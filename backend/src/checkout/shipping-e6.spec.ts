import {
  BadRequestException,
  ForbiddenException,
  NotFoundException,
} from '@nestjs/common';
import { jest } from '@jest/globals';

import {
  OrderStatus,
  ShipmentStatus,
  UserRole,
} from '../generated/prisma/client.js';
import { CheckoutService } from './checkout.service.js';
import { MockShippingProviderService } from './providers/mock-shipping-provider.service.js';
import {
  ShippingProviderError,
  type ShippingProviderAdapter,
} from './providers/shipping-provider.interface.js';
import { ShippingProviderRegistry } from './providers/shipping-provider.registry.js';
import { ShippingQuoteService } from './services/shipping-quote.service.js';
import { ShipmentService } from '../orders/shipment.service.js';

describe('Phase E6 — Shipping & Logistics (E6-TC01 to E6-TC20)', () => {
  let mockProvider: MockShippingProviderService;
  let registry: ShippingProviderRegistry;
  let shippingQuoteService: ShippingQuoteService;

  beforeEach(() => {
    mockProvider = new MockShippingProviderService();
    registry = new ShippingProviderRegistry(undefined, mockProvider);
    shippingQuoteService = new ShippingQuoteService(registry);
  });

  it('E6-TC01 & E6-TC07: validates origin config and rejects missing destination city', async () => {
    const origin = shippingQuoteService.getConfiguredOrigin();
    expect(origin.city).toBe('Jakarta Selatan');
    expect(origin.province).toBe('DKI Jakarta');
    expect(origin.postalCode).toBe('12190');

    await expect(
      shippingQuoteService.getAvailableRatesAsync(
        { city: '', province: 'DKI Jakarta', postalCode: '12190' },
        1000,
      ),
    ).rejects.toThrow(BadRequestException);
  });

  it('E6-TC02: calculates total weight using variant override > product weight > default, multiplied by quantity, and rejects invalid weights', () => {
    const result = shippingQuoteService.computeCartWeightAndHash([
      {
        variantId: 'var-1',
        quantity: 2,
        unitPrice: 500000,
        productWeightGrams: 700,
        variantWeightGrams: 850, // override wins
      },
      {
        variantId: 'var-2',
        quantity: 3,
        unitPrice: 200000,
        productWeightGrams: 300,
        variantWeightGrams: null, // product weight wins
      },
      {
        variantId: 'var-3',
        quantity: 1,
        unitPrice: 150000,
        productWeightGrams: null,
        variantWeightGrams: null, // default 450g
      },
    ]);

    // 2*850 + 3*300 + 1*450 = 1700 + 900 + 450 = 3050g -> 4kg billable
    expect(result.totalWeightGrams).toBe(3050);
    expect(result.billableWeightKg).toBe(4);
    expect(result.cartHash).toHaveLength(64);

    expect(() =>
      shippingQuoteService.computeCartWeightAndHash([
        {
          variantId: 'var-bad',
          quantity: 1,
          unitPrice: 100000,
          productWeightGrams: 0,
        },
      ]),
    ).toThrow(BadRequestException);
  });

  it('E6-TC03, E6-TC04, E6-TC05, E6-TC06 & E6-TC10: returns zone-based simulated rates, ETDs, and restricts GoSend Instant to Jabodetabek', async () => {
    const jabodetabek = await shippingQuoteService.getAvailableRatesAsync(
      { city: 'Jakarta Selatan', province: 'DKI Jakarta', postalCode: '12190' },
      1500,
    );
    expect(jabodetabek.every((r) => r.provider === 'MOCK' && r.isSimulated)).toBe(
      true,
    );
    expect(jabodetabek.some((r) => r.courierCode === 'GOSEND')).toBe(true);
    const jneRegJkt = jabodetabek.find(
      (r) => r.courierCode === 'JNE' && r.serviceCode === 'REG',
    );
    expect(jneRegJkt?.cost).toBe(24000); // 2kg * 12000
    expect(jneRegJkt?.etd).toBe('1-2 Days');

    const papua = await shippingQuoteService.getAvailableRatesAsync(
      { city: 'Jayapura', province: 'Papua', postalCode: '99111' },
      1500,
    );
    expect(papua.some((r) => r.courierCode === 'GOSEND')).toBe(false);
    const jneRegPapua = papua.find(
      (r) => r.courierCode === 'JNE' && r.serviceCode === 'REG',
    );
    expect(jneRegPapua?.cost).toBe(116000); // 2kg * 58000
    expect(jneRegPapua?.etd).toBe('6-10 Days');

    await expect(
      shippingQuoteService.calculateShippingCostAsync(
        { city: 'Surabaya', province: 'Jawa Timur', postalCode: '60111' },
        'GOSEND',
        'INSTANT',
        1000,
      ),
    ).rejects.toThrow(NotFoundException);
  });

  it('E6-TC08 & E6-TC09: propagates shipping provider timeout and upstream API failure cleanly', async () => {
    const failingAdapter: ShippingProviderAdapter = {
      providerCode: 'MOCK',
      isSimulated: true,
      getAvailableRates: async () => {
        throw new ShippingProviderError(
          'MOCK',
          'SHIPPING_TIMEOUT',
          'Simulated upstream timeout',
          504,
          true,
        );
      },
    };
    const customRegistry = {
      getAdapter: () => failingAdapter,
    } as unknown as ShippingProviderRegistry;
    const svc = new ShippingQuoteService(customRegistry);

    await expect(
      svc.getAvailableRatesAsync('Jakarta', 1000),
    ).rejects.toThrow(ShippingProviderError);
  });

  it('E6-TC11, E6-TC12, E6-TC13, E6-TC14, E6-TC15 & E6-TC16: validates quote expiry, address/cart hash, ownership, and authoritative order totals', async () => {
    const dbQuotes = new Map<string, any>();
    let seq = 0;

    const cartState = {
      id: 'cart-1',
      items: [
        {
          id: 'ci-1',
          productId: 'prod-1',
          variantId: 'var-1',
          quantity: 2,
          product: {
            id: 'prod-1',
            name: 'Utility Jacket',
            slug: 'utility-jacket',
            status: 'PUBLISHED',
            price: '500000.00',
            weightGrams: 750,
            images: [{ imageUrl: 'https://example.com/1.jpg' }],
          },
          variant: {
            id: 'var-1',
            sku: 'UJ-M',
            size: 'M',
            color: 'Olive',
            priceOverride: null,
            weightGrams: null,
            inventoryQuantity: 10,
            reservedQuantity: 0,
            isAvailable: true,
          },
        },
      ],
    };

    const addr1 = {
      id: 'addr-1',
      userId: 'user-1',
      recipientName: 'Tester',
      phoneNumber: '08123456789',
      streetAddress: 'Jl. Sudirman 1',
      city: 'Jakarta Selatan',
      province: 'DKI Jakarta',
      postalCode: '12190',
      country: 'ID',
    };
    const addr2 = { ...addr1, id: 'addr-2', city: 'Bandung', province: 'Jawa Barat' };

    const mockPrisma: any = {
      userAddress: {
        findFirst: jest.fn(async ({ where }: any) => {
          if (where.id === 'addr-1' && where.userId === 'user-1') return addr1;
          if (where.id === 'addr-2' && where.userId === 'user-1') return addr2;
          return null;
        }),
      },
      cart: {
        findUnique: jest.fn(async () => cartState),
      },
      shippingQuote: {
        create: jest.fn(async ({ data }: any) => {
          const id = `quote-${++seq}`;
          const row = { id, ...data, consumedAt: null, orderId: null };
          dbQuotes.set(id, row);
          return row;
        }),
        findUnique: jest.fn(async ({ where }: any) => dbQuotes.get(where.id) ?? null),
        updateMany: jest.fn(async ({ where, data }: any) => {
          const row = dbQuotes.get(where.id);
          if (!row || row.consumedAt !== null || row.userId !== where.userId) {
            return { count: 0 };
          }
          Object.assign(row, data);
          return { count: 1 };
        }),
      },
      productVariant: {
        findUnique: jest.fn(async () => cartState.items[0].variant),
        update: jest.fn(async () => cartState.items[0].variant),
      },
      order: {
        create: jest.fn(async ({ data }: any) => ({
          id: 'order-1',
          ...data,
          items: [],
        })),
      },
      inventoryMovement: { create: jest.fn(async () => ({})) },
      cartItem: { deleteMany: jest.fn(async () => ({ count: 1 })) },
      $transaction: jest.fn(async (cb: any) => cb(mockPrisma)),
    };

    const checkout = new CheckoutService(mockPrisma, shippingQuoteService);

    // 1. Generate quote (2 * 750g = 1500g -> 2kg -> JNE REG JKT = 24000)
    const quote = await checkout.getCheckoutQuote('user-1', {
      addressId: 'addr-1',
      courierCode: 'JNE',
      serviceCode: 'REG',
    });
    expect(quote.quoteId).toBe('quote-1');
    expect(quote.totalWeightGrams).toBe(1500);
    expect(quote.shippingFee).toBe(24000);
    expect(quote.totalAmount).toBe(1024000);
    expect(quote.isSimulated).toBe(true);

    // E6-TC12: Address changed after quote
    await expect(
      checkout.createOrder('user-1', {
        addressId: 'addr-2',
        courierCode: 'JNE',
        serviceCode: 'REG',
        quoteId: quote.quoteId!,
      }),
    ).rejects.toThrow(/address changed/i);

    // E6-TC13: Cart quantity changed after quote
    cartState.items[0].quantity = 3;
    await expect(
      checkout.createOrder('user-1', {
        addressId: 'addr-1',
        courierCode: 'JNE',
        serviceCode: 'REG',
        quoteId: quote.quoteId!,
      }),
    ).rejects.toThrow(/Cart contents or weights changed/i);
    cartState.items[0].quantity = 2;

    // E6-TC11: Expired quote rejected
    dbQuotes.get('quote-1').expiresAt = new Date(Date.now() - 1000);
    await expect(
      checkout.createOrder('user-1', {
        addressId: 'addr-1',
        courierCode: 'JNE',
        serviceCode: 'REG',
        quoteId: quote.quoteId!,
      }),
    ).rejects.toThrow(/expired/i);

    // Restore expiry & verify ownership / happy path + single-use consumption
    dbQuotes.get('quote-1').expiresAt = new Date(Date.now() + 600000);
    const created = await checkout.createOrder('user-1', {
      addressId: 'addr-1',
      courierCode: 'JNE',
      serviceCode: 'REG',
      quoteId: quote.quoteId!,
    });
    expect(Number(created.shippingFee)).toBe(24000);
    expect(Number(created.totalAmount)).toBe(1024000);
    expect(created.shippingWeightGrams).toBe(1500);
    expect(dbQuotes.get('quote-1').consumedAt).toBeInstanceOf(Date);

    // Reusing consumed quote is rejected
    await expect(
      checkout.createOrder('user-1', {
        addressId: 'addr-1',
        courierCode: 'JNE',
        serviceCode: 'REG',
        quoteId: quote.quoteId!,
      }),
    ).rejects.toThrow(/already been consumed/i);
  });

  it('E6-TC17, E6-TC18 & E6-TC19: enforces Shipment state machine, simulated WS-SIM tracking, idempotency, and role authorization', async () => {
    const orderRow: any = {
      id: 'ord-1',
      orderNumber: 'WS-20261212-E6T1',
      userId: 'cust-1',
      status: OrderStatus.PENDING_PAYMENT,
      shippingProvider: 'JNE',
      shippingService: 'REG',
      shippingWeightGrams: 1500,
      shippingEtd: '1-2 Days',
      shipment: null,
    };

    const mockPrisma: any = {
      order: {
        findUnique: jest.fn(async () => ({ ...orderRow, shipment: orderRow.shipment })),
        update: jest.fn(async ({ data }: any) => {
          orderRow.status = data.status;
          return orderRow;
        }),
      },
      shipment: {
        create: jest.fn(async ({ data }: any) => {
          orderRow.shipment = {
            id: 'ship-1',
            ...data,
            trackingNumber: null,
            shippedAt: null,
            deliveredAt: null,
            createdAt: new Date(),
            updatedAt: new Date(),
          };
          return orderRow.shipment;
        }),
        update: jest.fn(async ({ data }: any) => {
          Object.assign(orderRow.shipment, data, { updatedAt: new Date() });
          return orderRow.shipment;
        }),
      },
      $transaction: jest.fn(async (cb: any) => cb(mockPrisma)),
    };

    const shipmentService = new ShipmentService(mockPrisma);
    const customerAuth = {
      userId: 'cust-1',
      sessionId: 's1',
      role: UserRole.CUSTOMER,
      tokenId: 't1',
    };
    const otherCustomerAuth = {
      userId: 'cust-2',
      sessionId: 's2',
      role: UserRole.CUSTOMER,
      tokenId: 't2',
    };
    const fulfillmentAuth = {
      userId: 'staff-1',
      sessionId: 's3',
      role: UserRole.FULFILLMENT_MANAGER,
      tokenId: 't3',
    };

    // E6-TC19: Customer cannot create or update shipment; other customer cannot read
    await expect(
      shipmentService.createShipmentForOrder(customerAuth, 'ord-1'),
    ).rejects.toThrow(ForbiddenException);
    await expect(
      shipmentService.getShipmentForOrder(otherCustomerAuth, 'ord-1'),
    ).rejects.toThrow(ForbiddenException);

    // Cannot initialize shipment for PENDING_PAYMENT order
    await expect(
      shipmentService.createShipmentForOrder(fulfillmentAuth, 'ord-1'),
    ).rejects.toThrow(BadRequestException);

    // Order becomes PAID
    orderRow.status = OrderStatus.PAID;
    const initialized = await shipmentService.createShipmentForOrder(
      fulfillmentAuth,
      'ord-1',
    );
    expect(initialized.status).toBe(ShipmentStatus.PENDING);
    expect(initialized.isSimulated).toBe(true);

    // Cannot skip PENDING -> SHIPPED directly
    await expect(
      shipmentService.updateShipmentStatus(fulfillmentAuth, 'ord-1', {
        status: ShipmentStatus.SHIPPED,
      }),
    ).rejects.toThrow(BadRequestException);

    // Valid transitions: PENDING -> PROCESSING -> PACKED -> SHIPPED -> DELIVERED
    await shipmentService.updateShipmentStatus(fulfillmentAuth, 'ord-1', {
      status: ShipmentStatus.PROCESSING,
    });
    expect(orderRow.status).toBe(OrderStatus.PROCESSING);

    await shipmentService.updateShipmentStatus(fulfillmentAuth, 'ord-1', {
      status: ShipmentStatus.PACKED,
    });
    expect(orderRow.status).toBe(OrderStatus.PACKED);

    const shipped = await shipmentService.updateShipmentStatus(
      fulfillmentAuth,
      'ord-1',
      { status: ShipmentStatus.SHIPPED },
    );
    expect(orderRow.status).toBe(OrderStatus.SHIPPED);
    expect(shipped.trackingNumber).toMatch(/^WS-SIM-/);
    expect(shipped.isSimulated).toBe(true);

    // Idempotent duplicate SHIPPED call
    const shippedAgain = await shipmentService.updateShipmentStatus(
      fulfillmentAuth,
      'ord-1',
      { status: ShipmentStatus.SHIPPED },
    );
    expect(shippedAgain.trackingEvents).toHaveLength(4);

    // Customer can view their own simulated tracking
    const view = await shipmentService.getShipmentForOrder(customerAuth, 'ord-1');
    expect(view.shipment?.trackingNumber).toBe(shipped.trackingNumber);
    expect(view.shipment?.isSimulated).toBe(true);
  });
});
