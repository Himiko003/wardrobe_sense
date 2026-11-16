import type {
  WardrobeOccasion,
  WardrobeSeason,
  WardrobeStyle,
} from '../../generated/prisma/enums.js';

import type { EngineItem } from './types.js';

/**
 * Shared attribute rules used by the outfit scorer, the gap analyzer and
 * (later) the product compatibility engine. Pure data + pure functions.
 */

const STYLE_PAIR_AFFINITY: Readonly<Record<string, number>> = {
  'CASUAL|SMART_CASUAL': 0.65,
  'CASUAL|FORMAL': 0.2,
  'CASUAL|STREETWEAR': 0.8,
  'CASUAL|SPORTY': 0.7,
  'CASUAL|MINIMAL': 0.85,
  'CASUAL|VINTAGE': 0.7,
  'CASUAL|WORKWEAR': 0.6,
  'CASUAL|PREPPY': 0.65,
  'SMART_CASUAL|FORMAL': 0.8,
  'SMART_CASUAL|STREETWEAR': 0.4,
  'SMART_CASUAL|SPORTY': 0.25,
  'SMART_CASUAL|MINIMAL': 0.88,
  'SMART_CASUAL|VINTAGE': 0.6,
  'SMART_CASUAL|WORKWEAR': 0.85,
  'SMART_CASUAL|PREPPY': 0.88,
  'FORMAL|STREETWEAR': 0.1,
  'FORMAL|SPORTY': 0.05,
  'FORMAL|MINIMAL': 0.7,
  'FORMAL|VINTAGE': 0.45,
  'FORMAL|WORKWEAR': 0.75,
  'FORMAL|PREPPY': 0.7,
  'STREETWEAR|SPORTY': 0.75,
  'STREETWEAR|MINIMAL': 0.65,
  'STREETWEAR|VINTAGE': 0.65,
  'STREETWEAR|WORKWEAR': 0.55,
  'STREETWEAR|PREPPY': 0.3,
  'SPORTY|MINIMAL': 0.5,
  'SPORTY|VINTAGE': 0.35,
  'SPORTY|WORKWEAR': 0.3,
  'SPORTY|PREPPY': 0.25,
  'MINIMAL|VINTAGE': 0.6,
  'MINIMAL|WORKWEAR': 0.7,
  'MINIMAL|PREPPY': 0.7,
  'VINTAGE|WORKWEAR': 0.6,
  'VINTAGE|PREPPY': 0.65,
  'WORKWEAR|PREPPY': 0.7,
};

/** Score used whenever style information is missing or "OTHER". */
export const UNKNOWN_AFFINITY = 0.6;

/** 0..1 symmetric affinity between two styles. */
export function styleAffinity(
  a: WardrobeStyle | null | undefined,
  b: WardrobeStyle | null | undefined,
): number {
  if (!a || !b || a === 'OTHER' || b === 'OTHER') {
    return UNKNOWN_AFFINITY;
  }

  if (a === b) {
    return 1;
  }

  return (
    STYLE_PAIR_AFFINITY[`${a}|${b}`] ??
    STYLE_PAIR_AFFINITY[`${b}|${a}`] ??
    UNKNOWN_AFFINITY
  );
}

const STYLE_DEFAULT_FORMALITY: Readonly<Partial<Record<WardrobeStyle, number>>> = {
  FORMAL: 5,
  SMART_CASUAL: 3,
  WORKWEAR: 3,
  PREPPY: 3,
  MINIMAL: 2.5,
  VINTAGE: 2.5,
  CASUAL: 2,
  STREETWEAR: 2,
  SPORTY: 1,
};

/**
 * Explicit formality wins; otherwise it is inferred from style.
 * Returns null when neither is available.
 */
export function effectiveFormality(item: EngineItem): number | null {
  if (item.formality !== null) {
    return item.formality;
  }

  return item.style ? (STYLE_DEFAULT_FORMALITY[item.style] ?? null) : null;
}

export type FormalityBand = 'CASUAL' | 'SMART_CASUAL' | 'FORMAL';

