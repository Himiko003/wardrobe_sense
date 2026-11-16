import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import { AuthController } from './auth.controller.js';
import {
  AUTH_CONFIG,
  createAuthConfig,
} from './config/auth.config.js';
import { AuthService } from './auth.service.js';
import {
  AccessTokenService,
} from './security/access-token.service.js';
import { AccessTokenGuard } from './security/access-token.guard.js';
import { PasswordService } from './security/password.service.js';
import {
  TokenService,
} from './security/token.service.js';

@Module({
  controllers: [AuthController],
  providers: [
    {
      provide: AUTH_CONFIG,
      inject: [ConfigService],
      useFactory: createAuthConfig,
    },
    AuthService,
    AccessTokenService,
    AccessTokenGuard,
    PasswordService,
    TokenService,
  ],
  exports: [
    AUTH_CONFIG,
    AuthService,
    AccessTokenService,
    AccessTokenGuard,
  ],
})
export class AuthModule {}