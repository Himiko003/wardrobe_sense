import {
  BadRequestException,
  Body,
  Controller,
  HttpCode,
  HttpStatus,
  Optional,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import { plainToInstance } from 'class-transformer';
import { validate, type ValidationError } from 'class-validator';
import { AccessTokenGuard } from '../auth/security/access-token.guard.js';
import type { AuthenticatedRequest } from '../auth/security/access-token.guard.js';
import { AuthRateLimiterService } from '../auth/security/auth-rate-limiter.service.js';
import {
  MAX_IMAGE_UPLOAD_BYTES,
  validateImageBufferOrThrow,
} from '../common/utils/image-validation.js';
import { ClothingAnalyzerService } from './clothing-analyzer.service.js';
import { StylistChatService } from './stylist-chat.service.js';
import { StylistChatDto, CritiqueOutfitDto } from './dto/stylist-chat.dto.js';
import { AnalyzeClothingBase64Dto } from './dto/clothing-analysis.dto.js';

@Controller('ai')
@UseGuards(AccessTokenGuard)
export class AiController {
  constructor(
    private readonly clothingAnalyzer: ClothingAnalyzerService,
    private readonly stylistChat: StylistChatService,
    @Optional() private readonly rateLimiter?: AuthRateLimiterService,
  ) {}

  @Post('analyze-clothing')
  @HttpCode(HttpStatus.OK)
  async analyzeClothing(@Req() request: AuthenticatedRequest) {
    this.enforceAiRateLimit(request, 'analyze');

    const isMultipart =
      typeof (request as any).isMultipart === 'function' &&
      (request as any).isMultipart();

    if (isMultipart) {
      let fileBuffer: Buffer | null = null;
      let declaredMime: string | undefined;

      if (typeof (request as any).parts === 'function') {
        for await (const part of (request as any).parts()) {
          if (part.type !== 'file') {
            continue;
          }
          if (part.fieldname !== 'file') {
            // Drain unread stream before rejecting unexpected field
            await part.toBuffer().catch(() => undefined);
            throw new BadRequestException(
              `Unexpected multipart file field "${part.fieldname}". Expected "file".`,
            );
          }
          if (fileBuffer !== null) {
            await part.toBuffer().catch(() => undefined);
            throw new BadRequestException(
              'Only a single image file is allowed.',
            );
          }
          fileBuffer = await part.toBuffer();
          declaredMime = part.mimetype;
        }
      } else if (typeof (request as any).file === 'function') {
        const part = await (request as any).file();
        if (part) {
          if (part.fieldname && part.fieldname !== 'file') {
            throw new BadRequestException(
              `Unexpected multipart file field "${part.fieldname}". Expected "file".`,
            );
          }
          fileBuffer = await part.toBuffer();
          declaredMime = part.mimetype;
        }
      }

      if (!fileBuffer) {
        throw new BadRequestException('Image file is required.');
      }

      const inspected = validateImageBufferOrThrow(
        fileBuffer,
        declaredMime,
        MAX_IMAGE_UPLOAD_BYTES,
      );
      return this.clothingAnalyzer.analyzeClothing(
        fileBuffer,
        inspected.mimeType,
      );
    }

    const contentType = String(
      (request as any).headers?.['content-type'] ?? '',
    ).toLowerCase();

    if (!contentType.includes('application/json')) {
      throw new BadRequestException(
        'Unsupported Content-Type. Use multipart/form-data or application/json.',
      );
    }

    const rawBody = (request as any).body;
    if (!rawBody || typeof rawBody !== 'object' || Array.isArray(rawBody)) {
      throw new BadRequestException(
        'Either multipart image file or JSON imageBase64 payload is required.',
      );
    }

    const dto = plainToInstance(AnalyzeClothingBase64Dto, rawBody);
    const errors = await validate(dto, {
      whitelist: true,
      forbidNonWhitelisted: true,
    });
    if (errors.length > 0) {
      throw new BadRequestException(this.flattenValidationErrors(errors));
    }

    const cleanBase64 = dto.imageBase64
      .trim()
      .replace(/^data:image\/(?:jpeg|jpg|png|webp);base64,/i, '');

    if (
      cleanBase64.length === 0 ||
      cleanBase64.length % 4 !== 0 ||
      !/^[A-Za-z0-9+/]+={0,2}$/.test(cleanBase64)
    ) {
      throw new BadRequestException('Invalid base64 image payload.');
    }

    const buffer = Buffer.from(cleanBase64, 'base64');
    const inspected = validateImageBufferOrThrow(
      buffer,
      dto.mimeType,
      MAX_IMAGE_UPLOAD_BYTES,
    );
    return this.clothingAnalyzer.analyzeClothing(buffer, inspected.mimeType);
  }

  @Post('stylist/chat')
  @HttpCode(HttpStatus.OK)
  async chat(
    @Req() request: AuthenticatedRequest,
    @Body() input: StylistChatDto,
  ) {
    this.enforceAiRateLimit(request, 'chat');
    return this.stylistChat.chat(
      request.auth.userId,
      input.message,
      input.history,
    );
  }

  @Post('critique-outfit')
  @HttpCode(HttpStatus.OK)
  async critiqueOutfit(
    @Req() request: AuthenticatedRequest,
    @Body() input: CritiqueOutfitDto,
  ) {
    this.enforceAiRateLimit(request, 'critique');
    return this.stylistChat.critiqueOutfit(
      request.auth.userId,
      input.itemIds,
      input.occasion,
      input.temperatureC,
    );
  }

  private enforceAiRateLimit(
    request: AuthenticatedRequest,
    operation: 'analyze' | 'chat' | 'critique',
  ): void {
    if (!this.rateLimiter) {
      return;
    }
    const userId = request.auth?.userId ?? 'anonymous';
    const clientIp =
      (request as any).ip ||
      (request as any).headers?.['x-forwarded-for'] ||
      'unknown';

    this.rateLimiter.consume(`ai:${operation}:user:${userId}`, 20, 60_000);
    this.rateLimiter.consume(`ai:${operation}:ip:${clientIp}`, 30, 60_000);
  }

  private flattenValidationErrors(errors: ValidationError[]): string[] {
    const messages: string[] = [];
    for (const err of errors) {
      if (err.constraints) {
        messages.push(...Object.values(err.constraints));
      }
      if (err.children && err.children.length > 0) {
        messages.push(...this.flattenValidationErrors(err.children));
      }
    }
    return messages.length > 0 ? messages : ['Validation failed.'];
  }
}
