import type {
  WardrobeCategory,
  WardrobeOccasion,
} from '../../generated/prisma/enums.js';

import {
  effectiveFormality,
  formalityBand,
  occasionMatch,
  type FormalityBand,
} from './attributes.js';
import { normalizeColor } from './color-engine.js';
import type { EngineItem } from './types.js';

export type InsightSeverity = 'INFO' | 'SUGGESTION' | 'WARNING';

export interface WardrobeInsight {
  code: string;
  severity: InsightSeverity;
  category?: WardrobeCategory;
  band?: FormalityBand;
  message: string;
  evidence?: Record<string, number | string>;
}

export interface WardrobeGapReport {
  summary: string;
  totalItems: number;
  strengths: WardrobeInsight[];
  gaps: WardrobeInsight[];
  /** Over-represented items the user probably does not need more of. */
  saturation: WardrobeInsight[];
  stats: {
    countsByCategory: Record<WardrobeCategory, number>;
    countsByBand: Record<FormalityBand, number>;
    neutralShare: number | null;
    averageFormality: number | null;
  };
}

interface CategoryRule {
  label: string;
  /** Below this the category is a gap. */
  min: number;
  /** At or above this the category is a strength. */
  strong: number;
}

/** Thresholds are data, not logic, so they are easy to tune later. */
const CATEGORY_RULES: Readonly<Record<WardrobeCategory, CategoryRule>> = {
  TOPS: { label: 'tops', min: 4, strong: 6 },
  BOTTOMS: { label: 'bottoms', min: 3, strong: 4 },
  FOOTWEAR: { label: 'footwear', min: 2, strong: 3 },
  OUTERWEAR: { label: 'outerwear', min: 1, strong: 2 },
  ACCESSORIES: { label: 'accessories', min: 1, strong: 3 },
};

const CATEGORIES = Object.keys(CATEGORY_RULES) as WardrobeCategory[];

/** Categories every outfit needs; used for formality-band gap detection. */
const CORE_CATEGORIES: readonly WardrobeCategory[] = [
  'TOPS',
  'BOTTOMS',
  'FOOTWEAR',
];

const TRACKED_OCCASIONS: ReadonlyArray<{
  occasion: WardrobeOccasion;
  label: string;
}> = [
  { occasion: 'WORK', label: 'work' },
  { occasion: 'DINNER', label: 'dinner' },
  { occasion: 'CAMPUS', label: 'campus' },
];

const BAND_LABEL: Readonly<Record<FormalityBand, string>> = {
  CASUAL: 'casual',
  SMART_CASUAL: 'smart-casual',
  FORMAL: 'formal',
};

const SATURATION_THRESHOLD = 3;
const MIN_ITEMS_FOR_ANALYSIS = 3;
const LOW_NEUTRAL_SHARE = 0.3;
const HIGH_NEUTRAL_SHARE = 0.9;

function emptyCategoryCounts(): Record<WardrobeCategory, number> {
  return { TOPS: 0, BOTTOMS: 0, OUTERWEAR: 0, FOOTWEAR: 0, ACCESSORIES: 0 };
}

function emptyBandCounts(): Record<FormalityBand, number> {
  return { CASUAL: 0, SMART_CASUAL: 0, FORMAL: 0 };
}

function bandOf(item: EngineItem): FormalityBand | null {
  const formality = effectiveFormality(item);

  return formality === null ? null : formalityBand(formality);
}

function round(value: number, digits = 2): number {
  const factor = 10 ** digits;

  return Math.round(value * factor) / factor;
}

/**
 * Analyzes a wardrobe and reports what is strong, what is missing and what
 * is over-represented. Pure and deterministic: same items, same report.
 *
 * Callers must pass only items that are actually wearable (ACTIVE).
 */
