import { ConflictException } from '@nestjs/common';
import { beforeEach, describe, expect, it, jest } from '@jest/globals';

import {
  InventoryMovementType,
  OrderStatus,
  PaymentProvider,
  PaymentStatus,
  WebhookProcessingStatus,
} from '../generated/prisma/client.js';

import { PaymentLifecycleService } from './payment-lifecycle.service.js';
import { PaymentRepository } from './payment.repository.js';
import type { NormalizedProviderEvent } from './providers/payment-provider.interface.js';

describe('PaymentLifecycleService', () => {
  let service: PaymentLifecycleService;
  let prisma: {
    paymentWebhookEvent: {
      findUnique: ReturnType<typeof jest.fn>;
      create: ReturnType<typeof jest.fn>;
      update: ReturnType<typeof jest.fn>;
    };
    payment: {
      findUnique: ReturnType<typeof jest.fn>;
      update: ReturnType<typeof jest.fn>;
      updateMany: ReturnType<typeof jest.fn>;
    };
    order: {
      findUnique: ReturnType<typeof jest.fn>;
      update: ReturnType<typeof jest.fn>;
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

  const baseOrder = {
    id: 'order-1',
    orderNumber: 'WS-20261205-ABCD',
    userId: 'user-1',
    status: OrderStatus.PENDING_PAYMENT,
    currency: 'IDR',
    totalAmount: '879000.00',
    paymentExpiresAt: new Date(Date.now() + 12 * 60 * 60 * 1000),
    items: [
      { id: 'oi-1', variantId: 'var-1', quantity: 2 },
    ],
    payments: [],
  };

  const basePayment = {
    id: 'pay-1',
    orderId: 'order-1',
    userId: 'user-1',
    provider: PaymentProvider.MOCK,
    referenceId: 'WS-PAY-20261205-AAAABBBB',
    providerSessionId: 'mock_sess_1111',
    providerPaymentRef: null,
    amount: '879000.00',
    currency: 'IDR',
    status: PaymentStatus.PENDING,
    attemptNumber: 1,
    expiresAt: new Date(Date.now() + 60 * 60 * 1000),
    paidAt: null,
    failureReason: null,
    paymentMethod: null,
    requiresReconciliation: false,
    reconciliationReason: null,
    order: { orderNumber: 'WS-20261205-ABCD' },
  };

  beforeEach(() => {
    prisma = {
      paymentWebhookEvent: {
        findUnique: jest.fn<() => Promise<unknown>>().mockResolvedValue(null),
        create: jest.fn<() => Promise<unknown>>().mockResolvedValue({
          id: 'evt-row-1',
        }),
        update: jest.fn<() => Promise<unknown>>().mockResolvedValue({}),
      },
      payment: {
        findUnique: jest.fn<() => Promise<unknown>>(),
        update: jest.fn<() => Promise<unknown>>().mockResolvedValue({}),
        updateMany: jest
          .fn<() => Promise<unknown>>()
          .mockResolvedValue({ count: 0 }),
      },
      order: {
        findUnique: jest.fn<() => Promise<unknown>>(),
        update: jest.fn<() => Promise<unknown>>().mockResolvedValue({}),
        updateMany: jest
          .fn<() => Promise<unknown>>()
          .mockResolvedValue({ count: 1 }),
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

    const repo = new PaymentRepository(prisma as never);
    service = new PaymentLifecycleService(prisma as never, repo);
  });

  function makeEvent(
    overrides: Partial<NormalizedProviderEvent> = {},
  ): NormalizedProviderEvent {
    return {
      provider: PaymentProvider.MOCK,
      providerEventRef: 'evt_123',
      idempotencyKey: 'MOCK:mock.payment.paid:evt_123',
      eventType: 'mock.payment.paid',
      providerSessionId: 'mock_sess_1111',
      providerPaymentRef: 'mock_pay_999',
      referenceId: 'WS-PAY-20261205-AAAABBBB',
      status: PaymentStatus.PAID,
      amount: 879000,
      currency: 'IDR',
      paymentMethod: 'MOCK_VA',
      paidAt: new Date(),
      sanitizedMetadata: {
        token: 'SECRET_MUST_STRIP',
        channel: 'VA',
      },
      ...overrides,
    };
  }

  it('fulfills inventory and transitions Payment and Order to PAID on verified success', async () => {
    prisma.payment.findUnique.mockResolvedValue(basePayment);
    prisma.order.findUnique.mockResolvedValue({
      ...baseOrder,
      payments: [basePayment],
    });

    const res = await service.applyNormalizedEvent(makeEvent());

    expect(res.processed).toBe(true);
    expect(res.orderStatus).toBe(OrderStatus.PAID);
    expect(res.paymentStatus).toBe(PaymentStatus.PAID);
    expect(prisma.productVariant.updateMany).toHaveBeenCalledWith({
      where: {
        id: 'var-1',
        inventoryQuantity: { gte: 2 },
        reservedQuantity: { gte: 2 },
      },
      data: {
        inventoryQuantity: { decrement: 2 },
        reservedQuantity: { decrement: 2 },
      },
    });
    expect(prisma.inventoryMovement.create).toHaveBeenCalledWith({
      data: expect.objectContaining({
        variantId: 'var-1',
        orderId: 'order-1',
        type: InventoryMovementType.FULFILLMENT,
        quantity: 2,
      }),
    });
    // Sensitive keys stripped from stored metadata
    const createdEvtArgs = prisma.paymentWebhookEvent.create.mock.calls[0][0] as {
      data: { metadata: Record<string, unknown> };
    };
    expect(createdEvtArgs.data.metadata).toEqual({ channel: 'VA' });
  });

  it('deduplicates repeated webhook events cleanly without consuming stock twice', async () => {
    prisma.paymentWebhookEvent.findUnique.mockResolvedValue({
      id: 'evt-existing',
      paymentId: 'pay-1',
      processingStatus: WebhookProcessingStatus.PROCESSED,
    });

    const res = await service.applyNormalizedEvent(makeEvent());

    expect(res.deduplicated).toBe(true);
    expect(res.processed).toBe(false);
    expect(res.processingStatus).toBe(WebhookProcessingStatus.IGNORED_DUPLICATE);
    expect(prisma.$transaction).not.toHaveBeenCalled();
    expect(prisma.productVariant.updateMany).not.toHaveBeenCalled();
  });

  it('preserves inventory reservation on retryable FAILED attempt', async () => {
    prisma.payment.findUnique.mockResolvedValue(basePayment);
    prisma.order.findUnique.mockResolvedValue({
      ...baseOrder,
      payments: [basePayment],
    });

    const res = await service.applyNormalizedEvent(
      makeEvent({
        eventType: 'mock.payment.failed',
        idempotencyKey: 'MOCK:failed:1',
        status: PaymentStatus.FAILED,
        failureReason: 'Card declined',
        paidAt: null,
      }),
    );

    expect(res.processed).toBe(true);
    expect(res.paymentStatus).toBe(PaymentStatus.FAILED);
    expect(res.orderStatus).toBe(OrderStatus.PENDING_PAYMENT);
    expect(prisma.productVariant.updateMany).not.toHaveBeenCalled();
    expect(prisma.order.update).not.toHaveBeenCalled();
  });

  it('ignores out-of-order FAILED event arriving after Order is already PAID', async () => {
    prisma.payment.findUnique.mockResolvedValue({
      ...basePayment,
      status: PaymentStatus.PAID,
    });
    prisma.order.findUnique.mockResolvedValue({
      ...baseOrder,
      status: OrderStatus.PAID,
    });

    const res = await service.applyNormalizedEvent(
      makeEvent({
        eventType: 'mock.payment.failed',
        idempotencyKey: 'MOCK:late-fail:1',
        status: PaymentStatus.FAILED,
        paidAt: null,
      }),
    );

    expect(res.deduplicated).toBe(true);
    expect(res.outOfOrderIgnored).toBe(true);
    expect(prisma.payment.update).not.toHaveBeenCalled();
    expect(prisma.productVariant.updateMany).not.toHaveBeenCalled();
  });

  it('flags late PAID event after order cancellation for reconciliation instead of fulfilling', async () => {
    prisma.payment.findUnique.mockResolvedValue({
      ...basePayment,
      status: PaymentStatus.CANCELLED,
    });
    prisma.order.findUnique.mockResolvedValue({
      ...baseOrder,
      status: OrderStatus.CANCELLED,
    });

    const res = await service.applyNormalizedEvent(makeEvent());

    expect(res.processed).toBe(false);
    expect(res.requiresReconciliation).toBe(true);
    expect(res.processingStatus).toBe(
      WebhookProcessingStatus.RECONCILIATION_REQUIRED,
    );
    expect(prisma.payment.update).toHaveBeenCalledWith({
      where: { id: 'pay-1' },
      data: expect.objectContaining({
        requiresReconciliation: true,
      }),
    });
    expect(prisma.order.update).not.toHaveBeenCalled();
    expect(prisma.productVariant.updateMany).not.toHaveBeenCalled();
  });

  it('flags duplicate PAID event on sibling attempt without consuming stock twice', async () => {
    prisma.payment.findUnique.mockResolvedValue({
      ...basePayment,
      id: 'pay-2',
      attemptNumber: 2,
    });
    prisma.order.findUnique.mockResolvedValue({
      ...baseOrder,
      payments: [
        { ...basePayment, id: 'pay-1', status: PaymentStatus.PAID },
        { ...basePayment, id: 'pay-2', status: PaymentStatus.PENDING, attemptNumber: 2 },
      ],
    });

    const res = await service.applyNormalizedEvent(
      makeEvent({ idempotencyKey: 'MOCK:dup-attempt:2' }),
    );

    expect(res.requiresReconciliation).toBe(true);
    expect(prisma.productVariant.updateMany).not.toHaveBeenCalled();
  });

  it('releases reserved stock exactly once when expiring an overdue order', async () => {
    const expiredAt = new Date(Date.now() - 60_000);
    prisma.order.findUnique.mockResolvedValue({
      ...baseOrder,
      paymentExpiresAt: expiredAt,
    });

    const expired = await service.expireOrderIfOverdue('order-1');

    expect(expired).toBe(true);
    expect(prisma.order.updateMany).toHaveBeenCalledWith({
      where: { id: 'order-1', status: OrderStatus.PENDING_PAYMENT },
      data: expect.objectContaining({ status: OrderStatus.CANCELLED }),
    });
    expect(prisma.productVariant.updateMany).toHaveBeenCalledWith({
      where: { id: 'var-1', reservedQuantity: { gte: 2 } },
      data: { reservedQuantity: { decrement: 2 } },
    });
    expect(prisma.inventoryMovement.create).toHaveBeenCalledWith({
      data: expect.objectContaining({
        type: InventoryMovementType.RELEASE,
        quantity: 2,
      }),
    });
  });

  it('throws and rolls back transaction cleanly when stock fulfillment check fails', async () => {
    prisma.payment.findUnique.mockResolvedValue(basePayment);
    prisma.order.findUnique.mockResolvedValue({
      ...baseOrder,
      payments: [basePayment],
    });
    prisma.productVariant.updateMany.mockResolvedValue({ count: 0 });

    await expect(service.applyNormalizedEvent(makeEvent())).rejects.toThrow(
      ConflictException,
    );
    expect(prisma.order.update).not.toHaveBeenCalled();
  });
});
