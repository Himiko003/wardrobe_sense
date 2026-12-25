import {
  BadRequestException,
  ConflictException,
  Inject,
  Injectable,
  NotFoundException,
  Optional,
  UnauthorizedException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import {
  AUTH_CONFIG,
  type AuthConfig,
} from './config/auth.config.js';
import { EmailDeliveryRegistry } from './email/email-delivery.registry.js';
import { AccessTokenService } from './security/access-token.service.js';
import { AuthRateLimiterService } from './security/auth-rate-limiter.service.js';
import { PasswordService } from './security/password.service.js';
import {
  TokenService,
} from './security/token.service.js';

import { PrismaService } from '../database/prisma.service.js';

export interface AuthSessionResult {
  accessToken: string;
  refreshToken: string;
  accessTokenExpiresIn: number;
  refreshTokenExpiresAt: Date;
  user: {
    id: string;
    email: string;
    role: string;
  };
}

export interface CurrentUserResult {
  id: string;
  email: string;
  role: string;
  status: string;
  emailVerifiedAt: Date | null;
  profile: {
    firstName: string | null;
    lastName: string | null;
    displayName: string | null;
    avatarObjectKey: string | null;
    onboardingCompletedAt: Date | null;
  } | null;
}

export interface SessionInfoResult {
  id: string;
  userAgent: string | null;
  lastSeenAt: Date | null;
  expiresAt: Date;
  createdAt: Date;
  isCurrent: boolean;
}

@Injectable()
export class AuthService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly passwordService: PasswordService,
    private readonly tokenService: TokenService,
    private readonly accessTokenService: AccessTokenService,
    @Inject(AUTH_CONFIG)
    private readonly authConfig: AuthConfig,
    @Optional()
    private readonly emailDeliveryRegistry?: EmailDeliveryRegistry,
    @Optional()
    private readonly rateLimiter?: AuthRateLimiterService,
    @Optional()
    private readonly configService?: ConfigService,
  ) {}

  async register(
    email: string,
    password: string,
  ): Promise<AuthSessionResult> {
    const normalizedEmail = this.normalizeEmail(email);

    const existingUser = await this.prisma.user.findUnique({
      where: {
        email: normalizedEmail,
      },
      select: {
        id: true,
      },
    });

    if (existingUser) {
      throw new ConflictException(
        'An account with this email already exists.',
      );
    }

    const passwordHash =
      await this.passwordService.hash(password);

    const refreshToken =
      this.tokenService.generateOpaqueToken();

    const refreshTokenExpiresAt =
      this.calculateRefreshTokenExpiry();

    const created = await this.prisma.$transaction(
      async (tx) => {
        const user = await tx.user.create({
          data: {
            email: normalizedEmail,
            passwordHash,
            profile: {
              create: {},
            },
          },
          select: {
            id: true,
            email: true,
            role: true,
          },
        });

        const session = await tx.session.create({
          data: {
            userId: user.id,
            lastSeenAt: new Date(),
            expiresAt: refreshTokenExpiresAt,
          },
          select: {
            id: true,
          },
        });

        await tx.refreshToken.create({
          data: {
            sessionId: session.id,
            tokenHash: refreshToken.hash,
            expiresAt: refreshTokenExpiresAt,
          },
        });

        return {
          user,
          session,
        };
      },
    );

    return this.buildSessionResult(
      created.user.id,
      created.user.email,
      created.user.role,
      created.session.id,
      refreshToken,
      refreshTokenExpiresAt,
    );
  }

  async login(
    email: string,
    password: string,
  ): Promise<AuthSessionResult> {
    const normalizedEmail = this.normalizeEmail(email);

    const user = await this.prisma.user.findUnique({
      where: {
        email: normalizedEmail,
      },
      select: {
        id: true,
        email: true,
        passwordHash: true,
        role: true,
        status: true,
      },
    });

    if (!user || user.status !== 'ACTIVE') {
      throw new UnauthorizedException(
        'Invalid email or password.',
      );
    }

    const passwordMatches =
      await this.passwordService.verify(
        user.passwordHash,
        password,
      );

    if (!passwordMatches) {
      throw new UnauthorizedException(
        'Invalid email or password.',
      );
    }

    const refreshToken =
      this.tokenService.generateOpaqueToken();

    const refreshTokenExpiresAt =
      this.calculateRefreshTokenExpiry();

    const session = await this.prisma.$transaction(
      async (tx) => {
        await tx.user.update({
          where: {
            id: user.id,
          },
          data: {
            lastLoginAt: new Date(),
          },
        });

        const createdSession =
          await tx.session.create({
            data: {
              userId: user.id,
              lastSeenAt: new Date(),
              expiresAt: refreshTokenExpiresAt,
            },
            select: {
              id: true,
            },
          });

        await tx.refreshToken.create({
          data: {
            sessionId: createdSession.id,
            tokenHash: refreshToken.hash,
            expiresAt: refreshTokenExpiresAt,
          },
        });

        return createdSession;
      },
    );

    return this.buildSessionResult(
      user.id,
      user.email,
      user.role,
      session.id,
      refreshToken,
      refreshTokenExpiresAt,
    );
  }

  async refresh(
    rawRefreshToken: string,
  ): Promise<AuthSessionResult> {
    const tokenHash =
      this.tokenService.hash(rawRefreshToken);

    const stored = await this.prisma.refreshToken.findUnique({
      where: {
        tokenHash,
      },
      select: {
        id: true,
        sessionId: true,
        expiresAt: true,
        rotatedAt: true,
        revokedAt: true,
        session: {
          select: {
            id: true,
            userId: true,
            expiresAt: true,
            revokedAt: true,
            user: {
              select: {
                id: true,
                email: true,
                role: true,
                status: true,
              },
            },
          },
        },
      },
    });

    if (!stored) {
      throw new UnauthorizedException(
        'Invalid refresh token.',
      );
    }

    const now = new Date();

    if (stored.rotatedAt || stored.revokedAt) {
      await this.revokeSessionFamily(stored.sessionId);

      throw new UnauthorizedException(
        'Refresh token reuse detected.',
      );
    }

    if (
      stored.expiresAt <= now ||
      stored.session.expiresAt <= now ||
      stored.session.revokedAt ||
      stored.session.user.status !== 'ACTIVE'
    ) {
      throw new UnauthorizedException(
        'Invalid refresh token.',
      );
    }

    const nextRefreshToken =
      this.tokenService.generateOpaqueToken();

    const rotated = await this.prisma.$transaction(
      async (tx) => {
        const rotation = await tx.refreshToken.updateMany({
          where: {
            id: stored.id,
            rotatedAt: null,
            revokedAt: null,
          },
          data: {
            rotatedAt: now,
          },
        });

        if (rotation.count !== 1) {
          return null;
        }

        await tx.refreshToken.create({
          data: {
            sessionId: stored.sessionId,
            tokenHash: nextRefreshToken.hash,
            expiresAt: stored.session.expiresAt,
          },
        });

        await tx.session.update({
          where: {
            id: stored.sessionId,
          },
          data: {
            lastSeenAt: now,
          },
        });

        return {
          sessionId: stored.sessionId,
          expiresAt: stored.session.expiresAt,
        };
      },
    );

    if (!rotated) {
      await this.revokeSessionFamily(
        stored.sessionId,
      );

      throw new UnauthorizedException(
        'Refresh token reuse detected.',
      );
    }

    return this.buildSessionResult(
      stored.session.user.id,
      stored.session.user.email,
      stored.session.user.role,
      rotated.sessionId,
      nextRefreshToken,
      rotated.expiresAt,
    );
  }

    async getCurrentUser(
    userId: string,
  ): Promise<CurrentUserResult> {
    const user = await this.prisma.user.findUnique({
      where: {
        id: userId,
      },
      select: {
        id: true,
        email: true,
        role: true,
        status: true,
        emailVerifiedAt: true,
        profile: {
          select: {
            firstName: true,
            lastName: true,
            displayName: true,
            avatarObjectKey: true,
            onboardingCompletedAt: true,
          },
        },
      },
    });

    if (!user || user.status !== 'ACTIVE') {
      throw new UnauthorizedException(
        'User is no longer active.',
      );
    }

    return user;
  }

  async logout(sessionId: string): Promise<void> {
    await this.revokeSessionFamily(sessionId);
  }

  async forgotPassword(
    email: string,
    clientIp = 'unknown',
  ): Promise<{ message: string }> {
    const normalizedEmail = this.normalizeEmail(email);

    this.rateLimiter?.consume(`forgot:ip:${clientIp}`, 15, 15 * 60 * 1000);
    this.rateLimiter?.consume(
      `forgot:email:${normalizedEmail}`,
      5,
      15 * 60 * 1000,
    );

    const genericMessage =
      'If an account with that email exists, password reset instructions have been sent.';

    const user = await this.prisma.user.findUnique({
      where: { email: normalizedEmail },
      select: {
        id: true,
        email: true,
        status: true,
      },
    });

    // Generate opaque token regardless of account existence to reduce timing variance.
    const generated = this.tokenService.generateOpaqueToken();

    if (!user || user.status !== 'ACTIVE') {
      return { message: genericMessage };
    }

    const ttlMinutes = this.readPositiveInt(
      'PASSWORD_RESET_TTL_MINUTES',
      15,
      5,
      120,
    );
    const now = new Date();
    const expiresAt = new Date(now.getTime() + ttlMinutes * 60 * 1000);

    await this.prisma.$transaction(async (tx) => {
      await tx.passwordResetToken.updateMany({
        where: {
          userId: user.id,
          consumedAt: null,
        },
        data: {
          consumedAt: now,
        },
      });

      await tx.passwordResetToken.create({
        data: {
          userId: user.id,
          tokenHash: generated.hash,
          expiresAt,
        },
      });
    });

    if (this.emailDeliveryRegistry) {
      await this.emailDeliveryRegistry.getAdapter().send({
        to: user.email,
        subject: 'Wardrobe Sense Password Reset',
        text: [
          'You requested a password reset for your Wardrobe Sense account.',
          '',
          `Reset token: ${generated.raw}`,
          '',
          `This token expires in ${ttlMinutes} minutes and can only be used once.`,
        ].join('\n'),
      });
    }

    return { message: genericMessage };
  }

  async resetPassword(
    rawToken: string,
    newPassword: string,
    clientIp = 'unknown',
  ): Promise<{ message: string }> {
    this.rateLimiter?.consume(`reset:ip:${clientIp}`, 15, 15 * 60 * 1000);

    const tokenHash = this.tokenService.hash(rawToken.trim());
    const now = new Date();

    const record = await this.prisma.passwordResetToken.findUnique({
      where: { tokenHash },
      select: {
        id: true,
        userId: true,
        expiresAt: true,
        consumedAt: true,
        user: {
          select: {
            id: true,
            status: true,
          },
        },
      },
    });

    if (
      !record ||
      record.consumedAt !== null ||
      record.expiresAt <= now ||
      record.user.status !== 'ACTIVE'
    ) {
      throw new BadRequestException(
        'Invalid or expired password reset token.',
      );
    }

    const passwordHash = await this.passwordService.hash(newPassword);

    const claimed = await this.prisma.$transaction(async (tx) => {
      const claim = await tx.passwordResetToken.updateMany({
        where: {
          id: record.id,
          consumedAt: null,
          expiresAt: { gt: now },
        },
        data: {
          consumedAt: now,
        },
      });

      if (claim.count !== 1) {
        return false;
      }

      await tx.passwordResetToken.updateMany({
        where: {
          userId: record.userId,
          consumedAt: null,
        },
        data: {
          consumedAt: now,
        },
      });

      await tx.user.update({
        where: { id: record.userId },
        data: {
          passwordHash,
          passwordChangedAt: now,
        },
      });

      await tx.refreshToken.updateMany({
        where: {
          session: {
            userId: record.userId,
          },
          revokedAt: null,
        },
        data: {
          revokedAt: now,
        },
      });

      await tx.session.updateMany({
        where: {
          userId: record.userId,
          revokedAt: null,
        },
        data: {
          revokedAt: now,
        },
      });

      return true;
    });

    if (!claimed) {
      throw new BadRequestException(
        'Invalid or expired password reset token.',
      );
    }

    return {
      message:
        'Password has been reset. Please sign in with your new password.',
    };
  }

  async resendVerification(
    userId: string,
    clientIp = 'unknown',
  ): Promise<{ verified: boolean; message: string }> {
    this.rateLimiter?.consume(`resend:ip:${clientIp}`, 15, 15 * 60 * 1000);
    this.rateLimiter?.consume(`resend:user:${userId}`, 5, 15 * 60 * 1000);

    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: {
        id: true,
        email: true,
        status: true,
        emailVerifiedAt: true,
      },
    });

    if (!user || user.status !== 'ACTIVE') {
      throw new UnauthorizedException('User is no longer active.');
    }

    if (user.emailVerifiedAt) {
      return {
        verified: true,
        message: 'Email address is already verified.',
      };
    }

    const generated = this.tokenService.generateOpaqueToken();
    const ttlHours = this.readPositiveInt(
      'EMAIL_VERIFICATION_TTL_HOURS',
      24,
      1,
      168,
    );
    const now = new Date();
    const expiresAt = new Date(now.getTime() + ttlHours * 60 * 60 * 1000);

    await this.prisma.$transaction(async (tx) => {
      await tx.emailVerificationToken.updateMany({
        where: {
          userId: user.id,
          consumedAt: null,
        },
        data: {
          consumedAt: now,
        },
      });

      await tx.emailVerificationToken.create({
        data: {
          userId: user.id,
          tokenHash: generated.hash,
          expiresAt,
        },
      });
    });

    if (this.emailDeliveryRegistry) {
      await this.emailDeliveryRegistry.getAdapter().send({
        to: user.email,
        subject: 'Verify your Wardrobe Sense email',
        text: [
          'Verify your email address for Wardrobe Sense.',
          '',
          `Verification token: ${generated.raw}`,
          '',
          `This token expires in ${ttlHours} hours and can only be used once.`,
        ].join('\n'),
      });
    }

    return {
      verified: false,
      message: 'Verification email has been sent.',
    };
  }

  async verifyEmail(
    rawToken: string,
    clientIp = 'unknown',
  ): Promise<{ verified: boolean; emailVerifiedAt: Date }> {
    this.rateLimiter?.consume(`verify:ip:${clientIp}`, 20, 15 * 60 * 1000);

    const tokenHash = this.tokenService.hash(rawToken.trim());
    const now = new Date();

    const record = await this.prisma.emailVerificationToken.findUnique({
      where: { tokenHash },
      select: {
        id: true,
        userId: true,
        expiresAt: true,
        consumedAt: true,
        user: {
          select: {
            id: true,
            status: true,
            emailVerifiedAt: true,
          },
        },
      },
    });

    if (
      !record ||
      record.consumedAt !== null ||
      record.expiresAt <= now ||
      record.user.status !== 'ACTIVE'
    ) {
      throw new BadRequestException(
        'Invalid or expired verification token.',
      );
    }

    const result = await this.prisma.$transaction(async (tx) => {
      const claim = await tx.emailVerificationToken.updateMany({
        where: {
          id: record.id,
          consumedAt: null,
          expiresAt: { gt: now },
        },
        data: {
          consumedAt: now,
        },
      });

      if (claim.count !== 1) {
        return null;
      }

      await tx.emailVerificationToken.updateMany({
        where: {
          userId: record.userId,
          consumedAt: null,
        },
        data: {
          consumedAt: now,
        },
      });

      const verifiedAt = record.user.emailVerifiedAt ?? now;
      if (!record.user.emailVerifiedAt) {
        await tx.user.update({
          where: { id: record.userId },
          data: { emailVerifiedAt: verifiedAt },
        });
      }

      return verifiedAt;
    });

    if (!result) {
      throw new BadRequestException(
        'Invalid or expired verification token.',
      );
    }

    return {
      verified: true,
      emailVerifiedAt: result,
    };
  }

  async changePassword(
    userId: string,
    currentPassword: string,
    newPassword: string,
  ): Promise<AuthSessionResult> {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: {
        id: true,
        email: true,
        passwordHash: true,
        role: true,
        status: true,
      },
    });

    if (!user || user.status !== 'ACTIVE') {
      throw new UnauthorizedException('User is no longer active.');
    }

    const matches = await this.passwordService.verify(
      user.passwordHash,
      currentPassword,
    );
    if (!matches) {
      throw new UnauthorizedException('Current password is incorrect.');
    }

    if (currentPassword === newPassword) {
      throw new BadRequestException(
        'New password must be different from current password.',
      );
    }

    const nextHash = await this.passwordService.hash(newPassword);
    const nextRefreshToken = this.tokenService.generateOpaqueToken();
    const refreshTokenExpiresAt = this.calculateRefreshTokenExpiry();
    const now = new Date();

    const newSession = await this.prisma.$transaction(async (tx) => {
      await tx.refreshToken.updateMany({
        where: {
          session: { userId: user.id },
          revokedAt: null,
        },
        data: {
          revokedAt: now,
        },
      });

      await tx.session.updateMany({
        where: {
          userId: user.id,
          revokedAt: null,
        },
        data: {
          revokedAt: now,
        },
      });

      await tx.user.update({
        where: { id: user.id },
        data: {
          passwordHash: nextHash,
          passwordChangedAt: now,
        },
      });

      const createdSession = await tx.session.create({
        data: {
          userId: user.id,
          lastSeenAt: now,
          expiresAt: refreshTokenExpiresAt,
          createdAt: now,
        },
        select: { id: true },
      });

      await tx.refreshToken.create({
        data: {
          sessionId: createdSession.id,
          tokenHash: nextRefreshToken.hash,
          expiresAt: refreshTokenExpiresAt,
        },
      });

      return createdSession;
    });

    return this.buildSessionResult(
      user.id,
      user.email,
      user.role,
      newSession.id,
      nextRefreshToken,
      refreshTokenExpiresAt,
    );
  }

  async listSessions(
    userId: string,
    currentSessionId: string,
  ): Promise<SessionInfoResult[]> {
    const now = new Date();
    const sessions = await this.prisma.session.findMany({
      where: {
        userId,
        revokedAt: null,
        expiresAt: { gt: now },
      },
      orderBy: {
        lastSeenAt: 'desc',
      },
      select: {
        id: true,
        userAgent: true,
        lastSeenAt: true,
        expiresAt: true,
        createdAt: true,
      },
    });

    return sessions.map((session) => ({
      id: session.id,
      userAgent: session.userAgent,
      lastSeenAt: session.lastSeenAt,
      expiresAt: session.expiresAt,
      createdAt: session.createdAt,
      isCurrent: session.id === currentSessionId,
    }));
  }

  async revokeSession(
    userId: string,
    targetSessionId: string,
  ): Promise<{ revoked: boolean; sessionId: string }> {
    const session = await this.prisma.session.findUnique({
      where: { id: targetSessionId },
      select: {
        id: true,
        userId: true,
        revokedAt: true,
      },
    });

    if (!session || session.userId !== userId) {
      throw new NotFoundException('Session not found.');
    }

    if (!session.revokedAt) {
      await this.revokeSessionFamily(session.id);
    }

    return {
      revoked: true,
      sessionId: session.id,
    };
  }

  async revokeOtherSessions(
    userId: string,
    currentSessionId: string,
  ): Promise<{ revokedCount: number }> {
    const now = new Date();

    const revokedCount = await this.prisma.$transaction(async (tx) => {
      await tx.refreshToken.updateMany({
        where: {
          session: {
            userId,
            id: { not: currentSessionId },
            revokedAt: null,
          },
          revokedAt: null,
        },
        data: {
          revokedAt: now,
        },
      });

      const updated = await tx.session.updateMany({
        where: {
          userId,
          id: { not: currentSessionId },
          revokedAt: null,
        },
        data: {
          revokedAt: now,
        },
      });

      return updated.count;
    });

    return { revokedCount };
  }

  private readPositiveInt(
    key: string,
    fallback: number,
    min: number,
    max: number,
  ): number {
    const raw = this.configService?.get<string>(key);
    if (!raw) {
      return fallback;
    }
    const parsed = Number(raw);
    if (!Number.isInteger(parsed) || parsed < min || parsed > max) {
      return fallback;
    }
    return parsed;
  }
  private async revokeSessionFamily(
    sessionId: string,
  ): Promise<void> {
    const now = new Date();

    await this.prisma.$transaction(
      async (tx) => {
        await tx.refreshToken.updateMany({
          where: {
            sessionId,
            revokedAt: null,
          },
          data: {
            revokedAt: now,
          },
        });

        await tx.session.update({
          where: {
            id: sessionId,
          },
          data: {
            revokedAt: now,
          },
        });
      },
    );
  }

  private normalizeEmail(email: string): string {
    return email.trim().toLowerCase();
  }

  private calculateRefreshTokenExpiry(): Date {
    return new Date(
      Date.now() +
        this.authConfig.refreshTokenTtlDays *
          24 *
          60 *
          60 *
          1000,
    );
  }

  private async buildSessionResult(
    userId: string,
    email: string,
    role: string,
    sessionId: string,
    refreshToken: {
      raw: string;
      hash: string;
    },
    refreshTokenExpiresAt: Date,
  ): Promise<AuthSessionResult> {
    const accessToken =
      await this.accessTokenService.sign({
        userId,
        sessionId,
        role,
      });

    return {
      accessToken,
      refreshToken: refreshToken.raw,
      accessTokenExpiresIn:
        this.authConfig.accessTokenTtlSeconds,
      refreshTokenExpiresAt,
      user: {
        id: userId,
        email,
        role,
      },
    };
  }
}