import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';

import { AccessTokenGuard } from '../auth/security/access-token.guard.js';
import type { AuthenticatedRequest } from '../auth/security/access-token.guard.js';

import { GenerateOutfitsDto } from './dto/generate-outfits.dto.js';
import { RecommendationsService } from './recommendations.service.js';

@Controller('recommendations')
@UseGuards(AccessTokenGuard)
export class RecommendationsController {
  constructor(
    private readonly recommendationsService: RecommendationsService,
  ) {}

  @Post('outfits')
  @HttpCode(HttpStatus.OK)
  async generateOutfits(
    @Req() request: AuthenticatedRequest,
    @Body() input: GenerateOutfitsDto,
  ) {
    return this.recommendationsService.generateOutfits(
      request.auth.userId,
      input,
    );
  }

  @Get('wardrobe-gaps')
  async getWardrobeGaps(@Req() request: AuthenticatedRequest) {
    return this.recommendationsService.getWardrobeGaps(request.auth.userId);
  }
}

