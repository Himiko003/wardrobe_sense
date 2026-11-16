import {
  ConflictException,
  Inject,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';

import {
  AUTH_CONFIG,
  type AuthConfig,
} from './config/auth.config.js';
import { AccessTokenService } from './security/access-token.service.js';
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
  profile: {
    firstName: string | null;
    lastName: string | null;
    displayName: string | null;
    avatarObjectKey: string | null;
    onboardingCompletedAt: Date | null;
  } | null;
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