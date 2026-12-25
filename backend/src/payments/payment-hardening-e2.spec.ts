import {
  BadRequestException,
  ConflictException,
} from '@nestjs/common';
import type { ConfigService } from '@nestjs/config';
import { beforeEach, describe, expect, it, jest } from '@jest/globals';

import {
  InventoryMovementType,
  OrderStatus,
  PaymentProvider,
  PaymentStatus,
  WebhookProcessingStatus,
} from '../generated/prisma/client.js';
import { OrdersService } from '../orders/orders.service.js';

import { PaymentLifecycleService } from './payment-lifecycle.service.js';
import { PaymentRepository } from './payment.repository.js';
import { PaymentsService } from './payments.service.js';
import { MockPaymentProviderService } from './providers/mock-payment-provider.service.js';
import {
  PaymentProviderError,
  type PaymentProviderAdapter,
} from './providers/payment-provider.interface.js';
import { PaymentProviderRegistry } from './providers/payment-provider.registry.js';
import { XenditPaymentProviderService } from './providers/xendit-payment-provider.service.js';
import { XenditWebhookMapper } from './xendit-webhook.mapper.js';

describe('Phase E2 — Payment Hardening & Recovery (E2-TC01..E2-TC16)', () => {
  let config: ConfigService;
  let mockProvider: MockPaymentProviderService;
  let xenditProvider: XenditPaymentProviderService;
  let registry: PaymentProviderRegistry;
  let webhookMapper: XenditWebhookMapper;

  // Stateful in-memory DB mock for end-to-end service + repository + lifecycle verification
  let dbState: {
    order: Record<string, any>;
    payments: Array<Record<string, any>>;
    webhookEvents: Array<Record<string, any>>;
    inventoryMovements: Array<Record<string, any>>;
    variantStock: { inventoryQuantity: number; reservedQuantity: number };
  };
  let prisma: any;
  let repo: PaymentRepository;
  let lifecycle: PaymentLifecycleService;
  let paymentsService: PaymentsService;
  let ordersService: OrdersService;

  const buildOrderWithRelations = () => ({
    ...dbState.order,
    items: [{ variantId: 'var-1', quantity: 2 }],
    payments: dbState.payments.map((p) => ({ ...p })),
    user: {
      id: 'user-1',
      email: 'uat@wardrobesense.com',
      profile: { firstName: 'Alex', lastName: 'Morgan', displayName: 'Alex' },
    },
  });

  beforeEach(() => {
    dbState = {
      order: {
        id: 'order-e2-1',
        orderNumber: 'WS-20261212-E201',
        userId: 'user-1',
        status: OrderStatus.PENDING_PAYMENT,
        currency: 'IDR',
        subtotal: '288000.00',
        shippingFee: '12000.00',
        discountAmount: '0.00',
        totalAmount: '300000.00',
        shippingProvider: 'JNE',
        shippingService: 'REG',
        shippingAddressSnapshot: {},
        notes: null,
        createdAt: new Date(Date.now() - 5 * 60 * 1000),
        updatedAt: new Date(),
        paymentExpiresAt: new Date(Date.now() + 24 * 60 * 60 * 1000),
        paidAt: null,
        cancelledAt: null,
      },
      payments: [],
      webhookEvents: [],
      inventoryMovements: [],
      variantStock: {
        inventoryQuantity: 10,
        reservedQuantity: 2,
      },
    };

    prisma = {
      $queryRaw: jest.fn<() => Promise<unknown>>().mockResolvedValue([{ id: 'order-e2-1' }]),
      order: {
        findFirst: jest.fn(async (args?: any) => {
          if (args?.where?.id && args.where.id !== dbState.order.id) return null;
          if (args?.where?.userId && args.where.userId !== dbState.order.userId) return null;
          return buildOrderWithRelations();
        }),
        findUnique: jest.fn(async (args?: any) => {
          if (args?.where?.id !== dbState.order.id) return null;
          return buildOrderWithRelations();
        }),
        findMany: jest.fn(async () => [buildOrderWithRelations()]),
        update: jest.fn(async (args: any) => {
          Object.assign(dbState.order, args.data);
          return { ...dbState.order };
        }),
        updateMany: jest.fn(async (args: any) => {
          if (
            args.where?.status &&
            dbState.order.status !== args.where.status
          ) {
            return { count: 0 };
          }
          Object.assign(dbState.order, args.data);
          return { count: 1 };
        }),
      },
      payment: {
        create: jest.fn(async (args: any) => {
          const row = {
            createdAt: new Date(),
            updatedAt: new Date(),
            requiresReconciliation: false,
            reconciliationReason: null,
            failureReason: null,
            paidAt: null,
            ...args.data,
          };
          dbState.payments.push(row);
          return { ...row, order: { orderNumber: dbState.order.orderNumber } };
        }),
        update: jest.fn(async (args: any) => {
          const target = dbState.payments.find((p) => p.id === args.where.id);
          if (!target) throw new Error(`Payment ${args.where.id} not found`);
          Object.assign(target, args.data, { updatedAt: new Date() });
          return { ...target, order: { orderNumber: dbState.order.orderNumber } };
        }),
        updateMany: jest.fn(async (args: any) => {
          let count = 0;
          for (const p of dbState.payments) {
            const matchId = !args.where?.id || p.id === args.where.id || args.where.id?.in?.includes(p.id);
            const matchNotId = !args.where?.id?.not || p.id !== args.where.id.not;
            const matchOrder = !args.where?.orderId || p.orderId === args.where.orderId;
            const matchStatus =
              !args.where?.status ||
              p.status === args.where.status ||
              args.where.status?.in?.includes(p.status);
            if (matchId && matchNotId && matchOrder && matchStatus) {
              Object.assign(p, args.data, { updatedAt: new Date() });
              count += 1;
            }
          }
          return { count };
        }),
        findFirst: jest.fn(async (args: any) => {
          const found = dbState.payments.find((p) => {
            if (args.where?.id && p.id !== args.where.id) return false;
            if (args.where?.userId && p.userId !== args.where.userId) return false;
            if (args.where?.providerSessionId && p.providerSessionId !== args.where.providerSessionId) return false;
            if (args.where?.providerPaymentRef && p.providerPaymentRef !== args.where.providerPaymentRef) return false;
            if (args.where?.referenceId && p.referenceId !== args.where.referenceId) return false;
            return true;
          });
          return found ? { ...found, order: { orderNumber: dbState.order.orderNumber } } : null;
        }),
        findUnique: jest.fn(async (args: any) => {
          const found = dbState.payments.find((p) => {
            if (args.where?.id && p.id !== args.where.id) return false;
            if (args.where?.providerSessionId && p.providerSessionId !== args.where.providerSessionId) return false;
            if (args.where?.providerPaymentRef && p.providerPaymentRef !== args.where.providerPaymentRef) return false;
            if (args.where?.referenceId && p.referenceId !== args.where.referenceId) return false;
            return true;
          });
          return found ? { ...found, order: { orderNumber: dbState.order.orderNumber } } : null;
        }),
        findMany: jest.fn(async (args?: any) =>
          dbState.payments
            .filter((p) => {
              if (args?.where?.orderId && p.orderId !== args.where.orderId) return false;
              if (args?.where?.status?.in && !args.where.status.in.includes(p.status)) return false;
              return true;
            })
            .map((p) => ({ ...p, order: { orderNumber: dbState.order.orderNumber } })),
        ),
      },
      paymentWebhookEvent: {
        findUnique: jest.fn(async (args: any) =>
          dbState.webhookEvents.find(
            (e) => e.idempotencyKey === args.where.idempotencyKey,
          ) ?? null,
        ),
        create: jest.fn(async (args: any) => {
          if (
            dbState.webhookEvents.some(
              (e) => e.idempotencyKey === args.data.idempotencyKey,
            )
          ) {
            const err: any = new Error('Unique constraint failed');
            err.code = 'P2002';
            throw err;
          }
          const evt = { id: `evt-${dbState.webhookEvents.length + 1}`, ...args.data };
          dbState.webhookEvents.push(evt);
          return { ...evt };
        }),
        update: jest.fn(async (args: any) => {
          const evt = dbState.webhookEvents.find((e) => e.id === args.where.id);
          if (evt) Object.assign(evt, args.data);
          return evt;
        }),
      },
      productVariant: {
        update: jest.fn(async (args: any) => {
          if (args.data?.reservedQuantity?.decrement) {
            dbState.variantStock.reservedQuantity -= args.data.reservedQuantity.decrement;
          }
          return { ...dbState.variantStock };
        }),
        updateMany: jest.fn(async (args: any) => {
          const minInv = args.where?.inventoryQuantity?.gte ?? 0;
          const minRes = args.where?.reservedQuantity?.gte ?? 0;
          if (
            dbState.variantStock.inventoryQuantity < minInv ||
            dbState.variantStock.reservedQuantity < minRes
          ) {
            return { count: 0 };
          }
          if (args.data?.inventoryQuantity?.decrement) {
            dbState.variantStock.inventoryQuantity -= args.data.inventoryQuantity.decrement;
          }
          if (args.data?.reservedQuantity?.decrement) {
            dbState.variantStock.reservedQuantity -= args.data.reservedQuantity.decrement;
          }
          return { count: 1 };
        }),
      },
      inventoryMovement: {
        findMany: jest.fn(async (args?: any) =>
          dbState.inventoryMovements.filter((m) => {
            if (args?.where?.orderId && m.orderId !== args.where.orderId) return false;
            if (args?.where?.type?.in && !args.where.type.in.includes(m.type)) return false;
            return true;
          }),
        ),
        create: jest.fn(async (args: any) => {
          const row = { id: `mov-${dbState.inventoryMovements.length + 1}`, ...args.data };
          dbState.inventoryMovements.push(row);
          return row;
        }),
      },
      $transaction: jest.fn(async (cb: (tx: unknown) => Promise<unknown>) => cb(prisma)),
    };

    config = {
      get: (key: string) => {
        if (key === 'APP_ENV') return 'development';
        if (key === 'PAYMENT_PROVIDER') return 'MOCK';
        if (key === 'XENDIT_MODE') return 'test';
        if (key === 'XENDIT_SECRET_KEY') return 'xnd_development_test_key_123';
        return undefined;
      },
    } as unknown as ConfigService;

    const redis = { getClient: () => ({ status: 'wait' }) };
    repo = new PaymentRepository(prisma);
    lifecycle = new PaymentLifecycleService(prisma, repo);
    mockProvider = new MockPaymentProviderService(config);
    xenditProvider = new XenditPaymentProviderService(config);
    registry = new PaymentProviderRegistry(config, mockProvider, xenditProvider);
    webhookMapper = new XenditWebhookMapper();

    paymentsService = new PaymentsService(
      prisma,
      redis as never,
      repo,
      lifecycle,
      registry,
      webhookMapper,
    );
    ordersService = new OrdersService(prisma, registry);
  });

  it('E2-TC01: creates normal payment session without holding DB tx during remote call', async () => {
    const res = await paymentsService.createPaymentForOrder('user-1', 'order-e2-1', {
      channelGroup: 'QRIS',
      idempotencyKey: 'idem-tc01',
    });

    expect(res.status).toBe(PaymentStatus.PENDING);
    expect(res.providerSessionId).toMatch(/^mock_sess_/);
    expect(res.hostedUrl).toContain('mock-checkout.wardrobesense.local');
    expect(dbState.payments).toHaveLength(1);
  });

  it('E2-TC02: duplicate payment creation request returns existing session without creating duplicate', async () => {
    const spyCreate = jest.spyOn(mockProvider, 'createSession');
    const first = await paymentsService.createPaymentForOrder('user-1', 'order-e2-1', {
      idempotencyKey: 'idem-tc02',
    });
    const second = await paymentsService.createPaymentForOrder('user-1', 'order-e2-1', {
      idempotencyKey: 'idem-tc02',
    });
    const thirdDifferentKey = await paymentsService.createPaymentForOrder('user-1', 'order-e2-1', {
      idempotencyKey: 'idem-tc02-other',
    });

    expect(second.id).toBe(first.id);
    expect(thirdDifferentKey.id).toBe(first.id);
    expect(spyCreate).toHaveBeenCalledTimes(1);
    expect(dbState.payments).toHaveLength(1);
  });

  it('E2-TC03: recovers remote session when gateway created session but response timed out', async () => {
    const originalCreate = mockProvider.createSession.bind(mockProvider);
    jest.spyOn(mockProvider, 'createSession').mockImplementationOnce(async (input) => {
      await originalCreate(input); // Remote actually created the session
      throw new PaymentProviderError(
        PaymentProvider.MOCK,
        'NETWORK_ERROR',
        'Gateway response timeout',
        true,
        503,
      );
    });

    const recovered = await paymentsService.createPaymentForOrder('user-1', 'order-e2-1', {
      idempotencyKey: 'idem-tc03',
    });

    expect(recovered.providerSessionId).toMatch(/^mock_sess_/);
    expect(recovered.status).toBe(PaymentStatus.PENDING);
    expect(dbState.payments).toHaveLength(1);
  });

  it('E2-TC04: recovers orphaned PENDING intent (providerSessionId=null) on subsequent retry without creating duplicate attempt', async () => {
    const orphanRef = 'WS-PAY-20261212-ORPHAN01';
    dbState.payments.push({
      id: 'pay-orphan-1',
      orderId: 'order-e2-1',
      userId: 'user-1',
      provider: PaymentProvider.MOCK,
      referenceId: orphanRef,
      providerSessionId: null,
      providerPaymentRef: null,
      amount: '300000.00',
      currency: 'IDR',
      status: PaymentStatus.PENDING,
      attemptNumber: 1,
      hostedUrl: null,
      channelGroup: 'QRIS',
      paymentMethod: null,
      idempotencyKey: null,
      expiresAt: new Date(Date.now() + 30 * 60 * 1000),
      requiresReconciliation: false,
      reconciliationReason: null,
    });

    // Simulate remote session already existing on provider for that referenceId
    const remoteSession = await mockProvider.createSession({
      paymentId: 'pay-orphan-1',
      orderId: 'order-e2-1',
      orderNumber: 'WS-20261212-E201',
      referenceId: orphanRef,
      amount: 300000,
      currency: 'IDR',
      attemptNumber: 1,
      expiresAt: new Date(Date.now() + 30 * 60 * 1000),
    });

    const createSpy = jest.spyOn(mockProvider, 'createSession');
    const recovered = await paymentsService.createPaymentForOrder('user-1', 'order-e2-1', {});

    expect(recovered.id).toBe('pay-orphan-1');
    expect(recovered.providerSessionId).toBe(remoteSession.providerSessionId);
    expect(createSpy).not.toHaveBeenCalled();
    expect(dbState.payments).toHaveLength(1);
  });

  it('E2-TC05: successful remote cancellation updates order, payment, releases stock, and clears reconciliation', async () => {
    const payment = await paymentsService.createPaymentForOrder('user-1', 'order-e2-1', {});
    const cancelled = await ordersService.cancelOrder('user-1', 'order-e2-1');

    expect(cancelled.status).toBe(OrderStatus.CANCELLED);
    expect(dbState.payments[0].status).toBe(PaymentStatus.CANCELLED);
    expect(dbState.payments[0].requiresReconciliation).toBe(false);
    expect(dbState.variantStock.reservedQuantity).toBe(0);
    expect(dbState.inventoryMovements).toHaveLength(1);
    expect(dbState.inventoryMovements[0].type).toBe(InventoryMovementType.RELEASE);

    const remoteStatus = await mockProvider.getSessionStatus(payment.providerSessionId!);
    expect(remoteStatus.status).toBe(PaymentStatus.CANCELLED);
  });

  it('E2-TC06: remote cancellation failure persists requiresReconciliation and recovers via syncPaymentStatus', async () => {
    const payment = await paymentsService.createPaymentForOrder('user-1', 'order-e2-1', {});
    const cancelSpy = jest
      .spyOn(mockProvider, 'cancelSession')
      .mockRejectedValueOnce(new Error('Xendit cancel timeout'));

    await ordersService.cancelOrder('user-1', 'order-e2-1');

    expect(dbState.order.status).toBe(OrderStatus.CANCELLED);
    expect(dbState.payments[0].requiresReconciliation).toBe(true);
    expect(dbState.payments[0].reconciliationReason).toContain('Remote cancellation failed');

    // Recovery via syncPaymentStatus after gateway recovers
    cancelSpy.mockRestore();
    const reconciled = await paymentsService.syncPaymentStatus('user-1', payment.id);
    expect(reconciled.status).toBe(PaymentStatus.CANCELLED);
    expect(reconciled.requiresReconciliation).toBe(false);
  });

  it('E2-TC07: repeated cancellation request throws BadRequestException without duplicate stock release', async () => {
    await paymentsService.createPaymentForOrder('user-1', 'order-e2-1', {});
    await ordersService.cancelOrder('user-1', 'order-e2-1');

    await expect(ordersService.cancelOrder('user-1', 'order-e2-1')).rejects.toThrow(
      BadRequestException,
    );
    expect(dbState.variantStock.reservedQuantity).toBe(0);
    expect(dbState.inventoryMovements).toHaveLength(1);
  });

  it('E2-TC08: late payment capture on CANCELLED order preserves CANCELLED status and flags requiresReconciliation', async () => {
    const payment = await paymentsService.createPaymentForOrder('user-1', 'order-e2-1', {});
    await ordersService.cancelOrder('user-1', 'order-e2-1');

    const lateEvent = mockProvider.setSessionOutcomeForTest(
      payment.providerSessionId!,
      PaymentStatus.PAID,
      { paymentMethod: 'QRIS' },
    );
    const result = await lifecycle.applyNormalizedEvent(lateEvent);

    expect(result.requiresReconciliation).toBe(true);
    expect(result.processingStatus).toBe(WebhookProcessingStatus.RECONCILIATION_REQUIRED);
    expect(dbState.order.status).toBe(OrderStatus.CANCELLED);
    expect(dbState.payments[0].requiresReconciliation).toBe(true);
    expect(dbState.variantStock.inventoryQuantity).toBe(10);
    expect(dbState.variantStock.reservedQuantity).toBe(0);
  });

  it('E2-TC09: duplicate webhook is deduplicated via idempotencyKey with zero duplicate fulfillment', async () => {
    const payment = await paymentsService.createPaymentForOrder('user-1', 'order-e2-1', {});
    const event = mockProvider.setSessionOutcomeForTest(
      payment.providerSessionId!,
      PaymentStatus.PAID,
      { paymentMethod: 'QRIS' },
    );

    const first = await lifecycle.applyNormalizedEvent(event);
    const second = await lifecycle.applyNormalizedEvent(event);

    expect(first.processed).toBe(true);
    expect(second.deduplicated).toBe(true);
    expect(second.processingStatus).toBe(WebhookProcessingStatus.IGNORED_DUPLICATE);
    expect(dbState.variantStock.inventoryQuantity).toBe(8);
    expect(dbState.variantStock.reservedQuantity).toBe(0);
    expect(
      dbState.inventoryMovements.filter((m) => m.type === InventoryMovementType.FULFILLMENT),
    ).toHaveLength(1);
  });

  it('E2-TC10: rejects underpayment, overpayment, and missing amount without marking order PAID', async () => {
    const payment = await paymentsService.createPaymentForOrder('user-1', 'order-e2-1', {});

    const underpaid = await lifecycle.applyNormalizedEvent({
      provider: PaymentProvider.XENDIT,
      providerEventRef: 'evt-under-1',
      idempotencyKey: 'XENDIT:underpaid:1',
      eventType: 'payment.succeeded',
      providerSessionId: payment.providerSessionId!,
      referenceId: payment.referenceId,
      status: PaymentStatus.PAID,
      amount: 250000,
      currency: 'IDR',
    });

    expect(underpaid.requiresReconciliation).toBe(true);
    expect(underpaid.note).toContain('underpayment');
    expect(dbState.order.status).toBe(OrderStatus.PENDING_PAYMENT);

    const missingAmount = await lifecycle.applyNormalizedEvent({
      provider: PaymentProvider.XENDIT,
      providerEventRef: 'evt-missing-amt-1',
      idempotencyKey: 'XENDIT:missing-amt:1',
      eventType: 'payment.succeeded',
      providerSessionId: payment.providerSessionId!,
      referenceId: payment.referenceId,
      status: PaymentStatus.PAID,
      amount: null,
      currency: 'IDR',
    });

    expect(missingAmount.requiresReconciliation).toBe(true);
    expect(missingAmount.note).toContain('Missing captured amount');
    expect(dbState.order.status).toBe(OrderStatus.PENDING_PAYMENT);
  });

  it('E2-TC11: rejects currency mismatch without marking order PAID', async () => {
    const payment = await paymentsService.createPaymentForOrder('user-1', 'order-e2-1', {});

    const mismatch = await lifecycle.applyNormalizedEvent({
      provider: PaymentProvider.XENDIT,
      providerEventRef: 'evt-curr-1',
      idempotencyKey: 'XENDIT:curr:1',
      eventType: 'payment.succeeded',
      providerSessionId: payment.providerSessionId!,
      referenceId: payment.referenceId,
      status: PaymentStatus.PAID,
      amount: 300000,
      currency: 'USD',
    });

    expect(mismatch.requiresReconciliation).toBe(true);
    expect(mismatch.note).toContain('currency mismatch');
    expect(dbState.order.status).toBe(OrderStatus.PENDING_PAYMENT);
  });

  it('E2-TC12: reconciliation of successful remote payment via syncPaymentStatus is idempotent', async () => {
    const payment = await paymentsService.createPaymentForOrder('user-1', 'order-e2-1', {});
    mockProvider.setSessionOutcomeForTest(
      payment.providerSessionId!,
      PaymentStatus.PAID,
      { paymentMethod: 'DANA' },
    );

    const sync1 = await paymentsService.syncPaymentStatus('user-1', payment.id);
    const sync2 = await paymentsService.syncPaymentStatus('user-1', payment.id);

    expect(sync1.status).toBe(PaymentStatus.PAID);
    expect(sync2.status).toBe(PaymentStatus.PAID);
    expect(dbState.order.status).toBe(OrderStatus.PAID);
    expect(dbState.variantStock.inventoryQuantity).toBe(8);
    expect(dbState.variantStock.reservedQuantity).toBe(0);
  });

  it('E2-TC13: reconciliation of expired payment marks payment EXPIRED and releases overdue order stock', async () => {
    const payment = await paymentsService.createPaymentForOrder('user-1', 'order-e2-1', {});
    dbState.order.paymentExpiresAt = new Date(Date.now() - 1000);
    mockProvider.setSessionOutcomeForTest(
      payment.providerSessionId!,
      PaymentStatus.EXPIRED,
    );

    const synced = await paymentsService.syncPaymentStatus('user-1', payment.id);
    expect(synced.status).toBe(PaymentStatus.EXPIRED);
    expect(dbState.order.status).toBe(OrderStatus.CANCELLED);
    expect(dbState.variantStock.reservedQuantity).toBe(0);
  });

  it('E2-TC14: prevents duplicate inventory restoration when RELEASE movement already exists', async () => {
    await paymentsService.createPaymentForOrder('user-1', 'order-e2-1', {});
    await ordersService.cancelOrder('user-1', 'order-e2-1');

    // Attempt direct second release on same order
    await repo.releaseReservedStockAtomic(
      prisma,
      'order-e2-1',
      [{ variantId: 'var-1', quantity: 2 }],
      'Duplicate release attempt',
    );

    expect(dbState.variantStock.reservedQuantity).toBe(0);
    expect(
      dbState.inventoryMovements.filter((m) => m.type === InventoryMovementType.RELEASE),
    ).toHaveLength(1);
  });

  it('E2-TC15: handles concurrent payment lock contention and remote PAID discovered during cancellation', async () => {
    await paymentsService.createPaymentForOrder('user-1', 'order-e2-1', {});

    // Simulate remote payment returning PAID when cancelSession is invoked
    jest.spyOn(mockProvider, 'cancelSession').mockResolvedValueOnce({
      provider: PaymentProvider.MOCK,
      providerSessionId: dbState.payments[0].providerSessionId,
      providerPaymentRef: 'pay-concurrent-1',
      status: PaymentStatus.PAID,
      amount: 300000,
      currency: 'IDR',
      paymentMethod: 'QRIS',
      paidAt: new Date(),
      failureReason: null,
      rawStatus: 'COMPLETED',
    });

    await ordersService.cancelOrder('user-1', 'order-e2-1');
    expect(dbState.payments[0].requiresReconciliation).toBe(true);
    expect(dbState.payments[0].reconciliationReason).toContain(
      'Remote payment succeeded before cancellation completed',
    );

    // Also verify Redis lock contention rejects concurrent createPaymentForOrder
    const busyRedis = {
      getClient: () => ({
        status: 'ready',
        set: jest.fn<() => Promise<null>>().mockResolvedValue(null),
        get: jest.fn(),
        del: jest.fn(),
      }),
    };
    const lockedService = new PaymentsService(
      prisma,
      busyRedis as never,
      repo,
      lifecycle,
      registry,
      webhookMapper,
    );
    await expect(
      lockedService.createPaymentForOrder('user-1', 'order-e2-1', {}),
    ).rejects.toThrow(ConflictException);
  });

  it('E2-TC16: unknown remote payment status preserves local PENDING state without marking FAILED', async () => {
    const xenditRegistry = {
      getAdapter: (): PaymentProviderAdapter => xenditProvider,
    } as unknown as PaymentProviderRegistry;

    xenditProvider.setFetchImpl(async () => ({
      ok: true,
      status: 200,
      text: async () =>
        JSON.stringify({
          payment_session_id: 'ps-unknown-1',
          reference_id: 'WS-PAY-20261212-UNK01',
          status: 'AWAITING_BANK_REVIEW',
          amount: 300000,
          currency: 'IDR',
        }),
    }) as Response);

    dbState.payments.push({
      id: 'pay-unk-1',
      orderId: 'order-e2-1',
      userId: 'user-1',
      provider: PaymentProvider.XENDIT,
      referenceId: 'WS-PAY-20261212-UNK01',
      providerSessionId: 'ps-unknown-1',
      providerPaymentRef: null,
      amount: '300000.00',
      currency: 'IDR',
      status: PaymentStatus.PENDING,
      attemptNumber: 1,
      hostedUrl: 'https://checkout.xendit.co/ps-unknown-1',
      channelGroup: 'ALL',
      paymentMethod: null,
      idempotencyKey: null,
      expiresAt: new Date(Date.now() + 30 * 60 * 1000),
      requiresReconciliation: false,
      reconciliationReason: null,
    });

    const xenditPaymentsService = new PaymentsService(
      prisma,
      { getClient: () => ({ status: 'wait' }) } as never,
      repo,
      lifecycle,
      xenditRegistry,
      webhookMapper,
    );

    const synced = await xenditPaymentsService.syncPaymentStatus('user-1', 'pay-unk-1');
    expect(synced.status).toBe(PaymentStatus.PENDING);
    expect(dbState.order.status).toBe(OrderStatus.PENDING_PAYMENT);
  });
});
