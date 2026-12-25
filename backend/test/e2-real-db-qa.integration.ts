import {
  BadRequestException,
  ConflictException,
} from '@nestjs/common';
import type { ConfigService } from '@nestjs/config';
import {
  afterAll,
  beforeAll,
  beforeEach,
  describe,
  expect,
  it,
  jest,
} from '@jest/globals';
import * as crypto from 'node:crypto';

import { PrismaService } from '../src/database/prisma.service.js';
import {
  InventoryMovementType,
  OrderStatus,
  PaymentProvider,
  PaymentStatus,
  UserRole,
  UserStatus,
  WardrobeCategory,
  WebhookProcessingStatus,
} from '../src/generated/prisma/client.js';
import { OrdersService } from '../src/orders/orders.service.js';
import { PaymentLifecycleService } from '../src/payments/payment-lifecycle.service.js';
import { PaymentRepository } from '../src/payments/payment.repository.js';
import { PaymentsService } from '../src/payments/payments.service.js';
import {
  PaymentProviderError,
  type CancelPaymentSessionRequest,
  type CreatePaymentSessionRequest,
  type NormalizedPaymentStatus,
  type NormalizedProviderSession,
  type PaymentProviderAdapter,
} from '../src/payments/providers/payment-provider.interface.js';
import { PaymentProviderRegistry } from '../src/payments/providers/payment-provider.registry.js';
import { XenditWebhookMapper } from '../src/payments/xendit-webhook.mapper.js';

const ALLOWED_QA_DBS = new Set([
  'wardrobe_sense_e2_qa_test',
  'wardrobe_sense_e2_2_qa_test',
]);

class FaultInjectableMockAdapter implements PaymentProviderAdapter {
  readonly provider = PaymentProvider.MOCK;
  readonly supportsCancellation = true;
  supportsReferenceLookup = true;

  sessionsBySessionId = new Map<
    string,
    {
      providerSessionId: string;
      referenceId: string;
      status: PaymentStatus;
      amount: number;
      currency: string;
      hostedUrl: string;
      expiresAt: Date;
      paymentMethod: string | null;
      paidAt: Date | null;
      isUnknownStatus?: boolean;
      rawStatus: string;
    }
  >();
  sessionsByRef = new Map<string, string>();
  createCalls = 0;
  cancelCalls = 0;

  onCreateSession?: (
    input: CreatePaymentSessionRequest,
  ) => Promise<NormalizedProviderSession | void>;
  onCancelSession?: (
    input: CancelPaymentSessionRequest,
  ) => Promise<NormalizedPaymentStatus | void>;

  reset(): void {
    this.sessionsBySessionId.clear();
    this.sessionsByRef.clear();
    this.createCalls = 0;
    this.cancelCalls = 0;
    this.onCreateSession = undefined;
    this.onCancelSession = undefined;
  }

  async createSession(
    input: CreatePaymentSessionRequest,
  ): Promise<NormalizedProviderSession> {
    this.createCalls += 1;
    if (this.onCreateSession) {
      const override = await this.onCreateSession(input);
      if (override) return override;
    }

    const providerSessionId = `qa_sess_${input.referenceId}`;
    const hostedUrl = `https://mock-checkout.wardrobesense.local/sessions/${providerSessionId}`;
    this.sessionsBySessionId.set(providerSessionId, {
      providerSessionId,
      referenceId: input.referenceId,
      status: PaymentStatus.PENDING,
      amount: input.amount,
      currency: input.currency,
      hostedUrl,
      expiresAt: input.expiresAt,
      paymentMethod: null,
      paidAt: null,
      rawStatus: 'ACTIVE',
    });
    this.sessionsByRef.set(input.referenceId, providerSessionId);

    return {
      provider: PaymentProvider.MOCK,
      providerSessionId,
      providerPaymentRef: null,
      status: PaymentStatus.PENDING,
      hostedUrl,
      expiresAt: input.expiresAt,
      paymentMethod: null,
      rawStatus: 'ACTIVE',
    };
  }

