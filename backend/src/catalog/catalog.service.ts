import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../database/prisma.service.js';
import { ProductCompatibilityEngine, ProductCompatibilityResult } from './engine/product-compatibility.engine.js';
import { RecommendationsService } from '../recommendations/recommendations.service.js';
import { GetProductsQueryDto, ProductSortOption } from './dto/get-products.dto.js';
import { Prisma } from '../generated/prisma/client.js';

@Injectable()
export class CatalogService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly compatibilityEngine: ProductCompatibilityEngine,
    private readonly recommendationsService: RecommendationsService,
  ) {}

  async getProducts(query: GetProductsQueryDto, userId?: string) {
    const {
      category,
      brand,
      style,
      minPrice,
      maxPrice,
      search,
      sort = ProductSortOption.FEATURED,
      page = 1,
      limit = 20,
    } = query;

    const skip = (page - 1) * limit;

    const where: Prisma.ProductWhereInput = {
      status: 'PUBLISHED',
    };

    if (category) {
      where.OR = [
        { category: { slug: category } },
        { wardrobeCategory: category.toUpperCase() as any },
      ];
    }

    if (brand) {
      where.brand = { slug: brand };
    }

    if (style) {
      where.style = style;
    }

    if (minPrice !== undefined || maxPrice !== undefined) {
      where.price = {};
      if (minPrice !== undefined) where.price.gte = minPrice;
      if (maxPrice !== undefined) where.price.lte = maxPrice;
    }

    if (search && search.trim().length > 0) {
      const term = search.trim();
      where.AND = [
        {
          OR: [
            { name: { contains: term, mode: 'insensitive' } },
            { description: { contains: term, mode: 'insensitive' } },
            { subcategory: { contains: term, mode: 'insensitive' } },
            { brand: { name: { contains: term, mode: 'insensitive' } } },
          ],
        },
      ];
    }

    let orderBy: Prisma.ProductOrderByWithRelationInput = { createdAt: 'desc' };
    switch (sort) {
      case ProductSortOption.NEWEST:
        orderBy = { publishedAt: 'desc' };
        break;
      case ProductSortOption.PRICE_ASC:
        orderBy = { price: 'asc' };
        break;
      case ProductSortOption.PRICE_DESC:
        orderBy = { price: 'desc' };
        break;
      case ProductSortOption.RATING:
        orderBy = { rating: 'desc' };
        break;
      case ProductSortOption.FEATURED:
      default:
        orderBy = { reviewCount: 'desc' };
        break;
    }

    const [items, total] = await Promise.all([
      this.prisma.product.findMany({
        where,
        include: {
          brand: true,
          category: true,
          images: {
            orderBy: [{ isPrimary: 'desc' }, { sortOrder: 'asc' }],
          },
          variants: {
            where: { isAvailable: true },
          },
        },
        orderBy,
        skip,
        take: limit,
      }),
      this.prisma.product.count({ where }),
    ]);

    // Check wishlisted status if userId provided
    let wishlistedProductIds = new Set<string>();
    if (userId) {
      const wishlisted = await this.prisma.wishlistItem.findMany({
        where: {
          userId,
          productId: { in: items.map((p) => p.id) },
        },
        select: { productId: true },
      });
      wishlistedProductIds = new Set(wishlisted.map((w) => w.productId));
    }

    const enrichedItems = items.map((product) => ({
      ...product,
      isWishlisted: wishlistedProductIds.has(product.id),
    }));

    return {
      items: enrichedItems,
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async getProductByIdOrSlug(idOrSlug: string, userId?: string) {
    const isUuid =
      /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(
        idOrSlug,
      );

    const product = await this.prisma.product.findFirst({
      where: isUuid ? { id: idOrSlug } : { slug: idOrSlug },
      include: {
        brand: true,
        category: true,
        images: {
          orderBy: [{ isPrimary: 'desc' }, { sortOrder: 'asc' }],
        },
        variants: {
          where: { isAvailable: true },
        },
      },
    });

    if (!product) {
      throw new NotFoundException(`Product not found: ${idOrSlug}`);
    }

    let isWishlisted = false;
    if (userId) {
      const wishlistItem = await this.prisma.wishlistItem.findUnique({
        where: {
          userId_productId: {
            userId,
            productId: product.id,
          },
        },
      });
      isWishlisted = !!wishlistItem;
    }

    return {
      ...product,
      isWishlisted,
    };
  }

  async getProductCompatibility(
    productId: string,
    userId: string,
  ): Promise<ProductCompatibilityResult & { pairedItems: any[] }> {
    const product = await this.prisma.product.findUnique({
      where: { id: productId },
    });

    if (!product) {
      throw new NotFoundException(`Product not found: ${productId}`);
    }

    const [wardrobeItems, gapReport, userPreference] = await Promise.all([
      this.prisma.wardrobeItem.findMany({
        where: { userId, status: 'ACTIVE' },
        include: {
          images: {
            orderBy: [{ isPrimary: 'desc' }, { sortOrder: 'asc' }],
            take: 1,
          },
        },
      }),
      this.recommendationsService.getWardrobeGaps(userId),
      this.prisma.userStylePreference.findUnique({
        where: { userId },
      }),
    ]);

    const compatibility = this.compatibilityEngine.calculateCompatibility(
      product,
      wardrobeItems,
      gapReport,
      userPreference || undefined,
    );

    // Fetch the specific paired owned items with image info
    const pairedItems = wardrobeItems
      .filter((it) => compatibility.pairedItemIds.includes(it.id))
      .map((it) => {
        const rawKey = it.images[0]?.objectKey;
        let imageUrl: string | null = null;
        if (rawKey) {
          imageUrl =
            rawKey.startsWith('http://') || rawKey.startsWith('https://')
              ? rawKey
              : `/uploads/${rawKey.replace(/^\/+/, '')}`;
        }
        return {
          id: it.id,
          name: it.name,
          category: it.category,
          subcategory: it.subcategory,
          primaryColor: it.primaryColor,
          imageUrl,
        };
      });

    return {
      ...compatibility,
      pairedItems,
    };
  }

  async getRecommendedProducts(userId: string, limit = 8) {
    const [wardrobeItems, gapReport, userPreference, products] = await Promise.all([
      this.prisma.wardrobeItem.findMany({
        where: { userId, status: 'ACTIVE' },
      }),
      this.recommendationsService.getWardrobeGaps(userId),
      this.prisma.userStylePreference.findUnique({
        where: { userId },
      }),
      this.prisma.product.findMany({
        where: { status: 'PUBLISHED' },
        include: {
          brand: true,
          category: true,
          images: {
            orderBy: [{ isPrimary: 'desc' }, { sortOrder: 'asc' }],
          },
          variants: {
            where: { isAvailable: true },
          },
        },
        take: 30, // Evaluate top candidates
      }),
    ]);

    // Score all candidate products against user wardrobe
    const scored = products.map((product) => {
      const compat = this.compatibilityEngine.calculateCompatibility(
        product,
        wardrobeItems,
        gapReport,
        userPreference || undefined,
      );
      return {
        product,
        compatibility: compat,
      };
    });

    // Sort descending by overall compatibility score
    scored.sort((a, b) => b.compatibility.overallScore - a.compatibility.overallScore);

    const topRecommendations = scored.slice(0, limit);

    return topRecommendations.map(({ product, compatibility }) => ({
      ...product,
      compatibilityScore: compatibility.overallScore,
      compatibilityExplanation: compatibility.explanation,
      gapRecommendation: compatibility.gapRecommendation,
    }));
  }

  async getCategories() {
    return this.prisma.category.findMany({
      orderBy: { displayOrder: 'asc' },
    });
  }

  async getBrands() {
    return this.prisma.brand.findMany({
      orderBy: { name: 'asc' },
    });
  }
}

