import { jest } from '@jest/globals';

import {
  WardrobeCategory,
  WardrobeItemStatus,
} from '../generated/prisma/enums.js';
import type { PrismaService } from '../database/prisma.service.js';
import type { StorageService } from '../storage/storage.service.js';
import type { AuthenticatedRequest } from '../auth/security/access-token.guard.js';

import { WardrobeController } from './wardrobe.controller.js';
import { WardrobeService } from './wardrobe.service.js';

describe('Wardrobe Analytics (Phase 10)', () => {
  const prisma = {
    wardrobeItem: {
      findMany: jest.fn<(...args: unknown[]) => Promise<unknown[]>>(),
    },
  };

  const storageService = {
    getPublicUrl: jest.fn((key: string) => `https://cdn.local/${key}`),
  } as unknown as StorageService;

  let service: WardrobeService;
  let controller: WardrobeController;

  beforeEach(() => {
    jest.clearAllMocks();
    service = new WardrobeService(
      prisma as unknown as PrismaService,
      storageService,
    );
    controller = new WardrobeController(service);
  });

  it('returns zeroed analytics summary for an empty wardrobe', async () => {
    prisma.wardrobeItem.findMany.mockResolvedValue([]);

    const result = await service.getAnalytics('user-empty');

    expect(prisma.wardrobeItem.findMany).toHaveBeenCalledWith(
      expect.objectContaining({
        where: {
          userId: 'user-empty',
          status: WardrobeItemStatus.ACTIVE,
        },
      }),
    );
    expect(result).toEqual({
      totalItems: 0,
      wornItemsCount: 0,
      unusedItemsCount: 0,
      utilizationPercent: 0,
      totalEstimatedValue: 0,
      valuedItemsCount: 0,
      averageCostPerWear: null,
      trackedCpwItemsCount: 0,
      currency: 'IDR',
      categoryDistribution: [],
      colorDistribution: [],
      unusedItems: [],
      bestCpwItems: [],
      needsMoreWearItems: [],
    });
  });

  it('computes utilization, value, average CPW, distributions, unused items, and CPW rankings accurately', async () => {
    prisma.wardrobeItem.findMany.mockResolvedValue([
      {
        id: 'item-1',
        name: 'White Oxford Shirt',
        category: WardrobeCategory.TOPS,
        primaryColor: 'white',
        wearCount: 10,
        purchasePrice: '300000',
        currency: 'IDR',
        lastWornAt: new Date('2026-12-10T00:00:00.000Z'),
        createdAt: new Date('2026-10-01T00:00:00.000Z'),
        images: [{ objectKey: 'wardrobe/u1/shirt.jpg' }],
      },
      {
        id: 'item-2',
        name: 'Navy Wool Coat',
        category: WardrobeCategory.OUTERWEAR,
        primaryColor: 'Navy',
        wearCount: 0,
        purchasePrice: '1500000',
        currency: 'IDR',
        lastWornAt: null,
        createdAt: new Date('2026-09-01T00:00:00.000Z'),
        images: [],
      },
      {
        id: 'item-3',
        name: 'Black Linen Tee',
        category: WardrobeCategory.TOPS,
        primaryColor: 'black',
        wearCount: 2,
        purchasePrice: '200000',
        currency: 'IDR',
        lastWornAt: new Date('2026-12-05T00:00:00.000Z'),
        createdAt: new Date('2026-11-01T00:00:00.000Z'),
        images: [],
      },
      {
        id: 'item-4',
        name: 'Gift Scarf',
        category: WardrobeCategory.ACCESSORIES,
        primaryColor: 'white',
        wearCount: 0,
        purchasePrice: null,
        currency: 'IDR',
        lastWornAt: null,
        createdAt: new Date('2026-10-15T00:00:00.000Z'),
        images: [],
      },
    ]);

    const result = await service.getAnalytics('user-a');

    expect(result.totalItems).toBe(4);
    expect(result.wornItemsCount).toBe(2);
    expect(result.unusedItemsCount).toBe(2);
    expect(result.utilizationPercent).toBe(50);

    // Value: 300k + 1500k + 200k = 2,000,000 (3 valued items)
    expect(result.totalEstimatedValue).toBe(2000000);
    expect(result.valuedItemsCount).toBe(3);

    // Average CPW: (300k/10 + 200k/2) / 2 = (30k + 100k) / 2 = 65,000
    expect(result.trackedCpwItemsCount).toBe(2);
    expect(result.averageCostPerWear).toBe(65000);

    // Category distribution sorted desc
    expect(result.categoryDistribution).toEqual([
      { label: 'TOPS', count: 2, percentage: 50 },
      { label: 'ACCESSORIES', count: 1, percentage: 25 },
      { label: 'OUTERWEAR', count: 1, percentage: 25 },
    ]);

    // Color distribution normalized and sorted desc
    expect(result.colorDistribution).toEqual([
      { label: 'White', count: 2, percentage: 50 },
      { label: 'Black', count: 1, percentage: 25 },
      { label: 'Navy', count: 1, percentage: 25 },
    ]);

    // Unused items sorted oldest first
    expect(result.unusedItems.map((i) => i.id)).toEqual(['item-2', 'item-4']);

    // Best CPW sorted lowest first
    expect(result.bestCpwItems.map((i) => i.id)).toEqual(['item-1', 'item-3']);
    expect(result.bestCpwItems[0].costPerWear).toBe(30000);
    expect(result.bestCpwItems[0].imageUrl).toBe('https://cdn.local/wardrobe/u1/shirt.jpg');

    // Needs more wear sorted highest cost burden first (unworn 1.5M coat > 100k CPW tee > 30k CPW shirt)
    expect(result.needsMoreWearItems.map((i) => i.id)).toEqual([
      'item-2',
      'item-3',
      'item-1',
    ]);
  });

  it('controller delegates analytics query using authenticated userId', async () => {
    prisma.wardrobeItem.findMany.mockResolvedValue([]);
    const req = {
      auth: { userId: 'user-isolated-99' },
    } as AuthenticatedRequest;

    await controller.getAnalytics(req);

    expect(prisma.wardrobeItem.findMany).toHaveBeenCalledWith(
      expect.objectContaining({
        where: {
          userId: 'user-isolated-99',
          status: WardrobeItemStatus.ACTIVE,
        },
      }),
    );
  });
});
