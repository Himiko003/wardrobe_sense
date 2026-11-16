/**
 * Configurable weights for the outfit scorer.
 *
 * Weights live here (not inside widgets or the scorer body) so they can be
 * tuned, A/B tested or later overridden per user without touching the
 * algorithm.
 */
export interface ScoringWeights {
  style: number;
  color: number;
  occasion: number;
  weather: number;
  preference: number;
  diversity: number;
  /** Subtracted from the total; larger means "avoid repeating recent wears". */
  recentWearPenalty: number;
}

export const DEFAULT_SCORING_WEIGHTS: Readonly<ScoringWeights> = {
  style: 0.2,
  color: 0.22,
  occasion: 0.22,
  weather: 0.14,
  preference: 0.1,
  diversity: 0.07,
  recentWearPenalty: 0.12,
};

export function mergeWeights(
  overrides?: Partial<ScoringWeights>,
): ScoringWeights {
  return { ...DEFAULT_SCORING_WEIGHTS, ...overrides };
}
