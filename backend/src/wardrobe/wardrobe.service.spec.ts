import { jest } from '@jest/globals';

import {
  BadRequestException,
  NotFoundException,
} from '@nestjs/common';

import {
  WardrobeCategory,
  WardrobeItemStatus,
  WardrobeOccasion,
  WardrobePattern,
  WardrobeStyle,
} from '../generated/prisma/enums.js';

import { PrismaService } from '../database/prisma.service.js';
import type { StorageService } from '../storage/storage.service.js';

import { CreateWardrobeItemDto } from './dto/create-wardrobe-item.dto.js';
import { RecordWearDto } from './dto/record-wear.dto.js';
import { UpdateWardrobeItemDto } from './dto/update-wardrobe-item.dto.js';
import { WardrobeQueryDto } from './dto/wardrobe-query.dto.js';
import { WardrobeService } from './wardrobe.service.js';

describe('WardrobeService', () => {
  let service: WardrobeService;

  const prisma = {
    wardrobeItem: {
      create: jest.fn(),
      findMany: jest.fn(),
      findFirst: jest.fn(),
      count: jest.fn(),
      update: jest.fn(),
      updateMany: jest.fn(),
    },
    wearHistory: {
      findMany: jest.fn(),
    },
    $transaction: jest.fn(),
  } as unknown as PrismaService;

  const storageService = {
    getPublicUrl: jest.fn((key: string) => `http://localhost:3000/uploads/${key}`),
    storeFile: jest.fn(),
    deleteFile: jest.fn(),
  } as unknown as StorageService;

  beforeEach(() => {
    jest.clearAllMocks();
    service = new WardrobeService(prisma, storageService);
  });

  it('creates an item for the authenticated user and normalizes text', async () => {
    prisma.wardrobeItem.create = jest.fn().mockResolvedValue({
      id: 'item-1',
      userId: 'user-a',
      name: 'Oversized Black T-Shirt',
      category: WardrobeCategory.TOPS,
      subcategory: 'T-shirt',
      primaryColor: 'black',
      secondaryColor: null,
      pattern: WardrobePattern.SOLID,
      material: 'cotton',
      style: WardrobeStyle.CASUAL,
      formality: 2,
      seasons: [],
      occasions: [WardrobeOccasion.CAMPUS],
      size: 'L',
      brand: 'Example',
      purchasePrice: null,
      currency: 'IDR',
      purchaseDate: null,
      isFavorite: false,
      status: WardrobeItemStatus.ACTIVE,
      wearCount: 0,
      lastWornAt: null,
      notes: null,
    });

    const input: CreateWardrobeItemDto = {
      name: '  Oversized Black T-Shirt  ',
      category: WardrobeCategory.TOPS,
      subcategory: ' T-shirt ',
      primaryColor: ' black ',
      material: ' cotton ',
      style: WardrobeStyle.CASUAL,
      formality: 2,
      occasions: [WardrobeOccasion.CAMPUS],
      size: ' L ',
      brand: ' Example ',
    };

    const result = await service.create('user-a', input);

    expect(prisma.wardrobeItem.create).toHaveBeenCalledWith({
      data: expect.objectContaining({
        userId: 'user-a',
        name: 'Oversized Black T-Shirt',
        subcategory: 'T-shirt',
        primaryColor: 'black',
        material: 'cotton',
        size: 'L',
        brand: 'Example',
      }),
    });

    expect(result).toEqual(
      expect.objectContaining({
        id: 'item-1',
        userId: 'user-a',
      }),
    );
  });

  it('lists only the authenticated user wardrobe with pagination', async () => {
    const items = [
      {
        id: 'item-1',
        userId: 'user-a',
        purchasePrice: null,
      },
    ];

    prisma.wardrobeItem.findMany = jest
      .fn()
      .mockResolvedValue(items);

    prisma.wardrobeItem.count = jest
      .fn()
      .mockResolvedValue(7);

    prisma.$transaction = jest
      .fn()
      .mockResolvedValue([items, 7]);

    const query: WardrobeQueryDto = {
      page: 2,
      limit: 3,
      sortBy: 'createdAt',
      sortOrder: 'desc',
    };

    const result = await service.findMany('user-a', query);

    expect(prisma.wardrobeItem.findMany).toHaveBeenCalledWith({
      include: {
        images: {
          orderBy: {
            sortOrder: 'asc',
          },
        },
      },
      where: {
        userId: 'user-a',
        status: {
          not: WardrobeItemStatus.ARCHIVED,
        },
      },
      skip: 3,
      take: 3,
      orderBy: {
        createdAt: 'desc',
      },
    });

    expect(prisma.wardrobeItem.count).toHaveBeenCalledWith({
      where: {
        userId: 'user-a',
        status: {
          not: WardrobeItemStatus.ARCHIVED,
        },
      },
    });

    expect(result).toEqual({
      items: [
        {
          id: 'item-1',
          userId: 'user-a',
          purchasePrice: null,
        },
      ],
      page: 2,
      limit: 3,
      total: 7,
      totalPages: 3,
    });
  });

  it('never returns another user item', async () => {
    prisma.wardrobeItem.findFirst = jest.fn().mockResolvedValue(null);

    await expect(
      service.findOne('user-a', 'item-b'),
    ).rejects.toThrow(
      new NotFoundException('Wardrobe item not found.'),
    );

    expect(prisma.wardrobeItem.findFirst).toHaveBeenCalledWith({
      where: {
        id: 'item-b',
        userId: 'user-a',
      },
      include: {
        images: {
          orderBy: [
            { isPrimary: 'desc' },
            { sortOrder: 'asc' },
          ],
        },
        wearHistory: {
          orderBy: {
            wornAt: 'desc',
          },
          take: 20,
        },
      },
    });
  });

  it('updates only the owned item', async () => {
    prisma.wardrobeItem.findFirst = jest.fn().mockResolvedValue({
      id: 'item-1',
      userId: 'user-a',
    });

    prisma.wardrobeItem.update = jest.fn().mockResolvedValue({
      id: 'item-1',
      userId: 'user-a',
      purchasePrice: null,
      name: 'Updated Name',
    });

    const input = Object.assign(
      new UpdateWardrobeItemDto(),
      {
        name: '  Updated Name  ',
        isFavorite: true,
        brand: null,
      },
    );

    const result = await service.update(
      'user-a',
      'item-1',
      input,
    );

    expect(prisma.wardrobeItem.update).toHaveBeenCalledWith({
      where: {
        id: 'item-1',
      },
      data: {
        name: 'Updated Name',
        isFavorite: true,
        brand: null,
      },
      include: {
        images: {
          orderBy: [{ isPrimary: 'desc' }, { sortOrder: 'asc' }],
        },
      },
    });

    expect(result).toEqual(
      expect.objectContaining({
        id: 'item-1',
        name: 'Updated Name',
      }),
    );
  });

  it('archives an owned item instead of deleting it', async () => {
    prisma.wardrobeItem.updateMany = jest
      .fn()
      .mockResolvedValue({ count: 1 });

    await expect(
      service.archive('user-a', 'item-1'),
    ).resolves.toBeUndefined();

    expect(prisma.wardrobeItem.updateMany).toHaveBeenCalledWith({
      where: {
        id: 'item-1',
        userId: 'user-a',
        status: {
          not: WardrobeItemStatus.ARCHIVED,
        },
      },
      data: {
        status: WardrobeItemStatus.ARCHIVED,
        archivedAt: expect.any(Date),
      },
    });
  });

  it('restores an archived owned item', async () => {
    prisma.wardrobeItem.updateMany = jest
      .fn()
      .mockResolvedValue({ count: 1 });

    prisma.wardrobeItem.findFirst = jest.fn().mockResolvedValue({
      id: 'item-1',
      userId: 'user-a',
      purchasePrice: null,
      status: WardrobeItemStatus.ACTIVE,
    });

    const result = await service.restore(
      'user-a',
      'item-1',
    );

    expect(prisma.wardrobeItem.updateMany).toHaveBeenCalledWith({
      where: {
        id: 'item-1',
        userId: 'user-a',
        status: WardrobeItemStatus.ARCHIVED,
      },
      data: {
        status: WardrobeItemStatus.ACTIVE,
        archivedAt: null,
      },
    });

    expect(result).toEqual(
      expect.objectContaining({
        id: 'item-1',
        userId: 'user-a',
      }),
    );
  });

  it('rejects wear events in the future', async () => {
    prisma.wardrobeItem.findFirst = jest.fn().mockResolvedValue({
      id: 'item-1',
      userId: 'user-a',
      status: WardrobeItemStatus.ACTIVE,
    });

    const input: RecordWearDto = {
      wornAt: new Date(Date.now() + 60_000).toISOString(),
      occasion: WardrobeOccasion.CAMPUS,
    };

    await expect(
      service.recordWear(
        'user-a',
        'item-1',
        input,
      ),
    ).rejects.toThrow(
      new BadRequestException(
        'wornAt cannot be in the future.',
      ),
    );

    expect(prisma.$transaction).not.toHaveBeenCalled();
  });

  it('records wear and increments wearCount atomically', async () => {
    prisma.wardrobeItem.findFirst = jest.fn().mockResolvedValue({
      id: 'item-1',
      userId: 'user-a',
      status: WardrobeItemStatus.ACTIVE,
    });

    const wornAt = new Date('2026-09-28T10:00:00.000Z');

    const tx = {
      wearHistory: {
        create: jest.fn().mockResolvedValue({
          id: 'wear-1',
          wardrobeItemId: 'item-1',
          wornAt,
          occasion: WardrobeOccasion.CAMPUS,
          notes: null,
        }),
      },
      wardrobeItem: {
        findUnique: jest.fn().mockResolvedValue({
          lastWornAt: null,
        }),
        update: jest.fn().mockResolvedValue({
          id: 'item-1',
          userId: 'user-a',
          wearCount: 4,
          lastWornAt: wornAt,
          purchasePrice: null,
        }),
      },
    };

    prisma.$transaction = jest.fn(
      async (
        callback: (
          transaction: typeof tx,
        ) => Promise<unknown>,
      ) => callback(tx),
    );

    const result = await service.recordWear(
      'user-a',
      'item-1',
      {
        wornAt: wornAt.toISOString(),
        occasion: WardrobeOccasion.CAMPUS,
      },
    );

    expect(tx.wearHistory.create).toHaveBeenCalledWith({
      data: {
        wardrobeItemId: 'item-1',
        wornAt,
        occasion: WardrobeOccasion.CAMPUS,
        notes: undefined,
      },
    });

    expect(tx.wardrobeItem.update).toHaveBeenCalledWith({
      where: {
        id: 'item-1',
      },
      data: {
        wearCount: {
          increment: 1,
        },
        lastWornAt: wornAt,
      },
      include: {
        images: {
          orderBy: [{ isPrimary: 'desc' }, { sortOrder: 'asc' }],
        },
      },
    });

    expect(result).toEqual({
      wear: expect.objectContaining({
        id: 'wear-1',
      }),
      item: expect.objectContaining({
        id: 'item-1',
        wearCount: 4,
        lastWornAt: wornAt,
        purchasePrice: null,
      }),
    });
  });
});