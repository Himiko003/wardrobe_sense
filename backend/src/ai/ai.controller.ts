import {
  BadRequestException,
  Body,
  Controller,
  HttpCode,
  HttpStatus,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import { AccessTokenGuard } from '../auth/security/access-token.guard.js';
import type { AuthenticatedRequest } from '../auth/security/access-token.guard.js';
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
  ) {}

  @Post('analyze-clothing')
  @HttpCode(HttpStatus.OK)
  async analyzeClothing(
    @Req() request: AuthenticatedRequest,
    @Body() body?: AnalyzeClothingBase64Dto,
  ) {
    const isMultipart =
      typeof (request as any).isMultipart === 'function' &&
      (request as any).isMultipart();

    if (isMultipart) {
      const part = await (request as any).file();
      if (!part) {
        throw new BadRequestException('Image file is required');
      }
      const buffer = await part.toBuffer();
      return this.clothingAnalyzer.analyzeClothing(
        buffer,
        part.mimetype || 'image/jpeg',
      );
    }

    if (body?.imageBase64) {
      const mimeType = body.mimeType || 'image/jpeg';
      const cleanBase64 = body.imageBase64.replace(
        /^data:image\/\w+;base64,/,
        '',
      );
      const buffer = Buffer.from(cleanBase64, 'base64');
      return this.clothingAnalyzer.analyzeClothing(buffer, mimeType);
    }

    throw new BadRequestException(
      'Either multipart image file or imageBase64 payload is required.',
    );
  }

  @Post('stylist/chat')
  @HttpCode(HttpStatus.OK)
  async chat(
    @Req() request: AuthenticatedRequest,
    @Body() input: StylistChatDto,
  ) {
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
    return this.stylistChat.critiqueOutfit(
      request.auth.userId,
      input.itemIds,
      input.occasion,
      input.temperatureC,
    );
  }
}

