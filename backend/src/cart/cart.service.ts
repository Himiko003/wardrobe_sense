import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { PrismaService } from '../database/prisma.service.js';
import type { AddCartItemDto } from './dto/add-cart-item.dto.js';
import type { UpdateCartItemDto } from './dto/update-cart-item.dto.js';

@Injectable()
export class CartService {
  constructor(private readonly prisma: PrismaService) {}

  private async getOrCreateCart(userId: string) {
    return this.prisma.cart.upsert({
      where: { userId },
      update: {},
      create: { userId },
      include: {
        items: true,
      },
    });
  }

  async getCart(userId: string) {
    const cart = await this.prisma.cart.findUnique({
      where: { userId },
      include: {
        items: {
          include: {
            product: {
              include: {
                brand: true,
                category: true,
                images: {
                  where: { isPrimary: true },
                  take: 1,
                },
              },
            },
            variant: true,
          },
          orderBy: { createdAt: 'desc' },
        },
      },
    });

    if (!cart) {
      return {
        id: null,
        userId,
        items: [],
        totalItems: 0,
        subtotal: 0,
        currency: 'IDR',
      };
    }

    let subtotal = 0;
    let totalItems = 0;

    const formattedItems = cart.items.map((item) => {
      const unitPrice = Number(
        item.variant.priceOverride ?? item.product.price,
      );
      const lineTotal = unitPrice * item.quantity;
      const availableStock = Math.max(
        0,
        item.variant.inventoryQuantity - item.variant.reservedQuantity,
      );

      subtotal += lineTotal;
      totalItems += item.quantity;

      const primaryImage =
        item.product.images[0]?.imageUrl ?? null;

      return {
        id: item.id,
        productId: item.productId,
        productName: item.product.name,
        productSlug: item.product.slug,
        brandName: item.product.brand.name,
        categoryName: item.product.category.name,
        imageUrl: primaryImage,
        variantId: item.variantId,
        sku: item.variant.sku,
        size: item.variant.size,
        color: item.variant.color,
        unitPrice,
        quantity: item.quantity,
        lineTotal,
        availableStock,
        isAvailable:
          item.product.status === 'PUBLISHED' &&
          item.variant.isAvailable &&
          availableStock > 0,
        createdAt: item.createdAt,
      };
    });

    return {
      id: cart.id,
      userId: cart.userId,
      items: formattedItems,
      totalItems,
      subtotal,
      currency: 'IDR',
    };
  }

  async addItem(userId: string, dto: AddCartItemDto) {
    const cart = await this.getOrCreateCart(userId);

    const variant = await this.prisma.productVariant.findFirst({
      where: {
        id: dto.variantId,
        productId: dto.productId,
      },
      include: {
        product: true,
      },
    });

    if (!variant) {
      throw new NotFoundException('Selected product variant was not found.');
    }

    if (variant.product.status !== 'PUBLISHED') {
      throw new NotFoundException('This product is not available for purchase.');
    }

    if (!variant.isAvailable) {
      throw new BadRequestException('This product variant is currently unavailable.');
    }

    const runInTx =
      typeof (this.prisma as unknown as { $transaction?: unknown })
        .$transaction === 'function'
        ? <T>(fn: (tx: PrismaService) => Promise<T>) =>
            this.prisma.$transaction(fn as never)
        : <T>(fn: (tx: PrismaService) => Promise<T>) => fn(this.prisma);

    await runInTx(async (tx) => {
      const queryRawFn = (tx as unknown as { $queryRaw?: unknown }).$queryRaw;
      if (typeof queryRawFn === 'function') {
        await tx.$queryRaw`
          SELECT id FROM "Cart" WHERE id = ${cart.id}::uuid FOR UPDATE
        `;
      }

      const freshVariant = await tx.productVariant.findFirst({
        where: {
          id: dto.variantId,
          productId: dto.productId,
        },
        include: {
          product: true,
        },
      });

      if (!freshVariant) {
        throw new NotFoundException('Selected product variant was not found.');
      }

      if (freshVariant.product.status !== 'PUBLISHED') {
        throw new NotFoundException('This product is not available for purchase.');
      }

      if (!freshVariant.isAvailable) {
        throw new BadRequestException('This product variant is currently unavailable.');
      }

      const freshAvailableStock =
        freshVariant.inventoryQuantity - freshVariant.reservedQuantity;

      const existingItem = await tx.cartItem.findUnique({
        where: {
          cartId_variantId: {
            cartId: cart.id,
            variantId: dto.variantId,
          },
        },
      });

      const targetQuantity = (existingItem?.quantity ?? 0) + dto.quantity;

      if (targetQuantity > freshAvailableStock) {
        throw new BadRequestException(
          `Insufficient stock. Only ${freshAvailableStock} item(s) available in stock.`,
        );
      }

      if (existingItem) {
        await tx.cartItem.update({
          where: { id: existingItem.id },
          data: { quantity: targetQuantity },
        });
      } else {
        await tx.cartItem.create({
          data: {
            cartId: cart.id,
            productId: dto.productId,
            variantId: dto.variantId,
            quantity: dto.quantity,
          },
        });
      }
    });

    return this.getCart(userId);
  }

