import { ConflictException } from '@nestjs/common';
import type { ConfigService } from '@nestjs/config';
import { beforeEach, describe, expect, it, jest } from '@jest/globals';

import {
  OrderStatus,
  PaymentProvider,
  PaymentStatus,
  WebhookProcessingStatus,
} from '../generated/prisma/client.js';

import { PaymentLifecycleService } from './payment-lifecycle.service.js';
import { PaymentRepository } from './payment.repository.js';
import { PaymentsService } from './payments.service.js';
import { MockPaymentProviderService } from './providers/mock-payment-provider.service.js';
import { PaymentProviderError } from './providers/payment-provider.interface.js';
import { PaymentProviderRegistry } from './providers/payment-provider.registry.js';
import { XenditPaymentProviderService } from './providers/xendit-payment-provider.service.js';
import { XenditWebhookMapper } from './xendit-webhook.mapper.js';

describe('Phase E2.2 — Xendit Contract Gap Fix & Webhook Recovery (E22-TC01..E22-TC16)', () => {
  let dbState: {
    order: Record<string, any>;
    payments: Array<Record<string, any>>;
    webhookEvents: Array<Record<string, any>>;
    inventoryMovements: Array<Record<string, any>>;
    variantStock: { inventoryQuantity: number; reservedQuantity: number };
  };
  let prisma: any;
  let config: ConfigService;
  let mockProvider: MockPaymentProviderService;
  let xenditProvider: XenditPaymentProviderService;
  let registry: PaymentProviderRegistry;
  let webhookMapper: XenditWebhookMapper;
  let repo: PaymentRepository;
  let lifecycle: PaymentLifecycleService;
  let paymentsService: PaymentsService;

  const buildOrderWithRelations = () => ({
    ...dbState.order,
    items: [{ variantId: 'var-1', quantity: 1 }],
    payments: dbState.payments.map((p) => ({ ...p })),
    user: {
      id: 'user-1',
      email: 'e22@wardrobesense.com',
      profile: { firstName: 'Alex', lastName: 'Morgan', displayName: 'Alex' },
    },
  });

  beforeEach(() => {
    dbState = {
      order: {
        id: 'order-e22-1',
        orderNumber: 'WS-20261212-E221',
        userId: 'user-1',
        status: OrderStatus.PENDING_PAYMENT,
        currency: 'IDR',
        subtotal: '288000.00',
        shippingFee: '12000.00',
        discountAmount: '0.00',
        totalAmount: '300000.00',
        createdAt: new Date(Date.now() - 5 * 60 * 1000),
        updatedAt: new Date(),
        paymentExpiresAt: new Date(Date.now() + 24 * 60 * 60 * 1000),
        paidAt: null,
        cancelledAt: null,
      },
      payments: [],
      webhookEvents: [],
      inventoryMovements: [],
      variantStock: { inventoryQuantity: 10, reservedQuantity: 1 },
    };

    prisma = {
      $queryRaw: jest.fn<() => Promise<unknown>>().mockResolvedValue([{ id: 'order-e22-1' }]),
      order: {
        findFirst: jest.fn(async () => buildOrderWithRelations()),
        findUnique: jest.fn(async () => buildOrderWithRelations()),
        findMany: jest.fn(async () => [buildOrderWithRelations()]),
        update: jest.fn(async (args: any) => {
          Object.assign(dbState.order, args.data);
          return { ...dbState.order };
        }),
        updateMany: jest.fn(async (args: any) => {
          if (args.where?.status && dbState.order.status !== args.where.status) {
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
            const matchOrder = !args.where?.orderId || p.orderId === args.where.orderId;
            const matchNotId = !args.where?.id?.not || p.id !== args.where.id.not;
            const matchStatus =
              !args.where?.status ||
              p.status === args.where.status ||
              args.where.status?.in?.includes(p.status);
            if (matchOrder && matchNotId && matchStatus) {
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
        findMany: jest.fn(async () =>
          dbState.payments.map((p) => ({ ...p, order: { orderNumber: dbState.order.orderNumber } })),
        ),
      },
      paymentWebhookEvent: {
        findUnique: jest.fn(async (args: any) =>
          dbState.webhookEvents.find((e) => e.idempotencyKey === args.where.idempotencyKey) ?? null,
        ),
        create: jest.fn(async (args: any) => {
          if (dbState.webhookEvents.some((e) => e.idempotencyKey === args.data.idempotencyKey)) {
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
        updateMany: jest.fn(async (args: any) => {
          const minInv = args.where?.inventoryQuantity?.gte ?? 0;
          const minRes = args.where?.reservedQuantity?.gte ?? 0;
          if (dbState.variantStock.inventoryQuantity < minInv || dbState.variantStock.reservedQuantity < minRes) {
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
        findMany: jest.fn(async () => dbState.inventoryMovements),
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
        if (key === 'PAYMENT_PROVIDER') return 'XENDIT';
        if (key === 'XENDIT_MODE') return 'test';
        if (key === 'XENDIT_SECRET_KEY') return 'xnd_development_test_key_123';
        if (key === 'XENDIT_BUSINESS_ID') return 'biz_test_wardrobe';
        return undefined;
      },
    } as unknown as ConfigService;

    repo = new PaymentRepository(prisma);
    lifecycle = new PaymentLifecycleService(prisma, repo, config);
    mockProvider = new MockPaymentProviderService(config);
    xenditProvider = new XenditPaymentProviderService(config);
    registry = new PaymentProviderRegistry(config, mockProvider, xenditProvider);
    webhookMapper = new XenditWebhookMapper();

    paymentsService = new PaymentsService(
      prisma,
      { getClient: () => ({ status: 'wait' }) } as never,
      repo,
      lifecycle,
      registry,
      webhookMapper,
    );
  });

  it('E22-TC01: normal Xendit session creation persists payment session via POST /sessions', async () => {
    const calls: string[] = [];
    xenditProvider.setFetchImpl(async (url, init) => {
      calls.push(`${init?.method ?? 'GET'} ${url}`);
      return {
        ok: true,
        status: 201,
        text: async () =>
          JSON.stringify({
            payment_session_id: 'ps-e22-normal',
            reference_id: 'WS-PAY-TEST',
            status: 'ACTIVE',
            amount: 300000,
            currency: 'IDR',
            payment_link_url: 'https://checkout.xendit.co/ps-e22-normal',
          }),
      } as Response;
    });

    const res = await paymentsService.createPaymentForOrder('user-1', 'order-e22-1', {
      channelGroup: 'QRIS',
    });

    expect(res.providerSessionId).toBe('ps-e22-normal');
    expect(calls).toHaveLength(1);
    expect(calls[0]).toContain('POST https://api.xendit.co/sessions');
  });

  it('E22-TC02: unsupported GET /sessions?reference_id=... lookup is removed from Xendit provider', async () => {
    expect(xenditProvider.supportsReferenceLookup).toBe(false);
    expect((xenditProvider as unknown as Record<string, unknown>).findSessionByReference).toBeUndefined();

    const calledUrls: string[] = [];
    xenditProvider.setFetchImpl(async (url) => {
      calledUrls.push(url);
      throw new Error('AbortError: request timed out');
    });

    await expect(
      paymentsService.createPaymentForOrder('user-1', 'order-e22-1', {}),
    ).rejects.toThrow(PaymentProviderError);

    expect(calledUrls).toHaveLength(1);
    expect(calledUrls.some((u) => u.includes('reference_id='))).toBe(false);
  });

  it('E22-TC03: timeout after remote session may be created preserves PENDING intent with requiresReconciliation=true', async () => {
    xenditProvider.setFetchImpl(async () => {
      throw new Error('The operation was aborted due to timeout');
    });

    await expect(
      paymentsService.createPaymentForOrder('user-1', 'order-e22-1', {
        idempotencyKey: 'idem-e22-timeout',
      }),
    ).rejects.toThrow(PaymentProviderError);

    expect(dbState.payments).toHaveLength(1);
    expect(dbState.payments[0].status).toBe(PaymentStatus.PENDING);
    expect(dbState.payments[0].providerSessionId).toBeNull();
    expect(dbState.payments[0].requiresReconciliation).toBe(true);
    expect(dbState.payments[0].reconciliationReason).toContain('Ambiguous remote session creation');
    expect(dbState.variantStock.reservedQuantity).toBe(1);
  });

  it('E22-TC04: repeated request while outcome is ambiguous rejects without blind retry to POST /sessions', async () => {
    let postCalls = 0;
    xenditProvider.setFetchImpl(async () => {
      postCalls += 1;
      throw new Error('Gateway timeout');
    });

    await expect(
      paymentsService.createPaymentForOrder('user-1', 'order-e22-1', {
        idempotencyKey: 'idem-e22-repeat',
      }),
    ).rejects.toThrow(PaymentProviderError);

    await expect(
      paymentsService.createPaymentForOrder('user-1', 'order-e22-1', {
        idempotencyKey: 'idem-e22-repeat',
      }),
    ).rejects.toThrow(ConflictException);

    await expect(
      paymentsService.createPaymentForOrder('user-1', 'order-e22-1', {
        idempotencyKey: 'idem-e22-different-key',
      }),
    ).rejects.toThrow(ConflictException);

    expect(postCalls).toBe(1);
    expect(dbState.payments).toHaveLength(1);
  });

  it('E22-TC05: concurrent retry against unresolved payment creates no duplicate session', async () => {
    dbState.payments.push({
      id: 'pay-unresolved-1',
      orderId: 'order-e22-1',
      userId: 'user-1',
      provider: PaymentProvider.XENDIT,
      referenceId: 'WS-PAY-UNRESOLVED-1',
      providerSessionId: null,
      providerPaymentRef: null,
      amount: '300000.00',
      currency: 'IDR',
      status: PaymentStatus.PENDING,
      attemptNumber: 1,
      hostedUrl: null,
      idempotencyKey: null,
      expiresAt: new Date(Date.now() + 30 * 60 * 1000),
      requiresReconciliation: true,
      reconciliationReason: 'Ambiguous outcome',
    });

    let postCalls = 0;
    xenditProvider.setFetchImpl(async () => {
      postCalls += 1;
      throw new Error('Should not be called');
    });

    const results = await Promise.allSettled([
      paymentsService.createPaymentForOrder('user-1', 'order-e22-1', {}),
      paymentsService.createPaymentForOrder('user-1', 'order-e22-1', {}),
    ]);

    expect(results.every((r) => r.status === 'rejected')).toBe(true);
    expect(postCalls).toBe(0);
    expect(dbState.payments).toHaveLength(1);
  });

  it('E22-TC06: definitive 400 validation rejection marks FAILED and allows safe new attempt', async () => {
    let call = 0;
    xenditProvider.setFetchImpl(async () => {
      call += 1;
      if (call === 1) {
        return {
          ok: false,
          status: 400,
          text: async () =>
            JSON.stringify({
              error_code: 'INVALID_PAYMENT_CHANNEL',
              message: 'Unsupported channel',
            }),
        } as Response;
      }
      return {
        ok: true,
        status: 201,
        text: async () =>
          JSON.stringify({
            payment_session_id: 'ps-retry-ok',
            reference_id: 'WS-PAY-RETRY-OK',
            status: 'ACTIVE',
            amount: 300000,
            currency: 'IDR',
            payment_link_url: 'https://checkout.xendit.co/ps-retry-ok',
          }),
      } as Response;
    });

    await expect(
      paymentsService.createPaymentForOrder('user-1', 'order-e22-1', {}),
    ).rejects.toThrow(PaymentProviderError);

    expect(dbState.payments[0].status).toBe(PaymentStatus.FAILED);
    expect(dbState.payments[0].requiresReconciliation).toBe(false);

    const retryOk = await paymentsService.createPaymentForOrder('user-1', 'order-e22-1', {});
    expect(retryOk.providerSessionId).toBe('ps-retry-ok');
    expect(dbState.payments).toHaveLength(2);
  });

  it('E22-TC07: HTTP 5xx ambiguous outcome marks requiresReconciliation without releasing inventory', async () => {
    xenditProvider.setFetchImpl(async () => ({
      ok: false,
      status: 502,
      text: async () => JSON.stringify({ error_code: 'BAD_GATEWAY', message: 'Upstream 502' }),
    }) as Response);

    await expect(
      paymentsService.createPaymentForOrder('user-1', 'order-e22-1', {}),
    ).rejects.toThrow(PaymentProviderError);

    expect(dbState.payments[0].status).toBe(PaymentStatus.PENDING);
    expect(dbState.payments[0].requiresReconciliation).toBe(true);
    expect(dbState.variantStock.reservedQuantity).toBe(1);
    expect(dbState.inventoryMovements).toHaveLength(0);
  });

  it('E22-TC08: valid webhook binds remote payment_session_id to unresolved local intent and fulfills order', async () => {
    xenditProvider.setFetchImpl(async () => {
      throw new Error('Timeout during createSession');
    });
    await expect(
      paymentsService.createPaymentForOrder('user-1', 'order-e22-1', {}),
    ).rejects.toThrow();

    const refId = dbState.payments[0].referenceId;
    const webhookResult = await paymentsService.handleXenditWebhook({
      id: 'evt-session-completed-1',
      event: 'payment_session.completed',
      business_id: 'biz_test_wardrobe',
      created: new Date().toISOString(),
      data: {
        payment_session_id: 'ps-bound-via-webhook',
        reference_id: refId,
        payment_id: 'py-bound-1',
        status: 'COMPLETED',
        amount: 300000,
        currency: 'IDR',
        payment_method: 'QRIS',
      },
    });

    expect(webhookResult.processed).toBe(true);
    expect(webhookResult.orderStatus).toBe(OrderStatus.PAID);
    expect(dbState.payments[0].providerSessionId).toBe('ps-bound-via-webhook');
    expect(dbState.payments[0].requiresReconciliation).toBe(false);
    expect(dbState.variantStock.inventoryQuantity).toBe(9);
    expect(dbState.variantStock.reservedQuantity).toBe(0);
  });

  it('E22-TC09: webhook with unmatched reference_id is rejected into RECONCILIATION_REQUIRED', async () => {
    const res = await paymentsService.handleXenditWebhook({
      id: 'evt-unknown-ref',
      event: 'payment_session.completed',
      business_id: 'biz_test_wardrobe',
      data: {
        payment_session_id: 'ps-unknown-ref',
        reference_id: 'WS-PAY-DOES-NOT-EXIST',
        status: 'COMPLETED',
        amount: 300000,
        currency: 'IDR',
      },
    });

    expect(res.processed).toBe(false);
    expect(res.requiresReconciliation).toBe(true);
    expect(res.processingStatus).toBe(WebhookProcessingStatus.RECONCILIATION_REQUIRED);
    expect(dbState.order.status).toBe(OrderStatus.PENDING_PAYMENT);
  });

  it('E22-TC10: webhook amount or currency mismatch binds sessionId but flags RECONCILIATION_REQUIRED', async () => {
    dbState.payments.push({
      id: 'pay-ambig-1',
      orderId: 'order-e22-1',
      userId: 'user-1',
      provider: PaymentProvider.XENDIT,
      referenceId: 'WS-PAY-AMBIG-1',
      providerSessionId: null,
      providerPaymentRef: null,
      amount: '300000.00',
      currency: 'IDR',
      status: PaymentStatus.PENDING,
      attemptNumber: 1,
      hostedUrl: null,
      expiresAt: new Date(Date.now() + 30 * 60 * 1000),
      requiresReconciliation: true,
    });

    const res = await paymentsService.handleXenditWebhook({
      id: 'evt-mismatch-1',
      event: 'payment_session.completed',
      business_id: 'biz_test_wardrobe',
      data: {
        payment_session_id: 'ps-mismatch-1',
        reference_id: 'WS-PAY-AMBIG-1',
        status: 'COMPLETED',
        amount: 250000,
        currency: 'IDR',
      },
    });

    expect(res.requiresReconciliation).toBe(true);
    expect(dbState.order.status).toBe(OrderStatus.PENDING_PAYMENT);
    expect(dbState.payments[0].providerSessionId).toBe('ps-mismatch-1');
  });

  it('E22-TC11: conflicting remote payment_session_id does NOT overwrite existing sessionId and flags reconciliation', async () => {
    dbState.payments.push({
      id: 'pay-bound-1',
      orderId: 'order-e22-1',
      userId: 'user-1',
      provider: PaymentProvider.XENDIT,
      referenceId: 'WS-PAY-BOUND-1',
      providerSessionId: 'ps-original-1',
      providerPaymentRef: null,
      amount: '300000.00',
      currency: 'IDR',
      status: PaymentStatus.PENDING,
      attemptNumber: 1,
      hostedUrl: 'https://checkout.xendit.co/ps-original-1',
      expiresAt: new Date(Date.now() + 30 * 60 * 1000),
      requiresReconciliation: false,
    });

    const res = await paymentsService.handleXenditWebhook({
      id: 'evt-conflict-1',
      event: 'payment_session.completed',
      business_id: 'biz_test_wardrobe',
      data: {
        payment_session_id: 'ps-different-2',
        reference_id: 'WS-PAY-BOUND-1',
        status: 'COMPLETED',
        amount: 300000,
        currency: 'IDR',
      },
    });

    expect(res.requiresReconciliation).toBe(true);
    expect(res.note).toContain('Conflicting remote payment_session_id');
    expect(dbState.payments[0].providerSessionId).toBe('ps-original-1');
    expect(dbState.order.status).toBe(OrderStatus.PENDING_PAYMENT);
  });

  it('E22-TC12: duplicate recovery webhook is deduplicated idempotently', async () => {
    dbState.payments.push({
      id: 'pay-dup-1',
      orderId: 'order-e22-1',
      userId: 'user-1',
      provider: PaymentProvider.XENDIT,
      referenceId: 'WS-PAY-DUP-1',
      providerSessionId: null,
      providerPaymentRef: null,
      amount: '300000.00',
      currency: 'IDR',
      status: PaymentStatus.PENDING,
      attemptNumber: 1,
      hostedUrl: null,
      expiresAt: new Date(Date.now() + 30 * 60 * 1000),
      requiresReconciliation: true,
    });

    const payload = {
      id: 'evt-dup-rec-1',
      event: 'payment_session.completed',
      business_id: 'biz_test_wardrobe',
      created: '2026-12-12T02:10:00.000Z',
      data: {
        payment_session_id: 'ps-dup-1',
        reference_id: 'WS-PAY-DUP-1',
        status: 'COMPLETED',
        amount: 300000,
        currency: 'IDR',
      },
    };

    const r1 = await paymentsService.handleXenditWebhook(payload);
    const r2 = await paymentsService.handleXenditWebhook(payload);

    expect(r1.processed).toBe(true);
    expect(r2.deduplicated).toBe(true);
    expect(r2.processingStatus).toBe(WebhookProcessingStatus.IGNORED_DUPLICATE);
    expect(dbState.inventoryMovements).toHaveLength(1);
  });

  it('E22-TC13: recovery succeeds after simulated backend restart via fresh service instances', async () => {
    xenditProvider.setFetchImpl(async () => {
      throw new Error('Network dropped');
    });
    await expect(
      paymentsService.createPaymentForOrder('user-1', 'order-e22-1', {}),
    ).rejects.toThrow();

    const refId = dbState.payments[0].referenceId;

    // Fresh service instances after restart (zero in-memory state)
    const freshLifecycle = new PaymentLifecycleService(prisma, repo, config);
    const freshPaymentsService = new PaymentsService(
      prisma,
      { getClient: () => ({ status: 'wait' }) } as never,
      repo,
      freshLifecycle,
      registry,
      new XenditWebhookMapper(),
    );

    const recovered = await freshPaymentsService.handleXenditWebhook({
      id: 'evt-after-restart-1',
      event: 'payment_session.completed',
      business_id: 'biz_test_wardrobe',
      data: {
        payment_session_id: 'ps-after-restart',
        reference_id: refId,
        status: 'COMPLETED',
        amount: 300000,
        currency: 'IDR',
      },
    });

    expect(recovered.processed).toBe(true);
    expect(dbState.payments[0].providerSessionId).toBe('ps-after-restart');
    expect(dbState.order.status).toBe(OrderStatus.PAID);
  });

  it('E22-TC14: late capture webhook on CANCELLED order binds sessionId, keeps CANCELLED, flags reconciliation', async () => {
    dbState.order.status = OrderStatus.CANCELLED;
    dbState.variantStock.reservedQuantity = 0;
    dbState.payments.push({
      id: 'pay-late-1',
      orderId: 'order-e22-1',
      userId: 'user-1',
      provider: PaymentProvider.XENDIT,
      referenceId: 'WS-PAY-LATE-1',
      providerSessionId: null,
      providerPaymentRef: null,
      amount: '300000.00',
      currency: 'IDR',
      status: PaymentStatus.CANCELLED,
      attemptNumber: 1,
      hostedUrl: null,
      expiresAt: new Date(Date.now() + 30 * 60 * 1000),
      requiresReconciliation: true,
    });

    const res = await paymentsService.handleXenditWebhook({
      id: 'evt-late-e22-1',
      event: 'payment_session.completed',
      business_id: 'biz_test_wardrobe',
      data: {
        payment_session_id: 'ps-late-bound-1',
        reference_id: 'WS-PAY-LATE-1',
        status: 'COMPLETED',
        amount: 300000,
        currency: 'IDR',
      },
    });

    expect(res.requiresReconciliation).toBe(true);
    expect(dbState.order.status).toBe(OrderStatus.CANCELLED);
    expect(dbState.payments[0].providerSessionId).toBe('ps-late-bound-1');
    expect(dbState.variantStock.inventoryQuantity).toBe(10);
  });

  it('E22-TC15: MOCK provider regression preserves supportsReferenceLookup=true and recovery', async () => {
    expect(mockProvider.supportsReferenceLookup).toBe(true);

    const mockConfig = {
      get: (key: string) => (key === 'APP_ENV' ? 'development' : 'MOCK'),
    } as unknown as ConfigService;
    const mockReg = new PaymentProviderRegistry(mockConfig, mockProvider, xenditProvider);
    const mockSvc = new PaymentsService(
      prisma,
      { getClient: () => ({ status: 'wait' }) } as never,
      repo,
      lifecycle,
      mockReg,
      webhookMapper,
    );

    const orig = mockProvider.createSession.bind(mockProvider);
    jest.spyOn(mockProvider, 'createSession').mockImplementationOnce(async (input) => {
      await orig(input);
      throw new PaymentProviderError(PaymentProvider.MOCK, 'NETWORK_ERROR', 'Timeout', true, 503);
    });

    const recovered = await mockSvc.createPaymentForOrder('user-1', 'order-e22-1', {});
    expect(recovered.providerSessionId).toMatch(/^mock_sess_/);
  });

  it('E22-TC16: unknown remote outcome during createSession never releases inventory', async () => {
    xenditProvider.setFetchImpl(async () => {
      throw new Error('ECONNRESET');
    });

    await expect(
      paymentsService.createPaymentForOrder('user-1', 'order-e22-1', {}),
    ).rejects.toThrow();

    expect(dbState.order.status).toBe(OrderStatus.PENDING_PAYMENT);
    expect(dbState.variantStock.reservedQuantity).toBe(1);
    expect(dbState.inventoryMovements).toHaveLength(0);
  });

  it('E4-PRE-409: HTTP 409 Conflict during createSession keeps PENDING intent, flags reconciliation, and blocks blind retry', async () => {
    let postCalls = 0;
    xenditProvider.setFetchImpl(async () => {
      postCalls += 1;
      return {
        ok: false,
        status: 409,
        text: async () =>
          JSON.stringify({
            error_code: 'DUPLICATE_ERROR',
            message: 'Payment session reference already exists',
          }),
      } as Response;
    });

    await expect(
      paymentsService.createPaymentForOrder('user-1', 'order-e22-1', {}),
    ).rejects.toThrow(PaymentProviderError);

    expect(dbState.payments).toHaveLength(1);
    expect(dbState.payments[0].status).toBe(PaymentStatus.PENDING);
    expect(dbState.payments[0].requiresReconciliation).toBe(true);
    expect(dbState.variantStock.reservedQuantity).toBe(1);
    expect(dbState.inventoryMovements).toHaveLength(0);

    // Subsequent retry must be blocked without calling POST /sessions again
    await expect(
      paymentsService.createPaymentForOrder('user-1', 'order-e22-1', {}),
    ).rejects.toThrow(ConflictException);
    expect(postCalls).toBe(1);
  });
});
