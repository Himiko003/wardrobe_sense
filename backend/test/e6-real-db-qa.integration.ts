import { ForbiddenException } from '@nestjs/common';
import {
  afterAll,
  beforeAll,
  beforeEach,
  describe,
  expect,
  it,
} from '@jest/globals';
import * as crypto from 'node:crypto';

import { CheckoutService } from '../src/checkout/checkout.service.js';
import { MockShippingProviderService } from '../src/checkout/providers/mock-shipping-provider.service.js';
import { ShippingProviderRegistry } from '../src/checkout/providers/shipping-provider.registry.js';
import { ShippingQuoteService } from '../src/checkout/services/shipping-quote.service.js';
import { PrismaService } from '../src/database/prisma.service.js';
import {
  OrderStatus,
  ShipmentStatus,
  UserRole,
  UserStatus,
  WardrobeCategory,
} from '../src/generated/prisma/client.js';
import { OrdersService } from '../src/orders/orders.service.js';
import { ShipmentService } from '../src/orders/shipment.service.js';

const ALLOWED_QA_DBS = new Set(['wardrobe_sense_e6_qa_test']);

function assertIsolatedDatabase(): string {
  const url = process.env.DATABASE_URL ?? '';
  const match = url.match(/\/([^/?]+)(\?|$)/);
  const dbName = match?.[1] ?? '';
  if (!ALLOWED_QA_DBS.has(dbName)) {
    throw new Error(
      `Refusing to run E6 QA against non-isolated database "${dbName}".`,
    );
  }
  return dbName;
}