  async updateItem(userId: string, cartItemId: string, dto: UpdateCartItemDto) {
    const item = await this.prisma.cartItem.findFirst({
      where: {
        id: cartItemId,
        cart: { userId },
      },
      include: {
        product: true,
        variant: true,
      },
    });

    if (!item) {
      throw new NotFoundException(`Cart item not found: ${cartItemId}`);
    }

    if (dto.quantity <= 0) {
      await this.prisma.cartItem.delete({
        where: { id: cartItemId },
      });
      return this.getCart(userId);
    }

    if (item.product.status !== 'PUBLISHED') {
      throw new BadRequestException(
        `Product "${item.product.name}" is no longer available for purchase.`,
      );
    }

    if (!item.variant.isAvailable) {
      throw new BadRequestException(
        `Selected variant (${item.variant.size}) is currently unavailable.`,
      );
    }

    const availableStock =
      item.variant.inventoryQuantity - item.variant.reservedQuantity;

    if (dto.quantity > availableStock) {
      throw new BadRequestException(
        `Insufficient stock. Only ${availableStock} item(s) available.`,
      );
    }

    await this.prisma.cartItem.update({
      where: { id: cartItemId },
      data: { quantity: dto.quantity },
    });

    return this.getCart(userId);
  }

  async removeItem(userId: string, cartItemId: string) {
    const item = await this.prisma.cartItem.findFirst({
      where: {
        id: cartItemId,
        cart: { userId },
      },
    });

    if (!item) {
      throw new NotFoundException(`Cart item not found: ${cartItemId}`);
    }

    await this.prisma.cartItem.delete({
      where: { id: cartItemId },
    });

    return this.getCart(userId);
  }

  async clearCart(userId: string) {
    const cart = await this.prisma.cart.findUnique({
      where: { userId },
    });

    if (cart) {
      await this.prisma.cartItem.deleteMany({
        where: { cartId: cart.id },
      });
    }

    return this.getCart(userId);
  }

  async validateCart(userId: string) {
    const cart = await this.prisma.cart.findUnique({
      where: { userId },
      include: {
        items: {
          include: {
            variant: {
              include: {
                product: true,
              },
            },
          },
        },
      },
    });

    if (!cart || cart.items.length === 0) {
      return {
        isValid: false,
        error: 'Your cart is empty.',
        issues: [],
      };
    }

    const issues: { cartItemId: string; reason: string }[] = [];

    for (const item of cart.items) {
      if (item.variant.product.status !== 'PUBLISHED' || !item.variant.isAvailable) {
        issues.push({
          cartItemId: item.id,
          reason: `${item.variant.product.name} (${item.variant.size}) is no longer available.`,
        });
        continue;
      }

      const availableStock =
        item.variant.inventoryQuantity - item.variant.reservedQuantity;

      if (item.quantity > availableStock) {
        issues.push({
          cartItemId: item.id,
          reason: `Insufficient stock for ${item.variant.product.name}. Requested ${item.quantity}, but only ${availableStock} remaining.`,
        });
      }
    }

    return {
      isValid: issues.length === 0,
      issues,
    };
  }
}

