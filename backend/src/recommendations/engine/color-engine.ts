/**
 * Deterministic color utilities.
 *
 * Wardrobe items store free-text colors ("Dark Blue", "cream", "#1f2a44").
 * This module normalizes them to a profile and scores pairwise/palette
 * compatibility with classic color-theory rules, so color compatibility
 * never depends on an LLM.
 */

export interface ColorProfile {
  /** Canonical name, e.g. "navy". */
  name: string;
  /** 0..360 */
  hue: number;
  /** 0..1 */
  saturation: number;
  /** 0..1 */
  lightness: number;
  /** Neutrals pair with almost anything (black, white, grey, navy, beige...). */
  isNeutral: boolean;
}

export type ColorRelationship =
  | 'NEUTRAL_PAIR'
  | 'NEUTRAL_WITH_COLOR'
  | 'MONOCHROME'
  | 'ANALOGOUS'
  | 'COMPLEMENTARY'
  | 'TRIADIC'
  | 'CLASH';

interface ColorDefinition {
  hue: number;
  saturation: number;
  lightness: number;
  neutral: boolean;
}

const def = (
  hue: number,
  saturation: number,
  lightness: number,
  neutral = false,
): ColorDefinition => ({ hue, saturation, lightness, neutral });

const COLOR_TABLE: Readonly<Record<string, ColorDefinition>> = {
  // Neutrals
  black: def(0, 0, 0.05, true),
  white: def(0, 0, 1, true),
  'off white': def(45, 0.2, 0.96, true),
  ivory: def(55, 0.4, 0.95, true),
  cream: def(48, 0.5, 0.91, true),
  beige: def(40, 0.35, 0.82, true),
  sand: def(38, 0.4, 0.74, true),
  khaki: def(52, 0.3, 0.6, true),
  tan: def(34, 0.4, 0.55, true),
  camel: def(32, 0.5, 0.5, true),
  brown: def(25, 0.5, 0.25, true),
  chocolate: def(22, 0.55, 0.2, true),
  grey: def(0, 0, 0.5, true),
  'light grey': def(0, 0, 0.78, true),
  'dark grey': def(0, 0, 0.3, true),
  charcoal: def(210, 0.08, 0.22, true),
  silver: def(0, 0, 0.75, true),
  navy: def(222, 0.6, 0.2, true),
  denim: def(215, 0.45, 0.4, true),
  // Chromatic
  red: def(0, 0.8, 0.45),
  burgundy: def(345, 0.7, 0.25),
  maroon: def(0, 0.65, 0.25),
  wine: def(340, 0.55, 0.28),
  pink: def(340, 0.8, 0.8),
  rose: def(345, 0.6, 0.7),
  blush: def(10, 0.5, 0.85),
  coral: def(14, 0.85, 0.65),
  orange: def(28, 0.9, 0.5),
  rust: def(18, 0.7, 0.4),
  terracotta: def(14, 0.5, 0.5),
  mustard: def(45, 0.8, 0.45),
  yellow: def(55, 0.9, 0.55),
  gold: def(46, 0.8, 0.5),
  olive: def(70, 0.45, 0.3),
  green: def(120, 0.6, 0.4),
  'forest green': def(140, 0.5, 0.2),
  sage: def(110, 0.2, 0.6),
  mint: def(150, 0.5, 0.8),
  teal: def(180, 0.6, 0.3),
  turquoise: def(174, 0.7, 0.5),
  blue: def(220, 0.7, 0.5),
  'sky blue': def(200, 0.7, 0.7),
  'royal blue': def(225, 0.8, 0.45),
  purple: def(275, 0.6, 0.4),
  lavender: def(265, 0.6, 0.8),
  lilac: def(280, 0.4, 0.75),
  magenta: def(300, 0.8, 0.5),
};

const ALIASES: Readonly<Record<string, string>> = {
  gray: 'grey',
  'light gray': 'light grey',
  'dark gray': 'dark grey',
  offwhite: 'off white',
  'denim blue': 'denim',
  'dark blue': 'navy',
  'navy blue': 'navy',
  'light blue': 'sky blue',
  'baby blue': 'sky blue',
  'army green': 'olive',
  'dark green': 'forest green',
  'light green': 'mint',
  'off-white': 'off white',
  'bone': 'off white',
  'taupe': 'tan',
  'mocha': 'brown',
  'coffee': 'brown',
  'maroon red': 'maroon',
  'lime': 'green',
  'violet': 'purple',
  'fuchsia': 'magenta',
};

const LIGHTNESS_MODIFIERS: Readonly<Record<string, number>> = {
  light: 0.18,
  pale: 0.22,
  pastel: 0.25,
  dark: -0.18,
  deep: -0.15,
};

function clamp(value: number, min = 0, max = 1): number {
  return Math.min(max, Math.max(min, value));
}

function canonicalKey(raw: string): string {
  return raw
    .trim()
    .toLowerCase()
    .replace(/[_-]+/g, ' ')
    .replace(/\s+/g, ' ');
}

function hexToProfile(hex: string): ColorProfile | null {
  const match = /^#?([0-9a-f]{6})$/i.exec(hex.trim());

  if (!match?.[1]) {
    return null;
  }

  const value = parseInt(match[1], 16);
  const r = ((value >> 16) & 255) / 255;
  const g = ((value >> 8) & 255) / 255;
  const b = (value & 255) / 255;

  const max = Math.max(r, g, b);
  const min = Math.min(r, g, b);
  const lightness = (max + min) / 2;
  const delta = max - min;

  let hue = 0;
  let saturation = 0;

  if (delta !== 0) {
    saturation = delta / (1 - Math.abs(2 * lightness - 1));

    if (max === r) {
      hue = ((g - b) / delta) % 6;
    } else if (max === g) {
      hue = (b - r) / delta + 2;
    } else {
      hue = (r - g) / delta + 4;
    }

    hue = (hue * 60 + 360) % 360;
  }

  return {
    name: `#${match[1].toLowerCase()}`,
    hue,
    saturation,
    lightness,
    // Low saturation, or very dark/light, reads as a neutral.
    isNeutral: saturation < 0.15 || lightness < 0.12 || lightness > 0.92,
  };
}

