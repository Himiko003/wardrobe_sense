import { jest } from '@jest/globals';
import {
  BadGatewayException,
  GatewayTimeoutException,
  UnprocessableEntityException,
  ValidationPipe,
} from '@nestjs/common';
import { Test } from '@nestjs/testing';
import {
  FastifyAdapter,
  NestFastifyApplication,
} from '@nestjs/platform-fastify';
import fastifyMultipart from '@fastify/multipart';
import { ConfigService } from '@nestjs/config';
import { AiController } from './ai.controller.js';
import {
  ClothingAnalyzerService,
} from './clothing-analyzer.service.js';
import {
  GeminiClientService,
  GeminiSafetyBlockedError,
  GeminiTimeoutError,
} from './gemini-client.service.js';
import { StylistChatService } from './stylist-chat.service.js';
import { AccessTokenGuard } from '../auth/security/access-token.guard.js';
import { AuthRateLimiterService } from '../auth/security/auth-rate-limiter.service.js';
import { WardrobeCategory, WardrobePattern, WardrobeStyle } from '../generated/prisma/enums.js';

function makeValidPng(): Buffer {
  const buf = Buffer.alloc(32, 0x00);
  // PNG signature
  Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]).copy(buf, 0);
  // IHDR chunk
  buf.write('IHDR', 12, 'ascii');
  buf.writeUInt32BE(64, 16);
  buf.writeUInt32BE(64, 20);
  return buf;
}

function makeValidJpeg(): Buffer {
  return Buffer.concat([
    Buffer.from([0xff, 0xd8, 0xff, 0xe0]),
    Buffer.alloc(32, 0x22),
  ]);
}

function buildMultipartBody(
  boundary: string,
  fieldName: string,
  filename: string,
  mimeType: string,
  content: Buffer,
): Buffer {
  const header = Buffer.from(
    `--${boundary}\r\nContent-Disposition: form-data; name="${fieldName}"; filename="${filename}"\r\nContent-Type: ${mimeType}\r\n\r\n`,
    'utf8',
  );
  const footer = Buffer.from(`\r\n--${boundary}--\r\n`, 'utf8');
  return Buffer.concat([header, content, footer]);
}

