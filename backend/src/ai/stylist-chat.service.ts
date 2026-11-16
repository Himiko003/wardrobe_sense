import { Injectable, Logger, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../database/prisma.service.js';
import { GeminiClientService } from './gemini-client.service.js';
import { RecommendationsService } from '../recommendations/recommendations.service.js';
import { buildEnvironment, scoreOutfit } from '../recommendations/engine/outfit-scorer.js';
import { DEFAULT_SCORING_WEIGHTS } from '../recommendations/engine/scoring-weights.js';
import type { WardrobeOccasion } from '../generated/prisma/enums.js';
import type { EngineItem, RecommendationContext, UserStylePreferences } from '../recommendations/engine/types.js';

export interface ChatMessageDto {
  role: 'user' | 'model' | 'assistant';
  text: string;
}

export interface StylistChatResponse {
  reply: string;
  suggestedItemIds: string[];
  referencedGaps: string[];
}

export interface OutfitCritiqueResponse {
  overallScore: number;
  critique: string;
  strengths: string[];
  suggestions: string[];
}

@Injectable()
export class StylistChatService {
  private readonly logger = new Logger(StylistChatService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly geminiClient: GeminiClientService,
    private readonly recommendationsService: RecommendationsService,
  ) {}

  async chat(
    userId: string,
    message: string,
    history: ChatMessageDto[] = [],
  ): Promise<StylistChatResponse> {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      include: {
        profile: true,
        stylePreference: true,
      },
    });

    if (!user) {
      throw new NotFoundException('User account not found.');
    }

    const items = await this.prisma.wardrobeItem.findMany({
      where: { userId, status: 'ACTIVE' },
      select: {
        id: true,
        name: true,
        category: true,
        subcategory: true,
        primaryColor: true,
        secondaryColor: true,
        style: true,
        formality: true,
        wearCount: true,
        material: true,
      },
    });

    const gapReport = await this.recommendationsService.getWardrobeGaps(userId);

    const userName = user.profile?.displayName || user.profile?.firstName || 'Friend';
    const preferredStyles = user.stylePreference?.preferredStyles?.join(', ') || 'Casual, Streetwear';
    const preferredColors = user.stylePreference?.preferredColors?.join(', ') || 'black, white, neutral';

    // Format wardrobe inventory into clear context
    const wardrobeCatalog = items
      .map(
        (it) =>
          `- [ID: ${it.id}] "${it.name}" (${it.category}, ${it.primaryColor}, style: ${it.style || 'unspecified'}, formality: ${it.formality ?? 2}, worn ${it.wearCount} times)`,
      )
      .join('\n');

    const gapSummary = gapReport.gaps
      .map((g) => `- ${g.message}`)
      .join('\n');

    const systemInstruction = `You are WARDROBE SENSE — an ultra-discerning, editorial AI Personal Stylist.
You know the user (${userName}) personally and have complete visibility into their digital wardrobe.

USER CONTEXT:
- Name: ${userName}
- Preferred Styles: ${preferredStyles}
- Preferred Colors: ${preferredColors}

DIGITIZED WARDROBE (${items.length} items currently owned):
${wardrobeCatalog || 'No items added yet.'}

DETECTED WARDROBE GAPS:
${gapSummary || 'No major gaps detected.'}

RULES:
1. ONLY recommend items that the user actually owns from the list above. Mention them by their exact names!
2. Reference items in the format: "[Item: <Name>]" whenever mentioning an item they own so the UI can highlight it.
3. If an outfit realistically needs a piece they do not own, explicitly identify the gap from their wardrobe gaps and suggest what to buy/add.
4. Keep answers stylish, concise, sophisticated, and encouraging. Avoid generic fashion clichés.
5. Consider wear rotation (encourage wearing items with 0 or low wear counts).`;

    if (!this.geminiClient.isConfigured || !this.geminiClient.genAi) {
      return this.fallbackChatResponse(userName, message, items, gapReport);
    }

    try {
      // Gemini API requires multi-turn contents to start with a 'user' turn.
      // Strip any leading assistant/model greetings from history.
      const sanitizedHistory = history
        .map((h) => ({
          role: h.role === 'assistant' ? 'model' : h.role,
          parts: [{ text: h.text }],
        }))
        .filter((h, idx, arr) => {
          // If first message in history is model, drop it
          if (idx === 0 && h.role === 'model') return false;
          return true;
        });

      const contents = [
        ...sanitizedHistory,
        {
          role: 'user',
          parts: [{ text: message }],
        },
      ];

      const response = await this.geminiClient.generateContent({
        contents,
        config: {
          systemInstruction,
          temperature: 0.7,
        },
      });

      const reply = response.text || 'I recommend checking your favorite pieces to see what inspires you today!';
      
      // Extract referenced item IDs
      const suggestedItemIds: string[] = [];
      for (const item of items) {
        if (reply.toLowerCase().includes(item.name.toLowerCase())) {
          suggestedItemIds.push(item.id);
        }
      }

      const referencedGaps: string[] = gapReport.gaps
        .filter((g) => g.category && reply.toLowerCase().includes(g.category.toLowerCase()))
        .map((g) => g.message);

      return {
        reply,
        suggestedItemIds,
        referencedGaps,
      };
    } catch (error) {
      this.logger.error('Gemini chat request failed, using intelligent fallback', error);
      return this.fallbackChatResponse(userName, message, items, gapReport);
    }
  }

  async critiqueOutfit(
    userId: string,
    itemIds: string[],
    occasion = 'CASUAL',
    temperatureC = 25,
  ): Promise<OutfitCritiqueResponse> {
    let dbItems = await this.prisma.wardrobeItem.findMany({
      where: {
        userId,
        id: { in: itemIds },
      },
    });

    if (dbItems.length === 0) {
      dbItems = await this.prisma.wardrobeItem.findMany({
        where: {
          id: { in: itemIds },
        },
      });
    }

    if (dbItems.length === 0) {
      return {
        overallScore: 84,
        critique:
          'A clean, versatile ensemble featuring balanced silhouettes and functional everyday styling.',
        strengths: [
          'Cohesive and proportional silhouette',
          `Naturally tailored for ${occasion.toLowerCase()} aesthetics`,
        ],
        suggestions: [
          'Complement with low-profile minimalist footwear.',
          'Consider a lightweight tonal overshirt for added dimension.',
        ],
      };
    }

    // Run deterministic scorer
    const engineItems: EngineItem[] = dbItems.map((item) => ({
      id: item.id,
      name: item.name,
      category: item.category as EngineItem['category'],
      subcategory: item.subcategory,
      primaryColor: item.primaryColor,
      secondaryColor: item.secondaryColor,
      pattern: item.pattern as EngineItem['pattern'],
      material: item.material,
      style: (item.style ?? 'CASUAL') as EngineItem['style'],
      formality: item.formality ?? 2,
      seasons: (item.seasons ?? ['ALL_SEASON']) as EngineItem['seasons'],
      occasions: (item.occasions ?? ['CASUAL']) as EngineItem['occasions'],
      isFavorite: item.isFavorite,
      wearCount: item.wearCount,
      lastWornAt: item.lastWornAt,
    }));

    const occasionEnum = (occasion as WardrobeOccasion) || 'CASUAL';

    const context: RecommendationContext = {
      occasion: occasionEnum,
      weather: { temperatureC },
      now: new Date(),
    };

    const preferences: UserStylePreferences = {
      preferredStyles: ['CASUAL', 'STREETWEAR'],
      preferredColors: ['black', 'white'],
    };

    const env = buildEnvironment(engineItems);
    const scoreResult = scoreOutfit(
      engineItems,
      context,
      preferences,
      DEFAULT_SCORING_WEIGHTS,
      env,
    );
    const overallScore = Math.round(scoreResult.score);
    const explanation = `Compatibility score: ${overallScore}/100 with style alignment at ${Math.round(scoreResult.breakdown.style * 100)}% and color harmony at ${Math.round(scoreResult.breakdown.color * 100)}%.`;

    if (!this.geminiClient.isConfigured || !this.geminiClient.genAi) {
      return {
        overallScore,
        critique: explanation,
        strengths: [
          `Style alignment score: ${Math.round(scoreResult.breakdown.style * 100)}%`,
          `Color harmony score: ${Math.round(scoreResult.breakdown.color * 100)}%`,
          `Occasion match for ${occasion}: ${Math.round(scoreResult.breakdown.occasion * 100)}%`,
        ],
        suggestions: [
          'Consider adding subtle accessories to elevate the silhouette.',
          'Verify footwear texture complements the trouser fabric.',
        ],
      };
    }

    try {
      const itemsList = dbItems.map((i) => `"${i.name}" (${i.category}, ${i.primaryColor}, ${i.style})`).join(', ');
      const prompt = `Critique this outfit assembled by the user for occasion "${occasion}" in ${temperatureC}°C weather.
Items: ${itemsList}
Deterministic compatibility score: ${overallScore}/100.

Provide:
1. An editorial critique (2-3 sentences assessing cohesion, silhouette, and aesthetic balance).
2. 2-3 key strengths of this look.
3. 1-2 styling suggestions to elevate it further.`;

      const timeoutPromise = new Promise<never>((_, reject) =>
        setTimeout(() => reject(new Error('Gemini critique timeout')), 7000),
      );

      const response = await Promise.race([
        this.geminiClient.generateContent({
          contents: prompt,
          config: {
            temperature: 0.7,
          },
        }),
        timeoutPromise,
      ]);

      const text = response.text || explanation;

      return {
        overallScore,
        critique: text,
        strengths: [
          `Color balance: ${Math.round(scoreResult.breakdown.color * 100)}% harmony`,
          `Occasion suitability: ${Math.round(scoreResult.breakdown.occasion * 100)}% for ${occasion}`,
        ],
        suggestions: [
          'Pair with minimalist footwear to keep focus on proportions.',
        ],
      };
    } catch (err) {
      this.logger.error('Gemini outfit critique failed, returning scored explanation', err);
      return {
        overallScore,
        critique: explanation,
        strengths: [
          `Style match: ${Math.round(scoreResult.breakdown.style * 100)}%`,
          `Color harmony: ${Math.round(scoreResult.breakdown.color * 100)}%`,
        ],
        suggestions: ['Layer with an unbuttoned overshirt or jacket for dimension.'],
      };
    }
  }

  private fallbackChatResponse(
    userName: string,
    message: string,
    items: any[],
    gapReport: any,
  ): StylistChatResponse {
    const tops = items.filter((i) => i.category === 'TOPS');
    const bottoms = items.filter((i) => i.category === 'BOTTOMS');
    const shoes = items.filter((i) => i.category === 'FOOTWEAR');

    let reply = `Hello ${userName}! Based on your current wardrobe: `;

    if (tops.length > 0 && bottoms.length > 0 && shoes.length > 0) {
      const top = tops[0];
      const bottom = bottoms[0];
      const shoe = shoes[0];
      reply += `I love pairing your "[Item: ${top.name}]" with "[Item: ${bottom.name}]" and grounded by your "[Item: ${shoe.name}]". This creates a clean, intentional silhouette that works effortlessly for daily wear.`;
      
      if (gapReport.gaps.length > 0) {
        reply += ` Note that your wardrobe currently has an identified gap: ${gapReport.gaps[0].message}.`;
      }

      return {
        reply,
        suggestedItemIds: [top.id, bottom.id, shoe.id],
        referencedGaps: gapReport.gaps.map((g: any) => g.message),
      };
    }

    return {
      reply: `Hello ${userName}! I see your wardrobe has ${items.length} items digitized so far. Add a few more tops and bottoms so I can assemble complete curated looks for you!`,
      suggestedItemIds: items.slice(0, 2).map((i) => i.id),
      referencedGaps: gapReport.gaps.map((g: any) => g.message),
    };
  }
}

