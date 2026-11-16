import {
  ConflictException,
  UnauthorizedException,
} from '@nestjs/common';
import { jest } from '@jest/globals';

import type { AuthConfig } from './config/auth.config.js';
import { AuthService } from './auth.service.js';

describe('AuthService', () => {
  const authConfig: AuthConfig = {
    accessTokenSecret: 'S'.repeat(64),
    accessTokenTtlSeconds: 900,
    refreshTokenTtlDays: 30,
    issuer: 'wardrobe-sense-api',
    audience: 'wardrobe-sense-mobile',
  };

  const passwordService = {
    hash: jest.fn().mockResolvedValue(
      '$argon2id$test-hash',
    ),
    verify: jest.fn().mockResolvedValue(true),
  };

  const tokenService = {
    generateOpaqueToken: jest.fn().mockReturnValue({
      raw: 'refresh-token-raw',
      hash: 'a'.repeat(64),
    }),
    hash: jest.fn().mockReturnValue(
      'b'.repeat(64),
    ),
  };

  const accessTokenService = {
    sign: jest.fn().mockResolvedValue(
      'access-token',
    ),
  };

  const transactionClient = {
    user: {
      create: jest.fn().mockResolvedValue({
        id: 'user-123',
        email: 'customer@example.com',
        role: 'CUSTOMER',
      }),
      update: jest.fn().mockResolvedValue({
        id: 'user-123',
      }),
    },
    session: {
      create: jest.fn().mockResolvedValue({
        id: 'session-123',
      }),
      update: jest.fn().mockResolvedValue({
        id: 'session-123',
      }),
    },
    refreshToken: {
      create: jest.fn().mockResolvedValue({
        id: 'refresh-record-123',
      }),
      updateMany: jest.fn().mockResolvedValue({
        count: 1,
      }),
    },
  };

  const prisma = {
    user: {
      findUnique: jest.fn().mockResolvedValue(null),
    },
    refreshToken: {
      findUnique: jest.fn().mockResolvedValue(null),
    },
    $transaction: jest.fn(
      async (
        callback: (
          tx: typeof transactionClient,
        ) => Promise<unknown>,
      ) => callback(transactionClient),
    ),
  };

  const createService = () =>
    new AuthService(
      prisma as never,
      passwordService,
      tokenService,
      accessTokenService,
      authConfig,
    );

  beforeEach(() => {
    jest.clearAllMocks();

    prisma.user.findUnique.mockResolvedValue(null);
    prisma.refreshToken.findUnique.mockResolvedValue(null);

    passwordService.verify.mockResolvedValue(true);

    tokenService.generateOpaqueToken.mockReturnValue({
      raw: 'refresh-token-raw',
      hash: 'a'.repeat(64),
    });

    tokenService.hash.mockReturnValue(
      'b'.repeat(64),
    );

    accessTokenService.sign.mockResolvedValue(
      'access-token',
    );

    transactionClient.refreshToken.updateMany.mockResolvedValue({
      count: 1,
    });
  });

  it('creates user, profile, session, and refresh token in one transaction', async () => {
    const service = createService();

    const result = await service.register(
      '  Customer@Example.COM ',
      'Strong-Password-123!',
    );

    expect(
      transactionClient.user.create,
    ).toHaveBeenCalledWith({
      data: {
        email: 'customer@example.com',
        passwordHash: '$argon2id$test-hash',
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

    expect(result).toMatchObject({
      accessToken: 'access-token',
      refreshToken: 'refresh-token-raw',
      accessTokenExpiresIn: 900,
      user: {
        id: 'user-123',
        email: 'customer@example.com',
        role: 'CUSTOMER',
      },
    });
  });

  it('rejects an email that already exists', async () => {
    prisma.user.findUnique.mockResolvedValue({
      id: 'existing-user',
    });

    const service = createService();

    await expect(
      service.register(
        'customer@example.com',
        'Strong-Password-123!',
      ),
    ).rejects.toBeInstanceOf(ConflictException);

    expect(passwordService.hash).not.toHaveBeenCalled();
    expect(prisma.$transaction).not.toHaveBeenCalled();
  });

  it('logs in an active user and creates session credentials atomically', async () => {
    prisma.user.findUnique.mockResolvedValue({
      id: 'user-123',
      email: 'customer@example.com',
      passwordHash: '$argon2id$stored-hash',
      role: 'CUSTOMER',
      status: 'ACTIVE',
    });

    const service = createService();

    const result = await service.login(
      ' Customer@Example.COM ',
      'Strong-Password-123!',
    );

    expect(passwordService.verify).toHaveBeenCalledWith(
      '$argon2id$stored-hash',
      'Strong-Password-123!',
    );

    expect(
      transactionClient.user.update,
    ).toHaveBeenCalled();

    expect(result).toMatchObject({
      accessToken: 'access-token',
      refreshToken: 'refresh-token-raw',
      accessTokenExpiresIn: 900,
      user: {
        id: 'user-123',
        email: 'customer@example.com',
        role: 'CUSTOMER',
      },
    });
  });

  it('rejects an unknown user without creating a session', async () => {
    prisma.user.findUnique.mockResolvedValue(null);

    const service = createService();

    await expect(
      service.login(
        'unknown@example.com',
        'Wrong-Password-123!',
      ),
    ).rejects.toBeInstanceOf(UnauthorizedException);

    expect(passwordService.verify).not.toHaveBeenCalled();
    expect(prisma.$transaction).not.toHaveBeenCalled();
  });

  it('rejects a wrong password without creating a session', async () => {
    prisma.user.findUnique.mockResolvedValue({
      id: 'user-123',
      email: 'customer@example.com',
      passwordHash: '$argon2id$stored-hash',
      role: 'CUSTOMER',
      status: 'ACTIVE',
    });

    passwordService.verify.mockResolvedValue(false);

    const service = createService();

    await expect(
      service.login(
        'customer@example.com',
        'Wrong-Password-123!',
      ),
    ).rejects.toBeInstanceOf(UnauthorizedException);

    expect(prisma.$transaction).not.toHaveBeenCalled();
  });

  it('rejects an inactive user without creating a session', async () => {
    prisma.user.findUnique.mockResolvedValue({
      id: 'user-123',
      email: 'customer@example.com',
      passwordHash: '$argon2id$stored-hash',
      role: 'CUSTOMER',
      status: 'SUSPENDED',
    });

    const service = createService();

    await expect(
      service.login(
        'customer@example.com',
        'Strong-Password-123!',
      ),
    ).rejects.toBeInstanceOf(UnauthorizedException);

    expect(passwordService.verify).not.toHaveBeenCalled();
    expect(prisma.$transaction).not.toHaveBeenCalled();
  });

  it('rotates a valid refresh token and preserves absolute session expiry', async () => {
    const absoluteExpiry = new Date(
      '2026-10-28T12:00:00.000Z',
    );

    prisma.refreshToken.findUnique.mockResolvedValue({
      id: 'refresh-old',
      sessionId: 'session-123',
      expiresAt: absoluteExpiry,
      rotatedAt: null,
      revokedAt: null,
      session: {
        id: 'session-123',
        userId: 'user-123',
        expiresAt: absoluteExpiry,
        revokedAt: null,
        user: {
          id: 'user-123',
          email: 'customer@example.com',
          role: 'CUSTOMER',
          status: 'ACTIVE',
        },
      },
    });

    tokenService.generateOpaqueToken.mockReturnValue({
      raw: 'refresh-new-raw',
      hash: 'c'.repeat(64),
    });

    const service = createService();

    const result = await service.refresh(
      'refresh-old-raw',
    );

    expect(tokenService.hash).toHaveBeenCalledWith(
      'refresh-old-raw',
    );

    expect(
      transactionClient.refreshToken.updateMany,
    ).toHaveBeenCalledWith({
      where: {
        id: 'refresh-old',
        rotatedAt: null,
        revokedAt: null,
      },
      data: {
        rotatedAt: expect.any(Date),
      },
    });

    expect(
      transactionClient.refreshToken.create,
    ).toHaveBeenCalledWith({
      data: {
        sessionId: 'session-123',
        tokenHash: 'c'.repeat(64),
        expiresAt: absoluteExpiry,
      },
    });

    expect(
      transactionClient.session.update,
    ).toHaveBeenCalledWith({
      where: {
        id: 'session-123',
      },
      data: {
        lastSeenAt: expect.any(Date),
      },
    });

    expect(result).toMatchObject({
      accessToken: 'access-token',
      refreshToken: 'refresh-new-raw',
      accessTokenExpiresIn: 900,
      refreshTokenExpiresAt: absoluteExpiry,
      user: {
        id: 'user-123',
        email: 'customer@example.com',
        role: 'CUSTOMER',
      },
    });
  });

  it('rejects an unknown refresh token', async () => {
    prisma.refreshToken.findUnique.mockResolvedValue(null);

    const service = createService();

    await expect(
      service.refresh('unknown-refresh-token'),
    ).rejects.toBeInstanceOf(UnauthorizedException);
  });

  it('revokes the session family when a rotated refresh token is reused', async () => {
    prisma.refreshToken.findUnique.mockResolvedValue({
      id: 'refresh-old',
      sessionId: 'session-123',
      expiresAt: new Date(
        '2026-10-28T12:00:00.000Z',
      ),
      rotatedAt: new Date(
        '2026-09-28T12:10:00.000Z',
      ),
      revokedAt: null,
      session: {
        id: 'session-123',
        userId: 'user-123',
        expiresAt: new Date(
          '2026-10-28T12:00:00.000Z',
        ),
        revokedAt: null,
        user: {
          id: 'user-123',
          email: 'customer@example.com',
          role: 'CUSTOMER',
          status: 'ACTIVE',
        },
      },
    });

    const service = createService();

    await expect(
      service.refresh('reused-refresh-token'),
    ).rejects.toBeInstanceOf(UnauthorizedException);

    expect(
      transactionClient.refreshToken.updateMany,
    ).toHaveBeenCalledWith({
      where: {
        sessionId: 'session-123',
        revokedAt: null,
      },
      data: {
        revokedAt: expect.any(Date),
      },
    });

    expect(
      transactionClient.session.update,
    ).toHaveBeenCalledWith({
      where: {
        id: 'session-123',
      },
      data: {
        revokedAt: expect.any(Date),
      },
    });
  });

  it('treats a failed conditional rotation as refresh-token reuse', async () => {
    prisma.refreshToken.findUnique.mockResolvedValue({
      id: 'refresh-old',
      sessionId: 'session-123',
      expiresAt: new Date(
        '2026-10-28T12:00:00.000Z',
      ),
      rotatedAt: null,
      revokedAt: null,
      session: {
        id: 'session-123',
        userId: 'user-123',
        expiresAt: new Date(
          '2026-10-28T12:00:00.000Z',
        ),
        revokedAt: null,
        user: {
          id: 'user-123',
          email: 'customer@example.com',
          role: 'CUSTOMER',
          status: 'ACTIVE',
        },
      },
    });

    transactionClient.refreshToken.updateMany.mockResolvedValue({
      count: 0,
    });

    const service = createService();

    await expect(
      service.refresh('race-refresh-token'),
    ).rejects.toBeInstanceOf(UnauthorizedException);

    expect(
      transactionClient.refreshToken.updateMany,
    ).toHaveBeenCalledTimes(2);

    expect(
      transactionClient.session.update,
    ).toHaveBeenCalled();
  });

  it('rejects an expired refresh token', async () => {
    prisma.refreshToken.findUnique.mockResolvedValue({
      id: 'refresh-expired',
      sessionId: 'session-123',
      expiresAt: new Date(
        '2020-01-01T00:00:00.000Z',
      ),
      rotatedAt: null,
      revokedAt: null,
      session: {
        id: 'session-123',
        userId: 'user-123',
        expiresAt: new Date(
          '2020-01-01T00:00:00.000Z',
        ),
        revokedAt: null,
        user: {
          id: 'user-123',
          email: 'customer@example.com',
          role: 'CUSTOMER',
          status: 'ACTIVE',
        },
      },
    });

    const service = createService();

    await expect(
      service.refresh('expired-refresh-token'),
    ).rejects.toBeInstanceOf(UnauthorizedException);

    expect(prisma.$transaction).not.toHaveBeenCalled();
  });

  it('returns the active current user profile', async () => {
    prisma.user.findUnique.mockResolvedValue({
      id: 'user-123',
      email: 'customer@example.com',
      role: 'CUSTOMER',
      status: 'ACTIVE',
      profile: {
        firstName: 'Alex',
        lastName: 'Customer',
        displayName: 'Alex',
        avatarObjectKey: null,
      },
    });

    const service = createService();

    await expect(
      service.getCurrentUser('user-123'),
    ).resolves.toEqual({
      id: 'user-123',
      email: 'customer@example.com',
      role: 'CUSTOMER',
      status: 'ACTIVE',
      profile: {
        firstName: 'Alex',
        lastName: 'Customer',
        displayName: 'Alex',
        avatarObjectKey: null,
      },
    });
  });

  it('rejects an inactive current user', async () => {
    prisma.user.findUnique.mockResolvedValue({
      id: 'user-123',
      email: 'customer@example.com',
      role: 'CUSTOMER',
      status: 'SUSPENDED',
      profile: null,
    });

    const service = createService();

    await expect(
      service.getCurrentUser('user-123'),
    ).rejects.toBeInstanceOf(
      UnauthorizedException,
    );
  });

  it('revokes the entire session family on logout', async () => {
    const service = createService();

    await service.logout('session-123');

    expect(
      transactionClient.refreshToken.updateMany,
    ).toHaveBeenCalledWith({
      where: {
        sessionId: 'session-123',
        revokedAt: null,
      },
      data: {
        revokedAt: expect.any(Date),
      },
    });

    expect(
      transactionClient.session.update,
    ).toHaveBeenCalledWith({
      where: {
        id: 'session-123',
      },
      data: {
        revokedAt: expect.any(Date),
      },
    });
  });
});