import { jest } from '@jest/globals';
import {
  NotFoundException,
  ValidationPipe,
} from '@nestjs/common';
import { Test } from '@nestjs/testing';
import {
  FastifyAdapter,
  NestFastifyApplication,
} from '@nestjs/platform-fastify';
import { CatalogController } from './catalog.controller.js';
import { CatalogService } from './catalog.service.js';
import { WishlistController } from '../wishlist/wishlist.controller.js';
import { WishlistService } from '../wishlist/wishlist.service.js';
import { CartService } from '../cart/cart.service.js';
import { AccessTokenGuard } from '../auth/security/access-token.guard.js';
import { AccessTokenService } from '../auth/security/access-token.service.js';

describe('Phase 6 — Catalog, Wishlist & Cart Security & Validation', () => {
  describe('HTTP-level Fastify + Global ValidationPipe Integration', () => {
    let app: NestFastifyApplication;
    let catalogService: CatalogService;
    let mockPrisma: any;

    beforeEach(async () => {
      mockPrisma = {
        product: {
          findMany: jest.fn(async () => []),
          count: jest.fn(async () => 0),
          findFirst: jest.fn(async () => null),
          findUnique: jest.fn(async () => null),
        },
        category: {
          findMany: jest.fn(async () => []),
          findUnique: jest.fn(async () => null),
        },
        brand: {
          findMany: jest.fn(async () => []),
        },
        wishlistItem: {
          findMany: jest.fn(async () => []),
          findUnique: jest.fn(async () => null),
          upsert: jest.fn(async () => ({ id: 'w-1' })),
          deleteMany: jest.fn(async () => ({ count: 1 })),
        },
        wardrobeItem: {
          findMany: jest.fn(async () => []),
        },
        userStylePreference: {
          findUnique: jest.fn(async () => null),
        },
      };

      const compatEngine: any = {
        calculateCompatibility: jest.fn(() => ({
          productId: 'prod-1',
          overallScore: 75,
          colorScore: 75,
          styleScore: 75,
          occasionScore: 75,
          gapScore: 80,
          duplicatePenalty: 0,
          pairedItemIds: [],
          pairedItemCount: 0,
          explanation: 'Neutral',
        })),
      };
      const recsService: any = {
        getWardrobeGaps: jest.fn(async () => ({
          summary: '',
          totalItems: 0,
          strengths: [],
          gaps: [],
          saturation: [],
          stats: {},
        })),
      };

      catalogService = new CatalogService(
        mockPrisma,
        compatEngine,
        recsService,
      );
      const wishlistService = new WishlistService(mockPrisma);

      const moduleRef = await Test.createTestingModule({
        controllers: [CatalogController, WishlistController],
        providers: [
          { provide: CatalogService, useValue: catalogService },
          { provide: WishlistService, useValue: wishlistService },
          {
            provide: AccessTokenService,
            useValue: { verify: jest.fn(async () => ({ sub: 'user-1' })) },
          },
        ],
      })
        .overrideGuard(AccessTokenGuard)
        .useValue({
          canActivate: (ctx: any) => {
            const req = ctx.switchToHttp().getRequest();
            req.auth = { userId: 'user-1', email: 'u@test.com', role: 'CUSTOMER' };
            return true;
          },
        })
        .compile();

      app = moduleRef.createNestApplication<NestFastifyApplication>(
        new FastifyAdapter(),
      );
      app.useGlobalPipes(
        new ValidationPipe({
          whitelist: true,
          forbidNonWhitelisted: true,
          transform: true,
        }),
      );
      app.setGlobalPrefix('api/v1');
      await app.init();
      await app.getHttpAdapter().getInstance().ready();
    });

    afterEach(async () => {
      await app.close();
    });

    it('P6-TC07/D6-01: rejects invalid category with HTTP 400 and maps "shoes" to FOOTWEAR', async () => {
      const invalidRes = await app.inject({
        method: 'GET',
        url: '/api/v1/catalog/products?category=nonexistent_cat',
      });
      expect(invalidRes.statusCode).toBe(400);

      const shoesRes = await app.inject({
        method: 'GET',
        url: '/api/v1/catalog/products?category=shoes',
      });
      expect(shoesRes.statusCode).toBe(200);
      expect(mockPrisma.product.findMany).toHaveBeenCalledWith(
        expect.objectContaining({
          where: expect.objectContaining({
            status: 'PUBLISHED',
            OR: [
              { category: { slug: 'shoes' } },
              { wardrobeCategory: 'FOOTWEAR' },
            ],
          }),
        }),
      );
    });

    it('P6-TC15/TC16/D6-03: rejects invalid page, limit>50, negative/inverted price, unknown params, and invalid recommended limit', async () => {
      const cases = [
        '/api/v1/catalog/products?limit=51',
        '/api/v1/catalog/products?page=1.5',
        '/api/v1/catalog/products?minPrice=-10',
        '/api/v1/catalog/products?minPrice=500000&maxPrice=100000',
        '/api/v1/catalog/products?unknownField=abc',
        '/api/v1/catalog/recommended?limit=abc',
        '/api/v1/catalog/recommended?limit=100',
      ];

      for (const url of cases) {
        const res = await app.inject({ method: 'GET', url });
        expect(res.statusCode).toBe(400);
      }
    });

    it('P6-TC04/D6-03: ParseUUIDPipe rejects malformed UUIDs with HTTP 400 on compatibility and wishlist', async () => {
      const compatRes = await app.inject({
        method: 'GET',
        url: '/api/v1/catalog/products/not-a-uuid/compatibility',
      });
      expect(compatRes.statusCode).toBe(400);

      const wishAdd = await app.inject({
        method: 'POST',
        url: '/api/v1/wishlist/not-a-uuid',
      });
      expect(wishAdd.statusCode).toBe(400);

      const wishDel = await app.inject({
        method: 'DELETE',
        url: '/api/v1/wishlist/not-a-uuid',
      });
      expect(wishDel.statusCode).toBe(400);
    });
  });

  describe('PUBLISHED Product Visibility & Cart Contract (D6-02)', () => {
    it('P6-TC05: CatalogService, WishlistService, and CartService enforce status PUBLISHED', async () => {
      const mockPrisma: any = {
        product: {
          findFirst: jest.fn(async () => null),
        },
        wishlistItem: {
          findMany: jest.fn(async () => []),
        },
        cart: {
          findUnique: jest.fn(async () => ({
            id: 'cart-1',
            userId: 'user-1',
            items: [
              {
                id: 'ci-1',
                quantity: 1,
                variant: {
                  isAvailable: true,
                  inventoryQuantity: 10,
                  reservedQuantity: 0,
                  product: { name: 'Archived Coat', status: 'ARCHIVED' },
                },
              },
            ],
          })),
          create: jest.fn(async () => ({ id: 'cart-1', items: [] })),
          upsert: jest.fn(async () => ({ id: 'cart-1', items: [] })),
        },
        productVariant: {
          findFirst: jest.fn(async () => ({
            id: 'var-1',
            productId: 'prod-draft',
            isAvailable: true,
            inventoryQuantity: 5,
            reservedQuantity: 0,
            product: { id: 'prod-draft', status: 'DRAFT' },
          })),
        },
      };

      const catalog = new CatalogService(
        mockPrisma,
        {} as any,
        {} as any,
      );
      await expect(
        catalog.getProductByIdOrSlug('draft-slug'),
      ).rejects.toThrow(NotFoundException);
      expect(mockPrisma.product.findFirst).toHaveBeenCalledWith(
        expect.objectContaining({
          where: { slug: 'draft-slug', status: 'PUBLISHED' },
        }),
      );

      await expect(
        catalog.getProductCompatibility('prod-draft', 'user-1'),
      ).rejects.toThrow(NotFoundException);

      const wishlist = new WishlistService(mockPrisma);
      await expect(
        wishlist.addToWishlist('user-1', 'prod-draft'),
      ).rejects.toThrow(NotFoundException);

      await wishlist.getUserWishlist('user-1');
      expect(mockPrisma.wishlistItem.findMany).toHaveBeenCalledWith(
        expect.objectContaining({
          where: { userId: 'user-1', product: { status: 'PUBLISHED' } },
        }),
      );

      const cart = new CartService(mockPrisma);
      await expect(
        cart.addItem('user-1', {
          productId: 'prod-draft',
          variantId: 'var-1',
          quantity: 1,
        }),
      ).rejects.toThrow(NotFoundException);

      const validation = await cart.validateCart('user-1');
      expect(validation.isValid).toBe(false);
      expect(validation.issues[0].reason).toContain('no longer available');
    });
  });
});
