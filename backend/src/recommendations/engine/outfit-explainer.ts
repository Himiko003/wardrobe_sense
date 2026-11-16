import { normalizeColor } from './color-engine.js';
import type {
  EngineItem,
  RecommendationContext,
  ScoreBreakdown,
} from './types.js';

const STYLE_LABELS: Readonly<Record<string, string>> = {
  CASUAL: 'relaxed casual',
  SMART_CASUAL: 'smart-casual',
  FORMAL: 'formal',
  STREETWEAR: 'streetwear',
  SPORTY: 'sporty',
  MINIMAL: 'minimal',
  VINTAGE: 'vintage',
  WORKWEAR: 'workwear',
  PREPPY: 'preppy',
};

function dominantStyleLabel(
  items: ReadonlyArray<EngineItem>,
  requested?: string,
): string | null {
  if (requested && STYLE_LABELS[requested]) {
    return STYLE_LABELS[requested] ?? null;
  }

  const counts = new Map<string, number>();

  for (const item of items) {
    if (item.style && STYLE_LABELS[item.style]) {
      counts.set(item.style, (counts.get(item.style) ?? 0) + 1);
    }
  }

  const [top] = [...counts.entries()].sort(
    (a, b) => b[1] - a[1] || a[0].localeCompare(b[0]),
  );

  return top ? (STYLE_LABELS[top[0]] ?? null) : null;
}

function paletteDescription(
  items: ReadonlyArray<EngineItem>,
  colorScore: number,
): string {
  const profiles = items
    .map((item) => normalizeColor(item.primaryColor))
    .filter((profile) => profile !== null);

  const names = [...new Set(profiles.map((profile) => profile.name))];
  const chromatic = profiles.filter((profile) => !profile.isNeutral);
  const chromaticNames = [...new Set(chromatic.map((profile) => profile.name))];

  if (profiles.length === 0) {
    return 'A balanced combination';
  }

  if (chromatic.length === 0) {
    return `A restrained neutral palette (${names.slice(0, 3).join(', ')})`;
  }

  if (chromaticNames.length === 1) {
    return `A neutral base with ${chromaticNames[0]} as the accent`;
  }

  return colorScore >= 0.75
    ? `Closely related colors (${names.slice(0, 3).join(', ')})`
    : 'A bold mix of colors';
}

/**
 * Deterministic, template-based explanation. Phase 5 may layer an LLM
 * rewrite on top, but the app stays useful without AI.
 */
export function explainOutfit(
  items: ReadonlyArray<EngineItem>,
  context: RecommendationContext,
  breakdown: ScoreBreakdown,
): string {
  const palette = paletteDescription(items, breakdown.color);
  const style = dominantStyleLabel(items, context.style);

  let sentence = style
    ? `${palette} with a ${style} aesthetic`
    : palette;

  if (context.occasion) {
    sentence += `, suited to ${context.occasion.toLowerCase().replace('_', ' ')}`;
  }

  if (context.weather) {
    const temperature = Math.round(context.weather.temperatureC);

    sentence +=
      breakdown.weather >= 0.7
        ? ` and comfortable at ${temperature}°C`
        : `, though it is not an ideal match for ${temperature}°C`;
  }

  sentence += '.';

  if (breakdown.recentWearPenalty === 0 && breakdown.diversity >= 0.7) {
    sentence += " It also rotates in pieces you haven't worn much.";
  }

  return sentence;
}
