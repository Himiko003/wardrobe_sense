import { ConflictException, Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service.js';
import {
  InventoryMovementType,
  OrderStatus,
  PaymentProvider,
  PaymentStatus,
  WebhookProcessingStatus,
  type Prisma,
} from '../generated/prisma/client.js';

type PrismaLike = PrismaService | Prisma.TransactionClient;

@Injectable()
export class PaymentRepository {
  constructor(private readonly prisma: PrismaService) {}

  async lockOrderForUpdate(
    tx: PrismaLike,
    orderId: string,
  ): Promise<void> {
    const queryRawFn = (tx as unknown as { $queryRaw?: unknown }).$queryRaw;
    if (typeof queryRawFn === 'function') {
      await (tx as Prisma.TransactionClient).$queryRaw`
        SELECT id FROM "Order" WHERE id = ${orderId}::uuid FOR UPDATE
      `;
    }
  }

  async findOrderWithItemsAndPayments(
    tx: PrismaLike,
    orderId: string,
  ) {
    return tx.order.findUnique({
      where: { id: orderId },
      include: {
        items: true,
        payments: {
          orderBy: { attemptNumber: 'desc' },
        },
      },
    });
  }

  async findOrderOwnedByUser(
    tx: PrismaLike,
    orderId: string,
    userId: string,
  ) {
    return tx.order.findFirst({
      where: { id: orderId, userId },
      include: {
        items: true,
        payments: {
          orderBy: { attemptNumber: 'desc' },
        },
        user: {
          select: {
            id: true,
            email: true,
            profile: {
              select: {
                firstName: true,
                lastName: true,
                displayName: true,
              },
            },
          },
        },
      },
    });
  }

  async findPaymentsForOrder(orderId: string, userId: string) {
    return this.prisma.payment.findMany({
      where: { orderId, userId },
      include: {
        order: { select: { orderNumber: true } },
      },
      orderBy: { attemptNumber: 'desc' },
    });
  }

  async findPaymentByIdOwned(
    tx: PrismaLike,
    paymentId: string,
    userId: string,
  ) {
    return tx.payment.findFirst({
      where: { id: paymentId, userId },
      include: {
        order: {
          include: {
            items: true,
          },
        },
      },
    });
  }

  async findPaymentForEvent(
    tx: PrismaLike,
    params: {
      internalPaymentId?: string | null;
      providerSessionId?: string | null;
      providerPaymentRef?: string | null;
      referenceId?: string | null;
    },
  ) {
    if (params.internalPaymentId) {
      const byInternalId = await tx.payment.findUnique({
        where: { id: params.internalPaymentId },
        include: { order: { select: { orderNumber: true } } },
      });
      if (byInternalId) return byInternalId;
    }

    if (params.providerSessionId) {
      const bySession = await tx.payment.findUnique({
        where: { providerSessionId: params.providerSessionId },
        include: { order: { select: { orderNumber: true } } },
      });
      if (bySession) return bySession;
    }

    if (params.providerPaymentRef) {
      const byRef = await tx.payment.findUnique({
        where: { providerPaymentRef: params.providerPaymentRef },
        include: { order: { select: { orderNumber: true } } },
      });
      if (byRef) return byRef;
    }

    if (params.referenceId) {
      return tx.payment.findUnique({
        where: { referenceId: params.referenceId },
        include: { order: { select: { orderNumber: true } } },
      });
    }

    return null;
  }

  async consumeReservedStockAtomic(
    tx: PrismaLike,
    orderId: string,
    orderNumber: string,
    items: Array<{ variantId: string; quantity: number }>,
  ): Promise<void> {
    const existingMovements =
      typeof (tx.inventoryMovement as unknown as { findMany?: unknown })
        .findMany === 'function'
        ? await tx.inventoryMovement.findMany({
            where: {
              orderId,
              type: {
                in: [
                  InventoryMovementType.FULFILLMENT,
                  InventoryMovementType.RELEASE,
                ],
              },
            },
            select: { variantId: true, type: true },
          })
        : [];

    for (const item of items) {
      const alreadyReleased = existingMovements.some(
        (m) =>
          m.variantId === item.variantId &&
          m.type === InventoryMovementType.RELEASE,
      );
      if (alreadyReleased) {
        throw new ConflictException(
          `Reserved stock for variant ${item.variantId} on order ${orderNumber} was already released.`,
        );
      }

      const alreadyFulfilled = existingMovements.some(
        (m) =>
          m.variantId === item.variantId &&
          m.type === InventoryMovementType.FULFILLMENT,
      );
      if (alreadyFulfilled) {
        continue;
      }

      const updated = await tx.productVariant.updateMany({
        where: {
          id: item.variantId,
          inventoryQuantity: { gte: item.quantity },
          reservedQuantity: { gte: item.quantity },
        },
        data: {
          inventoryQuantity: { decrement: item.quantity },
          reservedQuantity: { decrement: item.quantity },
        },
      });

      if (updated.count === 0) {
        throw new ConflictException(
          `Unable to consume inventory for variant ${item.variantId} on order ${orderNumber}.`,
        );
      }

      await tx.inventoryMovement.create({
        data: {
          variantId: item.variantId,
          orderId,
          type: InventoryMovementType.FULFILLMENT,
          quantity: item.quantity,
          reason: `Payment confirmed for order: ${orderNumber}`,
        },
      });
    }
  }

  async releaseReservedStockAtomic(
    tx: PrismaLike,
    orderId: string,
    items: Array<{ variantId: string; quantity: number }>,
    reason: string,
  ): Promise<void> {
    const existingMovements =
      typeof (tx.inventoryMovement as unknown as { findMany?: unknown })
        .findMany === 'function'
        ? await tx.inventoryMovement.findMany({
            where: {
              orderId,
              type: {
                in: [
                  InventoryMovementType.RELEASE,
                  InventoryMovementType.FULFILLMENT,
                ],
              },
            },
            select: { variantId: true, type: true },
          })
        : [];

    for (const item of items) {
      const alreadyFinalized = existingMovements.some(
        (m) =>
          m.variantId === item.variantId &&
          (m.type === InventoryMovementType.RELEASE ||
            m.type === InventoryMovementType.FULFILLMENT),
      );
      if (alreadyFinalized) {
        continue;
      }

      const updated = await tx.productVariant.updateMany({
        where: {
          id: item.variantId,
          reservedQuantity: { gte: item.quantity },
        },
        data: {
          reservedQuantity: { decrement: item.quantity },
        },
      });

      if (updated.count === 0) {
        throw new ConflictException(
          `Unable to release reserved stock for variant ${item.variantId}.`,
        );
      }

      await tx.inventoryMovement.create({
        data: {
          variantId: item.variantId,
          orderId,
          type: InventoryMovementType.RELEASE,
          quantity: item.quantity,
          reason,
        },
      });
    }
  }

  async createWebhookEvent(
    tx: PrismaLike,
    data: {
      provider: PaymentProvider;
      providerEventRef: string | null;
      idempotencyKey: string;
      eventType: string;
      paymentId: string | null;
      processingStatus: WebhookProcessingStatus;
      processedAt?: Date | null;
      metadata?: Prisma.InputJsonValue;
      processingNote?: string | null;
    },
  ) {
    return tx.paymentWebhookEvent.create({
      data: {
        provider: data.provider,
        providerEventRef: data.providerEventRef,
        idempotencyKey: data.idempotencyKey,
        eventType: data.eventType,
        paymentId: data.paymentId,
        processingStatus: data.processingStatus,
        processedAt: data.processedAt ?? null,
        metadata: data.metadata,
        processingNote: data.processingNote ?? null,
      },
    });
  }

  async cancelActivePaymentsForOrder(
    tx: PrismaLike,
    orderId: string,
    excludePaymentId?: string,
    reason = 'Superseded by finalized order status',
  ): Promise<void> {
    await tx.payment.updateMany({
      where: {
        orderId,
        status: { in: [PaymentStatus.PENDING, PaymentStatus.PROCESSING] },
        ...(excludePaymentId ? { id: { not: excludePaymentId } } : {}),
      },
      data: {
        status: PaymentStatus.CANCELLED,
        failureReason: reason,
      },
    });
  }

  async findOverduePendingOrders(now: Date, take = 50) {
    return this.prisma.order.findMany({
      where: {
        status: OrderStatus.PENDING_PAYMENT,
        paymentExpiresAt: { lte: now },
      },
      select: { id: true },
      take,
      orderBy: { paymentExpiresAt: 'asc' },
    });
  }
}
