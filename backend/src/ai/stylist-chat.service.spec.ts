import { jest } from '@jest/globals';
import { StylistChatService } from './stylist-chat.service.js';
import { PrismaService } from '../database/prisma.service.js';
import { GeminiClientService } from './gemini-client.service.js';
import { RecommendationsService } from '../recommendations/recommendations.service.js';

describe('StylistChatService', () => {
  let service: StylistChatService;
  let mockPrisma: any;
  let mockGeminiClient: any;
  let mockRecommendations: any;

  beforeEach(() => {
    mockPrisma = {
      user: {
        findUnique: (jest.fn() as any).mockResolvedValue({
          id: 'user-1',
          email: 'alex@example.com',
          profile: { displayName: 'Alex Morgan' },
          stylePreference: {
            preferredStyles: ['STREETWEAR', 'CASUAL'],
            preferredColors: ['black', 'olive'],
          },
        }),
      },
      wardrobeItem: {
        findMany: (jest.fn() as any).mockResolvedValue([
          {
            id: 'item-top-1',
            name: 'Classic Black Tee',
            category: 'TOPS',
            subcategory: 'T-shirt',
            primaryColor: 'black',
            secondaryColor: null,
            style: 'CASUAL',
            formality: 1,
            wearCount: 0,
            material: 'Cotton',
          },
          {
            id: 'item-bottom-1',
            name: 'Relaxed Cargo Pants',
            category: 'BOTTOMS',
            subcategory: 'Cargo',
            primaryColor: 'black',
            secondaryColor: null,
            style: 'STREETWEAR',
            formality: 2,
            wearCount: 2,
            material: 'Ripstop',
          },
        ]),
      },
    };

    mockRecommendations = {
      getWardrobeGaps: (jest.fn() as any).mockResolvedValue({
        totalItems: 2,
        categoryCounts: { TOPS: 1, BOTTOMS: 1 },
        gaps: [
          {
            category: 'FOOTWEAR',
            severity: 'HIGH',
            description: 'Missing footwear coverage',
            recommendation: 'Add versatile sneakers or loafers',
          },
        ],
      }),
    };

    mockGeminiClient = {
      isConfigured: true,
      model: 'gemini-3.5-flash',
      genAi: {
        models: {
          generateContent: (jest.fn() as any).mockResolvedValue({
            text: 'I suggest wearing your "Classic Black Tee" with your "Relaxed Cargo Pants" for an effortless monochrome look. You might want to grab some white sneakers to complete this ensemble.',
          }),
        },
      },
      generateContent: (jest.fn() as any).mockResolvedValue({
        text: 'I suggest wearing your "Classic Black Tee" with your "Relaxed Cargo Pants" for an effortless monochrome look. You might want to grab some white sneakers to complete this ensemble.',
      }),
    };

    service = new StylistChatService(
      mockPrisma as PrismaService,
      mockGeminiClient as GeminiClientService,
      mockRecommendations as RecommendationsService,
    );
  });

  it('should generate stylist advice referencing owned wardrobe items', async () => {
    const response = await service.chat('user-1', 'What should I wear today?');

    expect(response.reply).toContain('Classic Black Tee');
    expect(response.suggestedItemIds).toContain('item-top-1');
  });

  it('should use fallback advice when Gemini is not configured', async () => {
    mockGeminiClient.isConfigured = false;
    mockGeminiClient.genAi = null;

    const response = await service.chat('user-1', 'Need styling advice');

    expect(response.reply).toBeDefined();
    expect(response.reply.length).toBeGreaterThan(10);
  });
});
