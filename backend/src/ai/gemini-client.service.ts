import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { GoogleGenAI } from '@google/genai';
import {
  DEFAULT_GEMINI_MODEL,
  DEFAULT_GEMINI_TIMEOUT_MS,
} from '../config/config.module.js';

export class GeminiSafetyBlockedError extends Error {
  constructor(message = 'Request blocked by AI safety filters.') {
    super(message);
    this.name = 'GeminiSafetyBlockedError';
  }
}

export class GeminiEmptyResponseError extends Error {
  constructor(message = 'AI provider returned an empty response.') {
    super(message);
    this.name = 'GeminiEmptyResponseError';
  }
}

export class GeminiTimeoutError extends Error {
  constructor(message = 'AI provider request timed out.') {
    super(message);
    this.name = 'GeminiTimeoutError';
  }
}

export class GeminiQuotaError extends Error {
  readonly retryAfterMs?: number;
  constructor(
    message = 'AI provider rate limit or quota exceeded.',
    retryAfterMs?: number,
  ) {
    super(message);
    this.name = 'GeminiQuotaError';
    this.retryAfterMs = retryAfterMs;
  }
}

const SAFETY_FINISH_REASONS = new Set([
  'SAFETY',
  'PROHIBITED_CONTENT',
  'BLOCKLIST',
  'SPII',
]);

@Injectable()
export class GeminiClientService {
  private readonly logger = new Logger(GeminiClientService.name);
  private client: GoogleGenAI | null = null;
  private readonly modelName: string;
  private readonly timeoutMs: number;

  private readonly cooldowns = new Map<string, number>();

  constructor(private readonly configService: ConfigService) {
    const apiKey = this.configService.get<string>('GEMINI_API_KEY')?.trim();
    this.modelName =
      this.configService.get<string>('GEMINI_MODEL')?.trim() ||
      DEFAULT_GEMINI_MODEL;

    const configuredTimeout = Number(
      this.configService.get<number>('GEMINI_TIMEOUT_MS') ??
        DEFAULT_GEMINI_TIMEOUT_MS,
    );
    this.timeoutMs =
      Number.isInteger(configuredTimeout) && configuredTimeout >= 1000
        ? configuredTimeout
        : DEFAULT_GEMINI_TIMEOUT_MS;

    if (apiKey && apiKey.length > 0 && apiKey !== 'your_gemini_api_key_here') {
      try {
        this.client = new GoogleGenAI({ apiKey });
        this.logger.log(
          `Gemini client initialized (model=${this.modelName}, timeoutMs=${this.timeoutMs})`,
        );
      } catch (err) {
        this.logger.error('Failed to initialize Gemini client', err);
      }
    } else {
      this.logger.warn(
        'GEMINI_API_KEY is not configured. Running in offline fallback mode.',
      );
    }
  }

  get isConfigured(): boolean {
    return this.client !== null;
  }

  get model(): string {
    return this.modelName;
  }

  get requestTimeoutMs(): number {
    return this.timeoutMs;
  }

  get genAi(): GoogleGenAI | null {
    return this.client;
  }