  async findSessionByReference(
    referenceId: string,
  ): Promise<NormalizedProviderSession | null> {
    const sid = this.sessionsByRef.get(referenceId);
    if (!sid) return null;
    const s = this.sessionsBySessionId.get(sid);
    if (!s) return null;
    return {
      provider: PaymentProvider.MOCK,
      providerSessionId: s.providerSessionId,
      providerPaymentRef: null,
      status: s.status,
      hostedUrl: s.hostedUrl,
      expiresAt: s.expiresAt,
      paymentMethod: s.paymentMethod,
      rawStatus: s.rawStatus,
    };
  }

  async getSessionStatus(
    providerSessionId: string,
  ): Promise<NormalizedPaymentStatus> {
    const s = this.sessionsBySessionId.get(providerSessionId);
    if (!s) {
      return {
        provider: PaymentProvider.MOCK,
        providerSessionId,
        providerPaymentRef: null,
        status: PaymentStatus.PENDING,
        amount: null,
        currency: null,
        paymentMethod: null,
        paidAt: null,
        failureReason: null,
        rawStatus: 'ACTIVE',
      };
    }
    return {
      provider: PaymentProvider.MOCK,
      providerSessionId: s.providerSessionId,
      providerPaymentRef: `qa_pay_${s.referenceId}`,
      status: s.status,
      amount: s.amount,
      currency: s.currency,
      isUnknownStatus: s.isUnknownStatus,
      paymentMethod: s.paymentMethod,
      paidAt: s.paidAt,
      failureReason: null,
      rawStatus: s.rawStatus,
    };
  }

  async cancelSession(
    input: CancelPaymentSessionRequest,
  ): Promise<NormalizedPaymentStatus> {
    this.cancelCalls += 1;
    if (this.onCancelSession) {
      const override = await this.onCancelSession(input);
      if (override) return override;
    }

    const s = this.sessionsBySessionId.get(input.providerSessionId);
    if (s) {
      s.status = PaymentStatus.CANCELLED;
      s.rawStatus = 'CANCELLED';
    }
    return {
      provider: PaymentProvider.MOCK,
      providerSessionId: input.providerSessionId,
      providerPaymentRef: null,
      status: PaymentStatus.CANCELLED,
      amount: s?.amount ?? null,
      currency: s?.currency ?? null,
      paymentMethod: s?.paymentMethod ?? null,
      paidAt: null,
      failureReason: input.reason ?? 'Cancelled',
      rawStatus: 'CANCELLED',
    };
  }

  normalizeStatus(rawStatus: string): PaymentStatus {
    return rawStatus === 'COMPLETED' ? PaymentStatus.PAID : PaymentStatus.PENDING;
  }
}

