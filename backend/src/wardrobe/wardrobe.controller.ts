import {
  BadRequestException,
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

import { CreateWardrobeItemDto } from './dto/create-wardrobe-item.dto.js';
import { RecordWearDto } from './dto/record-wear.dto.js';
import { UpdateWardrobeItemDto } from './dto/update-wardrobe-item.dto.js';
import { WardrobeQueryDto } from './dto/wardrobe-query.dto.js';
import { WardrobeService } from './wardrobe.service.js';

@Controller('wardrobe')
@UseGuards(AccessTokenGuard)
export class WardrobeController {
  constructor(private readonly wardrobeService: WardrobeService) {}

  @Post()
  async create(
    @Req() request: AuthenticatedRequest,
    @Body() input: CreateWardrobeItemDto,
  ) {
    return this.wardrobeService.create(
      request.auth.userId,
      input,
    );
  }

  @Get()
  async findMany(
    @Req() request: AuthenticatedRequest,
    @Query() query: WardrobeQueryDto,
  ) {
    return this.wardrobeService.findMany(
      request.auth.userId,
      query,
    );
  }

  @Get('analytics')
  async getAnalytics(@Req() request: AuthenticatedRequest) {
    return this.wardrobeService.getAnalytics(request.auth.userId);
  }

  @Get(':id')
  async findOne(
    @Req() request: AuthenticatedRequest,
    @Param('id', new ParseUUIDPipe()) itemId: string,
  ) {
    return this.wardrobeService.findOne(
      request.auth.userId,
      itemId,
    );
  }

  @Patch(':id')
  async update(
    @Req() request: AuthenticatedRequest,
    @Param('id', new ParseUUIDPipe()) itemId: string,
    @Body() input: UpdateWardrobeItemDto,
  ) {
    return this.wardrobeService.update(
      request.auth.userId,
      itemId,
      input,
    );
  }

  @Delete(':id')
  @HttpCode(HttpStatus.NO_CONTENT)
  async archive(
    @Req() request: AuthenticatedRequest,
    @Param('id', new ParseUUIDPipe()) itemId: string,
  ): Promise<void> {
    await this.wardrobeService.archive(
      request.auth.userId,
      itemId,
    );
  }

  @Delete(':id/permanent')
  @HttpCode(HttpStatus.NO_CONTENT)
  async deletePermanently(
    @Req() request: AuthenticatedRequest,
    @Param('id', new ParseUUIDPipe()) itemId: string,
  ): Promise<void> {
    await this.wardrobeService.deletePermanently(
      request.auth.userId,
      itemId,
    );
  }

  @Post(':id/restore')
  async restore(
    @Req() request: AuthenticatedRequest,
    @Param('id', new ParseUUIDPipe()) itemId: string,
  ) {
    return this.wardrobeService.restore(
      request.auth.userId,
      itemId,
    );
  }

  @Post(':id/wear')
  async recordWear(
    @Req() request: AuthenticatedRequest,
    @Param('id', new ParseUUIDPipe()) itemId: string,
    @Body() input: RecordWearDto,
  ) {
    return this.wardrobeService.recordWear(
      request.auth.userId,
      itemId,
      input,
    );
  }

  @Get(':id/wear-history')
  async getWearHistory(
    @Req() request: AuthenticatedRequest,
    @Param('id', new ParseUUIDPipe()) itemId: string,
  ) {
    return this.wardrobeService.getWearHistory(
      request.auth.userId,
      itemId,
    );
  }

  @Post(':id/images')
  async uploadImage(
    @Req() request: AuthenticatedRequest,
    @Param('id', new ParseUUIDPipe()) itemId: string,
  ) {
    const part = await (request as any).file();
    if (!part) {
      throw new BadRequestException('Image file is required');
    }
    const buffer = await part.toBuffer();
    return this.wardrobeService.uploadImage(
      request.auth.userId,
      itemId,
      {
        buffer,
        filename: part.filename,
        mimetype: part.mimetype,
      },
    );
  }

  @Delete(':id/images/:imageId')
  @HttpCode(HttpStatus.NO_CONTENT)
  async deleteImage(
    @Req() request: AuthenticatedRequest,
    @Param('id', new ParseUUIDPipe()) itemId: string,
    @Param('imageId', new ParseUUIDPipe()) imageId: string,
  ): Promise<void> {
    await this.wardrobeService.deleteImage(
      request.auth.userId,
      itemId,
      imageId,
    );
  }
}