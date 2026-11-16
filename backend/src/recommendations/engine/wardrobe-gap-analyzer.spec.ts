import { describe, expect, it } from '@jest/globals';

import { demoWardrobe, makeItem } from './testing/item-factory.js';
import { analyzeWardrobe } from './wardrobe-gap-analyzer.js';

describe('wardrobe-gap-analyzer', () => {
  it('handles empty wardrobes gracefully', () => {
    const report = analyzeWardrobe([]);

    expect(report.totalItems).toBe(0);
    expect(report.strengths).toHaveLength(0);
    expect(report.gaps).toHaveLength(0);
    expect(report.saturation).toHaveLength(0);
    expect(report.summary).toContain('wardrobe is empty');
  });

  it('matches the product vision for the demo wardrobe', () => {
    const wardrobe = demoWardrobe();
    const report = analyzeWardrobe(wardrobe);

    expect(report.totalItems).toBe(11);

    // 1. Saturation: detects the 4 black t-shirts
    const tShirtSaturation = report.saturation.find(
      (s) => s.category === 'TOPS' && s.evidence?.color === 'black',
    );
    expect(tShirtSaturation).toBeDefined();
    expect(tShirtSaturation?.message).toContain('already own 4 black');

    // 2. Strong coverage in casual band
    const bandStrength = report.strengths.find((s) => s.code === 'BAND_STRONG');
    expect(bandStrength).toBeDefined();
    expect(bandStrength?.band).toBe('CASUAL');

    // 3. Gap in smart-casual footwear with context note
    const footwearGap = report.gaps.find(
      (g) => g.category === 'FOOTWEAR' && g.band === 'SMART_CASUAL',
    );
    expect(footwearGap).toBeDefined();
    expect(footwearGap?.message).toBe(
      'You already have strong coverage in casual tops. Your wardrobe has a gap in smart-casual footwear.',
    );

    // 4. Summary includes key insights
    expect(report.summary).toContain('casual tops');
  });

  it('identifies missing essential categories', () => {
    // Only tops provided
    const items = [
      makeItem({ category: 'TOPS', formality: 2 }),
      makeItem({ category: 'TOPS', formality: 2 }),
    ];
    const report = analyzeWardrobe(items);

    const missingBottoms = report.gaps.find(
      (g) => g.code === 'CATEGORY_GAP' && g.category === 'BOTTOMS',
    );
    const missingFootwear = report.gaps.find(
      (g) => g.code === 'CATEGORY_GAP' && g.category === 'FOOTWEAR',
    );

    expect(missingBottoms).toBeDefined();
    expect(missingBottoms?.severity).toBe('WARNING');
    expect(missingFootwear).toBeDefined();
  });

  it('calculates neutral and color balance stats correctly', () => {
    const items = [
      makeItem({ primaryColor: 'black' }),
      makeItem({ primaryColor: 'white' }),
      makeItem({ primaryColor: 'navy' }),
      makeItem({ primaryColor: 'grey' }),
    ];
    const report = analyzeWardrobe(items);

    expect(report.stats.neutralShare).toBe(1);
    expect(report.gaps.some((g) => g.code === 'ALL_NEUTRALS')).toBe(true);
  });
});
