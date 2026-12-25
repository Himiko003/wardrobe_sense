import { jest } from '@jest/globals';
import { BadRequestException } from '@nestjs/common';

import type { PrismaService } from '../database/prisma.service.js';
import type { StorageService } from '../storage/storage.service.js';

import { OutfitsService } from './outfits.service.js';

describe('OutfitsService', () => {
  let service: OutfitsService;

  const mockPrisma = {
    wardrobeItem: {
      findMany: jest.fn(),
      update: jest.fn(),
    },
    outfit: {
      create: jest.fn(),
      findMany: jest.fn(),
      findFirst: jest.fn(),
      count: jest.fn(),
      update: jest.fn(),
      delete: jest.fn(),
    },
    outfitWearHistory: {
      create: jest.fn(),
    },
    wearHistory: {
      create: jest.fn(),
    },
    $transaction: jest.fn(),
  } as unknown as PrismaService;

  const mockStorage = {
    getPublicUrl: jest.fn((key: string) => `http://localhost:3000/uploads/${key}`),
  } as unknown as StorageService;

  beforeEach(() => {
    jest.clearAllMocks();
    service = new OutfitsService(mockPrisma, mockStorage);
  });

  describe('save', () => {
    it('throws BadRequestException if any item is not in user active wardrobe', async () => {
      (mockPrisma.wardrobeItem.findMany as any).mockResolvedValue([
        { id: 'item-1' },
      ]); // only 1 returned, but 2 requested

      await expect(
        service.save('user-1', {
          signature: 'item-1|item-2',
          items: [
            { itemId: 'item-1', slot: 'TOPS' as any },
            { itemId: 'item-2', slot: 'BOTTOMS' as any },
          ],
        }),
      ).rejects.toThrow(BadRequestException);
    });

    it('creates outfit when items are valid', async () => {
      (mockPrisma.wardrobeItem.findMany as any).mockResolvedValue([
        { id: 'item-1', category: 'TOPS' },
        { id: 'item-2', category: 'BOTTOMS' },
      ]);

      const createdOutfit = {
        id: 'outfit-1',
        name: 'My Cool Fit',
        signature: 'item-1|item-2',
        score: 95,
        items: [
          {
            slot: 'TOPS',
            wardrobeItem: {
              id: 'item-1',
              name: 'Shirt',
              status: 'ACTIVE',
              images: [{ objectKey: 'shirt.jpg' }],
            },
          },
          {
            slot: 'BOTTOMS',
            wardrobeItem: {
              id: 'item-2',
              name: 'Jeans',
              status: 'ACTIVE',
              images: [],
            },
          },
        ],
      };

      (mockPrisma.$transaction as any).mockImplementation(async (callback: any) => {
        const tx = {
          outfit: {
            findFirst: (jest.fn() as any).mockResolvedValue(null),
            create: (jest.fn() as any).mockResolvedValue(createdOutfit),
          },
        };
        return callback(tx);
      });

      const res = await service.save('user-1', {
        name: 'My Cool Fit',
        signature: 'item-1|item-2',
        score: 95,
        items: [
          { itemId: 'item-1', slot: 'TOPS' as any },
          { itemId: 'item-2', slot: 'BOTTOMS' as any },
        ],
      });

      expect(res.id).toBe('outfit-1');
      expect(res.items[0]!.imageUrl).toBe('http://localhost:3000/uploads/shirt.jpg');
      expect(res.items[1]!.imageUrl).toBeNull();
    });
  });

  describe('recordWear', () => {
    it('records wear for outfit and constituent items in transaction', async () => {
      (mockPrisma.outfit.findFirst as any).mockResolvedValue({
        id: 'outfit-1',
        name: 'Work Outfit',
        occasion: 'WORK',
        items: [
          {
            wardrobeItemId: 'item-1',
            slot: 'TOPS',
            wardrobeItem: { id: 'item-1', status: 'ACTIVE', lastWornAt: null },
          },
          {
            wardrobeItemId: 'item-2',
            slot: 'BOTTOMS',
            wardrobeItem: { id: 'item-2', status: 'ACTIVE', lastWornAt: null },
          },
        ],
      });

      (mockPrisma.$transaction as any).mockImplementation(async (callback: any) => {
        const tx = {
          outfitWearHistory: { create: jest.fn() },
          outfit: {
            update: jest.fn().mockResolvedValue({
              id: 'outfit-1',
              name: 'Work Outfit',
              wearCount: 1,
              items: [],
            }),
          },
          wardrobeItem: { update: jest.fn() },
          wearHistory: { create: jest.fn() },
        };
        return callback(tx);
      });

      const res = await service.recordWear('user-1', 'outfit-1', {
        notes: 'Wore to meeting',
      });

      expect(res.id).toBe('outfit-1');
      expect(mockPrisma.$transaction).toHaveBeenCalled();
    });
  });
});

