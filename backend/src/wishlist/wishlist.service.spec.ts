import { jest } from '@jest/globals';
import { WishlistService } from './wishlist.service.js';
import { PrismaService } from '../database/prisma.service.js';

describe('WishlistService', () => {
  let service: WishlistService;
  let mockPrisma: any;

  beforeEach(() => {
    mockPrisma = {
      wishlistItem: {
        findMany: (jest.fn() as any).mockResolvedValue([
          {
            id: 'wish-1',
            userId: 'user-1',
            productId: 'prod-1',
            createdAt: new Date(),
            product: {
              id: 'prod-1',
              name: 'Cream Overshirt',
              price: 499000,
            },
          },
        ]),
        upsert: (jest.fn() as any).mockResolvedValue({
          id: 'wish-1',
          userId: 'user-1',
          productId: 'prod-1',
        }),
        deleteMany: (jest.fn() as any).mockResolvedValue({ count: 1 }),
        count: (jest.fn() as any).mockResolvedValue(1),
      },
      product: {
        findFirst: (jest.fn() as any).mockResolvedValue({
          id: 'prod-1',
          name: 'Cream Overshirt',
          status: 'PUBLISHED',
        }),
      },
    };

    service = new WishlistService(mockPrisma as PrismaService);
  });

  it('retrieves user wishlist items', async () => {
    const items = await service.getUserWishlist('user-1');
    expect(items.length).toBe(1);
    expect(items[0].productId).toBe('prod-1');
    expect(items[0].product.isWishlisted).toBe(true);
  });

  it('adds product to wishlist via upsert', async () => {
    const res = await service.addToWishlist('user-1', 'prod-1');
    expect(res.success).toBe(true);
    expect(mockPrisma.wishlistItem.upsert).toHaveBeenCalled();
  });

  it('removes product from wishlist', async () => {
    const res = await service.removeFromWishlist('user-1', 'prod-1');
    expect(res.success).toBe(true);
    expect(mockPrisma.wishlistItem.deleteMany).toHaveBeenCalled();
  });

  it('checks if product is wishlisted', async () => {
    const isWishlisted = await service.isWishlisted('user-1', 'prod-1');
    expect(isWishlisted).toBe(true);
  });
});

