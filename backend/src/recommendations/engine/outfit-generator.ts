import { explainOutfit } from './outfit-explainer.js';
import {
  buildEnvironment,
  scoreOutfit,
  type ScoringEnvironment,
} from './outfit-scorer.js';
import { mergeWeights, type ScoringWeights } from './scoring-weights.js';
import type {
  EngineItem,
  OutfitRecommendation,
  RecommendationContext,
  UserStylePreferences,
} from './types.js';

export interface GenerateOutfitOptions {
  /** Max outfits returned. Default 3. */
  limit?: number;
  /** Signatures the user has already seen (powers "regenerate"). */
  excludeSignatures?: ReadonlyArray<string>;
  weights?: Partial<ScoringWeights>;
  /** Beam width per slot before combining. Default 6. */
  candidatesPerSlot?: number;
}

type Slot = EngineItem['category'];

const DEFAULT_LIMIT = 3;
const DEFAULT_BEAM = 6;

export function outfitSignature(items: ReadonlyArray<EngineItem>): string {
  return items
    .map((item) => item.id)
    .sort()
    .join('|');
}

/** Number of items two outfits have in common. */
function overlap(
  a: ReadonlyArray<EngineItem>,
  b: ReadonlyArray<EngineItem>,
): number {
  const ids = new Set(a.map((item) => item.id));

  return b.filter((item) => ids.has(item.id)).length;
}

interface SlotPlan {
  slot: Slot;
  candidates: Array<EngineItem | null>;
}

function rankSlot(
  items: ReadonlyArray<EngineItem>,
  context: RecommendationContext,
  preferences: UserStylePreferences,
  weights: ScoringWeights,
  env: ScoringEnvironment,
  beam: number,
): EngineItem[] {
  return items
    .map((item) => ({
      item,
      score: scoreOutfit([item], context, preferences, weights, env).score,
    }))
    .sort((a, b) => b.score - a.score || a.item.id.localeCompare(b.item.id))
    .slice(0, beam)
    .map((entry) => entry.item);
}

function planSlots(
  wardrobe: ReadonlyArray<EngineItem>,
  context: RecommendationContext,
  preferences: UserStylePreferences,
  weights: ScoringWeights,
  env: ScoringEnvironment,
  beam: number,
  anchor: EngineItem | undefined,
): SlotPlan[] {
  const temperature = context.weather?.temperatureC;
  const plans: SlotPlan[] = [];

  const byCategory = (slot: Slot): EngineItem[] =>
    wardrobe.filter((item) => item.category === slot);

  const candidatesFor = (slot: Slot): EngineItem[] => {
    if (anchor?.category === slot) {
      return [anchor];
    }

    return rankSlot(byCategory(slot), context, preferences, weights, env, beam);
  };

  for (const slot of ['TOPS', 'BOTTOMS', 'FOOTWEAR'] as const) {
    const candidates = candidatesFor(slot);

    if (candidates.length > 0) {
      plans.push({ slot, candidates });
    }
  }

  // Outerwear: required when cold, optional when mild, ignored when hot.
  if (temperature !== undefined && temperature <= 22) {
    const candidates = candidatesFor('OUTERWEAR');

    if (candidates.length > 0) {
      const required = temperature <= 18 || anchor?.category === 'OUTERWEAR';

      plans.push({
        slot: 'OUTERWEAR',
        candidates: required ? candidates : [...candidates, null],
      });
    }
  } else if (anchor?.category === 'OUTERWEAR') {
    plans.push({ slot: 'OUTERWEAR', candidates: [anchor] });
  }

  // Accessories are always optional; at most one is added.
  const accessories = candidatesFor('ACCESSORIES').slice(0, 3);

  if (accessories.length > 0) {
    plans.push({
      slot: 'ACCESSORIES',
      candidates: anchor?.category === 'ACCESSORIES' ? accessories : [...accessories, null],
    });
  }

  return plans;
}

function combine(plans: ReadonlyArray<SlotPlan>): EngineItem[][] {
  let combinations: EngineItem[][] = [[]];

  for (const plan of plans) {
    const next: EngineItem[][] = [];

    for (const partial of combinations) {
      for (const candidate of plan.candidates) {
        next.push(candidate ? [...partial, candidate] : partial);
      }
    }

    combinations = next;
  }

  return combinations;
}

/**
 * Builds ranked outfits from the user's own wardrobe. Fully deterministic:
 * the same wardrobe, context and weights always yield the same result.
 */
export function generateOutfits(
  wardrobe: ReadonlyArray<EngineItem>,
  context: RecommendationContext,
  preferences: UserStylePreferences,
  options: GenerateOutfitOptions = {},
): OutfitRecommendation[] {
  const weights = mergeWeights(options.weights);
  const env = buildEnvironment(wardrobe);
  const limit = options.limit ?? DEFAULT_LIMIT;
  const beam = options.candidatesPerSlot ?? DEFAULT_BEAM;
  const excluded = new Set(options.excludeSignatures ?? []);

  const anchor = context.anchorItemId
    ? wardrobe.find((item) => item.id === context.anchorItemId)
    : undefined;

  const plans = planSlots(wardrobe, context, preferences, weights, env, beam, anchor);

  // A single garment is not an outfit.
  if (plans.length < 2) {
    return [];
  }

  const ranked = combine(plans)
    .filter((items) => hasValidCoreSlots(items))
    .map((items) => ({
      items,
      signature: outfitSignature(items),
      ...scoreOutfit(items, context, preferences, weights, env),
    }))
    .filter((candidate) => !excluded.has(candidate.signature))
    .sort(
      (a, b) =>
        b.score - a.score || a.signature.localeCompare(b.signature),
    );

  // Prefer visibly different outfits over near-duplicates that differ by
  // a single accessory.
  const selected: typeof ranked = [];

  for (const candidate of ranked) {
    if (selected.length >= limit) {
      break;
    }

    const tooSimilar = selected.some(
      (existing) =>
        overlap(existing.items, candidate.items) >
        Math.floor(candidate.items.length / 2),
    );

    if (!tooSimilar) {
      selected.push(candidate);
    }
  }

  // Backfill if diversity filtering left room (small wardrobes).
  for (const candidate of ranked) {
    if (selected.length >= limit) {
      break;
    }

    if (!selected.includes(candidate)) {
      selected.push(candidate);
    }
  }

  return selected.map((candidate) => ({
    items: candidate.items,
    score: Math.round(candidate.score * 10) / 10,
    breakdown: candidate.breakdown,
    signature: candidate.signature,
    explanation: explainOutfit(candidate.items, context, candidate.breakdown),
  }));
}

function hasValidCoreSlots(items: ReadonlyArray<EngineItem>): boolean {
  if (items.length < 2) {
    return false;
  }

  const hasTop = items.some((i) => i.category === 'TOPS');
  const hasBottom = items.some((i) => i.category === 'BOTTOMS');
  const hasDress = items.some(
    (i) =>
      i.category === 'TOPS' &&
      (i.subcategory?.toLowerCase().includes('dress') ?? false),
  );

  // Standard outfit requires TOPS + BOTTOMS; dress-based outfit can pair with FOOTWEAR/OUTERWEAR.
  return (hasTop && hasBottom) || hasDress;
}
