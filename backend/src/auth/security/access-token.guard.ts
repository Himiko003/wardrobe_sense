import {
  CanActivate,
  ExecutionContext,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import type { FastifyRequest } from 'fastify';

import { PrismaService } from '../../database/prisma.service.js';
import { AccessTokenService } from './access-token.service.js';

export interface AuthContext {
  userId: string;
  sessionId: string;
  role: string;
  tokenId: string;
}

export type AuthenticatedRequest = FastifyRequest & {
  auth: AuthContext;
};

@Injectable()
export class AccessTokenGuard implements CanActivate {
  constructor(
    private readonly accessTokenService: AccessTokenService,
    private readonly prisma: PrismaService,
  ) {}

  async canActivate(
    context: ExecutionContext,
  ): Promise<boolean> {
    const request =
      context.switchToHttp().getRequest<AuthenticatedRequest>();

    const authorization = request.headers.authorization;

    if (
      typeof authorization !== 'string' ||
      !authorization.startsWith('Bearer ')
    ) {
      throw new UnauthorizedException(
        'Authentication required.',
      );
    }

    const token = authorization.slice(7).trim();

    if (!token) {
      throw new UnauthorizedException(
        'Authentication required.',
      );
    }

    let claims;

    try {
      claims =
        await this.accessTokenService.verify(token);
    } catch {
      throw new UnauthorizedException(
        'Invalid access token.',
      );
    }

    const session = await this.prisma.session.findUnique({
      where: {
        id: claims.sid,
      },
      select: {
        userId: true,
        createdAt: true,
        expiresAt: true,
        revokedAt: true,
        user: {
          select: {
            status: true,
            role: true,
            passwordChangedAt: true,
          },
        },
      },
    });

    if (
      !session ||
      session.userId !== claims.sub ||
      session.revokedAt ||
      session.expiresAt <= new Date() ||
      session.user.status !== 'ACTIVE' ||
      session.user.role !== claims.role
    ) {
      throw new UnauthorizedException(
        'Session is no longer active.',
      );
    }

    if (session.user.passwordChangedAt) {
      const passwordChangedAt = session.user.passwordChangedAt;
      const passwordChangedSec = Math.floor(
        passwordChangedAt.getTime() / 1000,
      );
      const issuedAtSec =
        typeof claims.iat === 'number' ? claims.iat : 0;

      if (
        issuedAtSec < passwordChangedSec ||
        session.createdAt < passwordChangedAt
      ) {
        throw new UnauthorizedException(
          'Session is no longer active.',
        );
      }
    }

    request.auth = {
      userId: claims.sub,
      sessionId: claims.sid,
      role: session.user.role,
      tokenId: claims.jti,
    };

    return true;
  }
}