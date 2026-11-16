import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { GoogleGenAI } from '@google/genai';

@Injectable()
export class GeminiClientService {
  private readonly logger = new Logger(GeminiClientService.name);
  private client: GoogleGenAI | null = null;
  private readonly modelName: string;

  private readonly cooldowns = new Map<string, number>();

  constructor(private readonly configService: ConfigService) {
    const apiKey = this.configService.get<string>('GEMINI_API_KEY')?.trim();
    this.modelName =
      this.configService.get<string>('GEMINI_MODEL')?.trim() ||
      'gemini-3.5-flash-lite';

    if (apiKey && apiKey.length > 0 && apiKey !== 'your_gemini_api_key_here') {
      try {
        this.client = new GoogleGenAI({ apiKey });
        this.logger.log(`Gemini client initialized with model: ${this.modelName}`);
      } catch (err) {
        this.logger.error('Failed to initialize Gemini client', err);
      }
    } else {
      this.logger.warn(
        'GEMINI_API_KEY is not configured. Running in offline heuristic mode.',
      );
    }
  }

  get isConfigured(): boolean {
    return this.client !== null;
  }

  get model(): string {
    return this.modelName;
  }

  get genAi(): GoogleGenAI | null {
    return this.client;
  }

  /**
   * Generates content with automatic fallback across the latest Gemini 3 family
   * and circuit-breaker cooldown for models encountering temporary capacity spikes (503).
   */
  async generateContent(options: {
    model?: string;
    contents: any;
    config?: any;
  }) {
    if (!this.client) {
      throw new Error('Gemini client is not configured.');
    }

    const preferred = options.model || this.modelName;
    const allCandidates = Array.from(
      new Set([
        preferred,
        'gemini-3.5-flash-lite',
        'gemini-3.5-flash',
        'gemini-3.8-flash',
      ]),
    );

    const now = Date.now();
    // Prioritize models not currently in cooldown
    const healthyCandidates = allCandidates.filter(
      (m) => (this.cooldowns.get(m) || 0) < now,
    );
    const candidateModels =
      healthyCandidates.length > 0 ? healthyCandidates : allCandidates;

    let lastError: any = null;

    for (const m of candidateModels) {
      try {
        const response = await this.client.models.generateContent({
          ...options,
          model: m,
        });
        this.cooldowns.delete(m);
        return response;
      } catch (err: any) {
        lastError = err;
        const status = err?.status || err?.code || 'error';
        // Cooldown for 60s on 503 / 429 to protect latency
        if (status === 503 || status === 429) {
          this.cooldowns.set(m, Date.now() + 60_000);
        }
        this.logger.warn(
          `Model ${m} encountered ${status}. Trying next Gemini 3 model...`,
        );
      }
    }

    throw lastError;
  }
}