describe('Phase E6 — Real PostgreSQL Shipping & Logistics Integration QA', () => {
  let prisma: PrismaService;
  let checkoutService: CheckoutService;
  let ordersService: OrdersService;
  let shipmentService: ShipmentService;

  let customerId: string;
  let staffId: string;
  let addressId: string;
  let productId: string;
  let variantId: string;
  let cartId: string;

  beforeAll(async () => {
    assertIsolatedDatabase();
    const qaConfig = {
      getOrThrow: (key: string) => {
        const val = process.env[key];
        if (!val) throw new Error(`Missing env ${key}`);
        return val;
      },
      get: (key: string) => process.env[key],
    } as unknown as import('@nestjs/config').ConfigService;
    prisma = new PrismaService(qaConfig);
    await prisma.$connect();

    const mockProvider = new MockShippingProviderService();
    const registry = new ShippingProviderRegistry(undefined, mockProvider);
    const quoteService = new ShippingQuoteService(registry);
    checkoutService = new CheckoutService(prisma, quoteService);
    ordersService = new OrdersService(prisma);
    shipmentService = new ShipmentService(prisma);
  });

  afterAll(async () => {
    await prisma.$disconnect();
  });

  beforeEach(async () => {
    await prisma.shipment.deleteMany({});
    await prisma.shippingQuote.deleteMany({});
    await prisma.inventoryMovement.deleteMany({});
    await prisma.payment.deleteMany({});
    await prisma.orderItem.deleteMany({});
    await prisma.order.deleteMany({});
    await prisma.cartItem.deleteMany({});
    await prisma.cart.deleteMany({});
    await prisma.userAddress.deleteMany({});
    await prisma.productVariant.deleteMany({});
    await prisma.product.deleteMany({});
    await prisma.category.deleteMany({});
    await prisma.brand.deleteMany({});
    await prisma.user.deleteMany({});

    const customer = await prisma.user.create({
      data: {
        email: `e6.customer.${crypto.randomBytes(3).toString('hex')}@test.local`,
        passwordHash: 'synthetic_hash',
        role: UserRole.CUSTOMER,
        status: UserStatus.ACTIVE,
      },
    });
    customerId = customer.id;

    const staff = await prisma.user.create({
      data: {
        email: `e6.staff.${crypto.randomBytes(3).toString('hex')}@test.local`,
        passwordHash: 'synthetic_hash',
        role: UserRole.FULFILLMENT_MANAGER,
        status: UserStatus.ACTIVE,
      },
    });
    staffId = staff.id;

    const address = await prisma.userAddress.create({
      data: {
        userId: customerId,
        recipientName: 'E6 QA',
        phoneNumber: '08123456789',
        streetAddress: 'Jl. Kemang 10',
        city: 'Jakarta Selatan',
        province: 'DKI Jakarta',
        postalCode: '12730',
        country: 'ID',
        isDefault: true,
      },
    });
    addressId = address.id;

    const brand = await prisma.brand.create({
      data: { name: 'E6 Brand', slug: `e6-brand-${Date.now()}` },
    });
    const category = await prisma.category.create({
      data: {
        name: 'Outerwear',
        slug: `e6-cat-${Date.now()}`,
        wardrobeCategory: WardrobeCategory.OUTERWEAR,
      },
    });

    const product = await prisma.product.create({
      data: {
        name: 'E6 Heavy Coat',
        slug: `e6-coat-${Date.now()}`,
        description: 'Synthetic E6 QA coat',
        brandId: brand.id,
        categoryId: category.id,
        wardrobeCategory: WardrobeCategory.OUTERWEAR,
        primaryColor: 'Olive',
        price: 500000,
        weightGrams: 700,
      },
    });
    productId = product.id;

    const variant = await prisma.productVariant.create({
      data: {
        productId,
        sku: `E6-COAT-M-${Date.now()}`,
        size: 'M',
        color: 'Olive',
        weightGrams: 850, // variant override
        inventoryQuantity: 10,
        reservedQuantity: 0,
        isAvailable: true,
      },
    });
    variantId = variant.id;

    const cart = await prisma.cart.create({
      data: {
        userId: customerId,
        items: {
          create: {
            productId,
            variantId,
            quantity: 2,
          },
        },
      },
    });
    cartId = cart.id;
  }, 30000);

  it('QA-E6-01: Concurrent quote consumption creates exactly one order and rejects the second', async () => {
    const quote = await checkoutService.getCheckoutQuote(customerId, {
      addressId,
      courierCode: 'JNE',
      serviceCode: 'REG',
    });

    // 2 * 850g = 1700g -> 2kg -> 2 * 12000 = 24000
    expect(quote.totalWeightGrams).toBe(1700);
    expect(quote.shippingFee).toBe(24000);
    expect(quote.totalAmount).toBe(1024000);
    expect(quote.quoteId).toBeTruthy();

    const results = await Promise.allSettled([
      checkoutService.createOrder(customerId, {
        addressId,
        courierCode: 'JNE',
        serviceCode: 'REG',
        quoteId: quote.quoteId!,
      }),
      checkoutService.createOrder(customerId, {
        addressId,
        courierCode: 'JNE',
        serviceCode: 'REG',
        quoteId: quote.quoteId!,
      }),
    ]);

    const fulfilled = results.filter((r) => r.status === 'fulfilled');
    const rejected = results.filter((r) => r.status === 'rejected');
    expect(fulfilled).toHaveLength(1);
    expect(rejected).toHaveLength(1);

    const orders = await prisma.order.findMany({ where: { userId: customerId } });
    expect(orders).toHaveLength(1);
    expect(orders[0].shippingWeightGrams).toBe(1700);
    expect(Number(orders[0].shippingFee)).toBe(24000);

    const updatedVariant = await prisma.productVariant.findUnique({
      where: { id: variantId },
    });
    expect(updatedVariant?.reservedQuantity).toBe(2);
  });

  it('QA-E6-02: Shipment lifecycle syncs with OrderStatus, generates WS-SIM resi, and enforces role authorization', async () => {
    const quote = await checkoutService.getCheckoutQuote(customerId, {
      addressId,
      courierCode: 'JNE',
      serviceCode: 'REG',
    });
    const order = await checkoutService.createOrder(customerId, {
      addressId,
      courierCode: 'JNE',
      serviceCode: 'REG',
      quoteId: quote.quoteId!,
    });

    await prisma.order.update({
      where: { id: order.id },
      data: { status: OrderStatus.PAID, paidAt: new Date() },
    });

    const customerAuth = {
      userId: customerId,
      sessionId: 's-c',
      role: UserRole.CUSTOMER,
      tokenId: 't-c',
    };
    const staffAuth = {
      userId: staffId,
      sessionId: 's-s',
      role: UserRole.FULFILLMENT_MANAGER,
      tokenId: 't-s',
    };

    await expect(
      shipmentService.createShipmentForOrder(customerAuth, order.id),
    ).rejects.toThrow(ForbiddenException);

    const created = await shipmentService.createShipmentForOrder(
      staffAuth,
      order.id,
    );
    expect(created.status).toBe(ShipmentStatus.PENDING);

    await shipmentService.updateShipmentStatus(staffAuth, order.id, {
      status: ShipmentStatus.PROCESSING,
    });
    await shipmentService.updateShipmentStatus(staffAuth, order.id, {
      status: ShipmentStatus.PACKED,
    });
    const shipped = await shipmentService.updateShipmentStatus(
      staffAuth,
      order.id,
      { status: ShipmentStatus.SHIPPED },
    );
    expect(shipped.trackingNumber).toMatch(/^WS-SIM-/);

    const delivered = await shipmentService.updateShipmentStatus(
      staffAuth,
      order.id,
      { status: ShipmentStatus.DELIVERED },
    );
    expect(delivered.status).toBe(ShipmentStatus.DELIVERED);

    const orderView = await ordersService.getOrderById(customerId, order.id);
    expect(orderView.status).toBe(OrderStatus.DELIVERED);
    expect(orderView.shipment?.trackingNumber).toBe(shipped.trackingNumber);
    expect(orderView.shipment?.isSimulated).toBe(true);
    expect(orderView.shipment?.trackingEvents.length).toBe(5);
  });

  it('QA-E6-03: Historical orders without Shipment or shippingWeightGrams remain readable', async () => {
    const legacyOrder = await prisma.order.create({
      data: {
        orderNumber: `WS-LEGACY-${Date.now()}`,
        userId: customerId,
        status: OrderStatus.PAID,
        currency: 'IDR',
        subtotal: 500000,
        shippingFee: 12000,
        discountAmount: 0,
        totalAmount: 512000,
        shippingAddressSnapshot: { city: 'Jakarta' },
        shippingProvider: 'JNE',
        shippingService: 'REG',
      },
    });

    const view = await ordersService.getOrderById(customerId, legacyOrder.id);
    expect(view.shippingWeightGrams).toBeNull();
    expect(view.shipment).toBeNull();
    expect(cartId).toBeTruthy();
  });
});
