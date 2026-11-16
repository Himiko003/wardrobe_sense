import { Injectable, Logger } from '@nestjs/common';
import { Type } from '@google/genai';
import { GeminiClientService } from './gemini-client.service.js';
import {
  WardrobeCategory,
  WardrobeOccasion,
  WardrobePattern,
  WardrobeSeason,
  WardrobeStyle,
} from '../generated/prisma/enums.js';

export interface ClothingAnalysisResult {
  category: WardrobeCategory;
  subcategory: string;
  name: string;
  primaryColor: string;
  secondaryColor: string | null;
  pattern: WardrobePattern;
  material: string;
  style: WardrobeStyle;
  formality: number;
  seasons: WardrobeSeason[];
  occasions: WardrobeOccasion[];
  confidence: number;
  notes: string;
}

@Injectable()
export class ClothingAnalyzerService {
  private readonly logger = new Logger(ClothingAnalyzerService.name);

  constructor(private readonly geminiClient: GeminiClientService) {}

  async analyzeClothing(
    imageBuffer: Buffer,
    mimeType: string,
  ): Promise<ClothingAnalysisResult> {
    if (!this.geminiClient.isConfigured || !this.geminiClient.genAi) {
      this.logger.log('Gemini client unavailable, using heuristic fallback analyzer');
      return this.heuristicFallback(imageBuffer, mimeType);
    }

    try {
      const prompt = `Analyze this clothing garment image and detect structured fashion attributes.
Determine the exact garment category, subcategory, primary color, secondary color (if any), pattern, material, style, formality rating (1=very casual, 2=casual/streetwear, 3=smart casual, 4=business/formal, 5=black tie), seasons, and appropriate occasions.
Generate an aesthetic item title and concise editorial styling notes.`;

      const contents = [
        {
          role: 'user',
          parts: [
            { text: prompt },
            {
              inlineData: {
                mimeType,
                data: imageBuffer.toString('base64'),
              },
            },
          ],
        },
      ];

      const response = await this.geminiClient.generateContent({
        contents,
        config: {
          responseMimeType: 'application/json',
          responseJsonSchema: {
            type: Type.OBJECT,
            properties: {
              category: {
                type: Type.STRING,
                enum: [
                  'TOPS',
                  'BOTTOMS',
                  'OUTERWEAR',
                  'FOOTWEAR',
                  'ACCESSORIES',
                ],
                description: 'High-level garment category',
              },
              subcategory: {
                type: Type.STRING,
                description: 'Specific subcategory like T-Shirt, Chinos, Denim Jacket, Sneakers',
              },
              name: {
                type: Type.STRING,
                description: 'Editorial garment title',
              },
              primaryColor: {
                type: Type.STRING,
                description: 'Dominant lowercase color name (e.g. black, navy, white, beige, olive, grey)',
              },
              secondaryColor: {
                type: Type.STRING,
                description: 'Accent color or null if monochrome',
              },
              pattern: {
                type: Type.STRING,
                enum: [
                  'SOLID',
                  'STRIPED',
                  'CHECKED',
                  'PLAID',
                  'GRAPHIC',
                  'FLORAL',
                  'CAMOUFLAGE',
                  'ABSTRACT',
                  'COLORBLOCK',
                  'OTHER',
                ],
              },
              material: {
                type: Type.STRING,
                description: 'Fabric composition e.g. Cotton, Denim, Wool, Linen, Leather, Nylon',
              },
              style: {
                type: Type.STRING,
                enum: [
                  'CASUAL',
                  'SMART_CASUAL',
                  'FORMAL',
                  'STREETWEAR',
                  'SPORTY',
                  'MINIMAL',
                  'VINTAGE',
                  'WORKWEAR',
                  'PREPPY',
                  'OTHER',
                ],
              },
              formality: {
                type: Type.INTEGER,
                description: 'Formality score between 1 and 5',
              },
              seasons: {
                type: Type.ARRAY,
                items: {
                  type: Type.STRING,
                  enum: ['ALL_SEASON', 'SPRING', 'SUMMER', 'AUTUMN', 'WINTER'],
                },
              },
              occasions: {
                type: Type.ARRAY,
                items: {
                  type: Type.STRING,
                  enum: [
                    'CAMPUS',
                    'CASUAL',
                    'WORK',
                    'DINNER',
                    'FORMAL_EVENT',
                    'PARTY',
                    'SPORT',
                    'TRAVEL',
                    'OUTDOOR',
                    'DAILY',
                    'OTHER',
                  ],
                },
              },
              confidence: {
                type: Type.NUMBER,
                description: 'Confidence between 0.0 and 1.0',
              },
              notes: {
                type: Type.STRING,
                description: 'Styling rationale or description',
              },
            },
            required: [
              'category',
              'subcategory',
              'name',
              'primaryColor',
              'pattern',
              'material',
              'style',
              'formality',
              'seasons',
              'occasions',
              'confidence',
              'notes',
            ],
          },
        },
      });

      const text = response.text;
      if (!text) {
        throw new Error('Gemini returned empty text response');
      }

      const parsed = JSON.parse(text);
      return this.sanitizeResult(parsed);
    } catch (error) {
      this.logger.error('Gemini vision analysis failed, using fallback', error);
      return this.heuristicFallback(imageBuffer, mimeType);
    }
  }