function profileFromDefinition(
  name: string,
  definition: ColorDefinition,
  lightnessShift = 0,
): ColorProfile {
  return {
    name,
    hue: definition.hue,
    saturation: definition.saturation,
    lightness: clamp(definition.lightness + lightnessShift),
    isNeutral: definition.neutral,
  };
}

/**
 * Normalizes a free-text color. Returns null when the color is unknown so
 * callers can score it neutrally instead of guessing.
 */
export function normalizeColor(raw: string | null | undefined): ColorProfile | null {
  if (!raw?.trim()) {
    return null;
  }

  const hex = hexToProfile(raw);

  if (hex) {
    return hex;
  }

  const key = canonicalKey(raw);
  const resolved = ALIASES[key] ?? key;
  const direct = COLOR_TABLE[resolved];

  if (direct) {
    return profileFromDefinition(resolved, direct);
  }

  // "light olive", "dark red", ...
  const [modifier, ...rest] = resolved.split(' ');
  const shift = modifier ? LIGHTNESS_MODIFIERS[modifier] : undefined;

  if (shift !== undefined && rest.length > 0) {
    const baseKey = rest.join(' ');
    const base = COLOR_TABLE[ALIASES[baseKey] ?? baseKey];

    if (base) {
      return profileFromDefinition(resolved, base, shift);
    }
  }

  return null;
}

function hueDistance(a: number, b: number): number {
  const diff = Math.abs(a - b) % 360;

  return diff > 180 ? 360 - diff : diff;
}

export function describeRelationship(
  a: ColorProfile,
  b: ColorProfile,
): ColorRelationship {
  if (a.isNeutral && b.isNeutral) {
    return 'NEUTRAL_PAIR';
  }

  if (a.isNeutral || b.isNeutral) {
    return 'NEUTRAL_WITH_COLOR';
  }

  const distance = hueDistance(a.hue, b.hue);

  if (distance <= 22) {
    return 'MONOCHROME';
  }

  if (distance <= 60) {
    return 'ANALOGOUS';
  }

  if (distance >= 150) {
    return 'COMPLEMENTARY';
  }

  if (distance >= 105 && distance <= 135) {
    return 'TRIADIC';
  }

  return 'CLASH';
}

const RELATIONSHIP_SCORE: Readonly<Record<ColorRelationship, number>> = {
  NEUTRAL_PAIR: 0.9,
  NEUTRAL_WITH_COLOR: 0.85,
  MONOCHROME: 0.88,
  ANALOGOUS: 0.82,
  COMPLEMENTARY: 0.72,
  TRIADIC: 0.55,
  CLASH: 0.3,
};

/** 0..1 compatibility between two already-normalized colors. */
export function profileCompatibility(a: ColorProfile, b: ColorProfile): number {
  let score = RELATIONSHIP_SCORE[describeRelationship(a, b)];

  // Strong lightness contrast reads as intentional (black + white).
  if (a.isNeutral && b.isNeutral && Math.abs(a.lightness - b.lightness) >= 0.4) {
    score += 0.05;
  }

  // Two very dark neutrals with different undertones look muddy (black + navy).
  if (
    a.isNeutral &&
    b.isNeutral &&
    a.lightness < 0.25 &&
    b.lightness < 0.25 &&
    a.name !== b.name
  ) {
    score -= 0.12;
  }

  // Fully saturated brights against a neutral still work, but are bolder.
  const bright = [a, b].find(
    (color) => !color.isNeutral && color.saturation > 0.8,
  );

  if (bright && (a.isNeutral || b.isNeutral)) {
    score -= 0.07;
  }

  return clamp(score);
}

/** 0..1 pairwise compatibility. Unknown colors score neutrally. */
export function colorCompatibility(
  first: string | null | undefined,
  second: string | null | undefined,
): number {
  const a = normalizeColor(first);
  const b = normalizeColor(second);

  if (!a || !b) {
    return 0.6;
  }

  return profileCompatibility(a, b);
}

/**
 * 0..1 harmony of a whole palette: the average pairwise score, reduced when
 * the outfit spreads across too many distinct chromatic hues.
 */
export function paletteHarmony(colors: ReadonlyArray<string | null | undefined>): number {
  const profiles = colors
    .map((color) => normalizeColor(color))
    .filter((color): color is ColorProfile => color !== null);

  if (profiles.length < 2) {
    return 0.8;
  }

  let total = 0;
  let pairs = 0;

  for (let i = 0; i < profiles.length; i += 1) {
    for (let j = i + 1; j < profiles.length; j += 1) {
      const a = profiles[i];
      const b = profiles[j];

      if (!a || !b) {
        continue;
      }

      total += profileCompatibility(a, b);
      pairs += 1;
    }
  }

  const average = pairs === 0 ? 0.8 : total / pairs;

  const chromaticHueFamilies = new Set(
    profiles
      .filter((color) => !color.isNeutral)
      .map((color) => Math.round(color.hue / 30)),
  );

  const extraFamilies = Math.max(0, chromaticHueFamilies.size - 2);

  return clamp(average - extraFamilies * 0.12);
}

