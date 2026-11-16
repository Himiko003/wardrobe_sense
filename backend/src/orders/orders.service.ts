import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { PrismaService } from '../database/prisma.service.js';
import { OrderStatus, InventoryMovementType } from '../generated/prisma/client.js';

@Injectable()
export class OrdersService {
  constructor(private readonly prisma: PrismaService) {}

  async getUserOrders(userId: string) {
    const orders = await this.prisma.order.findMany({
      where: { userId },
      include: {
        items: true,
      },
      orderBy: { createdAt: 'desc' },
    });

    return orders.map((order) => ({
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
      itemsCount: order.items.reduce((acc, i) => acc + i.quantity, 0),
      firstItemName: order.items[0]?.productNameSnapshot ?? 'Item',
      firstItemImage: order.items[0]?.imageUrlSnapshot ?? null,
      createdAt: order.createdAt,
    }));
  }

  async getOrderById(userId: string, orderId: string) {
    const order = await this.prisma.order.findFirst({
      where: {
        id: orderId,
        userId,
      },
      include: {
        items: true,
      },
    });

    if (!order) {
      throw new NotFoundException(`Order not found: ${orderId}`);
    }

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
      shippingAddress: order.shippingAddressSnapshot,
      notes: order.notes,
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
    const order = await this.prisma.order.findFirst({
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

    return this.prisma.$transaction(async (tx) => {
      // Release reserved stock for each variant
      for (const item of order.items) {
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

      const updated = await tx.order.update({
        where: { id: order.id },
        data: { status: OrderStatus.CANCELLED },
        include: { items: true },
      });

      return {
        id: updated.id,
        orderNumber: updated.orderNumber,
        status: updated.status,
      };
    });
  }
}

