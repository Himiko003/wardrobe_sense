import { jest } from '@jest/globals';
import {
  ConflictException,
  ForbiddenException,
} from '@nestjs/common';
import { CatalogService } from './catalog.service.js';
import { ProductCompatibilityEngine } from './engine/product-compatibility.engine.js';

describe('CatalogService Product Reviews', () => {
  const productId = '11111111-1111-4111-8111-111111111111';
  const userId = '22222222-2222-4222-8222-222222222222';
  const orderId = '33333333-3333-4333-8333-333333333333';

  function createService(overrides?: {
    product?: Record<string, unknown> | null;
    reviews?: Array<Record<string, unknown>>;
    existingReviews?: Array<Record<string, unknown>>;
    qualifyingOrderItems?: Array<Record<string, unknown>>;
  }) {
    const mockTx = {
      productReview: {
        create: jest.fn(async ({ data }: { data: Record<string, unknown> }) => ({
          id: 'rev-1',
          ...data,
          createdAt: new Date('2026-12-25T02:00:00Z'),
          user: { profile: { displayName: 'User One', firstName: 'User' } },
        })),
        aggregate: jest.fn(async () => ({
          _avg: { rating: 4.5 },
          _count: { _all: 2 },
        })),
      },
      product: {
        update: jest.fn(async () => ({})),
      },
    };

    const prisma = {
      product: {
        findFirst: jest.fn(async () =>
          overrides && 'product' in overrides
            ? overrides.product
            : {
                id: productId,
                name: 'Linen Shirt',
                rating: 0,
                reviewCount: 0,
              },
        ),
      },
      productReview: {
        findMany: jest.fn(async () =>
          overrides?.existingReviews ?? overrides?.reviews ?? [],
        ),
      },
      orderItem: {
        findMany: jest.fn(async () =>
          overrides && 'qualifyingOrderItems' in overrides
            ? overrides.qualifyingOrderItems
            : [{ orderId, variantSizeSnapshot: 'M' }],
        ),
      },
      $transaction: jest.fn(async (fn: (tx: typeof mockTx) => Promise<unknown>) =>
        fn(mockTx),
      ),
    } as never;

    const service = new CatalogService(
      prisma,
      new ProductCompatibilityEngine(),
      {} as never,
    );

    return { service, prisma, mockTx };
  }

  it('returns review summary with canReview=false for guest users', async () => {
    const { service } = createService({
      reviews: [
        {
          id: 'rev-1',
          productId,
          userId: 'other-user',
          rating: 5,
          comment: 'Great fabric',
          photoUrls: ['/uploads/reviews/pic.jpg'],
          variantLabel: 'Size M',
          isVerifiedPurchase: true,
          user: { profile: { displayName: 'Sora', firstName: 'Sora' } },
          createdAt: new Date('2026-12-25T01:00:00Z'),
        },
      ],
    });

    const res = await service.getProductReviews('linen-shirt');

    expect(res.averageRating).toBe(5);
    expect(res.totalReviews).toBe(1);
    expect(res.ratingBreakdown['5']).toBe(1);
    expect(res.canReview).toBe(false);
    expect(res.hasReviewed).toBe(false);
    expect(res.reviews[0].authorName).toBe('Sora');
  });

  it('allows verified buyer to submit star-only review without comment or photos', async () => {
    const { service, mockTx } = createService();

    const res = await service.createProductReview(productId, userId, {
      rating: 5,
    });

    expect(mockTx.productReview.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          productId,
          userId,
          orderId,
          rating: 5,
          comment: null,
          photoUrls: [],
          variantLabel: 'Size M',
          isVerifiedPurchase: true,
        }),
      }),
    );
    expect(mockTx.product.update).toHaveBeenCalledWith({
      where: { id: productId },
      data: { rating: 4.5, reviewCount: 2 },
    });
    expect(res.averageRating).toBe(4.5);
    expect(res.totalReviews).toBe(2);
  });

  it('rejects non-buyers with ForbiddenException', async () => {
    const { service } = createService({ qualifyingOrderItems: [] });

    await expect(
      service.createProductReview(productId, userId, {
        rating: 4,
        comment: 'Nice',
      }),
    ).rejects.toThrow(ForbiddenException);
  });

  it('rejects duplicate review for the same order with ConflictException', async () => {
    const { service } = createService({
      existingReviews: [{ orderId }],
    });

    await expect(
      service.createProductReview(productId, userId, { rating: 5, orderId }),
    ).rejects.toThrow(ConflictException);
  });
});
