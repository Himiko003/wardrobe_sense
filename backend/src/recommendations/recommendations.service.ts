import {
  Injectable,
  NotFoundException,
} from '@nestjs/common';

import { PrismaService } from '../database/prisma.service.js';
import { StorageService } from '../storage/storage.service.js';

import { GenerateOutfitsDto } from './dto/generate-outfits.dto.js';
import {
  analyzeWardrobe,
  type WardrobeGapReport,
} from './engine/wardrobe-gap-analyzer.js';
import { generateOutfits } from './engine/outfit-generator.js';
import type {
  EngineItem,
  RecommendationContext,
  UserStylePreferences,
} from './engine/types.js';

export interface FormattedOutfitItem {
  id: string;
  name: string;
  category: string;
  subcategory: string | null;
  primaryColor: string;
  secondaryColor: string | null;
  pattern: string;
  material: string | null;
  style: string | null;
  formality: number | null;
  isFavorite: boolean;
  wearCount: number;
  imageUrl: string | null;
}

export interface OutfitRecommendationDto {
  signature: string;
  score: number;
  matchPercentages: {
    styleMatch: number;
    colorHarmony: number;
    occasionMatch: number;
    weatherMatch: number;
    personalPreference: number;
  };
  explanation: string;
  items: FormattedOutfitItem[];
}

@Injectable()
export class RecommendationsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly storageService: StorageService,
  ) {}

  async getWardrobeGaps(userId: string): Promise<WardrobeGapReport> {
    const dbItems = await this.prisma.wardrobeItem.findMany({
      where: { userId, status: 'ACTIVE' },
      select: {
        id: true,
        name: true,
        category: true,
        subcategory: true,
        primaryColor: true,
        secondaryColor: true,
        pattern: true,
        material: true,
        style: true,
        formality: true,
        seasons: true,
        occasions: true,
        isFavorite: true,
        wearCount: true,
        lastWornAt: true,
      },
    });

    const engineItems = dbItems.map((item) => this.toEngineItem(item));

    return analyzeWardrobe(engineItems);
  }

  async generateOutfits(
    userId: string,
    input: GenerateOutfitsDto,
  ): Promise<{ recommendations: OutfitRecommendationDto[] }> {
    const dbItems = await this.prisma.wardrobeItem.findMany({
      where: { userId, status: 'ACTIVE' },
      include: {
        images: {
          where: { isPrimary: true },
          take: 1,
        },
      },
    });

    if (input.anchorItemId) {
      const anchorExists = dbItems.some((item) => item.id === input.anchorItemId);
      if (!anchorExists) {
        throw new NotFoundException(
          'Anchor item not found in your active wardrobe.',
        );
      }
    }

    const engineItems = dbItems.map((item) => this.toEngineItem(item));

    const context: RecommendationContext = {
      occasion: input.occasion,
      style: input.style,
      weather:
        input.temperatureC !== undefined
          ? {
              temperatureC: input.temperatureC,
              condition: input.condition,
            }
          : undefined,
      timeOfDay: input.timeOfDay,
      targetFormality: input.targetFormality,
      anchorItemId: input.anchorItemId,
      now: new Date(),
    };

    const storedPrefs = this.prisma.userStylePreference
      ? await this.prisma.userStylePreference.findUnique({
          where: { userId },
          select: {
            preferredStyles: true,
            preferredColors: true,
            occasions: true,
          },
        })
      : null;

    const preferences: UserStylePreferences = {
      preferredStyles:
        input.preferredStyles && input.preferredStyles.length > 0
          ? input.preferredStyles
          : (storedPrefs?.preferredStyles ?? []),
      preferredColors:
        input.preferredColors && input.preferredColors.length > 0
          ? input.preferredColors
          : (storedPrefs?.preferredColors ?? []),
      preferredOccasions: storedPrefs?.occasions ?? [],
    };

    const engineRecommendations = generateOutfits(
      engineItems,
      context,
      preferences,
      {
        limit: input.limit,
        excludeSignatures: input.excludeSignatures,
      },
    );

    const dbItemsById = new Map(dbItems.map((item) => [item.id, item]));

    const recommendations: OutfitRecommendationDto[] = engineRecommendations.map(
      (rec) => ({
        signature: rec.signature,
        score: rec.score,
        matchPercentages: {
          styleMatch: Math.round(rec.breakdown.style * 100),
          colorHarmony: Math.round(rec.breakdown.color * 100),
          occasionMatch: Math.round(rec.breakdown.occasion * 100),
          weatherMatch: Math.round(rec.breakdown.weather * 100),
          personalPreference: Math.round(rec.breakdown.preference * 100),
        },
        explanation: rec.explanation,
        items: rec.items.map((item) => {
          const dbItem = dbItemsById.get(item.id);
          const primaryImage = dbItem?.images?.[0];

          return {
            id: item.id,
            name: item.name,
            category: item.category,
            subcategory: item.subcategory,
            primaryColor: item.primaryColor,
            secondaryColor: item.secondaryColor,
            pattern: item.pattern,
            material: item.material,
            style: item.style,
            formality: item.formality,
            isFavorite: item.isFavorite,
            wearCount: item.wearCount,
            imageUrl: primaryImage
              ? this.storageService.getPublicUrl(primaryImage.objectKey)
              : null,
          };
        }),
      }),
    );

    return { recommendations };
  }

  private toEngineItem(item: {
    id: string;
    name: string;
    category: EngineItem['category'];
    subcategory: string | null;
    primaryColor: string;
    secondaryColor: string | null;
    pattern: EngineItem['pattern'];
    material: string | null;
    style: EngineItem['style'];
    formality: number | null;
    seasons: EngineItem['seasons'];
    occasions: EngineItem['occasions'];
    isFavorite: boolean;
    wearCount: number;
    lastWornAt: Date | null;
  }): EngineItem {
    return {
      id: item.id,
      name: item.name,
      category: item.category,
      subcategory: item.subcategory,
      primaryColor: item.primaryColor,
      secondaryColor: item.secondaryColor,
      pattern: item.pattern,
      material: item.material,
      style: item.style,
      formality: item.formality,
      seasons: item.seasons,
      occasions: item.occasions,
      isFavorite: item.isFavorite,
      wearCount: item.wearCount,
      lastWornAt: item.lastWornAt,
    };
  }
}

