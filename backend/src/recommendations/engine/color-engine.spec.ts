import {
  colorCompatibility,
  describeRelationship,
  normalizeColor,
  paletteHarmony,
} from './color-engine.js';

describe('color engine', () => {
  describe('normalizeColor', () => {
    it('returns null for empty or unknown colors', () => {
      expect(normalizeColor(null)).toBeNull();
      expect(normalizeColor('   ')).toBeNull();
      expect(normalizeColor('zorple')).toBeNull();
    });

    it('is case/whitespace/separator insensitive', () => {
      expect(normalizeColor('  Off-White ')?.name).toBe('off white');
      expect(normalizeColor('FOREST_GREEN')?.name).toBe('forest green');
    });

    it('resolves aliases', () => {
      expect(normalizeColor('Gray')?.name).toBe('grey');
      expect(normalizeColor('Denim Blue')?.name).toBe('denim');
      expect(normalizeColor('Dark Blue')?.name).toBe('navy');
    });

    it('applies lightness modifiers to known base colors', () => {
      const base = normalizeColor('olive');
      const light = normalizeColor('light olive');
      const dark = normalizeColor('dark olive');

      expect(light!.lightness).toBeGreaterThan(base!.lightness);
      expect(dark!.lightness).toBeLessThan(base!.lightness);
    });

    it('parses hex colors and flags neutrals', () => {
      expect(normalizeColor('#000000')?.isNeutral).toBe(true);
      expect(normalizeColor('#ff0000')?.isNeutral).toBe(false);
      expect(normalizeColor('#ff0000')?.hue).toBeCloseTo(0, 0);
    });

    it('treats core basics as neutrals', () => {
      for (const color of ['black', 'white', 'navy', 'beige', 'charcoal']) {
        expect(normalizeColor(color)?.isNeutral).toBe(true);
      }

      expect(normalizeColor('red')?.isNeutral).toBe(false);
    });
  });

  describe('describeRelationship', () => {
    it('classifies neutral pairings', () => {
      const black = normalizeColor('black')!;
      const white = normalizeColor('white')!;
      const red = normalizeColor('red')!;

      expect(describeRelationship(black, white)).toBe('NEUTRAL_PAIR');
      expect(describeRelationship(black, red)).toBe('NEUTRAL_WITH_COLOR');
    });

    it('classifies chromatic hue relationships', () => {
      const blue = normalizeColor('blue')!;
      const teal = normalizeColor('teal')!;
      const orange = normalizeColor('orange')!;
      const purple = normalizeColor('purple')!;

      expect(describeRelationship(blue, normalizeColor('royal blue')!)).toBe(
        'MONOCHROME',
      );
      expect(describeRelationship(blue, normalizeColor('sky blue')!)).toBe(
        'MONOCHROME',
      );
      expect(describeRelationship(blue, orange)).toBe('COMPLEMENTARY');
      expect(describeRelationship(blue, purple)).toBe('ANALOGOUS');
      expect(describeRelationship(teal, orange)).not.toBe('NEUTRAL_PAIR');
    });
  });

  describe('colorCompatibility', () => {
    it('scores neutral combinations high and clashes low', () => {
      expect(colorCompatibility('black', 'white')).toBeGreaterThan(0.9);
      expect(colorCompatibility('white', 'blue')).toBeGreaterThan(0.8);
      expect(colorCompatibility('red', 'green')).toBeLessThan(0.7);
      expect(colorCompatibility('orange', 'purple')).toBeLessThan(0.6);
    });

    it('penalizes muddy dark-neutral combinations', () => {
      expect(colorCompatibility('black', 'navy')).toBeLessThan(
        colorCompatibility('black', 'beige'),
      );
    });

    it('is symmetric', () => {
      expect(colorCompatibility('olive', 'cream')).toBeCloseTo(
        colorCompatibility('cream', 'olive'),
        5,
      );
    });

    it('scores unknown colors neutrally', () => {
      expect(colorCompatibility('zorple', 'black')).toBe(0.6);
    });
  });

  describe('paletteHarmony', () => {
    it('rewards all-neutral palettes', () => {
      expect(paletteHarmony(['black', 'white', 'charcoal'])).toBeGreaterThan(0.8);
    });

    it('penalizes palettes with many distinct chromatic hues', () => {
      const restrained = paletteHarmony(['black', 'white', 'blue']);
      const busy = paletteHarmony(['red', 'green', 'purple', 'yellow']);

      expect(restrained).toBeGreaterThan(busy);
    });

    it('returns a safe default for a single color', () => {
      expect(paletteHarmony(['black'])).toBe(0.8);
    });

    it('is always within 0..1', () => {
      const value = paletteHarmony(['red', 'green', 'purple', 'yellow', 'teal']);

      expect(value).toBeGreaterThanOrEqual(0);
      expect(value).toBeLessThanOrEqual(1);
    });
  });
});
