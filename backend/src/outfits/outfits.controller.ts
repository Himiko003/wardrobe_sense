import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Query,
  Req,
  UseGuards,
} from '@nestjs/common';

import { AccessTokenGuard } from '../auth/security/access-token.guard.js';
import type { AuthenticatedRequest } from '../auth/security/access-token.guard.js';

import { OutfitQueryDto } from './dto/outfit-query.dto.js';
import { RecordOutfitWearDto } from './dto/record-outfit-wear.dto.js';
import { SaveOutfitDto } from './dto/save-outfit.dto.js';
import { UpdateOutfitDto } from './dto/update-outfit.dto.js';
import { OutfitsService } from './outfits.service.js';

@Controller('outfits')
@UseGuards(AccessTokenGuard)
export class OutfitsController {
  constructor(private readonly outfitsService: OutfitsService) {}

  @Post()
  async save(
    @Req() request: AuthenticatedRequest,
    @Body() input: SaveOutfitDto,
  ) {
    return this.outfitsService.save(request.auth.userId, input);
  }

  @Get()
  async findMany(
    @Req() request: AuthenticatedRequest,
    @Query() query: OutfitQueryDto,
  ) {
    return this.outfitsService.findMany(request.auth.userId, query);
  }

  @Get(':id')
  async findOne(
    @Req() request: AuthenticatedRequest,
    @Param('id', new ParseUUIDPipe()) id: string,
  ) {
    return this.outfitsService.findOne(request.auth.userId, id);
  }

  @Patch(':id')
  async update(
    @Req() request: AuthenticatedRequest,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body() input: UpdateOutfitDto,
  ) {
    return this.outfitsService.update(request.auth.userId, id, input);
  }

  @Delete(':id')
  @HttpCode(HttpStatus.NO_CONTENT)
  async delete(
    @Req() request: AuthenticatedRequest,
    @Param('id', new ParseUUIDPipe()) id: string,
  ) {
    await this.outfitsService.delete(request.auth.userId, id);
  }

  @Post(':id/wear')
  async recordWear(
    @Req() request: AuthenticatedRequest,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body() input: RecordOutfitWearDto,
  ) {
    return this.outfitsService.recordWear(request.auth.userId, id, input);
  }
}

