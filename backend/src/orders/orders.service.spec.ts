import { jest } from '@jest/globals';
import { OrdersService } from './orders.service.js';
import { BadRequestException } from '@nestjs/common';
import { OrderStatus } from '../generated/prisma/client.js';

describe('OrdersService', () => {
  let service: OrdersService;
  let mockPrisma: any;

  beforeEach(() => {
    mockPrisma = {
      order: {
        findMany: jest.fn(),
        findFirst: jest.fn(),
        update: jest.fn(),
      },
      productVariant: {
        update: jest.fn(),
      },
      inventoryMovement: {
        create: jest.fn(),
      },
      $transaction: jest.fn(async (cb) => cb(mockPrisma)),
    };

    service = new OrdersService(mockPrisma);
  });

  it('getUserOrders returns user orders with calculated item counts', async () => {
    mockPrisma.order.findMany.mockResolvedValue([
      {
        id: 'o-1',
        orderNumber: 'WS-20261008-ABCD',
        status: OrderStatus.PENDING_PAYMENT,
        currency: 'IDR',
        subtotal: '500000.00',
        shippingFee: '15000.00',
        discountAmount: '0.00',
        totalAmount: '515000.00',
        shippingProvider: 'JNE',
        shippingService: 'REG',
        createdAt: new Date(),
        items: [
          { quantity: 2, productNameSnapshot: 'T-shirt', imageUrlSnapshot: null },
        ],
      },
    ]);

    const result = await service.getUserOrders('user-1');

    expect(result).toHaveLength(1);
    expect(result[0].orderNumber).toBe('WS-20261008-ABCD');
    expect(result[0].itemsCount).toBe(2);
    expect(result[0].totalAmount).toBe(515000);
  });

  it('cancelOrder releases reserved inventory when status is PENDING_PAYMENT', async () => {
    mockPrisma.order.findFirst.mockResolvedValue({
      id: 'o-1',
      orderNumber: 'WS-20261008-ABCD',
      status: OrderStatus.PENDING_PAYMENT,
      items: [{ variantId: 'v-1', quantity: 2 }],
    });
    mockPrisma.order.update.mockResolvedValue({
      id: 'o-1',
      orderNumber: 'WS-20261008-ABCD',
      status: OrderStatus.CANCELLED,
    });

    const result = await service.cancelOrder('user-1', 'o-1');

    expect(result.status).toBe(OrderStatus.CANCELLED);
    expect(mockPrisma.productVariant.update).toHaveBeenCalledWith({
      where: { id: 'v-1' },
      data: { reservedQuantity: { decrement: 2 } },
    });
    expect(mockPrisma.inventoryMovement.create).toHaveBeenCalled();
  });

  it('cancelOrder throws BadRequestException if order is already paid', async () => {
    mockPrisma.order.findFirst.mockResolvedValue({
      id: 'o-1',
      status: OrderStatus.PAID,
      items: [],
    });

    await expect(service.cancelOrder('user-1', 'o-1')).rejects.toThrow(
      BadRequestException,
    );
  });
});
