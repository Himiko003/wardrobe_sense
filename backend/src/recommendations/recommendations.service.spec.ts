import { jest } from '@jest/globals';
import { NotFoundException } from '@nestjs/common';

import type { PrismaService } from '../database/prisma.service.js';
import type { StorageService } from '../storage/storage.service.js';

import { GenerateOutfitsDto } from './dto/generate-outfits.dto.js';
import { RecommendationsService } from './recommendations.service.js';

describe('RecommendationsService', () => {
  let service: RecommendationsService;

  const mockPrisma = {
    wardrobeItem: {
      findMany: jest.fn(),
    },
  } as unknown as PrismaService;

  const mockStorage = {
    getPublicUrl: jest.fn((key: string) => `http://localhost:3000/uploads/${key}`),
  } as unknown as StorageService;

  beforeEach(() => {
    jest.clearAllMocks();
    service = new RecommendationsService(mockPrisma, mockStorage);
  });

  describe('getWardrobeGaps', () => {
    it('queries active items for the specific user and returns gap report', async () => {
      (mockPrisma.wardrobeItem.findMany as any).mockResolvedValue([
        {
          id: 'item-1',
          name: 'Black T-Shirt',
          category: 'TOPS',
          subcategory: 'T-shirt',
          primaryColor: 'black',
          secondaryColor: null,
          pattern: 'SOLID',
          material: 'Cotton',
          style: 'CASUAL',
          formality: 1,
          seasons: ['SUMMER'],
          occasions: ['CASUAL'],
          isFavorite: false,
          wearCount: 2,
          lastWornAt: null,
        },
      ]);

      const report = await service.getWardrobeGaps('user-123');

      expect(mockPrisma.wardrobeItem.findMany).toHaveBeenCalledWith({
        where: { userId: 'user-123', status: 'ACTIVE' },
        select: expect.any(Object),
      });

      expect(report.totalItems).toBe(1);
      expect(report.gaps.length).toBeGreaterThan(0);
    });
  });

  describe('generateOutfits', () => {
    const items = [
      {
        id: 'top-1',
        name: 'White Shirt',
        category: 'TOPS',
        subcategory: 'Shirt',
        primaryColor: 'white',
        secondaryColor: null,
        pattern: 'SOLID',
        material: 'Cotton',
        style: 'SMART_CASUAL',
        formality: 3,
        seasons: ['SPRING', 'SUMMER'],
        occasions: ['WORK'],
        isFavorite: false,
        wearCount: 0,
        lastWornAt: null,
        images: [{ objectKey: 'shirt.jpg' }],
      },
      {
        id: 'bot-1',
        name: 'Navy Chinos',
        category: 'BOTTOMS',
        subcategory: 'Chinos',
        primaryColor: 'navy',
        secondaryColor: null,
        pattern: 'SOLID',
        material: 'Cotton',
        style: 'SMART_CASUAL',
        formality: 3,
        seasons: ['SPRING', 'AUTUMN'],
        occasions: ['WORK'],
        isFavorite: false,
        wearCount: 0,
        lastWornAt: null,
        images: [{ objectKey: 'chinos.jpg' }],
      },
      {
        id: 'shoe-1',
        name: 'Brown Loafers',
        category: 'FOOTWEAR',
        subcategory: 'Loafers',
        primaryColor: 'brown',
        secondaryColor: null,
        pattern: 'SOLID',
        material: 'Leather',
        style: 'SMART_CASUAL',
        formality: 3,
        seasons: ['ALL_SEASON'],
        occasions: ['WORK'],
        isFavorite: false,
        wearCount: 0,
        lastWornAt: null,
        images: [],
      },
    ];

    it('generates outfit recommendations with percentage breakdowns and image urls', async () => {
      (mockPrisma.wardrobeItem.findMany as any).mockResolvedValue(items);

      const dto: GenerateOutfitsDto = {
        occasion: 'WORK' as any,
        limit: 1,
      };

      const result = await service.generateOutfits('user-123', dto);

      expect(result.recommendations.length).toBe(1);
      const outfit = result.recommendations[0]!;

      expect(outfit.score).toBeGreaterThan(0);
      expect(outfit.matchPercentages.occasionMatch).toBeGreaterThanOrEqual(0);
      expect(outfit.matchPercentages.colorHarmony).toBeGreaterThanOrEqual(0);
      expect(outfit.items).toHaveLength(3);

      const shirt = outfit.items.find((i) => i.id === 'top-1');
      expect(shirt?.imageUrl).toBe('http://localhost:3000/uploads/shirt.jpg');

      const shoe = outfit.items.find((i) => i.id === 'shoe-1');
      expect(shoe?.imageUrl).toBeNull();
    });

    it('throws NotFoundException when anchorItemId is not in user active wardrobe', async () => {
      (mockPrisma.wardrobeItem.findMany as any).mockResolvedValue(items);

      const dto: GenerateOutfitsDto = {
        anchorItemId: 'some-other-item-id',
        limit: 1,
      };

      await expect(service.generateOutfits('user-123', dto)).rejects.toThrow(
        NotFoundException,
      );
    });
  });
});