  /**
   * Generates content using SDK-native timeout/cancellation, safety inspection,
   * and bounded 429/503 fallback across candidate models.
   * Never retries 400/401/403/404, safety blocks, empty responses, or timeouts.
   */
  async generateContent(options: {
    model?: string;
    contents: any;
    config?: any;
    timeoutMs?: number;
  }) {
    if (!this.client) {
      throw new Error('Gemini client is not configured.');
    }

    const effectiveTimeoutMs = options.timeoutMs ?? this.timeoutMs;
    const preferred = options.model || this.modelName;
    const allCandidates = Array.from(
      new Set([
        preferred,
        DEFAULT_GEMINI_MODEL,
        'gemini-3.5-flash',
        'gemini-3.8-flash',
      ]),
    );

    const now = Date.now();
    const healthyCandidates = allCandidates.filter(
      (m) => (this.cooldowns.get(m) || 0) < now,
    );
    const candidateModels =
      healthyCandidates.length > 0 ? healthyCandidates : allCandidates;

    let lastError: unknown = null;

    for (const m of candidateModels) {
      const startedAt = Date.now();
      const controller = new AbortController();
      const timer = setTimeout(() => controller.abort(), effectiveTimeoutMs);

      try {
        const mergedConfig = {
          ...options.config,
          abortSignal: controller.signal,
          httpOptions: {
            ...options.config?.httpOptions,
            timeout: effectiveTimeoutMs,
          },
        };

        const response = await this.client.models.generateContent({
          model: m,
          contents: options.contents,
          config: mergedConfig,
        });

        const durationMs = Date.now() - startedAt;
        const finishReason =
          response?.candidates?.[0]?.finishReason ?? 'UNKNOWN';
        const blockReason = response?.promptFeedback?.blockReason;

        if (blockReason || SAFETY_FINISH_REASONS.has(String(finishReason))) {
          this.logger.warn(
            JSON.stringify({
              event: 'gemini_generate',
              model: m,
              durationMs,
              outcome: 'SAFETY_BLOCKED',
              finishReason: blockReason || finishReason,
            }),
          );
          throw new GeminiSafetyBlockedError();
        }

        const text = response?.text;
        if (!text || String(text).trim().length === 0) {
          this.logger.warn(
            JSON.stringify({
              event: 'gemini_generate',
              model: m,
              durationMs,
              outcome: 'EMPTY_RESPONSE',
              finishReason,
            }),
          );
          throw new GeminiEmptyResponseError();
        }

        this.cooldowns.delete(m);
        this.logger.log(
          JSON.stringify({
            event: 'gemini_generate',
            model: m,
            durationMs,
            outcome: 'SUCCESS',
            finishReason,
            usageMetadata: response?.usageMetadata
              ? {
                  promptTokenCount: response.usageMetadata.promptTokenCount,
                  candidatesTokenCount:
                    response.usageMetadata.candidatesTokenCount,
                  totalTokenCount: response.usageMetadata.totalTokenCount,
                }
              : undefined,
          }),
        );
        return response;
      } catch (err: any) {
        const durationMs = Date.now() - startedAt;

        if (
          err instanceof GeminiSafetyBlockedError ||
          err instanceof GeminiEmptyResponseError
        ) {
          throw err;
        }

        const isAbortOrTimeout =
          controller.signal.aborted ||
          err?.name === 'AbortError' ||
          err?.name === 'RequestTimeoutError';

        if (isAbortOrTimeout) {
          this.logger.warn(
            JSON.stringify({
              event: 'gemini_generate',
              model: m,
              durationMs,
              outcome: 'TIMEOUT',
            }),
          );
          throw new GeminiTimeoutError(
            `Gemini request timed out after ${effectiveTimeoutMs}ms`,
          );
        }

        const status = Number(err?.status ?? err?.code ?? 0);
        this.logger.warn(
          JSON.stringify({
            event: 'gemini_generate',
            model: m,
            durationMs,
            outcome: 'PROVIDER_ERROR',
            status: status || 'unknown',
          }),
        );

        // Non-retryable client/auth/config errors
        if (status === 400 || status === 401 || status === 403 || status === 404) {
          throw err;
        }

        // Retryable capacity/rate-limit errors (429 / 503)
        if (status === 429 || status === 503) {
          const retryAfterMs = this.parseRetryAfterMs(err);
          const cooldownMs = Math.min(
            Math.max(60_000, retryAfterMs ?? 60_000),
            300_000,
          );
          this.cooldowns.set(m, Date.now() + cooldownMs);
          lastError =
            status === 429
              ? new GeminiQuotaError(
                  err?.message || 'Gemini API rate limit exceeded.',
                  retryAfterMs,
                )
              : err;
          continue;
        }

        lastError = err;
        throw err;
      } finally {
        clearTimeout(timer);
      }
    }

    throw lastError ?? new Error('All Gemini candidate models failed.');
  }

  private parseRetryAfterMs(err: any): number | undefined {
    const rawHeader =
      typeof err?.headers?.get === 'function'
        ? err.headers.get('retry-after')
        : err?.response?.headers?.['retry-after'] ??
          err?.headers?.['retry-after'];
    if (!rawHeader) {
      return undefined;
    }
    const seconds = Number(rawHeader);
    if (Number.isFinite(seconds) && seconds > 0) {
      return Math.round(seconds * 1000);
    }
    const dateMs = Date.parse(String(rawHeader));
    if (Number.isFinite(dateMs)) {
      const diff = dateMs - Date.now();
      return diff > 0 ? diff : undefined;
    }
    return undefined;
  }
}
