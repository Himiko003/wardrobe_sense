import {
  ExecutionContext,
  UnauthorizedException,
} from '@nestjs/common';
import { jest } from '@jest/globals';

import {
  AccessTokenGuard,
  type AuthenticatedRequest,
} from './access-token.guard.js';

describe('AccessTokenGuard', () => {
  const accessTokenService = {
    verify: jest.fn(),
  };

  const prisma = {
    session: {
      findUnique: jest.fn(),
    },
  };

  const guard = new AccessTokenGuard(
    accessTokenService as never,
    prisma as never,
  );

  const createRequest = (
    authorization?: string,
  ) =>
    ({
      headers: {
        authorization,
      },
    }) as AuthenticatedRequest;

  const createContext = (
    request: AuthenticatedRequest,
  ) =>
    ({
      switchToHttp: () => ({
        getRequest: () => request,
      }),
    }) as unknown as ExecutionContext;

  beforeEach(() => {
    jest.clearAllMocks();
  });

  it('rejects a missing authorization header', async () => {
    await expect(
      guard.canActivate(
        createContext(createRequest()),
      ),
    ).rejects.toBeInstanceOf(
      UnauthorizedException,
    );
  });

  it('rejects an invalid authorization scheme', async () => {
    await expect(
      guard.canActivate(
        createContext(
          createRequest('Basic abc'),
        ),
      ),
    ).rejects.toBeInstanceOf(
      UnauthorizedException,
    );
  });

  it('rejects an invalid token', async () => {
    accessTokenService.verify.mockRejectedValue(
      new Error('invalid'),
    );

    await expect(
      guard.canActivate(
        createContext(
          createRequest('Bearer bad-token'),
        ),
      ),
    ).rejects.toBeInstanceOf(
      UnauthorizedException,
    );

    expect(
      prisma.session.findUnique,
    ).not.toHaveBeenCalled();
  });

  it('accepts a valid active session', async () => {
    accessTokenService.verify.mockResolvedValue({
      sub: 'user-123',
      sid: 'session-123',
      role: 'CUSTOMER',
      jti: 'token-123',
    });

    prisma.session.findUnique.mockResolvedValue({
      userId: 'user-123',
      expiresAt: new Date(
        Date.now() + 60_000,
      ),
      revokedAt: null,
      user: {
        status: 'ACTIVE',
        role: 'CUSTOMER',
      },
    });

    const request = createRequest(
      'Bearer valid-token',
    );

    await expect(
      guard.canActivate(
        createContext(request),
      ),
    ).resolves.toBe(true);

    expect(request.auth).toEqual({
      userId: 'user-123',
      sessionId: 'session-123',
      role: 'CUSTOMER',
      tokenId: 'token-123',
    });
  });

  it('rejects a revoked session', async () => {
    accessTokenService.verify.mockResolvedValue({
      sub: 'user-123',
      sid: 'session-123',
      role: 'CUSTOMER',
      jti: 'token-123',
    });

    prisma.session.findUnique.mockResolvedValue({
      userId: 'user-123',
      expiresAt: new Date(
        Date.now() + 60_000,
      ),
      revokedAt: new Date(),
      user: {
        status: 'ACTIVE',
        role: 'CUSTOMER',
      },
    });

    await expect(
      guard.canActivate(
        createContext(
          createRequest('Bearer valid-token'),
        ),
      ),
    ).rejects.toBeInstanceOf(
      UnauthorizedException,
    );
  });

  it('rejects a suspended user', async () => {
    accessTokenService.verify.mockResolvedValue({
      sub: 'user-123',
      sid: 'session-123',
      role: 'CUSTOMER',
      jti: 'token-123',
    });

    prisma.session.findUnique.mockResolvedValue({
      userId: 'user-123',
      expiresAt: new Date(
        Date.now() + 60_000,
      ),
      revokedAt: null,
      user: {
        status: 'SUSPENDED',
        role: 'CUSTOMER',
      },
    });

    await expect(
      guard.canActivate(
        createContext(
          createRequest('Bearer valid-token'),
        ),
      ),
    ).rejects.toBeInstanceOf(
      UnauthorizedException,
    );
  });

  it('rejects an expired session', async () => {
    accessTokenService.verify.mockResolvedValue({
      sub: 'user-123',
      sid: 'session-123',
      role: 'CUSTOMER',
      jti: 'token-123',
    });

    prisma.session.findUnique.mockResolvedValue({
      userId: 'user-123',
      expiresAt: new Date(
        Date.now() - 60_000,
      ),
      revokedAt: null,
      user: {
        status: 'ACTIVE',
        role: 'CUSTOMER',
      },
    });

    await expect(
      guard.canActivate(
        createContext(
          createRequest('Bearer valid-token'),
        ),
      ),
    ).rejects.toBeInstanceOf(
      UnauthorizedException,
    );
  });
});