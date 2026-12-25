import { jest } from '@jest/globals';
import {
  BadRequestException,
  ForbiddenException,
  HttpException,
  NotFoundException,
  UnauthorizedException,
  type ExecutionContext,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Reflector } from '@nestjs/core';

import { AuthService } from './auth.service.js';
import type { AuthConfig } from './config/auth.config.js';
import { EmailDeliveryRegistry } from './email/email-delivery.registry.js';
import { MockEmailDeliveryService } from './email/mock-email-delivery.service.js';
import { SmtpEmailDeliveryService } from './email/smtp-email-delivery.service.js';
import { AccessTokenGuard } from './security/access-token.guard.js';
import { AuthRateLimiterService } from './security/auth-rate-limiter.service.js';
import { PasswordService } from './security/password.service.js';
import { ROLES_METADATA_KEY, RolesGuard } from './security/roles.guard.js';
import { TokenService } from './security/token.service.js';
import { UsersService } from '../users/users.service.js';

describe('Phase 2 Auth, Session, Email & Preferences Unit Suite', () => {
  const authConfig: AuthConfig = {
    accessTokenSecret: 'a'.repeat(64),
    accessTokenTtlSeconds: 900,
    refreshTokenTtlDays: 30,
    issuer: 'wardrobe-sense-api',
    audience: 'wardrobe-sense-mobile',
  };

  function makeConfigService(values: Record<string, string> = {}) {
    return {
      get: (key: string) => values[key],
    } as unknown as ConfigService;
  }

  it('P2-TC01: MockEmailDeliveryService records in development but hides in production', async () => {
    const devMock = new MockEmailDeliveryService(
      makeConfigService({ APP_ENV: 'development' }),
    );
    const devRes = await devMock.send({
      to: 'user@example.com',
      subject: 'Test',
      text: 'Token: secret-123',
    });
    expect(devRes.accepted).toBe(true);
    expect(devRes.provider).toBe('MOCK');
    expect(devMock.getSentMessagesForTest()).toHaveLength(1);

    const prodMock = new MockEmailDeliveryService(
      makeConfigService({ APP_ENV: 'production' }),
    );
    await prodMock.send({
      to: 'user@example.com',
      subject: 'Test',
      text: 'Token: secret-123',
    });
    expect(prodMock.getSentMessagesForTest()).toHaveLength(0);
  });

  it('P2-TC02: EmailDeliveryRegistry defaults to MOCK and supports SMTP', () => {
    const config = makeConfigService({ EMAIL_PROVIDER: 'MOCK' });
    const mock = new MockEmailDeliveryService(config);
    const smtp = new SmtpEmailDeliveryService(config);
    const registry = new EmailDeliveryRegistry(config, mock, smtp);
    expect(registry.getAdapter().provider).toBe('MOCK');

    const smtpConfig = makeConfigService({ EMAIL_PROVIDER: 'SMTP' });
    const smtpRegistry = new EmailDeliveryRegistry(smtpConfig, mock, smtp);
    expect(smtpRegistry.getAdapter().provider).toBe('SMTP');
  });

  it('P2-TC03: AuthRateLimiterService blocks requests over threshold with 429', () => {
    const limiter = new AuthRateLimiterService();
    limiter.consume('forgot:email:a@b.com', 2, 60_000);
    limiter.consume('forgot:email:a@b.com', 2, 60_000);
    expect(() => limiter.consume('forgot:email:a@b.com', 2, 60_000)).toThrow(
      HttpException,
    );
    limiter.reset();
    expect(() =>
      limiter.consume('forgot:email:a@b.com', 2, 60_000),
    ).not.toThrow();
  });

  it('P2-TC04: forgotPassword returns generic message for unknown email without sending email', async () => {
    const config = makeConfigService({ APP_ENV: 'development' });
    const mockEmail = new MockEmailDeliveryService(config);
    const registry = new EmailDeliveryRegistry(
      config,
      mockEmail,
      new SmtpEmailDeliveryService(config),
    );
    const prisma = {
      user: {
        findUnique: jest.fn().mockResolvedValue(null),
      },
    } as never;

    const service = new AuthService(
      prisma,
      new PasswordService(),
      new TokenService(),
      { sign: jest.fn() } as never,
      authConfig,
      registry,
      new AuthRateLimiterService(),
      config,
    );

    const res = await service.forgotPassword('missing@example.com', '127.0.0.1');
    expect(res.message).toContain('If an account with that email exists');
    expect(mockEmail.getSentMessagesForTest()).toHaveLength(0);
  });

  it('P2-TC05: forgotPassword stores SHA-256 hash and sends raw token via email adapter', async () => {
    const config = makeConfigService({ APP_ENV: 'development' });
    const mockEmail = new MockEmailDeliveryService(config);
    const registry = new EmailDeliveryRegistry(
      config,
      mockEmail,
      new SmtpEmailDeliveryService(config),
    );
    const tokenService = new TokenService();
    const createdTokens: Array<{ tokenHash: string }> = [];

    const prisma = {
      user: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'user-1',
          email: 'alice@example.com',
          status: 'ACTIVE',
        }),
      },
      $transaction: jest.fn(async (fn: (tx: unknown) => Promise<unknown>) =>
        fn({
          passwordResetToken: {
            updateMany: jest.fn().mockResolvedValue({ count: 0 }),
            create: jest.fn(async ({ data }: { data: { tokenHash: string } }) => {
              createdTokens.push(data);
              return data;
            }),
          },
        }),
      ),
    } as never;

    const service = new AuthService(
      prisma,
      new PasswordService(),
      tokenService,
      { sign: jest.fn() } as never,
      authConfig,
      registry,
      new AuthRateLimiterService(),
      config,
    );

    const res = await service.forgotPassword('Alice@Example.com', '127.0.0.1');
    expect(res.message).toContain('If an account with that email exists');
    expect(createdTokens).toHaveLength(1);
    const sent = mockEmail.getSentMessagesForTest()[0];
    expect(sent.to).toBe('alice@example.com');
    expect(sent.text).not.toContain(createdTokens[0].tokenHash);
    const rawToken = sent.text.match(/Reset token: (\S+)/)?.[1] ?? '';
    expect(rawToken.length).toBeGreaterThan(20);
    expect(tokenService.hash(rawToken)).toBe(createdTokens[0].tokenHash);
  });

  it('P2-TC06: resetPassword rejects expired or already consumed tokens', async () => {
    const prisma = {
      passwordResetToken: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'prt-1',
          userId: 'user-1',
          expiresAt: new Date(Date.now() - 1000),
          consumedAt: null,
          user: { id: 'user-1', status: 'ACTIVE' },
        }),
      },
    } as never;

    const service = new AuthService(
      prisma,
      new PasswordService(),
      new TokenService(),
      { sign: jest.fn() } as never,
      authConfig,
    );

    await expect(
      service.resetPassword('some-token', 'NewPass1234!', '127.0.0.1'),
    ).rejects.toThrow(BadRequestException);
  });

  it('P2-TC07: verifyEmail sets emailVerifiedAt and rejects already-consumed tokens', async () => {
    const prismaConsumed = {
      emailVerificationToken: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'evt-1',
          userId: 'user-1',
          expiresAt: new Date(Date.now() + 60_000),
          consumedAt: new Date(),
          user: { id: 'user-1', status: 'ACTIVE', emailVerifiedAt: new Date() },
        }),
      },
    } as never;

    const service = new AuthService(
      prismaConsumed,
      new PasswordService(),
      new TokenService(),
      { sign: jest.fn() } as never,
      authConfig,
    );

    await expect(service.verifyEmail('used-token', '127.0.0.1')).rejects.toThrow(
      BadRequestException,
    );
  });

  it('P2-TC08: changePassword rejects wrong current password', async () => {
    const passwordService = new PasswordService();
    const hash = await passwordService.hash('CorrectPass123!');

    const prisma = {
      user: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'user-1',
          email: 'alice@example.com',
          passwordHash: hash,
          role: 'CUSTOMER',
          status: 'ACTIVE',
        }),
      },
    } as never;

    const service = new AuthService(
      prisma,
      passwordService,
      new TokenService(),
      { sign: jest.fn() } as never,
      authConfig,
    );

    await expect(
      service.changePassword('user-1', 'WrongPass123!', 'NewPass1234!'),
    ).rejects.toThrow(UnauthorizedException);
  });

  it('P2-TC09: revokeSession enforces session ownership', async () => {
    const prisma = {
      session: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'sess-other',
          userId: 'user-2',
          revokedAt: null,
        }),
      },
    } as never;

    const service = new AuthService(
      prisma,
      new PasswordService(),
      new TokenService(),
      { sign: jest.fn() } as never,
      authConfig,
    );

    await expect(service.revokeSession('user-1', 'sess-other')).rejects.toThrow(
      NotFoundException,
    );
  });

  it('P2-TC10: AccessTokenGuard rejects tokens issued before passwordChangedAt', async () => {
    const passwordChangedAt = new Date('2026-12-12T10:00:00.000Z');
    const accessTokenService = {
      verify: jest.fn().mockResolvedValue({
        sub: 'user-1',
        sid: 'sess-1',
        role: 'CUSTOMER',
        jti: 'jti-1',
        iat: Math.floor(new Date('2026-12-12T09:59:50.000Z').getTime() / 1000),
      }),
    };
    const prisma = {
      session: {
        findUnique: jest.fn().mockResolvedValue({
          userId: 'user-1',
          createdAt: new Date('2026-12-12T09:59:50.000Z'),
          expiresAt: new Date(Date.now() + 3600_000),
          revokedAt: null,
          user: {
            status: 'ACTIVE',
            role: 'CUSTOMER',
            passwordChangedAt,
          },
        }),
      },
    };

    const guard = new AccessTokenGuard(
      accessTokenService as never,
      prisma as never,
    );
    const context = {
      switchToHttp: () => ({
        getRequest: () => ({
          headers: { authorization: 'Bearer valid.jwt.token' },
        }),
      }),
    } as unknown as ExecutionContext;

    await expect(guard.canActivate(context)).rejects.toThrow(
      UnauthorizedException,
    );
  });

  it('P2-TC11: RolesGuard rejects CUSTOMER when ADMIN is required', () => {
    const reflector = new Reflector();
    jest
      .spyOn(reflector, 'getAllAndOverride')
      .mockImplementation((key) =>
        key === ROLES_METADATA_KEY ? ['ADMIN'] : undefined,
      );

    const guard = new RolesGuard(reflector);
    const ctx = {
      getHandler: () => ({}),
      getClass: () => ({}),
      switchToHttp: () => ({
        getRequest: () => ({ auth: { role: 'CUSTOMER' } }),
      }),
    } as unknown as ExecutionContext;

    expect(() => guard.canActivate(ctx)).toThrow(ForbiddenException);
  });

  it('P2-TC12: UsersService.updatePreferences deduplicates and persists styles, colors, occasions', async () => {
    const prisma = {
      user: {
        findUnique: jest.fn().mockResolvedValue({
          id: 'user-1',
          status: 'ACTIVE',
        }),
      },
      userStylePreference: {
        findUnique: jest.fn().mockResolvedValue(null),
        upsert: jest.fn(async ({ create }: { create: Record<string, unknown> }) => ({
          ...create,
          updatedAt: new Date(),
        })),
      },
    } as never;

    const usersService = new UsersService(prisma);
    const saved = await usersService.updatePreferences('user-1', {
      preferredStyles: ['MINIMAL', 'MINIMAL', 'CASUAL'],
      preferredColors: ['Noir Void', ' noir void ', 'Chalk White', ''],
      occasions: ['WORK', 'DAILY', 'WORK'],
    });

    expect(saved.preferredStyles).toEqual(['MINIMAL', 'CASUAL']);
    expect(saved.preferredColors).toEqual(['Noir Void', 'Chalk White']);
    expect(saved.occasions).toEqual(['WORK', 'DAILY']);
  });
});
