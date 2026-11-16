import { ProductCompatibilityEngine } from './product-compatibility.engine.js';
import { Product, WardrobeItem } from '../../generated/prisma/client.js';
import { WardrobeGapReport } from '../../recommendations/engine/wardrobe-gap-analyzer.js';

describe('ProductCompatibilityEngine', () => {
  let engine: ProductCompatibilityEngine;

  beforeEach(() => {
    engine = new ProductCompatibilityEngine();
  });

  const mockProduct = (overrides: Partial<Product> = {}): Product => ({
    id: 'prod-overshirt-1',
    name: 'Cream Heavyweight Overshirt',
    slug: 'cream-heavyweight-overshirt',
    description: 'Minimalist overshirt',
    brandId: 'brand-1',
    categoryId: 'cat-1',
    wardrobeCategory: 'TOPS',
    subcategory: 'Overshirt',
    primaryColor: 'cream',
    secondaryColor: null,
    pattern: 'SOLID',
    material: 'Cotton',
    style: 'SMART_CASUAL',
    formality: 2,
    seasons: ['SPRING', 'AUTUMN'],
    occasions: ['CASUAL', 'CAMPUS'],
    price: 499000 as any,
    compareAtPrice: 649000 as any,
    currency: 'IDR',
    rating: 4.9,
    reviewCount: 38,
    status: 'PUBLISHED',
    publishedAt: new Date(),
    createdAt: new Date(),
    updatedAt: new Date(),
    ...overrides,
  });

  const mockWardrobeItems: WardrobeItem[] = [
    {
      id: 'item-bottom-1',
      userId: 'user-1',
      name: 'Relaxed Black Cargo Pants',
      category: 'BOTTOMS',
      subcategory: 'Cargo',
      primaryColor: 'black',
      secondaryColor: null,
      pattern: 'SOLID',
      material: 'Ripstop',
      style: 'STREETWEAR',
      formality: 2,
      seasons: ['ALL_SEASON'],
      occasions: ['CASUAL', 'CAMPUS'],
      size: '32',
      brand: 'Zara',
      purchasePrice: 400000 as any,
      currency: 'IDR',
      purchaseDate: null,
      isFavorite: true,
      status: 'ACTIVE',
      wearCount: 3,
      lastWornAt: null,
      notes: null,
      archivedAt: null,
      createdAt: new Date(),
      updatedAt: new Date(),
    },
    {
      id: 'item-shoe-1',
      userId: 'user-1',
      name: 'Minimal White Leather Court Sneakers',
      category: 'FOOTWEAR',
      subcategory: 'Sneakers',
      primaryColor: 'white',
      secondaryColor: null,
      pattern: 'SOLID',
      material: 'Leather',
      style: 'MINIMAL',
      formality: 2,
      seasons: ['ALL_SEASON'],
      occasions: ['CASUAL', 'DAILY'],
      size: '42',
      brand: 'Common Projects',
      purchasePrice: 1200000 as any,
      currency: 'IDR',
      purchaseDate: null,
      isFavorite: true,
      status: 'ACTIVE',
      wearCount: 8,
      lastWornAt: null,
      notes: null,
      archivedAt: null,
      createdAt: new Date(),
      updatedAt: new Date(),
    },
  ];

  const emptyGapReport: WardrobeGapReport = {
    summary: 'Balanced wardrobe',
    totalItems: 2,
    strengths: [],
    gaps: [],
    saturation: [],
    stats: {
      countsByCategory: {
        TOPS: 0,
        BOTTOMS: 1,
        FOOTWEAR: 1,
        OUTERWEAR: 0,
        ACCESSORIES: 0,
      },
      countsByBand: { CASUAL: 2, SMART_CASUAL: 0, FORMAL: 0 },
      neutralShare: 1.0,
      averageFormality: 2,
    },
  };

  it('calculates high compatibility when product colors pair with owned bottoms and footwear', () => {
    const product = mockProduct();
    const result = engine.calculateCompatibility(
      product,
      mockWardrobeItems,
      emptyGapReport,
    );

    expect(result.overallScore).toBeGreaterThanOrEqual(70);
    expect(result.colorScore).toBeGreaterThanOrEqual(75);
    expect(result.pairedItemIds.length).toBeGreaterThan(0);
    expect(result.pairedItemIds).toContain('item-bottom-1');
  });

  it('boosts gap score and explanation when product fills a detected wardrobe gap', () => {
    const footwearProduct = mockProduct({
      id: 'prod-boots-1',
      name: 'Black Leather Chelsea Boots',
      wardrobeCategory: 'FOOTWEAR',
      primaryColor: 'black',
      style: 'SMART_CASUAL',
    });

    const gapReportWithFootwearGap: WardrobeGapReport = {
      ...emptyGapReport,
      gaps: [
        {
          code: 'GAP_FOOTWEAR',
          severity: 'WARNING',
          category: 'FOOTWEAR',
          message: 'Missing versatile footwear for smart-casual events',
        },
      ],
    };

    const result = engine.calculateCompatibility(
      footwearProduct,
      mockWardrobeItems,
      gapReportWithFootwearGap,
    );

    expect(result.gapScore).toBe(98);
    expect(result.gapRecommendation).toContain('Missing versatile footwear');
    expect(result.explanation).toContain('Fills your current footwear gap');
  });

  it('applies duplicate penalty when user already owns multiple items in identical category & color', () => {
    const blackTopProduct = mockProduct({
      id: 'prod-tee-black',
      name: 'Oversized Black Tee',
      wardrobeCategory: 'TOPS',
      primaryColor: 'black',
    });

    const wardrobeWithManyBlackTops: WardrobeItem[] = [
      ...mockWardrobeItems,
      {
        ...mockWardrobeItems[0],
        id: 'top-1',
        category: 'TOPS',
        primaryColor: 'black',
        name: 'Black Tee 1',
      },
      {
        ...mockWardrobeItems[0],
        id: 'top-2',
        category: 'TOPS',
        primaryColor: 'black',
        name: 'Black Tee 2',
      },
      {
        ...mockWardrobeItems[0],
        id: 'top-3',
        category: 'TOPS',
        primaryColor: 'black',
        name: 'Black Tee 3',
      },
    ];

    const result = engine.calculateCompatibility(
      blackTopProduct,
      wardrobeWithManyBlackTops,
      emptyGapReport,
    );

    expect(result.duplicatePenalty).toBe(25);
    expect(result.explanation).toContain('You already own 3 similar black tops pieces');
  });
});

