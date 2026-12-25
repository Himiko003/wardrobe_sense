import { jest } from '@jest/globals';
import { CheckoutService } from './checkout.service.js';
import { ShippingQuoteService } from './services/shipping-quote.service.js';
import { BadRequestException } from '@nestjs/common';

describe('CheckoutService', () => {
  let service: CheckoutService;
  let mockPrisma: any;
  let shippingQuoteService: ShippingQuoteService;

  beforeEach(() => {
    mockPrisma = {
      userAddress: {
        findFirst: jest.fn(),
      },
      cart: {
        findUnique: jest.fn(),
      },
      productVariant: {
        findUnique: jest.fn(),
        update: jest.fn(),
      },
      order: {
        create: jest.fn(),
      },
      inventoryMovement: {
        create: jest.fn(),
      },
      cartItem: {
        deleteMany: jest.fn(),
      },
      $transaction: jest.fn(async (cb) => cb(mockPrisma)),
    };

    shippingQuoteService = new ShippingQuoteService();
    service = new CheckoutService(mockPrisma, shippingQuoteService);
  });

  it('createOrder creates order, reserves inventory, and clears cart', async () => {
    mockPrisma.userAddress.findFirst.mockResolvedValue({
      id: 'addr-1',
      recipientName: 'Febriyan',
      phoneNumber: '08123456789',
      streetAddress: 'Jl. Sudirman 10',
      city: 'Jakarta',
      province: 'DKI Jakarta',
      postalCode: '10220',
      country: 'ID',
    });

    mockPrisma.cart.findUnique.mockResolvedValue({
      id: 'cart-1',
      items: [
        {
          id: 'item-1',
          productId: 'p-1',
          variantId: 'v-1',
          quantity: 1,
          product: {
            id: 'p-1',
            name: 'Cream Overshirt',
            slug: 'cream-overshirt',
            status: 'PUBLISHED',
            price: '550000.00',
            images: [{ imageUrl: 'https://cdn.example.com/overshirt.jpg' }],
          },
          variant: {
            sku: 'CO-M',
            size: 'M',
            color: 'Cream',
            priceOverride: null,
            inventoryQuantity: 5,
            reservedQuantity: 0,
            isAvailable: true,
          },
        },
      ],
    });

    mockPrisma.productVariant.findUnique.mockResolvedValue({
      id: 'v-1',
      sku: 'CO-M',
      size: 'M',
      color: 'Cream',
      priceOverride: null,
      inventoryQuantity: 5,
      reservedQuantity: 0,
      isAvailable: true,
    });

    mockPrisma.order.create.mockResolvedValue({
      id: 'order-1',
      orderNumber: 'WS-20261008-TEST',
      status: 'PENDING_PAYMENT',
      subtotal: 550000,
      shippingFee: 12000,
      totalAmount: 562000,
      items: [{ id: 'oi-1' }],
    });

    const result = await service.createOrder('user-1', {
      addressId: 'addr-1',
      courierCode: 'JNE',
      serviceCode: 'REG',
      quoteId: 'quote-1',
    });

    expect(result.orderNumber).toBe('WS-20261008-TEST');
    expect(mockPrisma.productVariant.update).toHaveBeenCalledWith({
      where: { id: 'v-1' },
      data: { reservedQuantity: { increment: 1 } },
    });
    expect(mockPrisma.inventoryMovement.create).toHaveBeenCalled();
    expect(mockPrisma.cartItem.deleteMany).toHaveBeenCalledWith({
      where: { cartId: 'cart-1' },
    });
  });

  it('createOrder rejects if cart is empty', async () => {
    mockPrisma.userAddress.findFirst.mockResolvedValue({
      id: 'addr-1',
      city: 'Jakarta',
    });
    mockPrisma.cart.findUnique.mockResolvedValue({
      id: 'cart-1',
      items: [],
    });

    await expect(
      service.createOrder('user-1', {
        addressId: 'addr-1',
        courierCode: 'JNE',
        serviceCode: 'REG',
        quoteId: 'quote-1',
      }),
    ).rejects.toThrow(BadRequestException);
  });
});
