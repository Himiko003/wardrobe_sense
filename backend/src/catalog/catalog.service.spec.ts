import { jest } from '@jest/globals';
import { CatalogService } from './catalog.service.js';
import { PrismaService } from '../database/prisma.service.js';
import { ProductCompatibilityEngine } from './engine/product-compatibility.engine.js';
import { RecommendationsService } from '../recommendations/recommendations.service.js';

describe('CatalogService', () => {
  let service: CatalogService;
  let mockPrisma: any;
  let mockCompatibilityEngine: any;
  let mockRecommendationsService: any;

  beforeEach(() => {
    mockPrisma = {
      product: {
        findMany: (jest.fn() as any).mockResolvedValue([
          {
            id: 'prod-1',
            name: 'Cream Overshirt',
            slug: 'cream-overshirt',
            price: 499000,
            status: 'PUBLISHED',
            brand: { name: 'Studio Minimal' },
            category: { name: 'Tops' },
            images: [],
            variants: [],
          },
        ]),
        count: (jest.fn() as any).mockResolvedValue(1),
        findFirst: (jest.fn() as any).mockResolvedValue({
          id: 'prod-1',
          name: 'Cream Overshirt',
          slug: 'cream-overshirt',
          price: 499000,
          status: 'PUBLISHED',
          brand: { name: 'Studio Minimal' },
          category: { name: 'Tops' },
          images: [],
          variants: [],
        }),
        findUnique: (jest.fn() as any).mockResolvedValue({
          id: 'prod-1',
          name: 'Cream Overshirt',
          wardrobeCategory: 'TOPS',
          primaryColor: 'cream',
        }),
      },
      wishlistItem: {
        findMany: (jest.fn() as any).mockResolvedValue([]),
        findUnique: (jest.fn() as any).mockResolvedValue(null),
      },
      wardrobeItem: {
        findMany: (jest.fn() as any).mockResolvedValue([]),
      },
      userStylePreference: {
        findUnique: (jest.fn() as any).mockResolvedValue(null),
      },
      category: {
        findMany: (jest.fn() as any).mockResolvedValue([
          { id: 'cat-1', name: 'Tops', slug: 'tops' },
        ]),
      },
      brand: {
        findMany: (jest.fn() as any).mockResolvedValue([
          { id: 'brand-1', name: 'Studio Minimal', slug: 'studio-minimal' },
        ]),
      },
    };

    mockCompatibilityEngine = {
      calculateCompatibility: (jest.fn() as any).mockReturnValue({
        productId: 'prod-1',
        overallScore: 88,
        colorScore: 90,
        styleScore: 85,
        occasionScore: 85,
        gapScore: 80,
        duplicatePenalty: 0,
        pairedItemIds: [],
        pairedItemCount: 0,
        explanation: 'Pairs well with your wardrobe items.',
      }),
    };

    mockRecommendationsService = {
      getWardrobeGaps: (jest.fn() as any).mockResolvedValue({
        summary: 'Balanced wardrobe',
        totalItems: 0,
        strengths: [],
        gaps: [],
        saturation: [],
        stats: {},
      }),
    };

    service = new CatalogService(
      mockPrisma as PrismaService,
      mockCompatibilityEngine as ProductCompatibilityEngine,
      mockRecommendationsService as RecommendationsService,
    );
  });

  it('retrieves paginated products with metadata', async () => {
    const result = await service.getProducts({});
    expect(result.items.length).toBe(1);
    expect(result.pagination.total).toBe(1);
    expect(result.items[0].name).toBe('Cream Overshirt');
  });

  it('retrieves single product by slug', async () => {
    const result = await service.getProductByIdOrSlug('cream-overshirt');
    expect(result.id).toBe('prod-1');
    expect(result.isWishlisted).toBe(false);
  });

  it('computes product compatibility for user', async () => {
    const result = await service.getProductCompatibility('prod-1', 'user-1');
    expect(result.overallScore).toBe(88);
    expect(result.explanation).toContain('Pairs well');
  });

  it('lists categories and brands', async () => {
    const categories = await service.getCategories();
    const brands = await service.getBrands();
    expect(categories.length).toBe(1);
    expect(brands.length).toBe(1);
  });
});

