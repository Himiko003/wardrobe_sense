import { jest } from '@jest/globals';
import { CartService } from './cart.service.js';
import { BadRequestException } from '@nestjs/common';

describe('CartService', () => {
  let service: CartService;
  let mockPrisma: any;

  beforeEach(() => {
    mockPrisma = {
      cart: {
        findUnique: jest.fn(),
        upsert: jest.fn(),
      },
      cartItem: {
        findFirst: jest.fn(),
        findUnique: jest.fn(),
        create: jest.fn(),
        update: jest.fn(),
        delete: jest.fn(),
        deleteMany: jest.fn(),
      },
      productVariant: {
        findFirst: jest.fn(),
      },
    };

    service = new CartService(mockPrisma);
  });

  it('getCart returns empty cart structure when no cart exists', async () => {
    mockPrisma.cart.findUnique.mockResolvedValue(null);

    const result = await service.getCart('user-1');

    expect(result.items).toEqual([]);
    expect(result.subtotal).toBe(0);
    expect(result.totalItems).toBe(0);
  });

  it('getCart calculates authoritative line items and subtotal', async () => {
    mockPrisma.cart.findUnique.mockResolvedValue({
      id: 'cart-1',
      userId: 'user-1',
      items: [
        {
          id: 'item-1',
          productId: 'p-1',
          variantId: 'v-1',
          quantity: 2,
          createdAt: new Date(),
          product: {
            name: 'Minimal White Sneakers',
            slug: 'minimal-white-sneakers',
            price: '899000.00',
            brand: { name: 'Atelier Sense' },
            category: { name: 'Footwear' },
            images: [{ imageUrl: 'https://cdn.example.com/sneakers.jpg' }],
          },
          variant: {
            sku: 'MWS-42',
            size: '42',
            color: 'White',
            priceOverride: null,
            inventoryQuantity: 10,
            reservedQuantity: 2,
            isAvailable: true,
          },
        },
      ],
    });

    const result = await service.getCart('user-1');

    expect(result.totalItems).toBe(2);
    expect(result.subtotal).toBe(1798000);
    expect(result.items[0].availableStock).toBe(8);
  });

  it('addItem throws BadRequestException when quantity exceeds available stock', async () => {
    mockPrisma.cart.upsert.mockResolvedValue({ id: 'cart-1', userId: 'user-1' });
    mockPrisma.productVariant.findFirst.mockResolvedValue({
      id: 'v-1',
      productId: 'p-1',
      isAvailable: true,
      inventoryQuantity: 5,
      reservedQuantity: 3, // only 2 available
      product: { name: 'Cap', status: 'PUBLISHED' },
    });
    mockPrisma.cartItem.findUnique.mockResolvedValue(null);

    await expect(
      service.addItem('user-1', {
        productId: 'p-1',
        variantId: 'v-1',
        quantity: 3, // exceeds 2 available
      }),
    ).rejects.toThrow(BadRequestException);
  });
});
