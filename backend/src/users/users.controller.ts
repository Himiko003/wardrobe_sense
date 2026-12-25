import {
  BadRequestException,
  Body,
  Controller,
  Delete,
  Get,
  Patch,
  Post,
  Put,
  Req,
  UseGuards,
} from '@nestjs/common';

import {
  AccessTokenGuard,
  type AuthenticatedRequest,
} from '../auth/security/access-token.guard.js';

import {
  type UserPreferencesResult,
  type UserProfileResult,
  UsersService,
} from './users.service.js';
import { UpdatePreferencesDto } from './dto/update-preferences.dto.js';
import { UpdateProfileDto } from './dto/update-profile.dto.js';

@Controller('users')
@UseGuards(AccessTokenGuard)
export class UsersController {
  constructor(
    private readonly usersService: UsersService,
  ) {}

  @Get('me/profile')
  async getProfile(
    @Req() request: AuthenticatedRequest,
  ): Promise<UserProfileResult> {
    return this.usersService.getProfile(
      request.auth.userId,
    );
  }

  @Patch('me/profile')
  async updateProfile(
    @Req() request: AuthenticatedRequest,
    @Body() dto: UpdateProfileDto,
  ): Promise<UserProfileResult> {
    return this.usersService.updateProfile(
      request.auth.userId,
      dto,
    );
  }

  @Post('me/avatar')
  async uploadAvatar(
    @Req() request: AuthenticatedRequest,
  ): Promise<UserProfileResult> {
    const part = await (
      request as unknown as {
        file: () => Promise<
          | {
              toBuffer: () => Promise<Buffer>;
              filename: string;
              mimetype: string;
            }
          | undefined
        >;
      }
    ).file();
    if (!part) {
      throw new BadRequestException('Avatar image file is required.');
    }
    const buffer = await part.toBuffer();
    return this.usersService.uploadAvatar(request.auth.userId, {
      buffer,
      filename: part.filename,
      mimetype: part.mimetype,
    });
  }

  @Delete('me/avatar')
  async deleteAvatar(
    @Req() request: AuthenticatedRequest,
  ): Promise<UserProfileResult> {
    return this.usersService.deleteAvatar(request.auth.userId);
  }

  @Post('me/onboarding/complete')
  async completeOnboarding(
    @Req() request: AuthenticatedRequest,
  ): Promise<UserProfileResult> {
    return this.usersService.completeOnboarding(
      request.auth.userId,
    );
  }

  @Get('me/preferences')
  async getPreferences(
    @Req() request: AuthenticatedRequest,
  ): Promise<UserPreferencesResult> {
    return this.usersService.getPreferences(request.auth.userId);
  }

  @Put('me/preferences')
  async updatePreferences(
    @Req() request: AuthenticatedRequest,
    @Body() dto: UpdatePreferencesDto,
  ): Promise<UserPreferencesResult> {
    return this.usersService.updatePreferences(request.auth.userId, dto);
  }
}