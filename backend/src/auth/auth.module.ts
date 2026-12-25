import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import { AuthController } from './auth.controller.js';
import {
  AUTH_CONFIG,
  createAuthConfig,
} from './config/auth.config.js';
import { AuthService } from './auth.service.js';
import { EmailDeliveryRegistry } from './email/email-delivery.registry.js';
import { MockEmailDeliveryService } from './email/mock-email-delivery.service.js';
import { SmtpEmailDeliveryService } from './email/smtp-email-delivery.service.js';
import {
  AccessTokenService,
} from './security/access-token.service.js';
import { AccessTokenGuard } from './security/access-token.guard.js';
import { AuthRateLimiterService } from './security/auth-rate-limiter.service.js';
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
    AuthRateLimiterService,
    PasswordService,
    TokenService,
    MockEmailDeliveryService,
    SmtpEmailDeliveryService,
    EmailDeliveryRegistry,
  ],
  exports: [
    AUTH_CONFIG,
    AuthService,
    AccessTokenService,
    AccessTokenGuard,
    AuthRateLimiterService,
    MockEmailDeliveryService,
  ],
})
export class AuthModule {}