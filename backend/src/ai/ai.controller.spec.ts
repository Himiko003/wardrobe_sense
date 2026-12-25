import { jest } from '@jest/globals';
import { AiController } from './ai.controller.js';
import { ClothingAnalyzerService } from './clothing-analyzer.service.js';
import { StylistChatService } from './stylist-chat.service.js';
import { WardrobeCategory } from '../generated/prisma/enums.js';

describe('AiController', () => {
  let controller: AiController;
  let mockClothingAnalyzer: any;
  let mockStylistChat: any;

  beforeEach(() => {
    mockClothingAnalyzer = {
      analyzeClothing: jest.fn().mockResolvedValue({
        category: WardrobeCategory.TOPS,
        subcategory: 'T-Shirt',
        name: 'Black Tee',
        confidence: 0.95,
      }),
    };

    mockStylistChat = {
      chat: jest.fn().mockResolvedValue({
        reply: 'Stylist says hello',
        suggestedItemIds: [],
        referencedGaps: [],
      }),
      critiqueOutfit: jest.fn().mockResolvedValue({
        overallScore: 88,
        critique: 'Great outfit silhouette',
        strengths: ['Color harmony'],
        suggestions: ['Add a watch'],
      }),
    };

    controller = new AiController(
      mockClothingAnalyzer as ClothingAnalyzerService,
      mockStylistChat as StylistChatService,
    );
  });

  it('should handle base64 image analysis payload', async () => {
    const validJpegBytes = Buffer.concat([
      Buffer.from([0xff, 0xd8, 0xff, 0xe0]),
      Buffer.alloc(32, 0x11),
    ]);
    const fakeReq: any = {
      isMultipart: () => false,
      headers: { 'content-type': 'application/json' },
      body: {
        imageBase64: validJpegBytes.toString('base64'),
        mimeType: 'image/jpeg',
      },
      auth: { userId: 'user-1' },
    };

    const result = await controller.analyzeClothing(fakeReq);

    expect(mockClothingAnalyzer.analyzeClothing).toHaveBeenCalled();
    expect(result.category).toBe(WardrobeCategory.TOPS);
  });

  it('should forward chat messages to StylistChatService', async () => {
    const fakeReq: any = { auth: { userId: 'user-1' } };
    const result = await controller.chat(fakeReq, {
      message: 'What should I wear tonight?',
    });

    expect(mockStylistChat.chat).toHaveBeenCalledWith(
      'user-1',
      'What should I wear tonight?',
      undefined,
    );
    expect(result.reply).toBe('Stylist says hello');
  });
});
