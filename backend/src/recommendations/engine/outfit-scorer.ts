import {
  effectiveFormality,
  occasionMatch,
  styleAffinity,
  targetFormalityFor,
  weatherSuitability,
} from './attributes.js';
import { normalizeColor, paletteHarmony } from './color-engine.js';
import type { ScoringWeights } from './scoring-weights.js';
import type {
  EngineItem,
  RecommendationContext,
  ScoreBreakdown,
  UserStylePreferences,
} from './types.js';

const DAY_MS = 24 * 60 * 60 * 1000;
/** Items worn within this many days are discouraged from repeating. */
const RECENT_WEAR_WINDOW_DAYS = 7;

export interface ScoringEnvironment {
  /** Highest wearCount across the whole wardrobe; anchors diversity scoring. */
  maxWearCount: number;
}

export function buildEnvironment(
  wardrobe: ReadonlyArray<EngineItem>,
): ScoringEnvironment {
  return {
    maxWearCount: wardrobe.reduce(
      (max, item) => Math.max(max, item.wearCount),
      0,
    ),
  };
}

export interface ScoredOutfit {
  /** 0..100 */
  score: number;
  breakdown: ScoreBreakdown;
}

const clamp01 = (value: number): number => Math.min(1, Math.max(0, value));

const mean = (values: ReadonlyArray<number>, fallback: number): number =>
  values.length === 0
    ? fallback
    : values.reduce((sum, value) => sum + value, 0) / values.length;

function styleScore(
  items: ReadonlyArray<EngineItem>,
  context: RecommendationContext,
): number {
  if (context.style) {
    return mean(
      items.map((item) => styleAffinity(item.style, context.style)),
      0.6,
    );
  }

  // No explicit style requested: reward internal coherence.
  const affinities: number[] = [];

  for (let i = 0; i < items.length; i += 1) {
    for (let j = i + 1; j < items.length; j += 1) {
      affinities.push(styleAffinity(items[i]?.style, items[j]?.style));
    }
  }

  return mean(affinities, 0.8);
}

function colorScore(items: ReadonlyArray<EngineItem>): number {
  const harmony = paletteHarmony(items.map((item) => item.primaryColor));

  const patterned = items.filter(
    (item) => item.pattern !== 'SOLID' && item.pattern !== 'OTHER',
  ).length;

  // Two competing patterns rarely work without deliberate styling.
  const patternFactor = patterned >= 3 ? 0.65 : patterned === 2 ? 0.8 : 1;

  return clamp01(harmony * patternFactor);
}

function occasionScore(
  items: ReadonlyArray<EngineItem>,
  context: RecommendationContext,
): number {
  const target = targetFormalityFor(context.occasion, context.targetFormality);
  const formalities = items
    .map((item) => effectiveFormality(item))
    .filter((value): value is number => value !== null);

  const spread =
    formalities.length === 0
      ? 0
      : Math.max(...formalities) - Math.min(...formalities);

  // Pieces of very different formality look mismatched together.
  const coherence = 1 - Math.min(spread, 4) / 4;

  if (!context.occasion && target === undefined) {
    return clamp01(0.7 * (0.7 + 0.3 * coherence));
  }

  const perItem = items.map((item) => {
    const match = context.occasion ? occasionMatch(item, context.occasion) : 0.7;
    const formality = effectiveFormality(item);
    const fit =
      target === undefined || formality === null
        ? 0.6
        : 1 - Math.min(Math.abs(formality - target), 4) / 4;

    return 0.6 * match + 0.4 * fit;
  });

  return clamp01(mean(perItem, 0.6) * (0.7 + 0.3 * coherence));
}

function weatherScore(
  items: ReadonlyArray<EngineItem>,
  context: RecommendationContext,
): number {
  if (!context.weather) {
    // No information: constant across candidates so ranking is unaffected.
    return 0.75;
  }

  const { temperatureC } = context.weather;
  let score = mean(
    items.map((item) => weatherSuitability(item, temperatureC)),
    0.6,
  );

  const hasOuterwear = items.some((item) => item.category === 'OUTERWEAR');

  if (temperatureC <= 18 && !hasOuterwear) {
    score *= 0.8;
  }

  if (temperatureC >= 27 && hasOuterwear) {
    score *= 0.7;
  }

  return clamp01(score);
}

