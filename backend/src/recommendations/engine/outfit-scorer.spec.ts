import { describe, expect, it } from '@jest/globals';

import { buildEnvironment, scoreOutfit } from './outfit-scorer.js';
import { DEFAULT_SCORING_WEIGHTS } from './scoring-weights.js';
import { makeItem } from './testing/item-factory.js';
import type { RecommendationContext, UserStylePreferences } from './types.js';

describe('outfit-scorer', () => {
  const defaultContext: RecommendationContext = {
    occasion: 'CASUAL',
    style: 'CASUAL',
    weather: { temperatureC: 22 },
    now: new Date('2026-10-05T12:00:00Z'),
  };

  const defaultPreferences: UserStylePreferences = {
    preferredStyles: ['CASUAL'],
    preferredColors: ['black', 'white'],
  };

  const basicOutfit = [
    makeItem({
      category: 'TOPS',
      primaryColor: 'black',
      style: 'CASUAL',
      formality: 2,
      occasions: ['CASUAL'],
      seasons: ['SPRING', 'SUMMER'],
    }),
    makeItem({
      category: 'BOTTOMS',
      primaryColor: 'beige',
      style: 'CASUAL',
      formality: 2,
      occasions: ['CASUAL'],
      seasons: ['SPRING', 'AUTUMN'],
    }),
    makeItem({
      category: 'FOOTWEAR',
      primaryColor: 'white',
      style: 'CASUAL',
      formality: 2,
      occasions: ['CASUAL'],
      seasons: ['ALL_SEASON'],
    }),
  ];

  it('calculates score within 0..100 with all normalized breakdown dimensions', () => {
    const env = buildEnvironment(basicOutfit);
    const scored = scoreOutfit(
      basicOutfit,
      defaultContext,
      defaultPreferences,
      DEFAULT_SCORING_WEIGHTS,
      env,
    );

    expect(scored.score).toBeGreaterThan(50);
    expect(scored.score).toBeLessThanOrEqual(100);

    expect(scored.breakdown.style).toBeGreaterThanOrEqual(0);
    expect(scored.breakdown.style).toBeLessThanOrEqual(1);
    expect(scored.breakdown.color).toBeGreaterThanOrEqual(0);
    expect(scored.breakdown.occasion).toBeGreaterThanOrEqual(0);
    expect(scored.breakdown.weather).toBeGreaterThanOrEqual(0);
    expect(scored.breakdown.preference).toBeGreaterThanOrEqual(0);
    expect(scored.breakdown.diversity).toBeGreaterThanOrEqual(0);
    expect(scored.breakdown.recentWearPenalty).toBeGreaterThanOrEqual(0);
  });

  it('penalizes items worn recently (within 48 hours)', () => {
    const recentlyWornOutfit = [
      makeItem({
        ...basicOutfit[0],
        lastWornAt: new Date('2026-10-05T08:00:00Z'), // 4 hours ago
      }),
      basicOutfit[1],
      basicOutfit[2],
    ];

    const env = buildEnvironment(recentlyWornOutfit);
    const scored = scoreOutfit(
      recentlyWornOutfit,
      defaultContext,
      defaultPreferences,
      DEFAULT_SCORING_WEIGHTS,
      env,
    );

    expect(scored.breakdown.recentWearPenalty).toBeGreaterThan(0);
  });

  it('penalizes style and formality mismatch for formal occasions', () => {
    const formalContext: RecommendationContext = {
      occasion: 'FORMAL_EVENT',
      style: 'FORMAL',
      weather: { temperatureC: 20 },
      now: new Date('2026-10-05T12:00:00Z'),
    };

    const env = buildEnvironment(basicOutfit);
    const scored = scoreOutfit(
      basicOutfit,
      formalContext,
      defaultPreferences,
      DEFAULT_SCORING_WEIGHTS,
      env,
    );

    // Casual outfit for a formal event should score noticeably lower on occasion & style
    expect(scored.breakdown.occasion).toBeLessThan(0.6);
  });
});

