import { Injectable } from '@nestjs/common';
import { Product, WardrobeItem, WardrobeStyle } from '../../generated/prisma/client.js';
import { colorCompatibility } from '../../recommendations/engine/color-engine.js';
import type { WardrobeGapReport, WardrobeInsight } from '../../recommendations/engine/wardrobe-gap-analyzer.js';

export interface ProductCompatibilityResult {
  productId: string;
  overallScore: number; // 0..100
  colorScore: number; // 0..100
  styleScore: number; // 0..100
  occasionScore: number; // 0..100
  gapScore: number; // 0..100
  duplicatePenalty: number; // 0..100
  pairedItemIds: string[];
  pairedItemCount: number;
  explanation: string;
  gapRecommendation?: string;
}

@Injectable()
export class ProductCompatibilityEngine {
  /**
   * Deterministically scores a commerce product against the user's active wardrobe,
   * style preferences, and detected wardrobe gaps.
   */
  calculateCompatibility(
    product: Product,
    wardrobeItems: WardrobeItem[],
    gapReport: WardrobeGapReport,
    userPreferences?: {
      preferredStyles?: WardrobeStyle[];
      preferredColors?: string[];
    },
  ): ProductCompatibilityResult {
    if (!wardrobeItems || wardrobeItems.length === 0) {
      return {
        productId: product.id,
        overallScore: 75,
        colorScore: 75,
        styleScore: 75,
        occasionScore: 75,
        gapScore: 80,
        duplicatePenalty: 0,
        pairedItemIds: [],
        pairedItemCount: 0,
        explanation: 'Great versatile piece to start building your wardrobe capsule.',
      };
    }

    // 1. Color Harmony with Complementary Categories
    // (A top pairs with bottoms/shoes; bottoms pair with tops/shoes, etc.)
    const complementaryItems = wardrobeItems.filter(
      (item) => item.category !== product.wardrobeCategory,
    );

    const targetItems = complementaryItems.length > 0 ? complementaryItems : wardrobeItems;

    const scoredPairs = targetItems.map((item) => {
      const colorHarmony = colorCompatibility(product.primaryColor, item.primaryColor);
      
      // Style match bonus
      let styleMatch = 0.7;
      if (product.style && item.style) {
        if (product.style === item.style) {
          styleMatch = 1.0;
        } else if (
          (product.style === 'SMART_CASUAL' && item.style === 'CASUAL') ||
          (product.style === 'CASUAL' && item.style === 'STREETWEAR') ||
          (product.style === 'MINIMAL' && item.style === 'CASUAL') ||
          (product.style === 'SMART_CASUAL' && item.style === 'MINIMAL')
        ) {
          styleMatch = 0.88;
        } else {
          styleMatch = 0.55;
        }
      }

      const pairScore = colorHarmony * 0.6 + styleMatch * 0.4;
      return { item, pairScore, colorHarmony, styleMatch };
    });

    // Sort by pair score descending
    scoredPairs.sort((a, b) => b.pairScore - a.pairScore);

    const topPairs = scoredPairs.slice(0, 5);
    const avgColorHarmony =
      topPairs.reduce((sum, p) => sum + p.colorHarmony, 0) / topPairs.length;
    const colorScore = Math.round(avgColorHarmony * 100);

    // 2. Style Score
    let styleScore = 75;
    if (userPreferences?.preferredStyles && userPreferences.preferredStyles.length > 0) {
      if (product.style && userPreferences.preferredStyles.includes(product.style)) {
        styleScore = 95;
      } else {
        styleScore = 70;
      }
    } else {
      const avgStyleMatch =
        topPairs.reduce((sum, p) => sum + p.styleMatch, 0) / topPairs.length;
      styleScore = Math.round(avgStyleMatch * 100);
    }

    // 3. Occasion Score
    let occasionScore = 75;
    if (product.occasions && product.occasions.length > 0) {
      const matchingOccasions = wardrobeItems.filter((it) =>
        it.occasions.some((occ) => product.occasions.includes(occ)),
      );
      occasionScore = Math.min(
        95,
        Math.max(65, Math.round((matchingOccasions.length / wardrobeItems.length) * 100)),
      );
    }

    // 4. Wardrobe Gap Boost
    let gapScore = 60;
    let gapRecommendation: string | undefined;

    const matchingGap = gapReport.gaps.find(
      (g: WardrobeInsight) =>
        g.category &&
        g.category.toUpperCase() === product.wardrobeCategory.toUpperCase(),
    );

    if (matchingGap) {
      gapScore = matchingGap.severity === 'WARNING' ? 98 : 88;
      gapRecommendation = matchingGap.message;
    }

    // 5. Duplicate / Overlap Penalty
    // If user already owns 3+ items with same category and same primary color
    const similarItems = wardrobeItems.filter(
      (it) =>
        it.category === product.wardrobeCategory &&
        it.primaryColor.toLowerCase() === product.primaryColor.toLowerCase(),
    );

    let duplicatePenalty = 0;
    if (similarItems.length >= 3) {
      duplicatePenalty = 25;
    } else if (similarItems.length === 2) {
      duplicatePenalty = 12;
    }

    // 6. Overall Weighted Score
    const rawOverall =
      colorScore * 0.3 +
      styleScore * 0.25 +
      occasionScore * 0.15 +
      gapScore * 0.3 -
      duplicatePenalty;

    const overallScore = Math.min(99, Math.max(15, Math.round(rawOverall)));

    const pairedItemIds = topPairs
      .filter((p) => p.pairScore >= 0.65)
      .map((p) => p.item.id);

    // 7. Editorial Explanation
    let explanation: string;
    const bestItem = topPairs[0]?.item;

    if (duplicatePenalty >= 20) {
      explanation = `You already own ${similarItems.length} similar ${product.primaryColor} ${product.wardrobeCategory.toLowerCase()} pieces. Consider pieces that expand your wardrobe diversity instead.`;
    } else if (matchingGap && bestItem) {
      explanation = `Fills your current ${product.wardrobeCategory.toLowerCase()} gap and pairs seamlessly with your ${bestItem.name}.`;
    } else if (bestItem && topPairs.length >= 2) {
      explanation = `Works with ${pairedItemIds.length} items in your wardrobe, creating versatile combinations with your ${bestItem.name} and ${topPairs[1].item.name}.`;
    } else if (bestItem) {
      explanation = `Coordinates well with your ${bestItem.name} and fits your signature aesthetic.`;
    } else {
      explanation = 'A versatile addition that complements your personal styling preferences.';
    }

    return {
      productId: product.id,
      overallScore,
      colorScore,
      styleScore,
      occasionScore,
      gapScore,
      duplicatePenalty,
      pairedItemIds,
      pairedItemCount: pairedItemIds.length,
      explanation,
      gapRecommendation,
    };
  }
}
