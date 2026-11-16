import { describe, expect, it } from '@jest/globals';

import { generateOutfits, outfitSignature } from './outfit-generator.js';
import { demoWardrobe, makeItem } from './testing/item-factory.js';
import type { RecommendationContext, UserStylePreferences } from './types.js';

describe('outfit-generator', () => {
  const defaultContext: RecommendationContext = {
    occasion: 'CAMPUS',
    style: 'CASUAL',
    weather: { temperatureC: 24 }, // warm weather -> outerwear optional
    now: new Date('2026-10-05T12:00:00Z'),
  };

  const defaultPreferences: UserStylePreferences = {
    preferredStyles: ['CASUAL', 'STREETWEAR'],
    preferredColors: ['black', 'beige', 'white'],
  };

  it('generates deterministic outfits from the demo wardrobe', () => {
    const wardrobe = demoWardrobe();
    const result1 = generateOutfits(wardrobe, defaultContext, defaultPreferences, {
      limit: 3,
    });
    const result2 = generateOutfits(wardrobe, defaultContext, defaultPreferences, {
      limit: 3,
    });

    expect(result1.length).toBeGreaterThan(0);
    expect(result1.length).toBeLessThanOrEqual(3);

    // Exact determinism: same items and identical signatures in the exact same order
    expect(result1.map((r) => r.signature)).toEqual(result2.map((r) => r.signature));
    expect(result1.map((r) => r.score)).toEqual(result2.map((r) => r.score));

    // Every outfit must have TOP, BOTTOM, FOOTWEAR
    for (const outfit of result1) {
      const categories = outfit.items.map((i) => i.category);
      expect(categories).toContain('TOPS');
      expect(categories).toContain('BOTTOMS');
      expect(categories).toContain('FOOTWEAR');
      expect(outfit.explanation).toBeTruthy();
    }
  });

  it('honors anchor item in all returned recommendations', () => {
    const wardrobe = demoWardrobe();
    const anchorId = 'cargo-olive'; // specific bottom

    const contextWithAnchor: RecommendationContext = {
      ...defaultContext,
      anchorItemId: anchorId,
    };

    const results = generateOutfits(wardrobe, contextWithAnchor, defaultPreferences, {
      limit: 3,
    });

    expect(results.length).toBeGreaterThan(0);
    for (const outfit of results) {
      expect(outfit.items.some((item) => item.id === anchorId)).toBe(true);
    }
  });

  it('requires outerwear in cold weather (temperature <= 18°C)', () => {
    const wardrobe = demoWardrobe();
    const coldContext: RecommendationContext = {
      ...defaultContext,
      weather: { temperatureC: 12 }, // cold weather
    };

    const results = generateOutfits(wardrobe, coldContext, defaultPreferences, {
      limit: 3,
    });

    expect(results.length).toBeGreaterThan(0);
    for (const outfit of results) {
      expect(outfit.items.some((i) => i.category === 'OUTERWEAR')).toBe(true);
    }
  });

  it('excludes already seen signatures to support regeneration', () => {
    const wardrobe = demoWardrobe();
    const firstRun = generateOutfits(wardrobe, defaultContext, defaultPreferences, {
      limit: 2,
    });
    expect(firstRun.length).toBe(2);

    const seenSignatures = firstRun.map((r) => r.signature);

    const secondRun = generateOutfits(wardrobe, defaultContext, defaultPreferences, {
      limit: 2,
      excludeSignatures: seenSignatures,
    });

    for (const outfit of secondRun) {
      expect(seenSignatures).not.toContain(outfit.signature);
    }
  });

  it('returns empty array when wardrobe lacks required categories', () => {
    // Only tops, no bottoms or footwear
    const incompleteWardrobe = [
      makeItem({ category: 'TOPS' }),
      makeItem({ category: 'TOPS' }),
    ];

    const results = generateOutfits(
      incompleteWardrobe,
      defaultContext,
      defaultPreferences,
    );

    expect(results).toHaveLength(0);
  });
});

