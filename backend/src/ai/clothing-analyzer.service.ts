import {
  BadGatewayException,
  GatewayTimeoutException,
  HttpException,
  HttpStatus,
  Injectable,
  Logger,
  ServiceUnavailableException,
  UnprocessableEntityException,
} from '@nestjs/common';
import { Type } from '@google/genai';
import {
  GeminiClientService,
  GeminiEmptyResponseError,
  GeminiQuotaError,
  GeminiSafetyBlockedError,
  GeminiTimeoutError,
} from './gemini-client.service.js';
import {
  WardrobeCategory,
  WardrobeOccasion,
  WardrobePattern,
  WardrobeSeason,
  WardrobeStyle,
} from '../generated/prisma/enums.js';

export type AiAnalysisSource = 'GEMINI' | 'FALLBACK' | 'MOCK';

export interface ClothingAnalysisResult {
  analysisSource: AiAnalysisSource;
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
      this.logger.log(
        'Gemini client unavailable, returning transparent FALLBACK estimate',
      );
      return this.heuristicFallback();
    }

    try {
      const prompt = `Analyze this clothing garment image and detect structured fashion attributes.
Determine the garment category, subcategory, primary color, secondary color (if any), pattern, likely material (leave empty string "" if material cannot be inferred visually), style, formality rating (1=very casual, 2=casual/streetwear, 3=smart casual, 4=business/formal, 5=black tie), seasons, and appropriate occasions.
Generate an editorial item title and concise styling notes.`;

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
          temperature: 0.2,
          maxOutputTokens: 512,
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
                description:
                  'Specific subcategory like T-Shirt, Chinos, Denim Jacket, Sneakers',
              },
              name: {
                type: Type.STRING,
                description: 'Editorial garment title',
              },
              primaryColor: {
                type: Type.STRING,
                description:
                  'Dominant lowercase color name (e.g. black, navy, white, beige, olive, grey)',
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
                  'FLORAL',
                  'GRAPHIC',
                  'TEXTURED',
                  'OTHER',
                ],
              },
              material: {
                type: Type.STRING,
                description:
                  'Visually inferred fabric/material or empty string if uncertain',
              },
              style: {
                type: Type.STRING,
                enum: [
                  'CASUAL',
                  'FORMAL',
                  'STREETWEAR',
                  'MINIMALIST',
                  'SPORTY',
                  'VINTAGE',
                  'CHIC',
                ],
              },
              formality: {
                type: Type.INTEGER,
                description: 'Formality rating 1-5',
              },
              seasons: {
                type: Type.ARRAY,
                items: {
                  type: Type.STRING,
                  enum: ['SPRING', 'SUMMER', 'AUTUMN', 'WINTER', 'ALL_SEASON'],
                },
              },
              occasions: {
                type: Type.ARRAY,
                items: {
                  type: Type.STRING,
                  enum: [
                    'CASUAL',
                    'CAMPUS',
                    'WORK',
                    'DINNER',
                    'PARTY',
                    'SPORT',
                    'TRAVEL',
                    'DAILY',
                  ],
                },
              },
              confidence: {
                type: Type.NUMBER,
                description: 'Model heuristic confidence 0.0 to 1.0',
              },
              notes: {
                type: Type.STRING,
                description: 'Concise editorial description',
              },
            },
            required: [
              'category',
              'subcategory',
              'name',
              'primaryColor',
              'pattern',
              'style',
              'formality',
              'seasons',
              'occasions',
              'notes',
            ],
          },
        },
      });

      const text = response?.text;
      if (!text) {
        throw new GeminiEmptyResponseError();
      }

      let parsed: unknown;
      try {
        parsed = JSON.parse(text);
      } catch {
        throw new BadGatewayException(
          'AI returned malformed clothing analysis output.',
        );
      }

      if (!parsed || typeof parsed !== 'object' || Array.isArray(parsed)) {
        throw new BadGatewayException(
          'AI returned unexpected structured analysis format.',
        );
      }

      return this.sanitizeResult(parsed as Record<string, unknown>);
    } catch (error) {
      if (error instanceof HttpException) {
        throw error;
      }
      if (error instanceof GeminiSafetyBlockedError) {
        throw new UnprocessableEntityException(
          'This image could not be analyzed due to AI safety filters. You can enter the details manually.',
        );
      }
      if (error instanceof GeminiTimeoutError) {
        throw new GatewayTimeoutException(
          'AI clothing analysis timed out. Please retry or enter details manually.',
        );
      }
      if (error instanceof GeminiQuotaError) {
        throw new HttpException(
          'AI clothing analysis rate limit reached. Please wait a moment or enter details manually.',
          HttpStatus.TOO_MANY_REQUESTS,
        );
      }
      if (error instanceof GeminiEmptyResponseError) {
        throw new BadGatewayException(
          'AI returned an empty clothing analysis response. Please retry or enter details manually.',
        );
      }

      this.logger.error('Gemini vision analysis failed', error);
      throw new ServiceUnavailableException(
        'AI clothing analysis is temporarily unavailable. Please retry or enter details manually.',
      );
    }
  }

  sanitizeResult(raw: Record<string, unknown>): ClothingAnalysisResult {
    const validCategories = Object.values(WardrobeCategory);
    const category = validCategories.includes(raw.category as WardrobeCategory)
      ? (raw.category as WardrobeCategory)
      : WardrobeCategory.TOPS;

    const validPatterns = Object.values(WardrobePattern);
    const pattern = validPatterns.includes(raw.pattern as WardrobePattern)
      ? (raw.pattern as WardrobePattern)
      : WardrobePattern.SOLID;

    const validStyles = Object.values(WardrobeStyle);
    const style = validStyles.includes(raw.style as WardrobeStyle)
      ? (raw.style as WardrobeStyle)
      : WardrobeStyle.CASUAL;

    const validSeasons = Object.values(WardrobeSeason);
    const seasons = Array.isArray(raw.seasons)
      ? raw.seasons.filter((s): s is WardrobeSeason =>
          validSeasons.includes(s as WardrobeSeason),
        )
      : [WardrobeSeason.ALL_SEASON];

    const validOccasions = Object.values(WardrobeOccasion);
    const occasions = Array.isArray(raw.occasions)
      ? raw.occasions.filter((o): o is WardrobeOccasion =>
          validOccasions.includes(o as WardrobeOccasion),
        )
      : [WardrobeOccasion.CASUAL];

    const formality =
      typeof raw.formality === 'number' && Number.isFinite(raw.formality)
        ? Math.min(Math.max(Math.round(raw.formality), 1), 5)
        : 2;

    const confidence =
      typeof raw.confidence === 'number' && Number.isFinite(raw.confidence)
        ? Math.min(Math.max(raw.confidence, 0.1), 1.0)
        : 0;

    const rawSubcategory =
      typeof raw.subcategory === 'string' ? raw.subcategory.trim() : '';
    const rawPrimaryColor =
      typeof raw.primaryColor === 'string'
        ? raw.primaryColor.toLowerCase().trim()
        : '';
    const rawName = typeof raw.name === 'string' ? raw.name.trim() : '';
    const rawMaterial =
      typeof raw.material === 'string' ? raw.material.trim() : '';
    const rawNotes = typeof raw.notes === 'string' ? raw.notes.trim() : '';

    return {
      analysisSource: 'GEMINI',
      category,
      subcategory: rawSubcategory || 'Garment',
      name:
        rawName ||
        `${rawPrimaryColor || 'Classic'} ${rawSubcategory || 'Piece'}`.trim(),
      primaryColor: rawPrimaryColor || 'black',
      secondaryColor:
        typeof raw.secondaryColor === 'string' &&
        raw.secondaryColor.trim().length > 0 &&
        raw.secondaryColor.trim().toLowerCase() !== 'null'
          ? raw.secondaryColor.toLowerCase().trim()
          : null,
      pattern,
      material: rawMaterial,
      style,
      formality,
      seasons: seasons.length > 0 ? seasons : [WardrobeSeason.ALL_SEASON],
      occasions: occasions.length > 0 ? occasions : [WardrobeOccasion.CASUAL],
      confidence,
      notes: rawNotes,
    };
  }

  private heuristicFallback(): ClothingAnalysisResult {
    return {
      analysisSource: 'FALLBACK',
      category: WardrobeCategory.TOPS,
      subcategory: 'T-Shirt',
      name: 'Casual Top Estimate',
      primaryColor: 'black',
      secondaryColor: null,
      pattern: WardrobePattern.SOLID,
      material: '',
      style: WardrobeStyle.CASUAL,
      formality: 2,
      seasons: [WardrobeSeason.ALL_SEASON],
      occasions: [WardrobeOccasion.CASUAL],
      confidence: 0,
      notes:
        'Local fallback estimate because AI Vision is not configured. Review and edit attributes manually.',
    };
  }
}