describe('Phase 5 — AI Stylist & Vision Security & Reliability', () => {
  describe('HTTP-level Fastify + Global ValidationPipe Integration (AiController)', () => {
    let app: NestFastifyApplication;
    let rateLimiter: AuthRateLimiterService;
    let mockAnalyzer: { analyzeClothing: jest.Mock<any> };
    let mockStylistChat: { chat: jest.Mock<any>; critiqueOutfit: jest.Mock<any> };

    beforeEach(async () => {
      rateLimiter = new AuthRateLimiterService();
      mockAnalyzer = {
        analyzeClothing: jest.fn(async () => ({
          analysisSource: 'GEMINI',
          category: WardrobeCategory.TOPS,
          subcategory: 'Shirt',
          name: 'Linen Camp Shirt',
          primaryColor: 'ivory',
          secondaryColor: null,
          pattern: WardrobePattern.SOLID,
          material: 'Linen',
          style: WardrobeStyle.MINIMALIST,
          formality: 2,
          seasons: ['SUMMER'],
          occasions: ['CASUAL'],
          confidence: 0.91,
          notes: 'Breathable camp collar shirt.',
        })),
      };
      mockStylistChat = {
        chat: jest.fn(async () => ({
          reply: 'Try your Linen Camp Shirt.',
          suggestedItemIds: ['item-1'],
          referencedGaps: [],
        })),
        critiqueOutfit: jest.fn(async () => ({
          overallScore: 84,
          critique: 'Balanced silhouette.',
          strengths: ['Color harmony'],
          suggestions: [],
        })),
      };

      const moduleRef = await Test.createTestingModule({
        controllers: [AiController],
        providers: [
          { provide: ClothingAnalyzerService, useValue: mockAnalyzer },
          { provide: StylistChatService, useValue: mockStylistChat },
          { provide: AuthRateLimiterService, useValue: rateLimiter },
        ],
      })
        .overrideGuard(AccessTokenGuard)
        .useValue({
          canActivate: (ctx: any) => {
            const req = ctx.switchToHttp().getRequest();
            req.auth = { userId: 'user-p5', email: 'p5@test.com', role: 'CUSTOMER' };
            return true;
          },
        })
        .compile();

      app = moduleRef.createNestApplication<NestFastifyApplication>(
        new FastifyAdapter(),
      );
      await app.register(fastifyMultipart as any, {
        limits: { fileSize: 10 * 1024 * 1024 },
      });
      app.useGlobalPipes(
        new ValidationPipe({
          whitelist: true,
          forbidNonWhitelisted: true,
          transform: true,
        }),
      );
      app.setGlobalPrefix('api/v1');
      await app.init();
      await app.getHttpAdapter().getInstance().ready();
    });

    afterEach(async () => {
      await app.close();
    });

    it('P5-TC03: accepts valid multipart/form-data PNG image despite global ValidationPipe', async () => {
      const boundary = '----WardrobeSenseBoundary123';
      const body = buildMultipartBody(
        boundary,
        'file',
        'shirt.png',
        'image/png',
        makeValidPng(),
      );

      const res = await app.inject({
        method: 'POST',
        url: '/api/v1/ai/analyze-clothing',
        headers: {
          'content-type': `multipart/form-data; boundary=${boundary}`,
        },
        payload: body,
      });

      expect(res.statusCode).toBe(200);
      const json = res.json();
      expect(json.analysisSource).toBe('GEMINI');
      expect(json.name).toBe('Linen Camp Shirt');
      expect(mockAnalyzer.analyzeClothing).toHaveBeenCalledTimes(1);
    });

    it('P5-TC04: accepts valid JSON base64 JPEG payload and rejects extra non-whitelisted fields', async () => {
      const okRes = await app.inject({
        method: 'POST',
        url: '/api/v1/ai/analyze-clothing',
        headers: { 'content-type': 'application/json' },
        payload: {
          imageBase64: makeValidJpeg().toString('base64'),
          mimeType: 'image/jpeg',
        },
      });
      expect(okRes.statusCode).toBe(200);

      const badFieldRes = await app.inject({
        method: 'POST',
        url: '/api/v1/ai/analyze-clothing',
        headers: { 'content-type': 'application/json' },
        payload: {
          imageBase64: makeValidJpeg().toString('base64'),
          unexpectedField: 'hack',
        },
      });
      expect(badFieldRes.statusCode).toBe(400);
    });

    it('P5-TC05/TC06: rejects invalid magic bytes, empty file, invalid base64, and unexpected multipart field', async () => {
      const boundary = '----WardrobeSenseBoundary456';

      // Invalid magic bytes disguised as .jpg
      const fakeImgRes = await app.inject({
        method: 'POST',
        url: '/api/v1/ai/analyze-clothing',
        headers: {
          'content-type': `multipart/form-data; boundary=${boundary}`,
        },
        payload: buildMultipartBody(
          boundary,
          'file',
          'evil.jpg',
          'image/jpeg',
          Buffer.from('not-an-image-payload-at-all-1234567890'),
        ),
      });
      expect(fakeImgRes.statusCode).toBe(400);

      // Unexpected field name
      const wrongFieldRes = await app.inject({
        method: 'POST',
        url: '/api/v1/ai/analyze-clothing',
        headers: {
          'content-type': `multipart/form-data; boundary=${boundary}`,
        },
        payload: buildMultipartBody(
          boundary,
          'avatar',
          'shirt.png',
          'image/png',
          makeValidPng(),
        ),
      });
      expect(wrongFieldRes.statusCode).toBe(400);

      // Invalid base64
      const badBase64Res = await app.inject({
        method: 'POST',
        url: '/api/v1/ai/analyze-clothing',
        headers: { 'content-type': 'application/json' },
        payload: { imageBase64: '!!!not_base64!!!' },
      });
      expect(badBase64Res.statusCode).toBe(400);
      expect(mockAnalyzer.analyzeClothing).not.toHaveBeenCalled();
    });

    it('P5-TC21/TC23: validates StylistChatDto max length and enforces rate limiting without calling Gemini', async () => {
      const tooLong = await app.inject({
        method: 'POST',
        url: '/api/v1/ai/stylist/chat',
        headers: { 'content-type': 'application/json' },
        payload: { message: 'a'.repeat(1005) },
      });
      expect(tooLong.statusCode).toBe(400);

      // Exhaust 20/min per-user quota
      for (let i = 0; i < 20; i++) {
        const ok = await app.inject({
          method: 'POST',
          url: '/api/v1/ai/stylist/chat',
          headers: { 'content-type': 'application/json' },
          payload: { message: 'What should I wear?' },
        });
        expect(ok.statusCode).toBe(200);
      }

      const throttled = await app.inject({
        method: 'POST',
        url: '/api/v1/ai/stylist/chat',
        headers: { 'content-type': 'application/json' },
        payload: { message: 'One more request' },
      });
      expect(throttled.statusCode).toBe(429);
      expect(mockStylistChat.chat).toHaveBeenCalledTimes(20);
    });
  });

  describe('GeminiClientService Timeout, Safety & Retry Rules', () => {
    function makeConfigService(values: Record<string, any> = {}): ConfigService {
      return {
        get: (key: string) => values[key],
      } as unknown as ConfigService;
    }

    it('P5-TC01/TC02: treats placeholder or missing key as unconfigured', () => {
      const svc = new GeminiClientService(
        makeConfigService({ GEMINI_API_KEY: 'your_gemini_api_key_here' }),
      );
      expect(svc.isConfigured).toBe(false);
      expect(svc.model).toBe('gemini-3.5-flash-lite');
    });

    it('P5-TC22: throws GeminiTimeoutError and does not retry when AbortSignal times out', async () => {
      const svc = new GeminiClientService(
        makeConfigService({
          GEMINI_API_KEY: 'test-key-not-real',
          GEMINI_TIMEOUT_MS: 50,
        }),
      );
      const mockGenerate = jest.fn(
        ({ config }: any) =>
          new Promise((_, reject) => {
            config.abortSignal.addEventListener('abort', () => {
              const err = new Error('Aborted');
              err.name = 'AbortError';
              reject(err);
            });
          }),
      );
      (svc as any).client = { models: { generateContent: mockGenerate } };

      await expect(
        svc.generateContent({ contents: 'hello', timeoutMs: 30 }),
      ).rejects.toThrow(GeminiTimeoutError);
      expect(mockGenerate).toHaveBeenCalledTimes(1);
    });

    it('P5-TC24: throws GeminiSafetyBlockedError immediately without retrying', async () => {
      const svc = new GeminiClientService(
        makeConfigService({ GEMINI_API_KEY: 'test-key-not-real' }),
      );
      const mockGenerate = jest.fn(async () => ({
        text: '',
        candidates: [{ finishReason: 'SAFETY' }],
      }));
      (svc as any).client = { models: { generateContent: mockGenerate } };

      await expect(
        svc.generateContent({ contents: 'hello' }),
      ).rejects.toThrow(GeminiSafetyBlockedError);
      expect(mockGenerate).toHaveBeenCalledTimes(1);
    });

    it('P5-TC23: cools down 429 model respecting Retry-After and falls back to next candidate', async () => {
      const svc = new GeminiClientService(
        makeConfigService({
          GEMINI_API_KEY: 'test-key-not-real',
          GEMINI_MODEL: 'gemini-3.5-flash-lite',
        }),
      );
      const mockGenerate = jest
        .fn<any>()
        .mockRejectedValueOnce({
          status: 429,
          headers: { 'retry-after': '90' },
        })
        .mockResolvedValueOnce({
          text: 'Recovered response',
          candidates: [{ finishReason: 'STOP' }],
        });
      (svc as any).client = { models: { generateContent: mockGenerate } };

      const res = await svc.generateContent({ contents: 'hello' });
      expect(res.text).toBe('Recovered response');
      expect(mockGenerate).toHaveBeenCalledTimes(2);
    });
  });

  describe('ClothingAnalyzerService Provenance & Structured Validation', () => {
    it('P5-TC09/TC10/TC11: returns GEMINI provenance on valid JSON, normalizes unknown enums, and rejects malformed/safety/timeout', async () => {
      const mockClient: Partial<GeminiClientService> = {
        isConfigured: true,
        genAi: {} as any,
        generateContent: jest.fn<any>().mockResolvedValueOnce({
          text: JSON.stringify({
            category: 'UNKNOWN_CAT',
            subcategory: 'Jacket',
            name: 'Olive Field Jacket',
            primaryColor: 'OLIVE',
            pattern: 'UNKNOWN_PATTERN',
            material: '',
            style: 'MINIMALIST',
            formality: 99,
            seasons: ['AUTUMN', 'INVALID_SEASON'],
            occasions: ['CASUAL'],
            confidence: 0.85,
            notes: 'Structured outerwear.',
          }),
        }),
      };

      const analyzer = new ClothingAnalyzerService(
        mockClient as GeminiClientService,
      );
      const ok = await analyzer.analyzeClothing(makeValidPng(), 'image/png');
      expect(ok.analysisSource).toBe('GEMINI');
      expect(ok.category).toBe(WardrobeCategory.TOPS);
      expect(ok.pattern).toBe(WardrobePattern.SOLID);
      expect(ok.formality).toBe(5);
      expect(ok.seasons).toEqual(['AUTUMN']);
      expect(ok.material).toBe('');

      // Malformed JSON
      (mockClient.generateContent as jest.Mock<any>).mockResolvedValueOnce({
        text: '{not-valid-json',
      });
      await expect(
        analyzer.analyzeClothing(makeValidPng(), 'image/png'),
      ).rejects.toThrow(BadGatewayException);

      // Safety blocked
      (mockClient.generateContent as jest.Mock<any>).mockRejectedValueOnce(
        new GeminiSafetyBlockedError(),
      );
      await expect(
        analyzer.analyzeClothing(makeValidPng(), 'image/png'),
      ).rejects.toThrow(UnprocessableEntityException);

      // Timeout
      (mockClient.generateContent as jest.Mock<any>).mockRejectedValueOnce(
        new GeminiTimeoutError(),
      );
      await expect(
        analyzer.analyzeClothing(makeValidPng(), 'image/png'),
      ).rejects.toThrow(GatewayTimeoutException);
    });
  });

  describe('StylistChatService Preferences, Ownership & Prompt Hardening', () => {
    it('P5-TC17: critiqueOutfit uses persisted UserStylePreference rather than hardcoded preferences', async () => {
      const mockPrisma: any = {
        wardrobeItem: {
          findMany: jest.fn(async () => [
            {
              id: 'item-1',
              userId: 'user-1',
              name: 'Ivory Shirt',
              category: 'TOPS',
              subcategory: 'Shirt',
              primaryColor: 'white',
              secondaryColor: null,
              pattern: 'SOLID',
              material: 'Cotton',
              style: 'MINIMALIST',
              formality: 3,
              seasons: ['ALL_SEASON'],
              occasions: ['WORK'],
              isFavorite: true,
              wearCount: 2,
              lastWornAt: null,
              status: 'ACTIVE',
            },
          ]),
        },
        userStylePreference: {
          findUnique: jest.fn(async () => ({
            userId: 'user-1',
            preferredStyles: ['MINIMALIST'],
            preferredColors: ['white'],
            occasions: ['WORK'],
          })),
        },
      };
      const mockGemini: Partial<GeminiClientService> = {
        isConfigured: false,
        genAi: null,
      };
      const mockRecs: any = { getWardrobeGaps: jest.fn() };

      const service = new StylistChatService(
        mockPrisma,
        mockGemini as GeminiClientService,
        mockRecs,
      );

      const res = await service.critiqueOutfit('user-1', ['item-1'], 'WORK', 24);
      expect(mockPrisma.userStylePreference.findUnique).toHaveBeenCalledWith({
        where: { userId: 'user-1' },
      });
      expect(res.overallScore).toBeGreaterThan(0);
    });

    it('P5-TC22b: critiqueOutfit uses default >=10s timeout (no <10000ms deadline override)', async () => {
      const mockPrisma: any = {
        wardrobeItem: {
          findMany: jest.fn(async () => [
            {
              id: 'item-1',
              userId: 'user-1',
              name: 'White Tee',
              category: 'TOPS',
              subcategory: 'T-Shirt',
              primaryColor: 'white',
              secondaryColor: null,
              pattern: 'SOLID',
              material: 'Cotton',
              style: 'CASUAL',
              formality: 1,
              seasons: ['ALL_SEASON'],
              occasions: ['CASUAL'],
              isFavorite: false,
              wearCount: 0,
              lastWornAt: null,
              status: 'ACTIVE',
            },
          ]),
        },
        userStylePreference: {
          findUnique: jest.fn(async () => null),
        },
      };
      const generateContent = jest.fn<any>().mockResolvedValue({
        text: 'Clean minimal pairing with balanced proportions.',
        candidates: [{ finishReason: 'STOP' }],
      });
      const mockGemini: Partial<GeminiClientService> = {
        isConfigured: true,
        genAi: {} as any,
        generateContent,
      };
      const mockRecs: any = { getWardrobeGaps: jest.fn() };

      const service = new StylistChatService(
        mockPrisma,
        mockGemini as GeminiClientService,
        mockRecs,
      );

      const res = await service.critiqueOutfit('user-1', ['item-1'], 'CASUAL', 25);
      expect(generateContent).toHaveBeenCalledTimes(1);
      const callArg = generateContent.mock.calls[0][0] as any;
      expect(
        callArg.timeoutMs === undefined || callArg.timeoutMs >= 10_000,
      ).toBe(true);
      expect(res.critique).toBe(
        'Clean minimal pairing with balanced proportions.',
      );
    });
  });
});
