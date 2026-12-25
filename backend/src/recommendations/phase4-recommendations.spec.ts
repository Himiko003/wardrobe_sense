import { jest } from '@jest/globals';
import {
  BadRequestException,
  ConflictException,
  NotFoundException,
} from '@nestjs/common';

import type { PrismaService } from '../database/prisma.service.js';
import type { StorageService } from '../storage/storage.service.js';
import { OutfitsService } from '../outfits/outfits.service.js';
import { generateOutfits } from './engine/outfit-generator.js';
import { makeItem } from './engine/testing/item-factory.js';
import type { RecommendationContext } from './engine/types.js';
import { RecommendationsService } from './recommendations.service.js';

describe('Phase 4 Recommendation Engine & Saved Outfits Suite', () => {
  const storageService = {
    getPublicUrl: jest.fn((key: string) => `http://localhost:3000/uploads/${key}`),
  } as unknown as StorageService;

  describe('Outfit Generator Core Slot Validation & Preferences', () => {
    const context: RecommendationContext = {
      occasion: 'CASUAL',
      weather: { temperatureC: 25 },
      now: new Date('2026-12-12T12:00:00Z'),
    };

    it('P4-GEN-01: rejects accessories-only or TOPS+ACCESSORIES without BOTTOMS', () => {
      const topOnlyWithAcc = [
        makeItem({ id: 'top-1', category: 'TOPS' }),
        makeItem({ id: 'acc-1', category: 'ACCESSORIES' }),
      ];
      expect(
        generateOutfits(topOnlyWithAcc, context, {
          preferredStyles: [],
          preferredColors: [],
        }),
      ).toHaveLength(0);

      const accOnly = [
        makeItem({ id: 'acc-1', category: 'ACCESSORIES' }),
        makeItem({ id: 'acc-2', category: 'ACCESSORIES' }),
      ];
      expect(
        generateOutfits(accOnly, context, {
          preferredStyles: [],
          preferredColors: [],
        }),
      ).toHaveLength(0);
    });

    it('P4-GEN-02: supports dress-based outfit without requiring BOTTOMS', () => {
      const dressWardrobe = [
        makeItem({
          id: 'dress-1',
          category: 'TOPS',
          subcategory: 'Silk Midi Dress',
          primaryColor: 'black',
        }),
        makeItem({
          id: 'shoe-1',
          category: 'FOOTWEAR',
          primaryColor: 'beige',
        }),
      ];

      const recs = generateOutfits(dressWardrobe, context, {
        preferredStyles: [],
        preferredColors: [],
      });
      expect(recs).toHaveLength(1);
      expect(recs[0]!.items.map((i) => i.id)).toEqual(['dress-1', 'shoe-1']);
    });

    it('P4-PREF-01: changing UserStylePreference changes ranking on identical wardrobe', () => {
      const wardrobe = [
        makeItem({
          id: 'top-min',
          category: 'TOPS',
          style: 'MINIMAL',
          primaryColor: 'blue',
          formality: 2,
          occasions: ['WORK', 'CASUAL'],
        }),
        makeItem({
          id: 'bot-min',
          category: 'BOTTOMS',
          style: 'MINIMAL',
          primaryColor: 'white',
          formality: 2,
          occasions: ['WORK', 'CASUAL'],
        }),
        makeItem({
          id: 'top-str',
          category: 'TOPS',
          style: 'STREETWEAR',
          primaryColor: 'olive',
          formality: 2,
          occasions: ['PARTY', 'CASUAL'],
        }),
        makeItem({
          id: 'bot-str',
          category: 'BOTTOMS',
          style: 'STREETWEAR',
          primaryColor: 'white',
          formality: 2,
          occasions: ['PARTY', 'CASUAL'],
        }),
        makeItem({
          id: 'shoe-1',
          category: 'FOOTWEAR',
          style: 'CASUAL',
          primaryColor: 'white',
          formality: 2,
          occasions: ['WORK', 'PARTY', 'CASUAL'],
        }),
      ];

      const minimalRecs = generateOutfits(wardrobe, context, {
        preferredStyles: ['MINIMAL'],
        preferredColors: ['blue'],
        preferredOccasions: ['WORK'],
      });
      const streetRecs = generateOutfits(wardrobe, context, {
        preferredStyles: ['STREETWEAR'],
        preferredColors: ['olive'],
        preferredOccasions: ['PARTY'],
      });

      expect(minimalRecs[0]!.items.some((i) => i.id === 'top-min')).toBe(true);
      expect(streetRecs[0]!.items.some((i) => i.id === 'top-str')).toBe(true);
    });
  });

  describe('RecommendationsService DB Preference Integration', () => {
    it('P4-PREF-02: loads persisted UserStylePreference from DB and respects DTO override', async () => {
      const mockPrisma = {
        wardrobeItem: {
          findMany: (jest.fn() as any).mockResolvedValue([
            {
              id: 'top-min',
              name: 'Blue Minimal Shirt',
              category: 'TOPS',
              subcategory: 'Shirt',
              primaryColor: 'blue',
              secondaryColor: null,
              pattern: 'SOLID',
              material: 'Cotton',
              style: 'MINIMAL',
              formality: 2,
              seasons: ['ALL_SEASON'],
              occasions: ['WORK', 'CASUAL'],
              isFavorite: false,
              wearCount: 0,
              lastWornAt: null,
              images: [],
            },
            {
              id: 'bot-min',
              name: 'White Minimal Trousers',
              category: 'BOTTOMS',
              subcategory: 'Trousers',
              primaryColor: 'white',
              secondaryColor: null,
              pattern: 'SOLID',
              material: 'Cotton',
              style: 'MINIMAL',
              formality: 2,
              seasons: ['ALL_SEASON'],
              occasions: ['WORK', 'CASUAL'],
              isFavorite: false,
              wearCount: 0,
              lastWornAt: null,
              images: [],
            },
            {
              id: 'top-str',
              name: 'Olive Street Hoodie',
              category: 'TOPS',
              subcategory: 'Hoodie',
              primaryColor: 'olive',
              secondaryColor: null,
              pattern: 'SOLID',
              material: 'Cotton',
              style: 'STREETWEAR',
              formality: 2,
              seasons: ['ALL_SEASON'],
              occasions: ['PARTY', 'CASUAL'],
              isFavorite: false,
              wearCount: 0,
              lastWornAt: null,
              images: [],
            },
            {
              id: 'bot-str',
              name: 'White Cargo Pants',
              category: 'BOTTOMS',
              subcategory: 'Cargo',
              primaryColor: 'white',
              secondaryColor: null,
              pattern: 'SOLID',
              material: 'Cotton',
              style: 'STREETWEAR',
              formality: 2,
              seasons: ['ALL_SEASON'],
              occasions: ['PARTY', 'CASUAL'],
              isFavorite: false,
              wearCount: 0,
              lastWornAt: null,
              images: [],
            },
            {
              id: 'shoe-1',
              name: 'White Sneakers',
              category: 'FOOTWEAR',
              subcategory: 'Sneakers',
              primaryColor: 'white',
              secondaryColor: null,
              pattern: 'SOLID',
              material: 'Leather',
              style: 'CASUAL',
              formality: 2,
              seasons: ['ALL_SEASON'],
              occasions: ['WORK', 'PARTY', 'CASUAL'],
              isFavorite: false,
              wearCount: 0,
              lastWornAt: null,
              images: [],
            },
          ]),
        },
        userStylePreference: {
          findUnique: (jest.fn() as any).mockResolvedValue({
            preferredStyles: ['STREETWEAR'],
            preferredColors: ['olive'],
            occasions: ['PARTY'],
          }),
        },
      } as unknown as PrismaService;

      const service = new RecommendationsService(mockPrisma, storageService);

      // Uses persisted DB preferences when DTO omits them
      const fromDb = await service.generateOutfits('user-1', { limit: 2 });
      expect(fromDb.recommendations[0]!.items.some((i) => i.id === 'top-str')).toBe(
        true,
      );

      // Explicit DTO preferences override persisted preferences
      const overridden = await service.generateOutfits('user-1', {
        limit: 2,
        preferredStyles: ['MINIMAL'],
        preferredColors: ['blue'],
      });
      expect(
        overridden.recommendations[0]!.items.some((i) => i.id === 'top-min'),
      ).toBe(true);
    });
  });

  describe('OutfitsService Integrity, Ownership & Archived Items', () => {
    it('P4-OUTFIT-01: computes canonical signature, validates slot, and rejects duplicate save', async () => {
      const mockPrisma = {
        wardrobeItem: {
          findMany: (jest.fn() as any).mockResolvedValue([
            { id: 'item-b', category: 'BOTTOMS' },
            { id: 'item-a', category: 'TOPS' },
          ]),
        },
        $transaction: jest.fn(async (cb: any) =>
          cb({
            outfit: {
              findFirst: (jest.fn() as any).mockResolvedValue({ id: 'existing-1' }),
              create: jest.fn(),
            },
          }),
        ),
      } as unknown as PrismaService;

      const outfitsService = new OutfitsService(mockPrisma, storageService);

      // Slot mismatch rejected
      await expect(
        outfitsService.save('user-1', {
          signature: 'fake',
          items: [
            { itemId: 'item-a', slot: 'BOTTOMS' as any },
            { itemId: 'item-b', slot: 'TOPS' as any },
          ],
        }),
      ).rejects.toThrow(BadRequestException);

      // Duplicate signature rejected with ConflictException
      await expect(
        outfitsService.save('user-1', {
          signature: 'client-tampered-sig',
          items: [
            { itemId: 'item-b', slot: 'BOTTOMS' as any },
            { itemId: 'item-a', slot: 'TOPS' as any },
          ],
        }),
      ).rejects.toThrow(ConflictException);
    });

    it('P4-OUTFIT-02: rejects recordWear if any garment in saved outfit is ARCHIVED', async () => {
      const mockPrisma = {
        outfit: {
          findFirst: (jest.fn() as any).mockResolvedValue({
            id: 'outfit-1',
            userId: 'user-1',
            items: [
              {
                wardrobeItemId: 'item-1',
                wardrobeItem: { id: 'item-1', status: 'ACTIVE', lastWornAt: null },
              },
              {
                wardrobeItemId: 'item-2',
                wardrobeItem: { id: 'item-2', status: 'ARCHIVED', lastWornAt: null },
              },
            ],
          }),
        },
        $transaction: jest.fn(),
      } as unknown as PrismaService;

      const outfitsService = new OutfitsService(mockPrisma, storageService);

      await expect(
        outfitsService.recordWear('user-1', 'outfit-1', {}),
      ).rejects.toThrow(BadRequestException);
      expect(mockPrisma.$transaction).not.toHaveBeenCalled();
    });

    it('P4-OUTFIT-03: enforces ownership on findOne, update, and delete', async () => {
      const mockPrisma = {
        outfit: {
          findFirst: (jest.fn() as any).mockResolvedValue(null),
        },
      } as unknown as PrismaService;

      const outfitsService = new OutfitsService(mockPrisma, storageService);
      await expect(outfitsService.findOne('user-b', 'outfit-a')).rejects.toThrow(
        NotFoundException,
      );
      await expect(
        outfitsService.update('user-b', 'outfit-a', { isFavorite: true }),
      ).rejects.toThrow(NotFoundException);
      await expect(outfitsService.delete('user-b', 'outfit-a')).rejects.toThrow(
        NotFoundException,
      );
    });
  });
});
