import {
  BadRequestException,
  ConflictException,
  NotFoundException,
} from '@nestjs/common';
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
import { PaymentProviderRegistry } from './providers/payment-provider.registry.js';
import { XenditPaymentProviderService } from './providers/xendit-payment-provider.service.js';
import { XenditWebhookMapper } from './xendit-webhook.mapper.js';

describe('PaymentsService', () => {
  let service: PaymentsService;
  let lifecycle: PaymentLifecycleService;
  let registry: PaymentProviderRegistry;
  let prisma: {
    order: {
      findFirst: ReturnType<typeof jest.fn>;
      findUnique: ReturnType<typeof jest.fn>;
      findMany: ReturnType<typeof jest.fn>;
      update: ReturnType<typeof jest.fn>;
      updateMany: ReturnType<typeof jest.fn>;
    };
    payment: {
      create: ReturnType<typeof jest.fn>;
      findFirst: ReturnType<typeof jest.fn>;
      findMany: ReturnType<typeof jest.fn>;
      updateMany: ReturnType<typeof jest.fn>;
    };
    productVariant: {
      updateMany: ReturnType<typeof jest.fn>;
    };
    inventoryMovement: {
      create: ReturnType<typeof jest.fn>;
    };
    $transaction: ReturnType<typeof jest.fn>;
  };

  const mockOrder = {
    id: 'order-1',
    orderNumber: 'WS-20261205-ABCD',
    userId: 'user-1',
    status: OrderStatus.PENDING_PAYMENT,
    currency: 'IDR',
    totalAmount: '879000.00',
    createdAt: new Date(),
    paymentExpiresAt: new Date(Date.now() + 24 * 60 * 60 * 1000),
    items: [{ variantId: 'var-1', quantity: 2 }],
    payments: [] as Array<Record<string, unknown>>,
  };

  beforeEach(() => {
    prisma = {
      order: {
        findFirst: jest.fn<() => Promise<unknown>>(),
        findUnique: jest.fn<() => Promise<unknown>>(),
        findMany: jest.fn<() => Promise<unknown>>().mockResolvedValue([]),
        update: jest.fn<() => Promise<unknown>>().mockResolvedValue({}),
        updateMany: jest
          .fn<() => Promise<unknown>>()
          .mockResolvedValue({ count: 1 }),
      },
      payment: {
        create: jest.fn<() => Promise<unknown>>(),
        findFirst: jest.fn<() => Promise<unknown>>(),
        findMany: jest.fn<() => Promise<unknown>>().mockResolvedValue([]),
        updateMany: jest
          .fn<() => Promise<unknown>>()
          .mockResolvedValue({ count: 0 }),
      },
      productVariant: {
        updateMany: jest
          .fn<() => Promise<unknown>>()
          .mockResolvedValue({ count: 1 }),
      },
      inventoryMovement: {
        create: jest.fn<() => Promise<unknown>>().mockResolvedValue({}),
      },
      $transaction: jest.fn(async (cb: (tx: unknown) => Promise<unknown>) =>
        cb(prisma),
      ),
    };

    const config = {
      get: (key: string) =>
        key === 'APP_ENV' ? 'development' : undefined,
    } as unknown as ConfigService;

    const redis = {
      getClient: () => ({ status: 'wait' }),
    };

    const repo = new PaymentRepository(prisma as never);
    lifecycle = new PaymentLifecycleService(prisma as never, repo);
    const mockProvider = new MockPaymentProviderService(config);
    const xenditProvider = new XenditPaymentProviderService(config);
    registry = new PaymentProviderRegistry(config, mockProvider, xenditProvider);
    const webhookMapper = new XenditWebhookMapper();

    service = new PaymentsService(
      prisma as never,
      redis as never,
      repo,
      lifecycle,
      registry,
      webhookMapper,
    );
  });

  it('creates a payment using server-authoritative Order.totalAmount', async () => {
    prisma.order.findFirst.mockResolvedValue({ ...mockOrder, payments: [] });
    prisma.payment.create.mockImplementation((args: { data: Record<string, unknown> }) =>
      Promise.resolve({
        ...args.data,
        createdAt: new Date(),
        updatedAt: new Date(),
        paidAt: null,
        failureReason: null,
        requiresReconciliation: false,
        order: { orderNumber: mockOrder.orderNumber },
      }),
    );

    const created = await service.createPaymentForOrder('user-1', 'order-1', {
      channelGroup: 'QRIS',
    });

    expect(created.amount).toBe(879000);
    expect(created.currency).toBe('IDR');
    expect(created.provider).toBe(PaymentProvider.MOCK);
    expect(created.status).toBe(PaymentStatus.PENDING);
    expect(created.attemptNumber).toBe(1);
    expect(created.hostedUrl).toMatch(/^https:\/\/mock-checkout/);
  });

  it('returns existing active PENDING payment idempotently to prevent duplicates', async () => {
    const active = {
      id: 'pay-existing',
      orderId: 'order-1',
      userId: 'user-1',
      provider: PaymentProvider.MOCK,
      referenceId: 'WS-PAY-20261205-ACTIVE01',
      providerSessionId: 'mock_sess_active',
      providerPaymentRef: null,
      amount: '879000.00',
      currency: 'IDR',
      status: PaymentStatus.PENDING,
      attemptNumber: 1,
      hostedUrl: 'https://mock-checkout.wardrobesense.local/sessions/mock_sess_active',
      channelGroup: 'ALL',
      paymentMethod: null,
      expiresAt: new Date(Date.now() + 30 * 60 * 1000),
      paidAt: null,
      failureReason: null,
      requiresReconciliation: false,
      createdAt: new Date(),
      updatedAt: new Date(),
    };
    prisma.order.findFirst.mockResolvedValue({
      ...mockOrder,
      payments: [active],
    });

    const result = await service.createPaymentForOrder('user-1', 'order-1', {});

    expect(result.id).toBe('pay-existing');
    expect(prisma.payment.create).not.toHaveBeenCalled();
  });

  it('rejects payment creation for PAID or CANCELLED orders and unowned orders', async () => {
    prisma.order.findFirst.mockResolvedValueOnce(null);
    await expect(
      service.createPaymentForOrder('user-other', 'order-1', {}),
    ).rejects.toBeInstanceOf(NotFoundException);

    prisma.order.findFirst.mockResolvedValue({
      ...mockOrder,
      status: OrderStatus.PAID,
    });
    await expect(
      service.createPaymentForOrder('user-1', 'order-1', {}),
    ).rejects.toBeInstanceOf(ConflictException);

    prisma.order.findFirst.mockResolvedValue({
      ...mockOrder,
      status: OrderStatus.CANCELLED,
    });
    await expect(
      service.createPaymentForOrder('user-1', 'order-1', {}),
    ).rejects.toBeInstanceOf(BadRequestException);
  });

  it('expires overdue order before throwing on payment creation', async () => {
    const pastOrder = {
      ...mockOrder,
      paymentExpiresAt: new Date(Date.now() - 10_000),
      payments: [],
    };
    prisma.order.findFirst.mockResolvedValue(pastOrder);
    prisma.order.findUnique.mockResolvedValue(pastOrder);

    await expect(
      service.createPaymentForOrder('user-1', 'order-1', {}),
    ).rejects.toBeInstanceOf(BadRequestException);

    expect(prisma.productVariant.updateMany).toHaveBeenCalled();
    expect(prisma.inventoryMovement.create).toHaveBeenCalled();
  });

  it('creates retry attempt #2 for FAILED payment while blocking retry on PAID or active attempt', async () => {
    const failedPayment = {
      id: 'pay-1',
      orderId: 'order-1',
      userId: 'user-1',
      provider: PaymentProvider.MOCK,
      referenceId: 'WS-PAY-1',
      providerSessionId: 'mock_sess_1',
      providerPaymentRef: null,
      amount: '879000.00',
      currency: 'IDR',
      status: PaymentStatus.FAILED,
      attemptNumber: 1,
      channelGroup: 'VA',
      expiresAt: new Date(Date.now() + 30 * 60 * 1000),
      order: { ...mockOrder },
    };
    prisma.payment.findFirst.mockResolvedValue(failedPayment);
    prisma.order.findFirst.mockResolvedValue({
      ...mockOrder,
      payments: [failedPayment],
    });
    prisma.payment.create.mockImplementation((args: { data: Record<string, unknown> }) =>
      Promise.resolve({
        ...args.data,
        createdAt: new Date(),
        updatedAt: new Date(),
        paidAt: null,
        failureReason: null,
        requiresReconciliation: false,
        order: { orderNumber: mockOrder.orderNumber },
      }),
    );

    const retried = await service.retryPayment('user-1', 'pay-1', {
      channelGroup: 'QRIS',
    });

    expect(retried.attemptNumber).toBe(2);
    expect(retried.status).toBe(PaymentStatus.PENDING);

    // Block retry if payment is already PAID
    const paidPayment = { ...failedPayment, status: PaymentStatus.PAID };
    prisma.payment.findFirst.mockResolvedValue(paidPayment);
    prisma.order.findFirst.mockResolvedValue({
      ...mockOrder,
      payments: [paidPayment],
    });
    await expect(
      service.retryPayment('user-1', 'pay-1', {}),
    ).rejects.toBeInstanceOf(ConflictException);
  });

  it('syncPaymentStatus reconciles late remote PAID capture on locally CANCELLED payment', async () => {
    const cancelledPayment = {
      id: 'pay-cancelled',
      orderId: 'order-1',
      userId: 'user-1',
      provider: PaymentProvider.XENDIT,
      referenceId: 'WS-PAY-20261206-INAL',
      providerSessionId: 'ps-late-paid',
      providerPaymentRef: null,
      amount: '1261000.00',
      currency: 'IDR',
      status: PaymentStatus.CANCELLED,
      attemptNumber: 1,
      hostedUrl: 'https://checkout.xendit.co/ps-late-paid',
      channelGroup: 'QRIS',
      paymentMethod: null,
      expiresAt: new Date(Date.now() + 60 * 60 * 1000),
      paidAt: null,
      failureReason: 'Order cancelled by user: WS-20261206-INAL',
      requiresReconciliation: false,
      createdAt: new Date(),
      updatedAt: new Date(),
      order: { orderNumber: 'WS-20261206-INAL' },
    };

    const reconciledPayment = {
      ...cancelledPayment,
      providerPaymentRef: 'py-late-1',
      paymentMethod: 'QRIS',
      paidAt: new Date('2026-12-06T14:48:02.991Z'),
      requiresReconciliation: true,
    };

    prisma.payment.findFirst
      .mockResolvedValueOnce(cancelledPayment)
      .mockResolvedValueOnce(cancelledPayment)
      .mockResolvedValueOnce(reconciledPayment);

    const getSessionStatusMock = jest.fn<
      (sessionId: string) => Promise<{
        provider: PaymentProvider;
        providerSessionId: string;
        providerPaymentRef: string | null;
        status: PaymentStatus;
        paymentMethod: string | null;
        paidAt: Date | null;
        failureReason: string | null;
        rawStatus: string;
      }>
    >().mockResolvedValue({
      provider: PaymentProvider.XENDIT,
      providerSessionId: 'ps-late-paid',
      providerPaymentRef: 'py-late-1',
      status: PaymentStatus.PAID,
      paymentMethod: 'QRIS',
      paidAt: new Date('2026-12-06T14:48:02.991Z'),
      failureReason: null,
      rawStatus: 'COMPLETED',
    });

    jest.spyOn(registry, 'getAdapter').mockReturnValue({
      provider: PaymentProvider.XENDIT,
      supportsCancellation: true,
      createSession: jest.fn() as never,
      getSessionStatus: getSessionStatusMock,
      normalizeStatus: jest.fn() as never,
    });

    const applySpy = jest
      .spyOn(lifecycle, 'applyNormalizedEvent')
      .mockResolvedValue({
        processed: true,
        deduplicated: false,
        requiresReconciliation: true,
        processingStatus: WebhookProcessingStatus.RECONCILIATION_REQUIRED,
      });

    const synced = await service.syncPaymentStatus('user-1', 'pay-cancelled');

    expect(getSessionStatusMock).toHaveBeenCalledWith('ps-late-paid');
    expect(applySpy).toHaveBeenCalledWith(
      expect.objectContaining({
        provider: PaymentProvider.XENDIT,
        providerSessionId: 'ps-late-paid',
        providerPaymentRef: 'py-late-1',
        status: PaymentStatus.PAID,
        paymentMethod: 'QRIS',
      }),
    );
    expect(synced.requiresReconciliation).toBe(true);
    expect(synced.status).toBe(PaymentStatus.CANCELLED);
  });
});
