import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import type { FastifyRequest } from 'fastify';

import {
  AuthService,
  type AuthSessionResult,
  type SessionInfoResult,
} from './auth.service.js';
import {
  AccessTokenGuard,
  type AuthenticatedRequest,
} from './security/access-token.guard.js';
import { ChangePasswordDto } from './dto/change-password.dto.js';
import { ForgotPasswordDto } from './dto/forgot-password.dto.js';
import { LoginDto } from './dto/login.dto.js';
import { RefreshTokenDto } from './dto/refresh-token.dto.js';
import { RegisterDto } from './dto/register.dto.js';
import { ResetPasswordDto } from './dto/reset-password.dto.js';
import { VerifyEmailDto } from './dto/verify-email.dto.js';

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

  @Post('forgot-password')
  @HttpCode(HttpStatus.OK)
  async forgotPassword(
    @Body() dto: ForgotPasswordDto,
    @Req() request: FastifyRequest,
  ): Promise<{ message: string }> {
    return this.authService.forgotPassword(dto.email, request.ip ?? 'unknown');
  }

  @Post('reset-password')
  @HttpCode(HttpStatus.OK)
  async resetPassword(
    @Body() dto: ResetPasswordDto,
    @Req() request: FastifyRequest,
  ): Promise<{ message: string }> {
    return this.authService.resetPassword(
      dto.token,
      dto.newPassword,
      request.ip ?? 'unknown',
    );
  }

  @Post('verify-email')
  @HttpCode(HttpStatus.OK)
  async verifyEmail(
    @Body() dto: VerifyEmailDto,
    @Req() request: FastifyRequest,
  ): Promise<{ verified: boolean; emailVerifiedAt: Date }> {
    return this.authService.verifyEmail(dto.token, request.ip ?? 'unknown');
  }

  @Post('resend-verification')
  @HttpCode(HttpStatus.OK)
  @UseGuards(AccessTokenGuard)
  async resendVerification(
    @Req() request: AuthenticatedRequest,
  ): Promise<{ verified: boolean; message: string }> {
    return this.authService.resendVerification(
      request.auth.userId,
      request.ip ?? 'unknown',
    );
  }

  @Post('change-password')
  @HttpCode(HttpStatus.OK)
  @UseGuards(AccessTokenGuard)
  async changePassword(
    @Req() request: AuthenticatedRequest,
    @Body() dto: ChangePasswordDto,
  ): Promise<AuthSessionResult> {
    return this.authService.changePassword(
      request.auth.userId,
      dto.currentPassword,
      dto.newPassword,
    );
  }

  @Get('sessions')
  @UseGuards(AccessTokenGuard)
  async listSessions(
    @Req() request: AuthenticatedRequest,
  ): Promise<SessionInfoResult[]> {
    return this.authService.listSessions(
      request.auth.userId,
      request.auth.sessionId,
    );
  }

  @Delete('sessions')
  @HttpCode(HttpStatus.OK)
  @UseGuards(AccessTokenGuard)
  async revokeOtherSessions(
    @Req() request: AuthenticatedRequest,
  ): Promise<{ revokedCount: number }> {
    return this.authService.revokeOtherSessions(
      request.auth.userId,
      request.auth.sessionId,
    );
  }

  @Delete('sessions/:sessionId')
  @HttpCode(HttpStatus.OK)
  @UseGuards(AccessTokenGuard)
  async revokeSession(
    @Req() request: AuthenticatedRequest,
    @Param('sessionId', ParseUUIDPipe) sessionId: string,
  ): Promise<{ revoked: boolean; sessionId: string }> {
    return this.authService.revokeSession(request.auth.userId, sessionId);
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