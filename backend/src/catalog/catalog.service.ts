import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
  Optional,
} from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import { PrismaService } from '../database/prisma.service.js';
import { ProductCompatibilityEngine, ProductCompatibilityResult } from './engine/product-compatibility.engine.js';
import { RecommendationsService } from '../recommendations/recommendations.service.js';
import { GetProductsQueryDto, ProductSortOption } from './dto/get-products.dto.js';
import { CreateProductReviewDto } from './dto/create-product-review.dto.js';
import { validateImageBufferOrThrow } from '../common/utils/image-validation.js';
import { StorageService } from '../storage/storage.service.js';
import { OrderStatus, Prisma, ProductStatus, WardrobeCategory } from '../generated/prisma/client.js';

const CATEGORY_ALIAS_MAP: Record<string, WardrobeCategory> = {
  top: WardrobeCategory.TOPS,
  tops: WardrobeCategory.TOPS,
  shirt: WardrobeCategory.TOPS,
  shirts: WardrobeCategory.TOPS,
  bottom: WardrobeCategory.BOTTOMS,
  bottoms: WardrobeCategory.BOTTOMS,
  pants: WardrobeCategory.BOTTOMS,
  trousers: WardrobeCategory.BOTTOMS,
  outerwear: WardrobeCategory.OUTERWEAR,
  jacket: WardrobeCategory.OUTERWEAR,
  jackets: WardrobeCategory.OUTERWEAR,
  shoes: WardrobeCategory.FOOTWEAR,
  shoe: WardrobeCategory.FOOTWEAR,
  footwear: WardrobeCategory.FOOTWEAR,
  accessory: WardrobeCategory.ACCESSORIES,
  accessories: WardrobeCategory.ACCESSORIES,
};

const UUID_REGEX =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

const REVIEW_QUALIFYING_ORDER_STATUSES: OrderStatus[] = [
  OrderStatus.DELIVERED,
];

