import type {
  WardrobeCategory,
  WardrobeOccasion,
  WardrobePattern,
  WardrobeSeason,
  WardrobeStyle,
} from '../../generated/prisma/enums.js';

/**
 * Minimal, persistence-agnostic view of a wardrobe item.
 *
 * The engine never touches Prisma or HTTP types, so it can be unit tested
 * without any infrastructure and reused by future callers (AI context
 * builder, shopping compatibility engine).
 */
export interface EngineItem {
  id: string;
  name: string;
  category: WardrobeCategory;
  subcategory: string | null;
  primaryColor: string;
  secondaryColor: string | null;
  pattern: WardrobePattern;
  material: string | null;
  style: WardrobeStyle | null;
  /** 1 (very casual) to 5 (very formal). */
  formality: number | null;
  seasons: WardrobeSeason[];
  occasions: WardrobeOccasion[];
  isFavorite: boolean;
  wearCount: number;
  lastWornAt: Date | null;
}

export type TimeOfDay = 'MORNING' | 'AFTERNOON' | 'EVENING' | 'NIGHT';

export interface WeatherContext {
  temperatureC: number;
  /** Free-form for now; reserved for a future weather provider. */
  condition?: 'CLEAR' | 'CLOUDY' | 'RAIN' | 'SNOW' | 'WINDY';
}

/**
 * Everything the engine needs to know about "right now".
 *
 * A weather API, calendar or dress-code source only has to produce this
 * shape; the engine itself never changes.
 */
export interface RecommendationContext {
  occasion?: WardrobeOccasion;
  /** Style the user explicitly asked for (e.g. "streetwear outfit"). */
  style?: WardrobeStyle;
  weather?: WeatherContext;
  timeOfDay?: TimeOfDay;
  /** Overrides the formality derived from the occasion (1-5). */
  targetFormality?: number;
  /** Item the outfit must be built around. */
  anchorItemId?: string;
  now: Date;
}

export interface UserStylePreferences {
  preferredStyles: WardrobeStyle[];
  /** Free-text color names; normalized by the color engine. */
  preferredColors: string[];
  preferredOccasions?: WardrobeOccasion[];
}

export interface ScoreBreakdown {
  /** All values are normalized to 0..1. */
  style: number;
  color: number;
  occasion: number;
  weather: number;
  preference: number;
  diversity: number;
  recentWearPenalty: number;
}

export interface OutfitRecommendation {
  items: EngineItem[];
  /** 0..100 weighted overall score. */
  score: number;
  breakdown: ScoreBreakdown;
  /** Stable identity for de-duplication and "regenerate". */
  signature: string;
  explanation: string;
}