export function formalityBand(formality: number): FormalityBand {
  if (formality <= 2.4) {
    return 'CASUAL';
  }

  if (formality < 4) {
    return 'SMART_CASUAL';
  }

  return 'FORMAL';
}

const OCCASION_TARGET_FORMALITY: Readonly<Partial<Record<WardrobeOccasion, number>>> = {
  CAMPUS: 2,
  CASUAL: 2,
  DAILY: 2,
  TRAVEL: 2,
  OUTDOOR: 2,
  SPORT: 1,
  WORK: 3.5,
  DINNER: 3.5,
  PARTY: 3.5,
  FORMAL_EVENT: 5,
};

export function targetFormalityFor(
  occasion: WardrobeOccasion | undefined,
  override?: number,
): number | undefined {
  if (override !== undefined) {
    return override;
  }

  return occasion ? OCCASION_TARGET_FORMALITY[occasion] : undefined;
}

const OCCASION_GROUPS: ReadonlyArray<ReadonlySet<WardrobeOccasion>> = [
  new Set<WardrobeOccasion>(['CAMPUS', 'CASUAL', 'DAILY', 'TRAVEL', 'OUTDOOR']),
  new Set<WardrobeOccasion>(['WORK', 'DINNER']),
  new Set<WardrobeOccasion>(['DINNER', 'PARTY', 'FORMAL_EVENT']),
  new Set<WardrobeOccasion>(['SPORT', 'OUTDOOR']),
];

export function occasionRelated(
  a: WardrobeOccasion,
  b: WardrobeOccasion,
): boolean {
  return OCCASION_GROUPS.some((group) => group.has(a) && group.has(b));
}

/** 0..1 for how well an item's tagged occasions cover the requested one. */
export function occasionMatch(
  item: EngineItem,
  occasion: WardrobeOccasion,
): number {
  if (item.occasions.length === 0) {
    return 0.55;
  }

  if (item.occasions.includes(occasion)) {
    return 1;
  }

  if (item.occasions.some((tagged) => occasionRelated(tagged, occasion))) {
    return 0.7;
  }

  return 0.2;
}

const SEASON_ORDER: ReadonlyArray<Exclude<WardrobeSeason, 'ALL_SEASON'>> = [
  'SPRING',
  'SUMMER',
  'AUTUMN',
  'WINTER',
];

export function desiredSeason(
  temperatureC: number,
): Exclude<WardrobeSeason, 'ALL_SEASON'> {
  if (temperatureC >= 26) {
    return 'SUMMER';
  }

  if (temperatureC >= 20) {
    return 'SPRING';
  }

  if (temperatureC >= 14) {
    return 'AUTUMN';
  }

  return 'WINTER';
}

const HEAVY_MATERIALS = ['wool', 'fleece', 'knit', 'cashmere', 'corduroy', 'sherpa'];
const LIGHT_MATERIALS = ['linen', 'mesh', 'chiffon'];

function seasonScore(item: EngineItem, desired: WardrobeSeason): number {
  if (item.seasons.length === 0) {
    return 0.6;
  }

  const desiredIndex = SEASON_ORDER.indexOf(
    desired as Exclude<WardrobeSeason, 'ALL_SEASON'>,
  );

  let best = 0;

  for (const season of item.seasons) {
    if (season === 'ALL_SEASON') {
      best = Math.max(best, 0.85);
      continue;
    }

    const index = SEASON_ORDER.indexOf(season);
    const distance = Math.min(
      Math.abs(index - desiredIndex),
      4 - Math.abs(index - desiredIndex),
    );

    best = Math.max(best, distance === 0 ? 1 : distance === 1 ? 0.55 : 0.15);
  }

  return best;
}

/** 0..1 weather suitability of a single item for a temperature. */
export function weatherSuitability(
  item: EngineItem,
  temperatureC: number,
): number {
  let score = seasonScore(item, desiredSeason(temperatureC));
  const material = item.material?.toLowerCase() ?? '';

  if (temperatureC >= 25 && HEAVY_MATERIALS.some((m) => material.includes(m))) {
    score *= 0.6;
  }

  if (temperatureC <= 15 && LIGHT_MATERIALS.some((m) => material.includes(m))) {
    score *= 0.7;
  }

  return score;
}
