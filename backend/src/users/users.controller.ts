import {
  Body,
  Controller,
  Get,
  Patch,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';

import {
  AccessTokenGuard,
  type AuthenticatedRequest,
} from '../auth/security/access-token.guard.js';

import {
  type UserProfileResult,
  UsersService,
} from './users.service.js';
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

  @Post('me/onboarding/complete')
  async completeOnboarding(
    @Req() request: AuthenticatedRequest,
  ): Promise<UserProfileResult> {
    return this.usersService.completeOnboarding(
      request.auth.userId,
    );
  }
}