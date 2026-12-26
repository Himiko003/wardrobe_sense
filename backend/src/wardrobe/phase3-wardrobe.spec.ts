import { jest } from '@jest/globals';
import { BadRequestException, NotFoundException } from '@nestjs/common';
import { plainToInstance } from 'class-transformer';
import { validate } from 'class-validator';

import { StylistChatService } from '../ai/stylist-chat.service.js';
import type { PrismaService } from '../database/prisma.service.js';
import type { StorageService } from '../storage/storage.service.js';
import { WardrobeCategory, WardrobeItemStatus } from '../generated/prisma/enums.js';
import { UpdateWardrobeItemDto } from './dto/update-wardrobe-item.dto.js';
import { WardrobeQueryDto } from './dto/wardrobe-query.dto.js';
import { WardrobeService } from './wardrobe.service.js';

describe('Phase 3 Digital Wardrobe Security & Minimal Fixes Suite', () => {
  const validPng = (() => {
    const buf = Buffer.alloc(32, 0);
    // PNG signature
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]).copy(buf, 0);
    // IHDR chunk + 640x480
    buf.write('IHDR', 12, 'ascii');
    buf.writeUInt32BE(640, 16);
    buf.writeUInt32BE(480, 20);
    return buf;
  })();

  const validJpeg = (() => {
    const buf = Buffer.alloc(40, 0);
    buf[0] = 0xff;
    buf[1] = 0xd8;
    buf[2] = 0xff;
    buf[3] = 0xe0;
    return buf;
  })();

  const validWebp = (() => {
    const buf = Buffer.alloc(24, 0);
    buf.write('RIFF', 0, 'ascii');
    buf.write('WEBP', 8, 'ascii');
    return buf;
  })();

  function makeWardrobeService() {
    const prisma = {
      wardrobeItem: {
        create: jest.fn(),
        findFirst: jest.fn(),
        findUnique: jest.fn(),
        update: jest.fn(),
        delete: jest.fn(),
      },
      wardrobeItemImage: {
        count: jest.fn(),
        create: jest.fn(),
      },
      wearHistory: {
        create: jest.fn(),
      },
      $transaction: jest.fn(),
    } as unknown as PrismaService;

    const storageService = {
      getPublicUrl: jest.fn((key: string) => `http://localhost:3000/uploads/${key}`),
      storeFile: jest.fn(async (buffer: Buffer, objectKey: string, mimeType: string) => ({
        objectKey,
        publicUrl: `http://localhost:3000/uploads/${objectKey}`,
        mimeType,
        byteSize: buffer.length,
        checksumSha256: 'abc123',
      })),
      deleteFile: jest.fn(),
    } as unknown as StorageService;

    return {
      prisma,
      storageService,
      service: new WardrobeService(prisma, storageService),
    };
  }

  describe('StylistChatService.critiqueOutfit IDOR fix', () => {
    function makeStylistService(findManyImpl: (args: unknown) => Promise<unknown[]>) {
      const mockPrisma = {
        wardrobeItem: {
          findMany: jest.fn(findManyImpl),
        },
      } as unknown as PrismaService;

      const mockGemini = {
        isConfigured: false,
        genAi: null,
        generateContent: jest.fn(),
      };

      const mockRecs = {
        getWardrobeGaps: jest.fn(),
      };

      return {
        mockPrisma,
        mockGemini,
        service: new StylistChatService(
          mockPrisma,
          mockGemini as never,
          mockRecs as never,
        ),
      };
    }

    const aliceItem = {
      id: 'item-alice-1',
      userId: 'user-alice',
      name: 'Alice Linen Shirt',
      category: 'TOPS',
      subcategory: 'Shirt',
      primaryColor: 'white',
      secondaryColor: null,
      pattern: 'SOLID',
      material: 'Linen',
      style: 'MINIMAL',
      formality: 3,
      seasons: ['ALL_SEASON'],
      occasions: ['WORK'],
      isFavorite: true,
      wearCount: 2,
      lastWornAt: null,
      status: 'ACTIVE',
    };

    it('P3-IDOR-01: allows critique when all requested items belong to user', async () => {
      const { service, mockPrisma } = makeStylistService(async () => [aliceItem]);
      const res = await service.critiqueOutfit('user-alice', ['item-alice-1']);
      expect(res.overallScore).toBeGreaterThan(0);
      expect(mockPrisma.wardrobeItem.findMany).toHaveBeenCalledTimes(1);
    });

    it('P3-IDOR-02: rejects when requesting another user items (no fallback query)', async () => {
      const { service, mockPrisma, mockGemini } = makeStylistService(async () => []);
      await expect(
        service.critiqueOutfit('user-bob', ['item-alice-1']),
      ).rejects.toThrow(NotFoundException);
      expect(mockPrisma.wardrobeItem.findMany).toHaveBeenCalledTimes(1);
      expect(mockGemini.generateContent).not.toHaveBeenCalled();
    });

    it('P3-IDOR-03: rejects mixed owned + other-user items', async () => {
      const { service } = makeStylistService(async () => [aliceItem]);
      await expect(
        service.critiqueOutfit('user-alice', ['item-alice-1', 'item-bob-1']),
      ).rejects.toThrow(NotFoundException);
    });

    it('P3-IDOR-04: rejects empty itemIds and deduplicates valid duplicate itemIds', async () => {
      const { service } = makeStylistService(async () => [aliceItem]);
      await expect(service.critiqueOutfit('user-alice', [])).rejects.toThrow(
        BadRequestException,
      );
      const deduped = await service.critiqueOutfit('user-alice', [
        'item-alice-1',
        'item-alice-1',
      ]);
      expect(deduped.overallScore).toBeGreaterThan(0);
    });
  });

  describe('WardrobeService.uploadImage security', () => {
    it('P3-IMG-01: accepts valid PNG, JPEG, and WEBP buffers with matching MIME', async () => {
      const { prisma, storageService, service } = makeWardrobeService();
      prisma.wardrobeItem.findFirst = (jest.fn() as any).mockResolvedValue({
        id: 'item-1',
        userId: 'user-a',
      });
      prisma.$transaction = jest.fn(async (fn: any) =>
        fn({
          wardrobeItemImage: {
            count: (jest.fn() as any).mockResolvedValue(0),
            create: (jest.fn() as any).mockImplementation(async ({ data }: any) => ({
              id: 'img-1',
              ...data,
            })),
          },
        }),
      ) as any;

      const pngRes = await service.uploadImage('user-a', 'item-1', {
        buffer: validPng,
        filename: 'shirt.png',
        mimetype: 'image/png',
      });
      expect(pngRes.mimeType).toBe('image/png');
      expect(pngRes.width).toBe(640);
      expect(pngRes.height).toBe(480);

      const jpgRes = await service.uploadImage('user-a', 'item-1', {
        buffer: validJpeg,
        filename: 'shirt.jpg',
        mimetype: 'image/jpeg',
      });
      expect(jpgRes.mimeType).toBe('image/jpeg');

      const webpRes = await service.uploadImage('user-a', 'item-1', {
        buffer: validWebp,
        filename: 'shirt.webp',
        mimetype: 'image/webp',
      });
      expect(webpRes.mimeType).toBe('image/webp');
      expect(storageService.storeFile).toHaveBeenCalledTimes(3);
    });

    it('P3-IMG-02: rejects empty, oversized, invalid signature, and MIME-mismatched files', async () => {
      const { prisma, storageService, service } = makeWardrobeService();
      prisma.wardrobeItem.findFirst = (jest.fn() as any).mockResolvedValue({
        id: 'item-1',
        userId: 'user-a',
      });

      await expect(
        service.uploadImage('user-a', 'item-1', {
          buffer: Buffer.alloc(0),
          filename: 'empty.jpg',
          mimetype: 'image/jpeg',
        }),
      ).rejects.toThrow(BadRequestException);

      await expect(
        service.uploadImage('user-a', 'item-1', {
          buffer: Buffer.alloc(10 * 1024 * 1024 + 1, 0xff),
          filename: 'huge.jpg',
          mimetype: 'image/jpeg',
        }),
      ).rejects.toThrow(BadRequestException);

      await expect(
        service.uploadImage('user-a', 'item-1', {
          buffer: Buffer.from('<html><script>alert(1)</script></html>'),
          filename: 'evil.jpg',
          mimetype: 'image/jpeg',
        }),
      ).rejects.toThrow(BadRequestException);

      await expect(
        service.uploadImage('user-a', 'item-1', {
          buffer: validPng,
          filename: 'sneaky.jpg',
          mimetype: 'image/jpeg',
        }),
      ).rejects.toThrow(BadRequestException);

      expect(storageService.storeFile).not.toHaveBeenCalled();
    });

    it('P3-IMG-03: rejects unauthorized upload and cleans up orphaned file on DB failure', async () => {
      const { prisma, storageService, service } = makeWardrobeService();
      prisma.wardrobeItem.findFirst = (jest.fn() as any).mockResolvedValue(null);

      await expect(
        service.uploadImage('user-b', 'item-a', {
          buffer: validPng,
          filename: 'shirt.png',
          mimetype: 'image/png',
        }),
      ).rejects.toThrow(NotFoundException);
      expect(storageService.storeFile).not.toHaveBeenCalled();

      prisma.wardrobeItem.findFirst = (jest.fn() as any).mockResolvedValue({
        id: 'item-1',
        userId: 'user-a',
      });
      prisma.$transaction = (jest.fn() as any).mockRejectedValue(
        new Error('DB write error'),
      );

      await expect(
        service.uploadImage('user-a', 'item-1', {
          buffer: validPng,
          filename: 'shirt.png',
          mimetype: 'image/png',
        }),
      ).rejects.toThrow('DB write error');
      expect(storageService.deleteFile).toHaveBeenCalledTimes(1);
    });
  });

  describe('Wear history & DTO validation fixes', () => {
    it('P3-WEAR-01: backdated wear does not overwrite newer lastWornAt', async () => {
      const { prisma, service } = makeWardrobeService();
      const newerDate = new Date('2026-12-10T10:00:00.000Z');
      const olderDate = '2026-12-01T10:00:00.000Z';

      prisma.wardrobeItem.findFirst = (jest.fn() as any).mockResolvedValue({
        id: 'item-1',
        userId: 'user-a',
        status: WardrobeItemStatus.ACTIVE,
      });

      let capturedLastWornAt: Date | undefined;
      prisma.$transaction = jest.fn(async (fn: any) =>
        fn({
          wardrobeItem: {
            findUnique: (jest.fn() as any).mockResolvedValue({
              lastWornAt: newerDate,
            }),
            update: (jest.fn() as any).mockImplementation(async ({ data }: any) => {
              capturedLastWornAt = data.lastWornAt;
              return {
                id: 'item-1',
                userId: 'user-a',
                name: 'Shirt',
                category: WardrobeCategory.TOPS,
                primaryColor: 'black',
                wearCount: 3,
                lastWornAt: data.lastWornAt,
                purchasePrice: null,
                images: [],
              };
            }),
          },
          wearHistory: {
            create: (jest.fn() as any).mockResolvedValue({ id: 'wear-1' }),
          },
        }),
      ) as any;

      await service.recordWear('user-a', 'item-1', { wornAt: olderDate });
      expect(capturedLastWornAt).toEqual(newerDate);
    });

    it('P3-DTO-01: validates WardrobeQueryDto.isFavorite and UpdateWardrobeItemDto.currency', async () => {
      const qTrue = plainToInstance(WardrobeQueryDto, { isFavorite: 'true' });
      expect(qTrue.isFavorite).toBe(true);
      expect(await validate(qTrue)).toHaveLength(0);

      const qFalse = plainToInstance(WardrobeQueryDto, { isFavorite: 'false' });
      expect(qFalse.isFavorite).toBe(false);
      expect(await validate(qFalse)).toHaveLength(0);

      const qInvalid = plainToInstance(WardrobeQueryDto, { isFavorite: 'maybe' });
      expect((await validate(qInvalid)).length).toBeGreaterThan(0);

      const cBlank = plainToInstance(UpdateWardrobeItemDto, { currency: '   ' });
      expect((await validate(cBlank)).length).toBeGreaterThan(0);

      const cValid = plainToInstance(UpdateWardrobeItemDto, { currency: ' idr ' });
      expect(cValid.currency).toBe('IDR');
      expect(await validate(cValid)).toHaveLength(0);
    });
  });

  describe('WardrobeService.deletePermanently', () => {
    it('P3-DEL-01: deletes owned wardrobe item and cleans up image files', async () => {
      const { prisma, storageService, service } = makeWardrobeService();
      prisma.wardrobeItem.findFirst = (jest.fn() as any).mockResolvedValue({
        id: 'item-1',
        userId: 'user-a',
        status: WardrobeItemStatus.ARCHIVED,
        images: [
          { objectKey: 'wardrobe/user-a/item-1/a.jpg' },
          { objectKey: 'wardrobe/user-a/item-1/b.png' },
        ],
      });
      prisma.wardrobeItem.delete = (jest.fn() as any).mockResolvedValue({
        id: 'item-1',
      });

      await service.deletePermanently('user-a', 'item-1');

      expect(prisma.wardrobeItem.findFirst).toHaveBeenCalledWith({
        where: { id: 'item-1', userId: 'user-a' },
        include: { images: { select: { objectKey: true } } },
      });
      expect(prisma.wardrobeItem.delete).toHaveBeenCalledWith({
        where: { id: 'item-1' },
      });
      expect(storageService.deleteFile).toHaveBeenNthCalledWith(
        1,
        'wardrobe/user-a/item-1/a.jpg',
      );
      expect(storageService.deleteFile).toHaveBeenNthCalledWith(
        2,
        'wardrobe/user-a/item-1/b.png',
      );
    });

    it('P3-DEL-02: rejects deleting missing or other-user item without removing files', async () => {
      const { prisma, storageService, service } = makeWardrobeService();
      prisma.wardrobeItem.findFirst = (jest.fn() as any).mockResolvedValue(null);

      await expect(
        service.deletePermanently('user-b', 'item-a'),
      ).rejects.toThrow(NotFoundException);
      expect(prisma.wardrobeItem.delete).not.toHaveBeenCalled();
      expect(storageService.deleteFile).not.toHaveBeenCalled();
    });
  });
});
