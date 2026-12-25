import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../database/prisma.service.js';

@Injectable()
export class WishlistService {
  constructor(private readonly prisma: PrismaService) {}

  async getUserWishlist(userId: string) {
    const items = await this.prisma.wishlistItem.findMany({
      where: {
        userId,
        product: { status: 'PUBLISHED' },
      },
      include: {
        product: {
          include: {
            brand: true,
            category: true,
            images: {
              where: { isPrimary: true },
              take: 1,
            },
            variants: {
              where: { isAvailable: true },
            },
          },
        },
      },
      orderBy: { createdAt: 'desc' },
    });

    return items.map((item) => ({
      id: item.id,
      productId: item.productId,
      addedAt: item.createdAt,
      product: {
        ...item.product,
        isWishlisted: true,
      },
    }));
  }

  async addToWishlist(userId: string, productId: string) {
    const product = await this.prisma.product.findFirst({
      where: { id: productId, status: 'PUBLISHED' },
    });

    if (!product) {
      throw new NotFoundException(`Product not found: ${productId}`);
    }

    const item = await this.prisma.wishlistItem.upsert({
      where: {
        userId_productId: {
          userId,
          productId,
        },
      },
      update: {},
      create: {
        userId,
        productId,
      },
    });

    return {
      success: true,
      wishlistItemId: item.id,
      productId,
    };
  }

  async removeFromWishlist(userId: string, productId: string) {
    await this.prisma.wishlistItem.deleteMany({
      where: {
        userId,
        productId,
      },
    });

    return {
      success: true,
      productId,
    };
  }

  async isWishlisted(userId: string, productId: string): Promise<boolean> {
    const count = await this.prisma.wishlistItem.count({
      where: {
        userId,
        productId,
      },
    });
    return count > 0;
  }
}

