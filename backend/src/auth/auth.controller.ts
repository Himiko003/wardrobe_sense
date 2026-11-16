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

import {
  AuthService,
  type AuthSessionResult,
} from './auth.service.js';
import {
  AccessTokenGuard,
  type AuthenticatedRequest,
} from './security/access-token.guard.js';
import { LoginDto } from './dto/login.dto.js';
import { RefreshTokenDto } from './dto/refresh-token.dto.js';
import { RegisterDto } from './dto/register.dto.js';

@Controller('auth')
export class AuthController {
  constructor(
    private readonly authService: AuthService,
  ) {}

  @Post('register')
  async register(
    @Body() dto: RegisterDto,
  ): Promise<AuthSessionResult> {
    return this.authService.register(
      dto.email,
      dto.password,
    );
  }

  @Post('login')
  @HttpCode(HttpStatus.OK)
  async login(
    @Body() dto: LoginDto,
  ): Promise<AuthSessionResult> {
    return this.authService.login(
      dto.email,
      dto.password,
    );
  }

  @Post('refresh')
  @HttpCode(HttpStatus.OK)
  async refresh(
    @Body() dto: RefreshTokenDto,
  ): Promise<AuthSessionResult> {
    return this.authService.refresh(
      dto.refreshToken,
    );
  }

  @Get('me')
  @UseGuards(AccessTokenGuard)
  async me(
    @Req() request: AuthenticatedRequest,
  ) {
    return this.authService.getCurrentUser(
      request.auth.userId,
    );
  }

  @Post('logout')
  @HttpCode(HttpStatus.NO_CONTENT)
  @UseGuards(AccessTokenGuard)
  async logout(
    @Req() request: AuthenticatedRequest,
  ): Promise<void> {
    await this.authService.logout(
      request.auth.sessionId,
    );
  }
}