function preferenceScore(
  items: ReadonlyArray<EngineItem>,
  preferences: UserStylePreferences,
): number {
  const preferredColors = preferences.preferredColors
    .map((color) => normalizeColor(color))
    .filter((color) => color !== null);

  const preferredOccasions = preferences.preferredOccasions ?? [];
  const hasStylePrefs = preferences.preferredStyles.length > 0;
  const hasColorPrefs = preferredColors.length > 0;
  const hasOccasionPrefs = preferredOccasions.length > 0;

  if (
    !hasStylePrefs &&
    !hasColorPrefs &&
    !hasOccasionPrefs &&
    !items.some((i) => i.isFavorite)
  ) {
    return 0.6;
  }

  const perItem = items.map((item) => {
    const stylePart = hasStylePrefs
      ? item.style && preferences.preferredStyles.includes(item.style)
        ? 1
        : 0.45
      : 0.6;

    const color = normalizeColor(item.primaryColor);
    const colorPart = hasColorPrefs
      ? color && preferredColors.some((preferred) => preferred?.name === color.name)
        ? 1
        : 0.45
      : 0.6;

    const favoritePart = item.isFavorite ? 1 : 0.4;

    if (!hasOccasionPrefs) {
      return 0.45 * stylePart + 0.4 * colorPart + 0.15 * favoritePart;
    }

    const occasionPart = item.occasions.some((occ) =>
      preferredOccasions.includes(occ),
    )
      ? 1
      : 0.45;

    return (
      0.38 * stylePart +
      0.35 * colorPart +
      0.12 * occasionPart +
      0.15 * favoritePart
    );
  });

  return clamp01(mean(perItem, 0.6));
}

/** Rewards under-used pieces so the wardrobe is actually rotated. */
function diversityScore(
  items: ReadonlyArray<EngineItem>,
  env: ScoringEnvironment,
): number {
  return clamp01(
    mean(
      items.map((item) => 1 - item.wearCount / (env.maxWearCount + 1)),
      0.5,
    ),
  );
}

function recentWearPenalty(
  items: ReadonlyArray<EngineItem>,
  context: RecommendationContext,
): number {
  // The user chose the anchor on purpose; never penalize it.
  const considered = items.filter((item) => item.id !== context.anchorItemId);

  return clamp01(
    mean(
      considered.map((item) => {
        if (!item.lastWornAt) {
          return 0;
        }

        const days = (context.now.getTime() - item.lastWornAt.getTime()) / DAY_MS;

        return days < 0 ? 1 : Math.max(0, 1 - days / RECENT_WEAR_WINDOW_DAYS);
      }),
      0,
    ),
  );
}

export function scoreOutfit(
  items: ReadonlyArray<EngineItem>,
  context: RecommendationContext,
  preferences: UserStylePreferences,
  weights: ScoringWeights,
  env: ScoringEnvironment,
): ScoredOutfit {
  const breakdown: ScoreBreakdown = {
    style: styleScore(items, context),
    color: colorScore(items),
    occasion: occasionScore(items, context),
    weather: weatherScore(items, context),
    preference: preferenceScore(items, preferences),
    diversity: diversityScore(items, env),
    recentWearPenalty: recentWearPenalty(items, context),
  };

  const positiveWeight =
    weights.style +
    weights.color +
    weights.occasion +
    weights.weather +
    weights.preference +
    weights.diversity;

  const raw =
    weights.style * breakdown.style +
    weights.color * breakdown.color +
    weights.occasion * breakdown.occasion +
    weights.weather * breakdown.weather +
    weights.preference * breakdown.preference +
    weights.diversity * breakdown.diversity -
    weights.recentWearPenalty * breakdown.recentWearPenalty;

  return {
    score: clamp01(raw / positiveWeight) * 100,
    breakdown,
  };
}