@Injectable()
export class CatalogService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly compatibilityEngine: ProductCompatibilityEngine,
    private readonly recommendationsService: RecommendationsService,
    @Optional() private readonly storageService?: StorageService,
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

    if (
      minPrice !== undefined &&
      maxPrice !== undefined &&
      minPrice > maxPrice
    ) {
      throw new BadRequestException('minPrice cannot exceed maxPrice.');
    }

    const skip = (page - 1) * limit;

    const where: Prisma.ProductWhereInput = {
      status: 'PUBLISHED',
    };

    if (category && category.trim().length > 0) {
      const trimmedCategory = category.trim();
      const lowerCategory = trimmedCategory.toLowerCase();
      const upperCategory = trimmedCategory.toUpperCase();
      const validEnums = Object.values(WardrobeCategory) as string[];
      const mappedEnum = validEnums.includes(upperCategory)
        ? (upperCategory as WardrobeCategory)
        : CATEGORY_ALIAS_MAP[lowerCategory];

      if (UUID_REGEX.test(trimmedCategory)) {
        where.categoryId = trimmedCategory;
      } else if (mappedEnum) {
        where.OR = [
          { category: { slug: lowerCategory } },
          { wardrobeCategory: mappedEnum },
        ];
      } else {
        const existingCategory =
          typeof this.prisma.category?.findUnique === 'function'
            ? await this.prisma.category.findUnique({
                where: { slug: lowerCategory },
                select: { id: true },
              })
            : null;
        if (!existingCategory) {
          throw new BadRequestException(`Invalid category filter: ${category}`);
        }
        where.categoryId = existingCategory.id;
      }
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

    let primaryOrderBy: Prisma.ProductOrderByWithRelationInput = {
      createdAt: 'desc',
    };
    switch (sort) {
      case ProductSortOption.NEWEST:
        primaryOrderBy = { publishedAt: 'desc' };
        break;
      case ProductSortOption.PRICE_ASC:
        primaryOrderBy = { price: 'asc' };
        break;
      case ProductSortOption.PRICE_DESC:
        primaryOrderBy = { price: 'desc' };
        break;
      case ProductSortOption.RATING:
        primaryOrderBy = { rating: 'desc' };
        break;
      case ProductSortOption.FEATURED:
      default:
        primaryOrderBy = { reviewCount: 'desc' };
        break;
    }
    const orderBy: Prisma.ProductOrderByWithRelationInput[] = [
      primaryOrderBy,
      { id: 'asc' },
    ];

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
    const isUuid = UUID_REGEX.test(idOrSlug);

    const product = await this.prisma.product.findFirst({
      where: isUuid
        ? { id: idOrSlug, status: 'PUBLISHED' }
        : { slug: idOrSlug, status: 'PUBLISHED' },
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
    const product = await this.prisma.product.findFirst({
      where: { id: productId, status: 'PUBLISHED' },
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

  private async findPublishedProductOrThrow(idOrSlug: string) {
    const isUuid = UUID_REGEX.test(idOrSlug);
    const product = await this.prisma.product.findFirst({
      where: {
        ...(isUuid ? { id: idOrSlug } : { slug: idOrSlug }),
        status: ProductStatus.PUBLISHED,
      },
      select: {
        id: true,
        name: true,
        rating: true,
        reviewCount: true,
      },
    });
    if (!product) {
      throw new NotFoundException(`Product not found: ${idOrSlug}`);
    }
    return product;
  }

  private formatAuthorName(profile?: {
    displayName?: string | null;
    firstName?: string | null;
  } | null): string {
    const display = profile?.displayName?.trim();
    if (display) return display;
    const first = profile?.firstName?.trim();
    if (first) return first;
    return 'Wardrobe Member';
  }

  async uploadReviewPhoto(
    userId: string,
    file: {
      buffer: Buffer;
      filename: string;
      mimetype: string;
    },
  ) {
    if (!this.storageService) {
      throw new BadRequestException('Storage service is not available.');
    }
    const validated = validateImageBufferOrThrow(file.buffer, file.mimetype);
    const objectKey = `reviews/${userId}/${randomUUID()}.${validated.ext}`;
    const stored = await this.storageService.storeFile(
      file.buffer,
      objectKey,
      validated.mimeType,
    );
    return {
      imageUrl: stored.publicUrl,
      objectKey: stored.objectKey,
    };
  }

  async getProductReviews(
    idOrSlug: string,
    userId?: string,
    orderId?: string,
  ) {
    const product = await this.findPublishedProductOrThrow(idOrSlug);
    const normalizedOrderId =
      orderId && UUID_REGEX.test(orderId.trim()) ? orderId.trim() : undefined;

    const reviews = await this.prisma.productReview.findMany({
      where: { productId: product.id },
      orderBy: { createdAt: 'desc' },
      include: {
        user: {
          select: {
            id: true,
            profile: {
              select: {
                displayName: true,
                firstName: true,
              },
            },
          },
        },
      },
    });

    const breakdown: Record<string, number> = {
      '5': 0,
      '4': 0,
      '3': 0,
      '2': 0,
      '1': 0,
    };
    let sum = 0;
    for (const r of reviews) {
      sum += r.rating;
      const key = String(r.rating);
      if (key in breakdown) {
        breakdown[key] += 1;
      }
    }

    const totalReviews = reviews.length;
    const averageRating =
      totalReviews > 0 ? Math.round((sum / totalReviews) * 10) / 10 : 0;

    let hasReviewed = false;
    let canReview = false;
    let myReview: Record<string, unknown> | null = null;

    const mapped = reviews.map((r) => {
      const isMine = Boolean(userId && r.userId === userId);
      const item = {
        id: r.id,
        productId: r.productId,
        orderId: r.orderId,
        rating: r.rating,
        comment: r.comment,
        photoUrls: r.photoUrls,
        variantLabel: r.variantLabel,
        isVerifiedPurchase: r.isVerifiedPurchase,
        authorName: this.formatAuthorName(r.user?.profile),
        isMine,
        createdAt: r.createdAt,
      };
      if (isMine && (!normalizedOrderId || r.orderId === normalizedOrderId)) {
        hasReviewed = true;
        myReview = item;
      }
      return item;
    });

    if (userId && !hasReviewed) {
      const qualifyingOrderItems = await this.prisma.orderItem.findMany({
        where: {
          productId: product.id,
          ...(normalizedOrderId ? { orderId: normalizedOrderId } : {}),
          order: {
            userId,
            status: { in: REVIEW_QUALIFYING_ORDER_STATUSES },
          },
        },
        select: { orderId: true },
      });
      const reviewedOrderIds = new Set(
        reviews
          .filter((r) => r.userId === userId && r.orderId)
          .map((r) => r.orderId as string),
      );
      canReview = qualifyingOrderItems.some(
        (oi) => !reviewedOrderIds.has(oi.orderId),
      );
    }

    return {
      productId: product.id,
      averageRating,
      totalReviews,
      ratingBreakdown: breakdown,
      canReview,
      hasReviewed,
      myReview,
      reviews: mapped,
    };
  }

  async createProductReview(
    idOrSlug: string,
    userId: string,
    dto: CreateProductReviewDto,
  ) {
    const product = await this.findPublishedProductOrThrow(idOrSlug);

    const requestedOrderId = dto.orderId?.trim();
    const qualifyingOrderItems = await this.prisma.orderItem.findMany({
      where: {
        productId: product.id,
        ...(requestedOrderId ? { orderId: requestedOrderId } : {}),
        order: {
          userId,
          status: { in: REVIEW_QUALIFYING_ORDER_STATUSES },
        },
      },
      orderBy: { createdAt: 'desc' },
      select: {
        orderId: true,
        variantSizeSnapshot: true,
      },
    });

    if (qualifyingOrderItems.length === 0) {
      throw new ForbiddenException(
        'Only customers whose order has been delivered can leave a review.',
      );
    }

    const existingReviews = await this.prisma.productReview.findMany({
      where: {
        productId: product.id,
        orderId: { in: qualifyingOrderItems.map((oi) => oi.orderId) },
      },
      select: { orderId: true },
    });
    const reviewedOrderIds = new Set(
      existingReviews.map((r) => r.orderId).filter(Boolean),
    );
    const targetOrderItem = qualifyingOrderItems.find(
      (oi) => !reviewedOrderIds.has(oi.orderId),
    );

    if (!targetOrderItem) {
      throw new ConflictException(
        'You have already reviewed this product for this order.',
      );
    }

    const trimmedComment = dto.comment?.trim();
    const cleanedPhotoUrls = (dto.photoUrls ?? [])
      .map((u) => u.trim())
      .filter((u) => u.length > 0)
      .slice(0, 5);
    const variantLabel = targetOrderItem.variantSizeSnapshot
      ? `Size ${targetOrderItem.variantSizeSnapshot}`
      : null;

    const created = await this.prisma.$transaction(async (tx) => {
      const review = await tx.productReview.create({
        data: {
          productId: product.id,
          userId,
          orderId: targetOrderItem.orderId,
          rating: dto.rating,
          comment: trimmedComment && trimmedComment.length > 0 ? trimmedComment : null,
          photoUrls: cleanedPhotoUrls,
          variantLabel,
          isVerifiedPurchase: true,
        },
        include: {
          user: {
            select: {
              profile: {
                select: {
                  displayName: true,
                  firstName: true,
                },
              },
            },
          },
        },
      });

      const aggregate = await tx.productReview.aggregate({
        where: { productId: product.id },
        _avg: { rating: true },
        _count: { _all: true },
      });

      const nextCount = aggregate._count._all;
      const nextAvg =
        nextCount > 0 && aggregate._avg.rating != null
          ? Math.round(aggregate._avg.rating * 10) / 10
          : 0;

      await tx.product.update({
        where: { id: product.id },
        data: {
          rating: nextAvg,
          reviewCount: nextCount,
        },
      });

      return {
        review,
        averageRating: nextAvg,
        totalReviews: nextCount,
      };
    });

    return {
      review: {
        id: created.review.id,
        productId: created.review.productId,
        rating: created.review.rating,
        comment: created.review.comment,
        photoUrls: created.review.photoUrls,
        variantLabel: created.review.variantLabel,
        isVerifiedPurchase: created.review.isVerifiedPurchase,
        authorName: this.formatAuthorName(created.review.user?.profile),
        isMine: true,
        createdAt: created.review.createdAt,
      },
      averageRating: created.averageRating,
      totalReviews: created.totalReviews,
    };
  }
}

