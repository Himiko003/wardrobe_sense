import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import * as crypto from 'node:crypto';

import type { AuthContext } from '../auth/security/access-token.guard.js';
import { PrismaService } from '../database/prisma.service.js';
import {
  OrderStatus,
  ShipmentStatus,
  UserRole,
} from '../generated/prisma/client.js';
import type { UpdateShipmentStatusDto } from './dto/update-shipment-status.dto.js';

export interface SimulatedTrackingEvent {
  status: ShipmentStatus;
  title: string;
  description: string;
  location: string;
  timestamp: string;
  actorId: string;
  actorRole: string;
  isSimulated: boolean;
}

const ALLOWED_SHIPMENT_TRANSITIONS: Readonly<
  Record<ShipmentStatus, readonly ShipmentStatus[]>
> = {
  [ShipmentStatus.PENDING]: [ShipmentStatus.PROCESSING, ShipmentStatus.CANCELLED],
  [ShipmentStatus.PROCESSING]: [ShipmentStatus.PACKED, ShipmentStatus.CANCELLED],
  [ShipmentStatus.PACKED]: [ShipmentStatus.SHIPPED],
  [ShipmentStatus.SHIPPED]: [ShipmentStatus.DELIVERED],
  [ShipmentStatus.DELIVERED]: [],
  [ShipmentStatus.CANCELLED]: [],
};

const SHIPMENT_TO_ORDER_STATUS: Partial<Record<ShipmentStatus, OrderStatus>> = {
  [ShipmentStatus.PROCESSING]: OrderStatus.PROCESSING,
  [ShipmentStatus.PACKED]: OrderStatus.PACKED,
  [ShipmentStatus.SHIPPED]: OrderStatus.SHIPPED,
  [ShipmentStatus.DELIVERED]: OrderStatus.DELIVERED,
};

@Injectable()
export class ShipmentService {
  constructor(private readonly prisma: PrismaService) {}

  private isFulfillmentOperator(role: string): boolean {
    return (
      role === UserRole.ADMIN || role === UserRole.FULFILLMENT_MANAGER
    );
  }

  private assertOperator(auth: AuthContext): void {
    if (!this.isFulfillmentOperator(auth.role)) {
      throw new ForbiddenException(
        'Only ADMIN or FULFILLMENT_MANAGER can manage shipments.',
      );
    }
  }

  private generateSimulatedTrackingNumber(orderNumber: string): string {
    const suffix = crypto.randomBytes(3).toString('hex').toUpperCase();
    const cleanedOrder = orderNumber.replace(/[^A-Z0-9]/gi, '').slice(-8);
    return `WS-SIM-${cleanedOrder}-${suffix}`;
  }

  private parseTrackingEvents(raw: unknown): SimulatedTrackingEvent[] {
    if (!Array.isArray(raw)) {
      return [];
    }
    return raw as SimulatedTrackingEvent[];
  }

  private describeStatusEvent(
    status: ShipmentStatus,
    note?: string,
  ): { title: string; description: string } {
    switch (status) {
      case ShipmentStatus.PENDING:
        return {
          title: 'Shipment Initialized (Simulated)',
          description: note || 'Order confirmed and queued for fulfillment.',
        };
      case ShipmentStatus.PROCESSING:
        return {
          title: 'Processing in Warehouse (Simulated)',
          description: note || 'Garments are being picked and inspected.',
        };
      case ShipmentStatus.PACKED:
        return {
          title: 'Packed & Ready for Dispatch (Simulated)',
          description: note || 'Parcel sealed and awaiting simulated courier pickup.',
        };
      case ShipmentStatus.SHIPPED:
        return {
          title: 'Dispatched with Simulated Courier',
          description:
            note ||
            'Parcel handed over to simulated carrier. Tracking number is for demonstration only.',
        };
      case ShipmentStatus.DELIVERED:
        return {
          title: 'Delivered (Simulated)',
          description: note || 'Parcel marked as delivered to recipient address.',
        };
      case ShipmentStatus.CANCELLED:
        return {
          title: 'Shipment Cancelled',
          description: note || 'Shipment cancelled.',
        };
    }
  }

  async getShipmentForOrder(auth: AuthContext, orderId: string) {
    const order = await this.prisma.order.findUnique({
      where: { id: orderId },
      include: { shipment: true },
    });

    if (!order) {
      throw new NotFoundException(`Order not found: ${orderId}`);
    }

    if (
      !this.isFulfillmentOperator(auth.role) &&
      order.userId !== auth.userId
    ) {
      throw new ForbiddenException(
        'You do not have permission to view this order shipment.',
      );
    }

    return {
      orderId: order.id,
      orderNumber: order.orderNumber,
      orderStatus: order.status,
      shippingProvider: order.shippingProvider,
      shippingService: order.shippingService,
      shippingWeightGrams: order.shippingWeightGrams,
      shippingEtd: order.shippingEtd,
      shipment: order.shipment
        ? {
            id: order.shipment.id,
            provider: order.shipment.provider,
            courierCode: order.shipment.courierCode,
            serviceCode: order.shipment.serviceCode,
            trackingNumber: order.shipment.trackingNumber,
            isSimulated: order.shipment.isSimulated,
            status: order.shipment.status,
            etd: order.shipment.etd,
            trackingEvents: this.parseTrackingEvents(order.shipment.trackingEvents),
            shippedAt: order.shipment.shippedAt,
            deliveredAt: order.shipment.deliveredAt,
            createdAt: order.shipment.createdAt,
            updatedAt: order.shipment.updatedAt,
          }
        : null,
    };
  }

