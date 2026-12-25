import { jest } from '@jest/globals';
import { ClothingAnalyzerService } from './clothing-analyzer.service.js';
import { GeminiClientService } from './gemini-client.service.js';
import { WardrobeCategory } from '../generated/prisma/enums.js';

describe('ClothingAnalyzerService', () => {
  let service: ClothingAnalyzerService;
  let mockGeminiClient: Partial<GeminiClientService>;

  beforeEach(() => {
    mockGeminiClient = {
      isConfigured: true,
      model: 'gemini-3.5-flash',
      genAi: {
        models: {
          generateContent: (jest.fn() as any).mockResolvedValue({
            text: JSON.stringify({
              category: 'TOPS',
              subcategory: 'T-Shirt',
              name: 'Oversized Washed Black Tee',
              primaryColor: 'black',
              secondaryColor: null,
              pattern: 'SOLID',
              material: 'Heavyweight Cotton',
              style: 'STREETWEAR',
              formality: 1,
              seasons: ['SUMMER', 'SPRING'],
              occasions: ['CASUAL', 'CAMPUS'],
              confidence: 0.95,
              notes: 'Boxy streetwear silhouette with clean dropped shoulders.',
            }),
          }),
        },
      } as any,
      generateContent: (jest.fn() as any).mockResolvedValue({
        text: JSON.stringify({
          category: 'TOPS',
          subcategory: 'T-Shirt',
          name: 'Oversized Washed Black Tee',
          primaryColor: 'black',
          secondaryColor: null,
          pattern: 'SOLID',
          material: 'Heavyweight Cotton',
          style: 'STREETWEAR',
          formality: 1,
          seasons: ['SUMMER', 'SPRING'],
          occasions: ['CASUAL', 'CAMPUS'],
          confidence: 0.95,
          notes: 'Boxy streetwear silhouette with clean dropped shoulders.',
        }),
      }),
    };

    service = new ClothingAnalyzerService(mockGeminiClient as GeminiClientService);
  });

  it('should analyze image and return structured attributes via Gemini', async () => {
    const buffer = Buffer.from('fake-image-bytes');
    const result = await service.analyzeClothing(buffer, 'image/jpeg');

    expect(result.category).toBe(WardrobeCategory.TOPS);
    expect(result.subcategory).toBe('T-Shirt');
    expect(result.name).toBe('Oversized Washed Black Tee');
    expect(result.primaryColor).toBe('black');
    expect(result.formality).toBe(1);
    expect(result.confidence).toBe(0.95);
  });

  it('should fall back gracefully when Gemini client is not configured', async () => {
    const unconfiguredClient: Partial<GeminiClientService> = {
      isConfigured: false,
      genAi: null,
    };
    const fallbackService = new ClothingAnalyzerService(
      unconfiguredClient as GeminiClientService,
    );

    const buffer = Buffer.from('fake-image-bytes');
    const result = await fallbackService.analyzeClothing(buffer, 'image/jpeg');

    expect(result.analysisSource).toBe('FALLBACK');
    expect(result.category).toBe(WardrobeCategory.TOPS);
    expect(result.confidence).toBe(0);
    expect(result.material).toBe('');
    expect(result.name).toBeDefined();
  });
});