export function analyzeWardrobe(items: readonly EngineItem[]): WardrobeGapReport {
  const countsByCategory = emptyCategoryCounts();
  const countsByBand = emptyBandCounts();
  const bandByCategory: Record<WardrobeCategory, Record<FormalityBand, number>> =
    {
      TOPS: emptyBandCounts(),
      BOTTOMS: emptyBandCounts(),
      OUTERWEAR: emptyBandCounts(),
      FOOTWEAR: emptyBandCounts(),
      ACCESSORIES: emptyBandCounts(),
    };

  let formalitySum = 0;
  let formalityCount = 0;
  let neutralCount = 0;
  let colorCount = 0;

  for (const item of items) {
    countsByCategory[item.category] += 1;

    const formality = effectiveFormality(item);

    if (formality !== null) {
      const band = formalityBand(formality);
      countsByBand[band] += 1;
      bandByCategory[item.category][band] += 1;
      formalitySum += formality;
      formalityCount += 1;
    }

    const color = normalizeColor(item.primaryColor);

    if (color) {
      colorCount += 1;

      if (color.isNeutral) {
        neutralCount += 1;
      }
    }
  }

  const stats: WardrobeGapReport['stats'] = {
    countsByCategory,
    countsByBand,
    neutralShare: colorCount > 0 ? round(neutralCount / colorCount) : null,
    averageFormality:
      formalityCount > 0 ? round(formalitySum / formalityCount) : null,
  };

  if (items.length === 0) {
    return {
      summary:
        'Your wardrobe is empty. Add a few items and Wardrobe Sense will start analyzing it.',
      totalItems: 0,
      strengths: [],
      gaps: [],
      saturation: [],
      stats,
    };
  }

  const strengths: WardrobeInsight[] = [];
  const gaps: WardrobeInsight[] = [];

  // 1. Category coverage.
  for (const category of CATEGORIES) {
    const rule = CATEGORY_RULES[category];
    const count = countsByCategory[category];

    if (count < rule.min) {
      gaps.push({
        code: 'CATEGORY_GAP',
        severity: count === 0 && category !== 'ACCESSORIES' ? 'WARNING' : 'SUGGESTION',
        category,
        message:
          count === 0
            ? `You have no ${rule.label} yet.`
            : `You only have ${count} ${rule.label}; around ${rule.min} would give you flexibility.`,
        evidence: { count, recommendedMinimum: rule.min },
      });
    } else if (count >= rule.strong) {
      strengths.push({
        code: 'CATEGORY_STRONG',
        severity: 'INFO',
        category,
        message: `Strong ${rule.label} coverage (${count} items).`,
        evidence: { count },
      });
    }
  }

  // 2. Formality-band gaps inside the core categories.
  if (items.length >= MIN_ITEMS_FOR_ANALYSIS) {
    const strongestCasual = CORE_CATEGORIES.map((category) => ({
      category,
      count: bandByCategory[category].CASUAL,
    })).sort((a, b) => b.count - a.count)[0];

    for (const category of CORE_CATEGORIES) {
      const bands = bandByCategory[category];
      const covered = bands.CASUAL + bands.SMART_CASUAL + bands.FORMAL;

      if (covered === 0 || bands.SMART_CASUAL > 0 || bands.FORMAL > 0) {
        continue;
      }

      const rule = CATEGORY_RULES[category];
      const coverageNote =
        strongestCasual && strongestCasual.count >= 2
          ? `You already have strong coverage in casual ${CATEGORY_RULES[strongestCasual.category].label}. `
          : '';

      gaps.push({
        code: 'BAND_GAP',
        severity: 'SUGGESTION',
        category,
        band: 'SMART_CASUAL',
        message: `${coverageNote}Your wardrobe has a gap in smart-casual ${rule.label}.`,
        evidence: { casual: bands.CASUAL, smartCasual: 0 },
      });
    }

    const dominantBand = (Object.keys(countsByBand) as FormalityBand[]).sort(
      (a, b) => countsByBand[b] - countsByBand[a],
    )[0]!;
    const known = countsByBand.CASUAL + countsByBand.SMART_CASUAL + countsByBand.FORMAL;

    if (known >= MIN_ITEMS_FOR_ANALYSIS && countsByBand[dominantBand] / known >= 0.7) {
      strengths.push({
        code: 'BAND_STRONG',
        severity: 'INFO',
        band: dominantBand,
        message: `Your wardrobe leans ${BAND_LABEL[dominantBand]} (${Math.round(
          (countsByBand[dominantBand] / known) * 100,
        )}% of items).`,
        evidence: { share: round(countsByBand[dominantBand] / known) },
      });
    }
  }

  // 3. Occasion coverage: every core category needs a clearly tagged item.
  for (const { occasion, label } of TRACKED_OCCASIONS) {
    const missing = CORE_CATEGORIES.filter(
      (category) =>
        !items.some(
          (item) =>
            item.category === category &&
            item.occasions.length > 0 &&
            occasionMatch(item, occasion) >= 0.7,
        ),
    );

    if (missing.length === 0) {
      strengths.push({
        code: 'OCCASION_COVERED',
        severity: 'INFO',
        message: `You can put together a complete ${label} outfit.`,
        evidence: { occasion },
      });
    } else if (missing.length < CORE_CATEGORIES.length) {
      gaps.push({
        code: 'OCCASION_GAP',
        severity: 'SUGGESTION',
        message: `For ${label} outfits you are missing ${missing
          .map((category) => CATEGORY_RULES[category].label)
          .join(' and ')}.`,
        evidence: { occasion, missing: missing.join(',') },
      });
    }
  }

  // 4. Color balance.
  if (stats.neutralShare !== null && colorCount >= MIN_ITEMS_FOR_ANALYSIS) {
    if (stats.neutralShare < LOW_NEUTRAL_SHARE) {
      gaps.push({
        code: 'LOW_NEUTRALS',
        severity: 'SUGGESTION',
        message:
          'Very few neutral pieces. Black, white, grey, navy or beige basics make colorful items easier to combine.',
        evidence: { neutralShare: stats.neutralShare },
      });
    } else if (stats.neutralShare > HIGH_NEUTRAL_SHARE) {
      gaps.push({
        code: 'ALL_NEUTRALS',
        severity: 'INFO',
        message:
          'Your wardrobe is almost entirely neutral. A single accent color could add variety.',
        evidence: { neutralShare: stats.neutralShare },
      });
    } else {
      strengths.push({
        code: 'BALANCED_COLORS',
        severity: 'INFO',
        message: 'Good balance of neutral and colored pieces.',
        evidence: { neutralShare: stats.neutralShare },
      });
    }
  }

  // 5. Saturation: many near-identical items.
  const groups = new Map<
    string,
    { category: WardrobeCategory; color: string; kind: string; count: number }
  >();

  for (const item of items) {
    const color = normalizeColor(item.primaryColor)?.name ?? item.primaryColor.toLowerCase();
    const kind = (item.subcategory ?? '').trim().toLowerCase();
    const key = `${item.category}|${color}|${kind}`;
    const group = groups.get(key);

    if (group) {
      group.count += 1;
    } else {
      groups.set(key, { category: item.category, color, kind, count: 1 });
    }
  }

  const saturation: WardrobeInsight[] = [...groups.values()]
    .filter((group) => group.count >= SATURATION_THRESHOLD)
    .sort((a, b) => b.count - a.count || a.color.localeCompare(b.color))
    .map((group) => {
      const noun = group.kind || CATEGORY_RULES[group.category].label;

      return {
        code: 'SATURATION',
        severity: 'INFO' as const,
        category: group.category,
        message: `You already own ${group.count} ${group.color} ${noun}. More of the same adds little.`,
        evidence: { count: group.count, color: group.color },
      };
    });

  return {
    summary: buildSummary(items.length, strengths, gaps),
    totalItems: items.length,
    strengths,
    gaps,
    saturation,
    stats,
  };
}

function buildSummary(
  total: number,
  strengths: readonly WardrobeInsight[],
  gaps: readonly WardrobeInsight[],
): string {
  const priority = (gap: WardrobeInsight) =>
    gap.severity === 'WARNING' ? 0 : gap.code === 'BAND_GAP' ? 1 : 2;
  const topGap = [...gaps].sort((a, b) => priority(a) - priority(b))[0];
  const topStrength = strengths.find((s) => s.code === 'CATEGORY_STRONG');

  if (topGap && topStrength) {
    return `${topStrength.message} ${topGap.message}`;
  }

  if (topGap) {
    return topGap.message;
  }

  if (topStrength) {
    return `${topStrength.message} No major gaps found across ${total} items.`;
  }

  return `No major gaps found across ${total} items.`;
}
