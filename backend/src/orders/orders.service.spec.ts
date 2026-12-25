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

  it('cancelOrder cancels active payments and rejects concurrent PAID transition race', async () => {
    const paymentUpdateMany = jest.fn<() => Promise<unknown>>().mockResolvedValue({ count: 1 });
    const orderUpdateMany = jest.fn<() => Promise<unknown>>()
      .mockResolvedValueOnce({ count: 1 })
      .mockResolvedValueOnce({ count: 0 });
    mockPrisma.order.updateMany = orderUpdateMany;
    mockPrisma.payment = { updateMany: paymentUpdateMany };

    mockPrisma.order.findFirst.mockResolvedValue({
      id: 'o-1',
      orderNumber: 'WS-20261205-RACE',
      status: OrderStatus.PENDING_PAYMENT,
      items: [{ variantId: 'v-1', quantity: 1 }],
    });

    const ok = await service.cancelOrder('user-1', 'o-1');
    expect(ok.status).toBe(OrderStatus.CANCELLED);
    expect(paymentUpdateMany).toHaveBeenCalled();

    // Concurrent race where updateMany count === 0 must not release inventory
    mockPrisma.productVariant.update.mockClear();
    await expect(service.cancelOrder('user-1', 'o-1')).rejects.toThrow(
      BadRequestException,
    );
    expect(mockPrisma.productVariant.update).not.toHaveBeenCalled();
  });

  it('cancelOrder attempts remote provider session cancellation after commit without failing if gateway errors', async () => {
    const cancelSession = jest
      .fn<() => Promise<unknown>>()
      .mockRejectedValueOnce(new Error('temporary gateway timeout'))
      .mockResolvedValueOnce({ status: 'CANCELLED' });

    const mockRegistry = {
      getAdapter: jest.fn().mockReturnValue({
        supportsCancellation: true,
        cancelSession,
      }),
    };

    const serviceWithRegistry = new OrdersService(
      mockPrisma,
      mockRegistry as never,
    );

    const paymentFindMany = jest.fn<() => Promise<unknown>>().mockResolvedValue([
      {
        provider: 'XENDIT',
        providerSessionId: 'ps-active-1',
        referenceId: 'WS-PAY-ACTIVE-1',
      },
    ]);
    const paymentUpdateMany = jest
      .fn<() => Promise<unknown>>()
      .mockResolvedValue({ count: 1 });
    mockPrisma.order.updateMany = jest
      .fn<() => Promise<unknown>>()
      .mockResolvedValue({ count: 1 });
    mockPrisma.payment = {
      findMany: paymentFindMany,
      updateMany: paymentUpdateMany,
    };

    mockPrisma.order.findFirst.mockResolvedValue({
      id: 'o-1',
      orderNumber: 'WS-20261206-INAL',
      status: OrderStatus.PENDING_PAYMENT,
      items: [{ variantId: 'v-1', quantity: 1 }],
    });

    const firstResult = await serviceWithRegistry.cancelOrder('user-1', 'o-1');
    expect(firstResult.status).toBe(OrderStatus.CANCELLED);
    expect(cancelSession).toHaveBeenCalledWith({
      providerSessionId: 'ps-active-1',
      referenceId: 'WS-PAY-ACTIVE-1',
      reason: 'Order cancelled by user: WS-20261206-INAL',
    });

    const secondResult = await serviceWithRegistry.cancelOrder('user-1', 'o-1');
    expect(secondResult.status).toBe(OrderStatus.CANCELLED);
    expect(cancelSession).toHaveBeenCalledTimes(2);
  });
});
