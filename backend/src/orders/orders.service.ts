import {
  BadRequestException,
  Injectable,
  Logger,
  NotFoundException,
  Optional,
} from '@nestjs/common';
import { PrismaService } from '../database/prisma.service.js';
import {
  OrderStatus,
  InventoryMovementType,
  PaymentStatus,
} from '../generated/prisma/client.js';
import { PaymentProviderRegistry } from '../payments/providers/payment-provider.registry.js';

@Injectable()
export class OrdersService {
  private readonly logger = new Logger(OrdersService.name);

  constructor(
    private readonly prisma: PrismaService,
    @Optional() private readonly providerRegistry?: PaymentProviderRegistry,
  ) {}

  async getUserOrders(userId: string) {
    const orders = await this.prisma.order.findMany({
      where: { userId },
      include: {
        items: true,
        shipment: true,
        payments: {
          orderBy: { attemptNumber: 'desc' },
          take: 1,
        },
      },
      orderBy: { createdAt: 'desc' },
    });

    return orders.map((order) => {
      const latestPayment = order.payments?.[0] ?? null;
      return {
        id: order.id,
        orderNumber: order.orderNumber,
        status: order.status,
        currency: order.currency,
        subtotal: Number(order.subtotal),
        shippingFee: Number(order.shippingFee),
        discountAmount: Number(order.discountAmount),
        totalAmount: Number(order.totalAmount),
        shippingProvider: order.shippingProvider,
        shippingService: order.shippingService,
        shippingWeightGrams: order.shippingWeightGrams ?? null,
        shippingEtd: order.shippingEtd ?? null,
        shipment: order.shipment
          ? {
              id: order.shipment.id,
              status: order.shipment.status,
              trackingNumber: order.shipment.trackingNumber,
              isSimulated: order.shipment.isSimulated,
              etd: order.shipment.etd,
            }
          : null,
        itemsCount: order.items.reduce((acc, i) => acc + i.quantity, 0),
        firstItemName: order.items[0]?.productNameSnapshot ?? 'Item',
        firstItemImage: order.items[0]?.imageUrlSnapshot ?? null,
        paymentExpiresAt: order.paymentExpiresAt ?? null,
        paidAt: order.paidAt ?? null,
        latestPayment: latestPayment
          ? {
              id: latestPayment.id,
              referenceId: latestPayment.referenceId,
              provider: latestPayment.provider,
              status: latestPayment.status,
              hostedUrl: latestPayment.hostedUrl,
              expiresAt: latestPayment.expiresAt,
              paidAt: latestPayment.paidAt,
              requiresReconciliation: latestPayment.requiresReconciliation,
            }
          : null,
        createdAt: order.createdAt,
      };
    });
  }