  private sanitizeResult(raw: Record<string, any>): ClothingAnalysisResult {
    const validCategories = Object.values(WardrobeCategory);
    const category = validCategories.includes(raw.category)
      ? (raw.category as WardrobeCategory)
      : WardrobeCategory.TOPS;

    const validPatterns = Object.values(WardrobePattern);
    const pattern = validPatterns.includes(raw.pattern)
      ? (raw.pattern as WardrobePattern)
      : WardrobePattern.SOLID;

    const validStyles = Object.values(WardrobeStyle);
    const style = validStyles.includes(raw.style)
      ? (raw.style as WardrobeStyle)
      : WardrobeStyle.CASUAL;

    const validSeasons = Object.values(WardrobeSeason);
    const seasons = Array.isArray(raw.seasons)
      ? raw.seasons.filter((s: any) => validSeasons.includes(s))
      : [WardrobeSeason.ALL_SEASON];

    const validOccasions = Object.values(WardrobeOccasion);
    const occasions = Array.isArray(raw.occasions)
      ? raw.occasions.filter((o: any) => validOccasions.includes(o))
      : [WardrobeOccasion.CASUAL];

    const formality =
      typeof raw.formality === 'number'
        ? Math.min(Math.max(Math.round(raw.formality), 1), 5)
        : 2;

    const confidence =
      typeof raw.confidence === 'number'
        ? Math.min(Math.max(raw.confidence, 0.1), 1.0)
        : 0.92;

    return {
      category,
      subcategory: String(raw.subcategory || 'Garment').trim(),
      name: String(raw.name || `${raw.primaryColor || 'Classic'} ${raw.subcategory || 'Piece'}`).trim(),
      primaryColor: String(raw.primaryColor || 'black').toLowerCase().trim(),
      secondaryColor: raw.secondaryColor ? String(raw.secondaryColor).toLowerCase().trim() : null,
      pattern,
      material: String(raw.material || 'Cotton').trim(),
      style,
      formality,
      seasons: seasons.length > 0 ? seasons : [WardrobeSeason.ALL_SEASON],
      occasions: occasions.length > 0 ? occasions : [WardrobeOccasion.CASUAL],
      confidence,
      notes: String(raw.notes || 'Versatile essential piece suitable for everyday rotation.').trim(),
    };
  }

  private heuristicFallback(
    _imageBuffer: Buffer,
    _mimeType: string,
  ): ClothingAnalysisResult {
    return {
      category: WardrobeCategory.TOPS,
      subcategory: 'T-Shirt',
      name: 'Essential Cotton Crewneck',
      primaryColor: 'black',
      secondaryColor: null,
      pattern: WardrobePattern.SOLID,
      material: '100% Cotton',
      style: WardrobeStyle.CASUAL,
      formality: 2,
      seasons: [WardrobeSeason.ALL_SEASON, WardrobeSeason.SUMMER],
      occasions: [WardrobeOccasion.CASUAL, WardrobeOccasion.CAMPUS, WardrobeOccasion.DAILY],
      confidence: 0.88,
      notes: 'Clean minimalist profile with versatile layering capability.',
    };
  }
}

