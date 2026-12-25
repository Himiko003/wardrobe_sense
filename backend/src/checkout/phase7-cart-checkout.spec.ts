import { jest } from '@jest/globals';
import { BadRequestException, ValidationPipe } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import {
  FastifyAdapter,
  type NestFastifyApplication,
} from '@nestjs/platform-fastify';
import { AccessTokenGuard } from '../auth/security/access-token.guard.js';
import { AddressesController } from '../addresses/addresses.controller.js';
import { AddressesService } from '../addresses/addresses.service.js';
import { CartController } from '../cart/cart.controller.js';
import { CartService } from '../cart/cart.service.js';
import { CheckoutController } from './checkout.controller.js';
import { CheckoutService } from './checkout.service.js';
import { ShippingQuoteService } from './services/shipping-quote.service.js';

describe('Phase 7 — Cart, Checkout & Address Security & Validation', () => {
  describe('HTTP ValidationPipe & ParseUUIDPipe (AUD-01, AUD-03)', () => {
    let app: NestFastifyApplication;
    const mockCartService = {
      getCart: jest.fn(),
      addItem: jest.fn(),
      updateItem: jest.fn(),
      removeItem: jest.fn(),
      clearCart: jest.fn(),
      validateCart: jest.fn(),
    };
    const mockCheckoutService = {
      getShippingOptions: jest.fn(),
      getCheckoutQuote: jest.fn(),
      createOrder: jest.fn(),
    };
    const mockAddressesService = {
      getUserAddresses: jest.fn(),
      getAddressById: jest.fn(),
      createAddress: jest.fn(),
      updateAddress: jest.fn(),
      setDefaultAddress: jest.fn(),
      deleteAddress: jest.fn(),
    };

    beforeAll(async () => {
      const moduleRef = await Test.createTestingModule({
        controllers: [CartController, CheckoutController, AddressesController],
        providers: [
          { provide: CartService, useValue: mockCartService },
          { provide: CheckoutService, useValue: mockCheckoutService },
          { provide: AddressesService, useValue: mockAddressesService },
        ],
      })
        .overrideGuard(AccessTokenGuard)
        .useValue({
          canActivate: (ctx: any) => {
            const req = ctx.switchToHttp().getRequest();
            req.auth = { userId: '11111111-1111-4111-8111-111111111111' };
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
      await app.init();
      await app.getHttpAdapter().getInstance().ready();
    });

    afterAll(async () => {
      await app.close();
    });

    it('P7-TC04/AUD-03: rejects malformed UUID path params with HTTP 400 (no Prisma P2023)', async () => {
      const endpoints = [
        { method: 'PATCH' as const, url: '/cart/items/not-a-uuid', payload: { quantity: 1 } },
        { method: 'DELETE' as const, url: '/cart/items/not-a-uuid' },
        { method: 'GET' as const, url: '/checkout/shipping-options/not-a-uuid' },
        { method: 'GET' as const, url: '/addresses/not-a-uuid' },
        { method: 'PATCH' as const, url: '/addresses/not-a-uuid', payload: { city: 'Bandung' } },
        { method: 'POST' as const, url: '/addresses/not-a-uuid/default' },
        { method: 'DELETE' as const, url: '/addresses/not-a-uuid' },
      ];

      for (const ep of endpoints) {
        const res = await app.inject({
          method: ep.method,
          url: ep.url,
          payload: ep.payload,
        });
        expect(res.statusCode).toBe(400);
      }
    });

    it('P7-TC15/AUD-01: createOrder rejects missing quoteId and client-supplied price/shippingFee', async () => {
      const missingQuote = await app.inject({
        method: 'POST',
        url: '/checkout/orders',
        payload: {
          addressId: '22222222-2222-4222-8222-222222222222',
          courierCode: 'JNE',
          serviceCode: 'REG',
        },
      });
      expect(missingQuote.statusCode).toBe(400);

      const priceManipulation = await app.inject({
        method: 'POST',
        url: '/checkout/orders',
        payload: {
          addressId: '22222222-2222-4222-8222-222222222222',
          courierCode: 'JNE',
          serviceCode: 'REG',
          quoteId: '33333333-3333-4333-8333-333333333333',
          shippingFee: 1,
          totalAmount: 1,
        },
      });
      expect(priceManipulation.statusCode).toBe(400);
      expect(mockCheckoutService.createOrder).not.toHaveBeenCalled();
    });
  });

  describe('D7-02, AUD-02, AUD-04, AUD-05: Service Transactional & Status Guards', () => {
    it('P7-TC17/D7-02: createOrder rejects DRAFT/ARCHIVED products inside transaction without reserving stock', async () => {
      const mockPrisma: any = {
        userAddress: {
          findFirst: jest.fn(async () => ({
            id: 'addr-1',
            userId: 'user-1',
            recipientName: 'Tester',
            phoneNumber: '08123',
            streetAddress: 'Jl. 1',
            city: 'Jakarta',
            province: 'DKI Jakarta',
            postalCode: '12190',
            country: 'ID',
          })),
        },
        cart: {
          findUnique: jest.fn(async () => ({
            id: 'cart-1',
            items: [
              {
                id: 'ci-1',
                productId: 'prod-draft',
                variantId: 'var-1',
                quantity: 1,
                product: {
                  id: 'prod-draft',
                  name: 'Draft Coat',
                  slug: 'draft-coat',
                  status: 'PUBLISHED', // stale outside-tx snapshot
                  price: '500000',
                  weightGrams: 500,
                  images: [],
                },
                variant: {
                  id: 'var-1',
                  productId: 'prod-draft',
                  sku: 'DC-M',
                  size: 'M',
                  color: 'Beige',
                  priceOverride: null,
                  weightGrams: null,
                  inventoryQuantity: 10,
                  reservedQuantity: 0,
                  isAvailable: true,
                },
              },
            ],
          })),
        },
        $queryRaw: jest.fn(async () => []),
        productVariant: {
          findUnique: jest.fn(async () => ({
            id: 'var-1',
            productId: 'prod-draft',
            sku: 'DC-M',
            size: 'M',
            color: 'Beige',
            priceOverride: null,
            weightGrams: null,
            inventoryQuantity: 10,
            reservedQuantity: 0,
            isAvailable: true,
            product: {
              id: 'prod-draft',
              name: 'Draft Coat',
              slug: 'draft-coat',
              status: 'ARCHIVED', // fresh in-tx status
              price: '500000',
              weightGrams: 500,
              images: [],
            },
          })),
          update: jest.fn(),
        },
        order: { create: jest.fn() },
        cartItem: { deleteMany: jest.fn() },
        $transaction: jest.fn(async (cb: any) => cb(mockPrisma)),
      };

      const checkout = new CheckoutService(mockPrisma, new ShippingQuoteService());
      await expect(
        checkout.createOrder('user-1', {
          addressId: 'addr-1',
          courierCode: 'JNE',
          serviceCode: 'REG',
          quoteId: 'quote-1',
        }),
      ).rejects.toThrow(BadRequestException);

      expect(mockPrisma.productVariant.update).not.toHaveBeenCalled();
      expect(mockPrisma.order.create).not.toHaveBeenCalled();
      expect(mockPrisma.cartItem.deleteMany).not.toHaveBeenCalled();
    });

    it('AUD-02: getCheckoutQuote and getShippingOptions reject unpublished or out-of-stock cart items', async () => {
      const mockPrisma: any = {
        userAddress: {
          findFirst: jest.fn(async () => ({
            id: 'addr-1',
            userId: 'user-1',
            city: 'Jakarta',
            province: 'DKI Jakarta',
            postalCode: '12190',
            country: 'ID',
          })),
        },
        cart: {
          findUnique: jest.fn(async () => ({
            id: 'cart-1',
            items: [
              {
                id: 'ci-1',
                productId: 'prod-1',
                variantId: 'var-1',
                quantity: 1,
                product: {
                  id: 'prod-1',
                  name: 'Draft Tee',
                  status: 'DRAFT',
                  price: '200000',
                  weightGrams: 300,
                },
                variant: {
                  id: 'var-1',
                  productId: 'prod-1',
                  sku: 'DT-M',
                  size: 'M',
                  inventoryQuantity: 5,
                  reservedQuantity: 0,
                  isAvailable: true,
                },
              },
            ],
          })),
        },
      };

      const checkout = new CheckoutService(mockPrisma, new ShippingQuoteService());
      await expect(checkout.getShippingOptions('user-1', 'addr-1')).rejects.toThrow(
        BadRequestException,
      );
      await expect(
        checkout.getCheckoutQuote('user-1', {
          addressId: 'addr-1',
          courierCode: 'JNE',
          serviceCode: 'REG',
        }),
      ).rejects.toThrow(BadRequestException);
    });

    it('AUD-04: createOrder locks Product and ProductVariant in deterministic ascending ID order', async () => {
      const lockedQueries: string[] = [];
      const quoteSvc = new ShippingQuoteService();
      const { cartHash } = quoteSvc.computeCartWeightAndHash([
        { variantId: 'var-a', quantity: 1, unitPrice: 100000, productWeightGrams: 500 },
        { variantId: 'var-b', quantity: 1, unitPrice: 100000, productWeightGrams: 500 },
      ]);

      const mockPrisma: any = {
        userAddress: {
          findFirst: jest.fn(async () => ({
            id: 'addr-1',
            userId: 'user-1',
            recipientName: 'Tester',
            phoneNumber: '081',
            streetAddress: 'Jl. 1',
            city: 'Jakarta',
            province: 'DKI',
            postalCode: '12190',
            country: 'ID',
          })),
        },
        cart: {
          findUnique: jest.fn(async () => ({
            id: 'cart-1',
            items: [
              {
                id: 'ci-b',
                productId: 'prod-b',
                variantId: 'var-b', // intentionally unsorted
                quantity: 1,
                product: { id: 'prod-b', name: 'B', slug: 'b', status: 'PUBLISHED', price: '100000', weightGrams: 500, images: [] },
                variant: { id: 'var-b', productId: 'prod-b', sku: 'B', size: 'M', priceOverride: null, weightGrams: null, inventoryQuantity: 5, reservedQuantity: 0, isAvailable: true },
              },
              {
                id: 'ci-a',
                productId: 'prod-a',
                variantId: 'var-a',
                quantity: 1,
                product: { id: 'prod-a', name: 'A', slug: 'a', status: 'PUBLISHED', price: '100000', weightGrams: 500, images: [] },
                variant: { id: 'var-a', productId: 'prod-a', sku: 'A', size: 'M', priceOverride: null, weightGrams: null, inventoryQuantity: 5, reservedQuantity: 0, isAvailable: true },
              },
            ],
          })),
        },
        $queryRaw: jest.fn(async (strings: TemplateStringsArray, ...values: unknown[]) => {
          lockedQueries.push(`${strings.join('?')}:${values.join(',')}`);
          return [];
        }),
        productVariant: {
          findUnique: jest.fn(async ({ where }: any) => ({
            id: where.id,
            productId: where.id === 'var-a' ? 'prod-a' : 'prod-b',
            sku: where.id,
            size: 'M',
            color: 'Black',
            priceOverride: null,
            weightGrams: null,
            inventoryQuantity: 5,
            reservedQuantity: 0,
            isAvailable: true,
            product: {
              id: where.id === 'var-a' ? 'prod-a' : 'prod-b',
              name: where.id,
              slug: where.id,
              status: 'PUBLISHED',
              price: '100000',
              weightGrams: 500,
              images: [],
            },
          })),
          update: jest.fn(async () => ({})),
        },
        shippingQuote: {
          findUnique: jest.fn(async () => ({
            id: 'quote-1',
            userId: 'user-1',
            addressId: 'addr-1',
            cartHash,
            courierCode: 'JNE',
            serviceCode: 'REG',
            shippingFee: 12000,
            consumedAt: null,
            expiresAt: new Date(Date.now() + 60000),
          })),
          updateMany: jest.fn(async () => ({ count: 1 })),
        },
        order: {
          findUnique: jest.fn(async () => null),
          create: jest.fn(async ({ data }: any) => ({ id: 'ord-1', ...data, items: [] })),
        },
        inventoryMovement: { create: jest.fn(async () => ({})) },
        cartItem: { deleteMany: jest.fn(async () => ({ count: 2 })) },
        $transaction: jest.fn(async (cb: any) => cb(mockPrisma)),
      };

      const checkout = new CheckoutService(mockPrisma, quoteSvc);
      await checkout.createOrder('user-1', {
        addressId: 'addr-1',
        courierCode: 'JNE',
        serviceCode: 'REG',
        quoteId: 'quote-1',
      });

      const variantLocks = lockedQueries.filter((q) => q.includes('"ProductVariant"'));
      expect(variantLocks[0]).toContain('var-a');
      expect(variantLocks[1]).toContain('var-b');
    });

    it('AUD-05: CartService.getCart marks DRAFT product unavailable and updateItem rejects qty > 0 but allows removal', async () => {
      const mockPrisma: any = {
        cart: {
          findUnique: jest.fn(async () => ({
            id: 'cart-1',
            userId: 'user-1',
            items: [
              {
                id: 'ci-1',
                productId: 'p-1',
                variantId: 'v-1',
                quantity: 1,
                createdAt: new Date(),
                product: {
                  name: 'Archived Shirt',
                  slug: 'archived-shirt',
                  status: 'ARCHIVED',
                  price: '300000',
                  brand: { name: 'Studio' },
                  category: { name: 'Tops' },
                  images: [],
                },
                variant: {
                  sku: 'AS-M',
                  size: 'M',
                  color: 'White',
                  priceOverride: null,
                  inventoryQuantity: 5,
                  reservedQuantity: 0,
                  isAvailable: true,
                },
              },
            ],
          })),
        },
        cartItem: {
          findFirst: jest.fn(async () => ({
            id: 'ci-1',
            product: { name: 'Archived Shirt', status: 'ARCHIVED' },
            variant: { size: 'M', isAvailable: true, inventoryQuantity: 5, reservedQuantity: 0 },
          })),
          delete: jest.fn(async () => ({})),
        },
      };

      const cartSvc = new CartService(mockPrisma);
      const cart = await cartSvc.getCart('user-1');
      expect(cart.items[0].isAvailable).toBe(false);

      await expect(
        cartSvc.updateItem('user-1', 'ci-1', { quantity: 2 }),
      ).rejects.toThrow(BadRequestException);

      await cartSvc.updateItem('user-1', 'ci-1', { quantity: 0 });
      expect(mockPrisma.cartItem.delete).toHaveBeenCalledWith({
        where: { id: 'ci-1' },
      });
    });
  });
});