  async getOrderById(userId: string, orderId: string) {
    const order = await this.prisma.order.findFirst({
      where: {
        id: orderId,
        userId,
      },
      include: {
        items: true,
        shipment: true,
        payments: {
          orderBy: { attemptNumber: 'desc' },
          take: 1,
        },
      },
    });

    if (!order) {
      throw new NotFoundException(`Order not found: ${orderId}`);
    }

    const latestPayment = order.payments?.[0] ?? null;

    return {
      id: order.id,
      orderNumber: order.orderNumber,
      status: order.status,
      currency: order.currency,
      subtotal: Number(order.subtotal),
      shippingFee: Number(order.shippingFee),
      discountAmount: Number(order.discountAmount),
      totalAmount: Number(order.totalAmount),
      shippingProvider: order.shippingProvider,
      shippingService: order.shippingService,
      shippingWeightGrams: order.shippingWeightGrams ?? null,
      shippingEtd: order.shippingEtd ?? null,
      shippingOrigin: order.shippingOriginSnapshot ?? null,
      shipment: order.shipment
        ? {
            id: order.shipment.id,
            provider: order.shipment.provider,
            courierCode: order.shipment.courierCode,
            serviceCode: order.shipment.serviceCode,
            status: order.shipment.status,
            trackingNumber: order.shipment.trackingNumber,
            isSimulated: order.shipment.isSimulated,
            etd: order.shipment.etd,
            trackingEvents: Array.isArray(order.shipment.trackingEvents)
              ? order.shipment.trackingEvents
              : [],
            shippedAt: order.shipment.shippedAt,
            deliveredAt: order.shipment.deliveredAt,
          }
        : null,
      shippingAddress: order.shippingAddressSnapshot,
      notes: order.notes,
      paymentExpiresAt: order.paymentExpiresAt ?? null,
      paidAt: order.paidAt ?? null,
      cancelledAt: order.cancelledAt ?? null,
      latestPayment: latestPayment
        ? {
            id: latestPayment.id,
            referenceId: latestPayment.referenceId,
            provider: latestPayment.provider,
            status: latestPayment.status,
            attemptNumber: latestPayment.attemptNumber,
            hostedUrl: latestPayment.hostedUrl,
            expiresAt: latestPayment.expiresAt,
            paidAt: latestPayment.paidAt,
            failureReason: latestPayment.failureReason,
            requiresReconciliation: latestPayment.requiresReconciliation,
          }
        : null,
      createdAt: order.createdAt,
      updatedAt: order.updatedAt,
      items: order.items.map((i) => ({
        id: i.id,
        productId: i.productId,
        variantId: i.variantId,
        productName: i.productNameSnapshot,
        productSlug: i.productSlugSnapshot,
        sku: i.variantSkuSnapshot,
        size: i.variantSizeSnapshot,
        color: i.variantColorSnapshot,
        unitPrice: Number(i.unitPrice),
        quantity: i.quantity,
        subtotal: Number(i.subtotal),
        imageUrl: i.imageUrlSnapshot,
      })),
    };
  }

