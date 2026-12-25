import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';

import { PrismaService } from '../database/prisma.service.js';
import { StorageService } from '../storage/storage.service.js';

import { OutfitQueryDto } from './dto/outfit-query.dto.js';
import { RecordOutfitWearDto } from './dto/record-outfit-wear.dto.js';
import { SaveOutfitDto } from './dto/save-outfit.dto.js';

@Injectable()
export class OutfitsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly storageService: StorageService,
  ) {}

  async save(userId: string, input: SaveOutfitDto) {
    const itemIds = input.items.map((i) => i.itemId);
    const uniqueItemIds = Array.from(new Set(itemIds));

    if (uniqueItemIds.length !== itemIds.length) {
      throw new BadRequestException(
        'Duplicate wardrobe items are not allowed in an outfit.',
      );
    }

    const userItems = await this.prisma.wardrobeItem.findMany({
      where: {
        id: { in: uniqueItemIds },
        userId,
        status: 'ACTIVE',
      },
      select: { id: true, category: true },
    });

    if (userItems.length !== uniqueItemIds.length) {
      throw new BadRequestException(
        'One or more items do not exist in your active wardrobe.',
      );
    }

    const categoryById = new Map(userItems.map((u) => [u.id, u.category]));
    for (const slotItem of input.items) {
      const actualCategory = categoryById.get(slotItem.itemId);
      if (actualCategory && actualCategory !== slotItem.slot) {
        throw new BadRequestException(
          `Item slot ${slotItem.slot} does not match garment category ${actualCategory}.`,
        );
      }
    }

    const canonicalSignature = [...uniqueItemIds].sort().join('|');

    const outfit = await this.prisma.$transaction(async (tx) => {
      if (typeof tx.$executeRaw === 'function') {
        const lockKey = `outfit_save:${userId}:${canonicalSignature}`;
        await tx.$executeRaw`SELECT pg_advisory_xact_lock(hashtext(${lockKey}))`;
      }

      const duplicate = await tx.outfit.findFirst({
        where: {
          userId,
          signature: canonicalSignature,
        },
        select: { id: true },
      });

      if (duplicate) {
        throw new ConflictException(
          'This outfit combination has already been saved.',
        );
      }

      return tx.outfit.create({
        data: {
          userId,
          name: input.name?.trim() || null,
          signature: canonicalSignature,
          score: input.score,
          matchPercentages: input.matchPercentages as any,
          explanation: input.explanation,
          occasion: input.occasion,
          style: input.style,
          isFavorite: input.isFavorite ?? false,
          items: {
            create: input.items.map((item) => ({
              wardrobeItemId: item.itemId,
              slot: item.slot,
            })),
          },
        },
        include: {
          items: {
            include: {
              wardrobeItem: {
                include: {
                  images: {
                    where: { isPrimary: true },
                    take: 1,
                  },
                },
              },
            },
          },
        },
      });
    });

    return this.formatOutfit(outfit);
  }

  async findMany(userId: string, query: OutfitQueryDto) {
    const where: any = { userId };

    if (query.isFavorite !== undefined) {
      where.isFavorite = query.isFavorite;
    }
    if (query.occasion !== undefined) {
      where.occasion = query.occasion;
    }
    if (query.style !== undefined) {
      where.style = query.style;
    }

    const skip = (query.page - 1) * query.limit;

    const [total, outfits] = await Promise.all([
      this.prisma.outfit.count({ where }),
      this.prisma.outfit.findMany({
        where,
        skip,
        take: query.limit,
        orderBy: { [query.sortBy]: query.sortOrder },
        include: {
          items: {
            include: {
              wardrobeItem: {
                include: {
                  images: {
                    where: { isPrimary: true },
                    take: 1,
                  },
                },
              },
            },
          },
        },
      }),
    ]);

    return {
      items: outfits.map((o) => this.formatOutfit(o)),
      meta: {
        total,
        page: query.page,
        limit: query.limit,
        totalPages: Math.ceil(total / query.limit),
      },
    };
  }

  async findOne(userId: string, outfitId: string) {
    const outfit = await this.prisma.outfit.findFirst({
      where: { id: outfitId, userId },
      include: {
        items: {
          include: {
            wardrobeItem: {
              include: {
                images: {
                  where: { isPrimary: true },
                  take: 1,
                },
              },
            },
          },
        },
        wearHistory: {
          orderBy: { wornAt: 'desc' },
          take: 20,
        },
      },
    });

    if (!outfit) {
      throw new NotFoundException('Outfit not found.');
    }

    return this.formatOutfit(outfit);
  }

  async update(
    userId: string,
    outfitId: string,
    input: { name?: string; isFavorite?: boolean },
  ) {
    const existing = await this.prisma.outfit.findFirst({
      where: { id: outfitId, userId },
    });

    if (!existing) {
      throw new NotFoundException('Outfit not found.');
    }

    const updated = await this.prisma.outfit.update({
      where: { id: outfitId },
      data: {
        name: input.name !== undefined ? input.name.trim() || null : undefined,
        isFavorite: input.isFavorite,
      },
      include: {
        items: {
          include: {
            wardrobeItem: {
              include: {
                images: {
                  where: { isPrimary: true },
                  take: 1,
                },
              },
            },
          },
        },
      },
    });

    return this.formatOutfit(updated);
  }

  async delete(userId: string, outfitId: string) {
    const existing = await this.prisma.outfit.findFirst({
      where: { id: outfitId, userId },
    });

    if (!existing) {
      throw new NotFoundException('Outfit not found.');
    }

    await this.prisma.outfit.delete({
      where: { id: outfitId },
    });
  }

  async recordWear(
    userId: string,
    outfitId: string,
    input: RecordOutfitWearDto,
  ) {
    const outfit = await this.prisma.outfit.findFirst({
      where: { id: outfitId, userId },
      include: {
        items: {
          include: {
            wardrobeItem: {
              select: {
                id: true,
                status: true,
                lastWornAt: true,
              },
            },
          },
        },
      },
    });

    if (!outfit) {
      throw new NotFoundException('Outfit not found.');
    }

    const wornAt = input.wornAt ? new Date(input.wornAt) : new Date();
    if (wornAt.getTime() > Date.now()) {
      throw new BadRequestException('wornAt cannot be in the future.');
    }

    const hasInactiveItem = outfit.items.some(
      (item) => !item.wardrobeItem || item.wardrobeItem.status !== 'ACTIVE',
    );
    if (hasInactiveItem) {
      throw new BadRequestException(
        'Cannot record wear because one or more garments in this outfit are archived or unavailable.',
      );
    }

    const occasion = input.occasion ?? outfit.occasion;

    return this.prisma.$transaction(async (tx) => {
      // 1. Record wear for the outfit
      await tx.outfitWearHistory.create({
        data: {
          outfitId,
          userId,
          wornAt,
          occasion,
          notes: input.notes,
        },
      });

      const nextOutfitLastWornAt =
        !outfit.lastWornAt || wornAt.getTime() > outfit.lastWornAt.getTime()
          ? wornAt
          : outfit.lastWornAt;

      // 2. Update outfit wear stats
      const updatedOutfit = await tx.outfit.update({
        where: { id: outfitId },
        data: {
          wearCount: { increment: 1 },
          lastWornAt: nextOutfitLastWornAt,
        },
        include: {
          items: {
            include: {
              wardrobeItem: {
                include: {
                  images: {
                    where: { isPrimary: true },
                    take: 1,
                  },
                },
              },
            },
          },
        },
      });

      // 3. Update each constituent wardrobe item's wear stats & wear history
      for (const item of outfit.items) {
        const currentLast = item.wardrobeItem?.lastWornAt;
        const nextItemLastWornAt =
          !currentLast || wornAt.getTime() > currentLast.getTime()
            ? wornAt
            : currentLast;

        await tx.wardrobeItem.update({
          where: { id: item.wardrobeItemId },
          data: {
            wearCount: { increment: 1 },
            lastWornAt: nextItemLastWornAt,
          },
        });

        await tx.wearHistory.create({
          data: {
            wardrobeItemId: item.wardrobeItemId,
            wornAt,
            occasion,
            notes: input.notes
              ? `Worn with outfit: ${outfit.name ?? 'Saved Outfit'}. ${input.notes}`
              : `Worn with outfit: ${outfit.name ?? 'Saved Outfit'}`,
          },
        });
      }

      return this.formatOutfit(updatedOutfit);
    });
  }

  private formatOutfit(outfit: any) {
    return {
      id: outfit.id,
      name: outfit.name,
      signature: outfit.signature,
      score: outfit.score,
      matchPercentages: outfit.matchPercentages,
      explanation: outfit.explanation,
      occasion: outfit.occasion,
      style: outfit.style,
      isFavorite: outfit.isFavorite,
      wearCount: outfit.wearCount,
      lastWornAt: outfit.lastWornAt,
      createdAt: outfit.createdAt,
      updatedAt: outfit.updatedAt,
      wearHistory: outfit.wearHistory,
      items: outfit.items.map((oi: any) => {
        const item = oi.wardrobeItem;
        const primaryImage = item?.images?.[0];

        return {
          id: item.id,
          slot: oi.slot,
          name: item.name,
          category: item.category,
          subcategory: item.subcategory,
          primaryColor: item.primaryColor,
          secondaryColor: item.secondaryColor,
          pattern: item.pattern,
          material: item.material,
          style: item.style,
          formality: item.formality,
          isFavorite: item.isFavorite,
          status: item.status ?? 'ACTIVE',
          wearCount: item.wearCount,
          lastWornAt: item.lastWornAt,
          archivedAt: item.archivedAt ?? null,
          imageUrl: primaryImage
            ? this.storageService.getPublicUrl(primaryImage.objectKey)
            : null,
        };
      }),
    };
  }
}