  async createShipmentForOrder(auth: AuthContext, orderId: string) {
    this.assertOperator(auth);

    return this.prisma.$transaction(async (tx) => {
      const queryRawFn = (tx as unknown as { $queryRaw?: unknown }).$queryRaw;
      if (typeof queryRawFn === 'function') {
        await tx.$queryRaw`
          SELECT id FROM "Order" WHERE id = ${orderId}::uuid FOR UPDATE
        `;
      }

      const order = await tx.order.findUnique({
        where: { id: orderId },
        include: { shipment: true },
      });

      if (!order) {
        throw new NotFoundException(`Order not found: ${orderId}`);
      }

      if (order.shipment) {
        return order.shipment;
      }

      if (order.status !== OrderStatus.PAID) {
        throw new BadRequestException(
          `Shipment can only be initialized for PAID orders. Current order status: ${order.status}`,
        );
      }

      const now = new Date().toISOString();
      const { title, description } = this.describeStatusEvent(
        ShipmentStatus.PENDING,
      );
      const initialEvent: SimulatedTrackingEvent = {
        status: ShipmentStatus.PENDING,
        title,
        description,
        location: 'Jakarta Selatan Warehouse (Simulated)',
        timestamp: now,
        actorId: auth.userId,
        actorRole: auth.role,
        isSimulated: true,
      };

      return tx.shipment.create({
        data: {
          orderId: order.id,
          provider: 'MOCK',
          courierCode: order.shippingProvider,
          serviceCode: order.shippingService,
          isSimulated: true,
          status: ShipmentStatus.PENDING,
          etd: order.shippingEtd ?? null,
          trackingEvents: [initialEvent] as unknown as object[],
        },
      });
    });
  }

  async updateShipmentStatus(
    auth: AuthContext,
    orderId: string,
    dto: UpdateShipmentStatusDto,
  ) {
    this.assertOperator(auth);

    return this.prisma.$transaction(async (tx) => {
      const queryRawFn = (tx as unknown as { $queryRaw?: unknown }).$queryRaw;
      if (typeof queryRawFn === 'function') {
        await tx.$queryRaw`
          SELECT id FROM "Order" WHERE id = ${orderId}::uuid FOR UPDATE
        `;
      }

      const order = await tx.order.findUnique({
        where: { id: orderId },
        include: { shipment: true },
      });

      if (!order) {
        throw new NotFoundException(`Order not found: ${orderId}`);
      }

      if (!order.shipment) {
        throw new BadRequestException(
          'Shipment has not been initialized for this order.',
        );
      }

      const shipment = order.shipment;

      // Idempotent if already at target status
      if (shipment.status === dto.status) {
        return shipment;
      }

      const allowedNext = ALLOWED_SHIPMENT_TRANSITIONS[shipment.status] ?? [];
      if (!allowedNext.includes(dto.status)) {
        throw new BadRequestException(
          `Invalid shipment status transition from ${shipment.status} to ${dto.status}.`,
        );
      }

      if (
        dto.status !== ShipmentStatus.CANCELLED &&
        (order.status === OrderStatus.PENDING_PAYMENT ||
          order.status === OrderStatus.CANCELLED ||
          order.status === OrderStatus.REFUNDED)
      ) {
        throw new BadRequestException(
          `Cannot advance shipment while order status is ${order.status}.`,
        );
      }

      const now = new Date();
      let trackingNumber = shipment.trackingNumber;
      if (dto.status === ShipmentStatus.SHIPPED && !trackingNumber) {
        const requestedTracking = dto.trackingNumber?.trim();
        trackingNumber = requestedTracking
          ? requestedTracking.startsWith('WS-SIM-')
            ? requestedTracking
            : `WS-SIM-${requestedTracking}`
          : this.generateSimulatedTrackingNumber(order.orderNumber);
      }

      const existingEvents = this.parseTrackingEvents(shipment.trackingEvents);
      const { title, description } = this.describeStatusEvent(
        dto.status,
        dto.note,
      );
      const newEvent: SimulatedTrackingEvent = {
        status: dto.status,
        title,
        description,
        location: dto.location?.trim() || 'Jakarta Selatan Hub (Simulated)',
        timestamp: now.toISOString(),
        actorId: auth.userId,
        actorRole: auth.role,
        isSimulated: true,
      };

      const updatedShipment = await tx.shipment.update({
        where: { id: shipment.id },
        data: {
          status: dto.status,
          trackingNumber,
          isSimulated: true,
          trackingEvents: [...existingEvents, newEvent] as unknown as object[],
          shippedAt:
            dto.status === ShipmentStatus.SHIPPED
              ? (shipment.shippedAt ?? now)
              : shipment.shippedAt,
          deliveredAt:
            dto.status === ShipmentStatus.DELIVERED
              ? (shipment.deliveredAt ?? now)
              : shipment.deliveredAt,
        },
      });

      const targetOrderStatus = SHIPMENT_TO_ORDER_STATUS[dto.status];
      if (targetOrderStatus && order.status !== targetOrderStatus) {
        await tx.order.update({
          where: { id: order.id },
          data: { status: targetOrderStatus },
        });
      }

      return updatedShipment;
    });
  }
}