  async cancelOrder(userId: string, orderId: string) {
    const result = await this.prisma.$transaction(async (tx) => {
      const queryRawFn = (tx as unknown as { $queryRaw?: unknown }).$queryRaw;
      if (typeof queryRawFn === 'function') {
        await tx.$queryRaw`
          SELECT id FROM "Order" WHERE id = ${orderId}::uuid FOR UPDATE
        `;
      }

      const order = await tx.order.findFirst({
        where: { id: orderId, userId },
        include: { items: true },
      });

      if (!order) {
        throw new NotFoundException(`Order not found: ${orderId}`);
      }

      if (order.status !== OrderStatus.PENDING_PAYMENT) {
        throw new BadRequestException(
          `Only orders with status PENDING_PAYMENT can be cancelled. Current status: ${order.status}`,
        );
      }

      const cancelledAt = new Date();
      const updateManyFn = (tx.order as unknown as { updateMany?: unknown })
        .updateMany;
      if (typeof updateManyFn === 'function') {
        const transitioned = await tx.order.updateMany({
          where: {
            id: order.id,
            userId,
            status: OrderStatus.PENDING_PAYMENT,
          },
          data: {
            status: OrderStatus.CANCELLED,
            cancelledAt,
          },
        });
        if (transitioned.count === 0) {
          throw new BadRequestException(
            `Order ${order.orderNumber} could not be cancelled because its status changed concurrently.`,
          );
        }
      } else {
        await tx.order.update({
          where: { id: order.id },
          data: {
            status: OrderStatus.CANCELLED,
            cancelledAt,
          },
          include: { items: true },
        });
      }

      const paymentModel = (tx as unknown as { payment?: typeof tx.payment })
        .payment;
      const activeRemoteSessions: Array<{
        paymentId: string;
        provider: import('../generated/prisma/client.js').PaymentProvider;
        providerSessionId: string;
        referenceId: string;
      }> = [];

      if (paymentModel) {
        if (typeof paymentModel.findMany === 'function') {
          const activePayments = await paymentModel.findMany({
            where: {
              orderId: order.id,
              status: { in: [PaymentStatus.PENDING, PaymentStatus.PROCESSING] },
            },
            select: {
              id: true,
              provider: true,
              providerSessionId: true,
              referenceId: true,
            },
          });
          for (const p of activePayments) {
            if (p.providerSessionId) {
              activeRemoteSessions.push({
                paymentId: p.id,
                provider: p.provider,
                providerSessionId: p.providerSessionId,
                referenceId: p.referenceId,
              });
            }
          }
        }

        if (typeof paymentModel.updateMany === 'function') {
          await paymentModel.updateMany({
            where: {
              orderId: order.id,
              status: { in: [PaymentStatus.PENDING, PaymentStatus.PROCESSING] },
            },
            data: {
              status: PaymentStatus.CANCELLED,
              failureReason: `Order cancelled by user: ${order.orderNumber}`,
            },
          });
        }
      }

      // Release reserved stock for each variant idempotently (skip if already released/fulfilled)
      const invFindMany = (
        tx.inventoryMovement as unknown as { findMany?: unknown }
      ).findMany;
      const existingMovements =
        typeof invFindMany === 'function'
          ? await tx.inventoryMovement.findMany({
              where: {
                orderId: order.id,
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

      for (const item of order.items) {
        const alreadyFinalized = existingMovements.some(
          (m) =>
            m.variantId === item.variantId &&
            (m.type === InventoryMovementType.RELEASE ||
              m.type === InventoryMovementType.FULFILLMENT),
        );
        if (alreadyFinalized) {
          continue;
        }

        await tx.productVariant.update({
          where: { id: item.variantId },
          data: {
            reservedQuantity: { decrement: item.quantity },
          },
        });

        await tx.inventoryMovement.create({
          data: {
            variantId: item.variantId,
            orderId: order.id,
            type: InventoryMovementType.RELEASE,
            quantity: item.quantity,
            reason: `Order cancelled by user: ${order.orderNumber}`,
          },
        });
      }

      return {
        response: {
          id: order.id,
          orderNumber: order.orderNumber,
          status: OrderStatus.CANCELLED,
        },
        activeRemoteSessions,
      };
    });

    if (this.providerRegistry && result.activeRemoteSessions.length > 0) {
      for (const session of result.activeRemoteSessions) {
        try {
          const adapter = this.providerRegistry.getAdapter(session.provider);
          if (adapter.supportsCancellation && adapter.cancelSession) {
            const cancelOutcome = await adapter.cancelSession({
              providerSessionId: session.providerSessionId,
              referenceId: session.referenceId,
              reason: `Order cancelled by user: ${result.response.orderNumber}`,
            });

            if (cancelOutcome.status === PaymentStatus.PAID) {
              await this.markCancellationReconciliation(
                session.paymentId,
                'Remote payment succeeded before cancellation completed',
              );
            }
          }
        } catch (error) {
          const msg = error instanceof Error ? error.message : String(error);
          this.logger.warn(
            `Remote session cancellation failed for ${session.providerSessionId}: ${msg}`,
          );
          await this.markCancellationReconciliation(
            session.paymentId,
            `Remote cancellation failed: ${msg.slice(0, 180)}`,
          );
        }
      }
    }

    return result.response;
  }

  private async markCancellationReconciliation(
    paymentId: string | undefined,
    reason: string,
  ): Promise<void> {
    if (!paymentId) {
      return;
    }

    const paymentRepo = (
      this.prisma as unknown as {
        payment?: { updateMany?: unknown };
      }
    ).payment;

    if (paymentRepo && typeof paymentRepo.updateMany === 'function') {
      await this.prisma.payment.updateMany({
        where: { id: paymentId },
        data: {
          requiresReconciliation: true,
          reconciliationReason: reason.slice(0, 255),
        },
      });
    }
  }
}