describe('Phase E2.1 QA — Real PostgreSQL & Concurrency Integration Suite', () => {
  jest.setTimeout(60000);

  let prisma: PrismaService;
  let adapter: FaultInjectableMockAdapter;
  let lifecycle: PaymentLifecycleService;
  let paymentsService: PaymentsService;
  let ordersService: OrdersService;

  let testUserId: string;
  let testVariantId: string;
  let testProductId: string;
  let initialInventoryQty = 500;

  const createServiceStack = (db: PrismaService, customAdapter: FaultInjectableMockAdapter) => {
    const mockConfig = {
      get: (key: string) => {
        if (key === 'APP_ENV') return 'development';
        if (key === 'PAYMENT_PROVIDER') return 'MOCK';
        return undefined;
      },
    } as unknown as ConfigService;

    // Disable Redis lock so PostgreSQL FOR UPDATE & DB constraints are genuinely tested!
    const noRedis = {
      getClient: () => ({ status: 'wait' }),
    };

    const r = new PaymentRepository(db);
    const lc = new PaymentLifecycleService(db, r);
    const reg = {
      getAdapter: () => customAdapter,
    } as unknown as PaymentProviderRegistry;
    const ps = new PaymentsService(
      db,
      noRedis as never,
      r,
      lc,
      reg,
      new XenditWebhookMapper(),
    );
    const os = new OrdersService(db, reg);
    return { config: mockConfig, repo: r, lifecycle: lc, paymentsService: ps, ordersService: os };
  };

  const createReservedOrder = async (
    qty = 2,
    totalAmount = 300000,
    expiresInMs = 24 * 60 * 60 * 1000,
  ) => {
    const orderId = crypto.randomUUID();
    const orderNumber = `WS-QA-${crypto.randomBytes(4).toString('hex').toUpperCase()}`;

    await prisma.$transaction(async (tx) => {
      await tx.productVariant.update({
        where: { id: testVariantId },
        data: { reservedQuantity: { increment: qty } },
      });

      await tx.order.create({
        data: {
          id: orderId,
          orderNumber,
          userId: testUserId,
          status: OrderStatus.PENDING_PAYMENT,
          currency: 'IDR',
          subtotal: totalAmount - 12000,
          shippingFee: 12000,
          discountAmount: 0,
          totalAmount,
          shippingAddressSnapshot: { city: 'Jakarta' },
          shippingProvider: 'JNE',
          shippingService: 'REG',
          paymentExpiresAt: new Date(Date.now() + expiresInMs),
          items: {
            create: {
              productId: testProductId,
              variantId: testVariantId,
              productNameSnapshot: 'QA Test Garment',
              productSlugSnapshot: 'qa-test-garment',
              variantSkuSnapshot: 'QA-SKU-001',
              variantSizeSnapshot: 'M',
              unitPrice: Math.floor((totalAmount - 12000) / qty),
              quantity: qty,
              subtotal: totalAmount - 12000,
            },
          },
          inventoryMovements: {
            create: {
              variantId: testVariantId,
              type: InventoryMovementType.RESERVATION,
              quantity: qty,
              reason: `QA reservation ${orderNumber}`,
            },
          },
        },
      });
    });

    return { orderId, orderNumber };
  };

  beforeAll(async () => {
    const dbUrl = process.env.DATABASE_URL ?? '';
    const matchedDb = [...ALLOWED_QA_DBS].find((name) => dbUrl.includes(name));
    if (!matchedDb) {
      throw new Error(
        `Safety abort: DATABASE_URL must target an isolated QA database, not main database.`,
      );
    }

    const dbConfig = {
      getOrThrow: (key: string) => {
        if (key === 'DATABASE_URL') return dbUrl;
        throw new Error(`Missing config key: ${key}`);
      },
    } as unknown as ConfigService;

    prisma = new PrismaService(dbConfig);
    await prisma.$connect();

    const activeDb = await prisma.$queryRaw<Array<{ current_database: string }>>`
      SELECT current_database();
    `;
    if (!ALLOWED_QA_DBS.has(activeDb[0]?.current_database ?? '')) {
      throw new Error(
        `Safety abort: active PostgreSQL database is "${activeDb[0]?.current_database}", expected isolated QA database.`,
      );
    }

    // Seed isolated synthetic fixtures
    const user = await prisma.user.create({
      data: {
        email: `qa.${Date.now()}@wardrobesense.test`,
        passwordHash: 'synthetic-argon2-hash',
        role: UserRole.CUSTOMER,
        status: UserStatus.ACTIVE,
        profile: {
          create: {
            firstName: 'QA',
            lastName: 'Tester',
            displayName: 'QA Tester',
          },
        },
      },
    });
    testUserId = user.id;

    const brand = await prisma.brand.create({
      data: { name: 'QA Brand', slug: `qa-brand-${Date.now()}` },
    });
    const category = await prisma.category.create({
      data: {
        name: 'QA Tops',
        slug: `qa-tops-${Date.now()}`,
        wardrobeCategory: WardrobeCategory.TOPS,
      },
    });
    const product = await prisma.product.create({
      data: {
        name: 'QA Test Garment',
        slug: `qa-test-garment-${Date.now()}`,
        description: 'Synthetic product for PostgreSQL concurrency QA',
        brandId: brand.id,
        categoryId: category.id,
        wardrobeCategory: WardrobeCategory.TOPS,
        primaryColor: 'Cream',
        price: 144000,
        variants: {
          create: {
            sku: `QA-SKU-${Date.now()}`,
            size: 'M',
            inventoryQuantity: initialInventoryQty,
            reservedQuantity: 0,
          },
        },
      },
      include: { variants: true },
    });
    testProductId = product.id;
    testVariantId = product.variants[0].id;

    adapter = new FaultInjectableMockAdapter();
    const stack = createServiceStack(prisma, adapter);
    lifecycle = stack.lifecycle;
    paymentsService = stack.paymentsService;
    ordersService = stack.ordersService;
  });

  afterAll(async () => {
    if (prisma) {
      await prisma.$disconnect();
    }
  });

  beforeEach(() => {
    adapter.reset();
  });

  it('QA-TC01 (20 iterations): concurrent payment session creation never creates duplicate active payments', async () => {
    let conflictCount = 0;
    let bothSucceededSameId = 0;

    for (let i = 0; i < 20; i += 1) {
      const { orderId } = await createReservedOrder(1, 156000);
      const idemKey = `qa-tc01-${i}`;

      const results = await Promise.allSettled([
        paymentsService.createPaymentForOrder(testUserId, orderId, {
          idempotencyKey: idemKey,
        }),
        paymentsService.createPaymentForOrder(testUserId, orderId, {
          idempotencyKey: idemKey,
        }),
      ]);

      const fulfilled = results.filter((r) => r.status === 'fulfilled');
      const rejected = results.filter((r) => r.status === 'rejected');
      expect(fulfilled.length).toBeGreaterThanOrEqual(1);
      if (fulfilled.length === 2) {
        expect(fulfilled[0].value.id).toBe(fulfilled[1].value.id);
        bothSucceededSameId += 1;
      } else {
        conflictCount += rejected.length;
      }

      const dbPayments = await prisma.payment.findMany({ where: { orderId } });
      expect(dbPayments).toHaveLength(1);
      expect(dbPayments[0].providerSessionId).toBeTruthy();
    }

    expect(bothSucceededSameId + conflictCount).toBeGreaterThanOrEqual(20);
  });

  it('QA-TC02: ambiguous session creation timeout recovers remote session without duplicate', async () => {
    const { orderId } = await createReservedOrder(1, 200000);
    let capturedRef = '';

    adapter.onCreateSession = async (input) => {
      capturedRef = input.referenceId;
      // Remote actually created session before timeout!
      const sid = `qa_sess_${input.referenceId}`;
      adapter.sessionsBySessionId.set(sid, {
        providerSessionId: sid,
        referenceId: input.referenceId,
        status: PaymentStatus.PENDING,
        amount: input.amount,
        currency: input.currency,
        hostedUrl: `https://mock-checkout.wardrobesense.local/sessions/${sid}`,
        expiresAt: input.expiresAt,
        paymentMethod: null,
        paidAt: null,
        rawStatus: 'ACTIVE',
      });
      adapter.sessionsByRef.set(input.referenceId, sid);
      throw new PaymentProviderError(
        PaymentProvider.MOCK,
        'NETWORK_ERROR',
        'Simulated timeout after remote create',
        true,
        503,
      );
    };

    const recovered = await paymentsService.createPaymentForOrder(
      testUserId,
      orderId,
      { idempotencyKey: 'qa-tc02' },
    );

    expect(recovered.providerSessionId).toBe(`qa_sess_${capturedRef}`);
    expect(adapter.createCalls).toBe(1);
    const dbPayments = await prisma.payment.findMany({ where: { orderId } });
    expect(dbPayments).toHaveLength(1);
  });

  it('QA-TC03 (20 iterations): concurrent order cancellation releases stock exactly once', async () => {
    for (let i = 0; i < 20; i += 1) {
      const { orderId } = await createReservedOrder(2, 300000);
      await paymentsService.createPaymentForOrder(testUserId, orderId, {});

      const [r1, r2] = await Promise.allSettled([
        ordersService.cancelOrder(testUserId, orderId),
        ordersService.cancelOrder(testUserId, orderId),
      ]);

      const successes = [r1, r2].filter((r) => r.status === 'fulfilled');
      const failures = [r1, r2].filter((r) => r.status === 'rejected');
      expect(successes).toHaveLength(1);
      expect(failures).toHaveLength(1);
      expect((failures[0] as PromiseRejectedResult).reason).toBeInstanceOf(
        BadRequestException,
      );

      const releases = await prisma.inventoryMovement.findMany({
        where: { orderId, type: InventoryMovementType.RELEASE },
      });
      expect(releases).toHaveLength(1);
    }
  });

  it('QA-TC04 (20 iterations): concurrent payment capture fulfills inventory exactly once', async () => {
    for (let i = 0; i < 20; i += 1) {
      const { orderId } = await createReservedOrder(1, 156000);
      const payment = await paymentsService.createPaymentForOrder(
        testUserId,
        orderId,
        {},
      );

      const [r1, r2] = await Promise.all([
        lifecycle.applyNormalizedEvent({
          provider: PaymentProvider.MOCK,
          providerEventRef: `evt-a-${i}`,
          idempotencyKey: `QA:CAPTURE:A:${i}`,
          eventType: 'payment.succeeded',
          internalPaymentId: payment.id,
          providerSessionId: payment.providerSessionId,
          referenceId: payment.referenceId,
          status: PaymentStatus.PAID,
          amount: 156000,
          currency: 'IDR',
          paymentMethod: 'QRIS',
        }),
        lifecycle.applyNormalizedEvent({
          provider: PaymentProvider.MOCK,
          providerEventRef: `evt-b-${i}`,
          idempotencyKey: `QA:CAPTURE:B:${i}`,
          eventType: 'payment.succeeded',
          internalPaymentId: payment.id,
          providerSessionId: payment.providerSessionId,
          referenceId: payment.referenceId,
          status: PaymentStatus.PAID,
          amount: 156000,
          currency: 'IDR',
          paymentMethod: 'QRIS',
        }),
      ]);

      const processedCount = [r1, r2].filter((r) => r.processed).length;
      const dedupCount = [r1, r2].filter((r) => r.deduplicated).length;
      expect(processedCount).toBe(1);
      expect(dedupCount).toBe(1);

      const fulfillments = await prisma.inventoryMovement.findMany({
        where: { orderId, type: InventoryMovementType.FULFILLMENT },
      });
      expect(fulfillments).toHaveLength(1);
    }
  });

  it('QA-TC05 (20 iterations): concurrent payment capture vs order cancellation preserves legal final state', async () => {
    for (let i = 0; i < 20; i += 1) {
      const { orderId } = await createReservedOrder(1, 156000);
      const payment = await paymentsService.createPaymentForOrder(
        testUserId,
        orderId,
        {},
      );

      await Promise.allSettled([
        lifecycle.applyNormalizedEvent({
          provider: PaymentProvider.MOCK,
          providerEventRef: `evt-race-${i}`,
          idempotencyKey: `QA:RACE:${i}`,
          eventType: 'payment.succeeded',
          internalPaymentId: payment.id,
          providerSessionId: payment.providerSessionId,
          referenceId: payment.referenceId,
          status: PaymentStatus.PAID,
          amount: 156000,
          currency: 'IDR',
          paymentMethod: 'QRIS',
        }),
        ordersService.cancelOrder(testUserId, orderId),
      ]);

      const finalOrder = await prisma.order.findUnique({ where: { id: orderId } });
      const finalPayment = await prisma.payment.findUnique({
        where: { id: payment.id },
      });
      const movements = await prisma.inventoryMovement.findMany({
        where: {
          orderId,
          type: {
            in: [InventoryMovementType.FULFILLMENT, InventoryMovementType.RELEASE],
          },
        },
      });

      expect([OrderStatus.PAID, OrderStatus.CANCELLED]).toContain(
        finalOrder!.status,
      );
      expect(movements).toHaveLength(1);

      if (finalOrder!.status === OrderStatus.CANCELLED) {
        expect(movements[0].type).toBe(InventoryMovementType.RELEASE);
        expect(finalPayment!.requiresReconciliation).toBe(true);
      } else {
        expect(movements[0].type).toBe(InventoryMovementType.FULFILLMENT);
      }
    }
  });

  it('QA-TC06 & QA-TC07: durable remote cancellation & recovery after simulated backend restart', async () => {
    const { orderId } = await createReservedOrder(1, 156000);
    const payment = await paymentsService.createPaymentForOrder(
      testUserId,
      orderId,
      {},
    );

    adapter.onCancelSession = async () => {
      throw new Error('Gateway network unreachable during cancel');
    };

    await ordersService.cancelOrder(testUserId, orderId);

    const persistedBeforeRestart = await prisma.payment.findUnique({
      where: { id: payment.id },
    });
    expect(persistedBeforeRestart!.requiresReconciliation).toBe(true);
    expect(persistedBeforeRestart!.reconciliationReason).toContain(
      'Remote cancellation failed',
    );

    // Simulate backend restart: brand new PrismaService + brand new PaymentsService (zero shared memory)
    const freshDbConfig = {
      getOrThrow: (key: string) => {
        if (key === 'DATABASE_URL') return process.env.DATABASE_URL!;
        throw new Error(`Missing config key: ${key}`);
      },
    } as unknown as ConfigService;
    const freshPrisma = new PrismaService(freshDbConfig);
    await freshPrisma.$connect();
    try {
      adapter.onCancelSession = undefined; // Gateway is reachable again
      const freshStack = createServiceStack(freshPrisma, adapter);
      const recovered = await freshStack.paymentsService.syncPaymentStatus(
        testUserId,
        payment.id,
      );

      expect(recovered.status).toBe(PaymentStatus.CANCELLED);
      expect(recovered.requiresReconciliation).toBe(false);

      const persistedAfterRestart = await freshPrisma.payment.findUnique({
        where: { id: payment.id },
      });
      expect(persistedAfterRestart!.requiresReconciliation).toBe(false);
      expect(persistedAfterRestart!.reconciliationReason).toBeNull();
    } finally {
      await freshPrisma.$disconnect();
    }
  });

  it('QA-TC08: transaction atomicity rolls back webhook event, order, and payment when stock consumption fails', async () => {
    const { orderId } = await createReservedOrder(1, 156000);
    const payment = await paymentsService.createPaymentForOrder(
      testUserId,
      orderId,
      {},
    );

    // Save current reservedQuantity, force reservedQuantity=0 to trigger mid-tx ConflictException, then restore
    const before = await prisma.productVariant.findUnique({
      where: { id: testVariantId },
    });
    await prisma.productVariant.update({
      where: { id: testVariantId },
      data: { reservedQuantity: 0 },
    });

    await expect(
      lifecycle.applyNormalizedEvent({
        provider: PaymentProvider.MOCK,
        providerEventRef: 'evt-rollback-1',
        idempotencyKey: 'QA:ROLLBACK:1',
        eventType: 'payment.succeeded',
        internalPaymentId: payment.id,
        providerSessionId: payment.providerSessionId,
        referenceId: payment.referenceId,
        status: PaymentStatus.PAID,
        amount: 156000,
        currency: 'IDR',
      }),
    ).rejects.toThrow(ConflictException);

    // Verify full rollback: no PaymentWebhookEvent, no FULFILLMENT, Order still PENDING_PAYMENT
    const evt = await prisma.paymentWebhookEvent.findUnique({
      where: { idempotencyKey: 'QA:ROLLBACK:1' },
    });
    const orderAfter = await prisma.order.findUnique({ where: { id: orderId } });
    const paymentAfter = await prisma.payment.findUnique({
      where: { id: payment.id },
    });
    expect(evt).toBeNull();
    expect(orderAfter!.status).toBe(OrderStatus.PENDING_PAYMENT);
    expect(paymentAfter!.status).toBe(PaymentStatus.PENDING);

    // Restore exact prior reservedQuantity and cancel cleanly
    await prisma.productVariant.update({
      where: { id: testVariantId },
      data: { reservedQuantity: before!.reservedQuantity },
    });
    await ordersService.cancelOrder(testUserId, orderId);
  });

  it('QA-TC09: concurrent reconciliation via syncPaymentStatus is idempotent', async () => {
    const { orderId } = await createReservedOrder(1, 156000);
    const payment = await paymentsService.createPaymentForOrder(
      testUserId,
      orderId,
      {},
    );

    const s = adapter.sessionsBySessionId.get(payment.providerSessionId!)!;
    s.status = PaymentStatus.PAID;
    s.rawStatus = 'COMPLETED';
    s.paidAt = new Date();
    s.paymentMethod = 'DANA';

    const results = await Promise.all([
      paymentsService.syncPaymentStatus(testUserId, payment.id),
      paymentsService.syncPaymentStatus(testUserId, payment.id),
      paymentsService.syncPaymentStatus(testUserId, payment.id),
    ]);

    for (const res of results) {
      expect(res.status).toBe(PaymentStatus.PAID);
    }
    const fulfillments = await prisma.inventoryMovement.findMany({
      where: { orderId, type: InventoryMovementType.FULFILLMENT },
    });
    expect(fulfillments).toHaveLength(1);
  });

  it('QA-TC10: rejects underpayment, overpayment, currency mismatch, missing amount & missing currency in real PostgreSQL', async () => {
    const cases: Array<{
      name: string;
      amount: number | null;
      currency: string | null;
    }> = [
      { name: 'underpayment', amount: 100000, currency: 'IDR' },
      { name: 'overpayment', amount: 200000, currency: 'IDR' },
      { name: 'currency_mismatch', amount: 156000, currency: 'USD' },
      { name: 'missing_amount', amount: null, currency: 'IDR' },
      { name: 'missing_currency', amount: 156000, currency: null },
    ];

    for (const c of cases) {
      const { orderId } = await createReservedOrder(1, 156000);
      const payment = await paymentsService.createPaymentForOrder(
        testUserId,
        orderId,
        {},
      );

      const res = await lifecycle.applyNormalizedEvent({
        provider: PaymentProvider.MOCK,
        providerEventRef: `evt-${c.name}`,
        idempotencyKey: `QA:INVALID:${c.name}`,
        eventType: 'payment.succeeded',
        internalPaymentId: payment.id,
        providerSessionId: payment.providerSessionId,
        referenceId: payment.referenceId,
        status: PaymentStatus.PAID,
        amount: c.amount,
        currency: c.currency,
      });

      expect(res.requiresReconciliation).toBe(true);
      expect(res.processingStatus).toBe(
        WebhookProcessingStatus.RECONCILIATION_REQUIRED,
      );

      const dbOrder = await prisma.order.findUnique({ where: { id: orderId } });
      const dbPayment = await prisma.payment.findUnique({
        where: { id: payment.id },
      });
      expect(dbOrder!.status).toBe(OrderStatus.PENDING_PAYMENT);
      expect(dbPayment!.requiresReconciliation).toBe(true);
    }
  });

  it('QA-TC11: unknown remote status preserves PENDING state without invalid release, then reconciles when PAID', async () => {
    const { orderId } = await createReservedOrder(1, 156000);
    const payment = await paymentsService.createPaymentForOrder(
      testUserId,
      orderId,
      {},
    );

    const s = adapter.sessionsBySessionId.get(payment.providerSessionId!)!;
    s.isUnknownStatus = true;
    s.rawStatus = 'ON_HOLD_BANK_VERIFICATION';

    const duringUnknown = await paymentsService.syncPaymentStatus(
      testUserId,
      payment.id,
    );
    expect(duringUnknown.status).toBe(PaymentStatus.PENDING);

    const dbOrderMid = await prisma.order.findUnique({ where: { id: orderId } });
    expect(dbOrderMid!.status).toBe(OrderStatus.PENDING_PAYMENT);

    // Later remote resolves to PAID
    s.isUnknownStatus = false;
    s.status = PaymentStatus.PAID;
    s.rawStatus = 'COMPLETED';
    s.paidAt = new Date();
    adapter.supportsReferenceLookup = true;
    const afterResolved = await paymentsService.syncPaymentStatus(
      testUserId,
      payment.id,
    );
    expect(afterResolved.status).toBe(PaymentStatus.PAID);
  });

  it('QA-TC13 (E2.2): ambiguous createSession without lookup persists intent, blocks blind retry, and recovers via webhook in PostgreSQL', async () => {
    const { orderId } = await createReservedOrder(1, 156000);
    adapter.supportsReferenceLookup = false;
    adapter.onCreateSession = async () => {
      throw new PaymentProviderError(
        PaymentProvider.XENDIT,
        'NETWORK_ERROR',
        'Simulated timeout without lookup',
        true,
        503,
      );
    };

    try {
      await expect(
        paymentsService.createPaymentForOrder(testUserId, orderId, {}),
      ).rejects.toThrow(PaymentProviderError);

      // Repeated retry must be blocked with ConflictException (no blind POST /sessions)
      await expect(
        paymentsService.createPaymentForOrder(testUserId, orderId, {}),
      ).rejects.toThrow(ConflictException);
      expect(adapter.createCalls).toBe(1);

      const persisted = await prisma.payment.findFirst({ where: { orderId } });
      expect(persisted!.providerSessionId).toBeNull();
      expect(persisted!.requiresReconciliation).toBe(true);

      // Authenticated webhook binds remote session & fulfills order
      const bound = await paymentsService.handleXenditWebhook({
        id: `evt-e22-pg-${orderId}`,
        event: 'payment_session.completed',
        data: {
          payment_session_id: `ps-pg-${orderId}`,
          reference_id: persisted!.referenceId,
          status: 'COMPLETED',
          amount: 156000,
          currency: 'IDR',
          payment_method: 'QRIS',
        },
      });

      expect(bound.processed).toBe(true);
      expect(bound.orderStatus).toBe(OrderStatus.PAID);
      const afterWebhook = await prisma.payment.findUnique({
        where: { id: persisted!.id },
      });
      expect(afterWebhook!.providerSessionId).toBe(`ps-pg-${orderId}`);
      expect(afterWebhook!.requiresReconciliation).toBe(false);
    } finally {
      adapter.supportsReferenceLookup = true;
    }
  });

  it('QA-TC12: independent PostgreSQL inventory consistency audit passes across all QA records', async () => {
    const variant = await prisma.productVariant.findUnique({
      where: { id: testVariantId },
    });
    expect(variant!.inventoryQuantity).toBeGreaterThanOrEqual(0);
    expect(variant!.reservedQuantity).toBeGreaterThanOrEqual(0);

    // Check duplicate RELEASE or FULFILLMENT movements per (orderId, variantId)
    const dupReleases = await prisma.$queryRaw<Array<{ count: bigint }>>`
      SELECT COUNT(*) as count
      FROM "InventoryMovement"
      WHERE "type" = 'RELEASE'
      GROUP BY "orderId", "variantId"
      HAVING COUNT(*) > 1;
    `;
    expect(dupReleases).toHaveLength(0);

    const dupFulfillments = await prisma.$queryRaw<Array<{ count: bigint }>>`
      SELECT COUNT(*) as count
      FROM "InventoryMovement"
      WHERE "type" = 'FULFILLMENT'
      GROUP BY "orderId", "variantId"
      HAVING COUNT(*) > 1;
    `;
    expect(dupFulfillments).toHaveLength(0);

    // Verify exact stock equation:
    // initialInventoryQty - SUM(FULFILLMENT) === variant.inventoryQuantity
    // SUM(RESERVATION) - SUM(FULFILLMENT) - SUM(RELEASE) === variant.reservedQuantity
    const sums = await prisma.$queryRaw<
      Array<{ type: string; total: bigint }>
    >`
      SELECT "type", COALESCE(SUM("quantity"), 0) as total
      FROM "InventoryMovement"
      WHERE "variantId" = ${testVariantId}::uuid
      GROUP BY "type";
    `;
    const byType = new Map(sums.map((r) => [r.type, Number(r.total)]));
    const reserved = byType.get('RESERVATION') ?? 0;
    const fulfilled = byType.get('FULFILLMENT') ?? 0;
    const released = byType.get('RELEASE') ?? 0;

    expect(initialInventoryQty - fulfilled).toBe(variant!.inventoryQuantity);
    expect(reserved - fulfilled - released).toBe(variant!.reservedQuantity);

    // Also verify every PAID order has FULFILLMENT and no CANCELLED order has FULFILLMENT
    const paidOrders = await prisma.order.findMany({
      where: { status: OrderStatus.PAID },
      include: { inventoryMovements: true },
    });
    for (const o of paidOrders) {
      expect(
        o.inventoryMovements.some(
          (m) => m.type === InventoryMovementType.FULFILLMENT,
        ),
      ).toBe(true);
    }

    const cancelledOrders = await prisma.order.findMany({
      where: { status: OrderStatus.CANCELLED },
      include: { inventoryMovements: true },
    });
    for (const o of cancelledOrders) {
      expect(
        o.inventoryMovements.some(
          (m) => m.type === InventoryMovementType.FULFILLMENT,
        ),
      ).toBe(false);
    }
  });
});
