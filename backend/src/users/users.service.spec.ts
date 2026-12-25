import {
  NotFoundException,
  UnauthorizedException,
} from '@nestjs/common';
import { jest } from '@jest/globals';

import { UsersService } from './users.service.js';

describe('UsersService', () => {
  const prisma = {
    user: {
      findUnique: jest.fn(),
    },
    userProfile: {
      findUnique: jest.fn(),
      upsert: jest.fn(),
    },
  };

  const storageService = {
    storeFile: jest.fn(async (_buf: Buffer, key: string) => ({
      objectKey: key,
      publicUrl: `http://localhost:3000/uploads/${key}`,
      mimeType: 'image/png',
      byteSize: 16,
      checksumSha256: 'abc',
    })),
    deleteFile: jest.fn(async () => undefined),
  };

  const service = new UsersService(
    prisma as never,
    storageService as never,
  );

  beforeEach(() => {
    jest.clearAllMocks();
  });

  it('returns the current user profile', async () => {
    const profile = {
      firstName: 'Alex',
      lastName: 'Customer',
      displayName: 'Alex',
      avatarObjectKey: null,
      onboardingCompletedAt: null,
    };

    prisma.userProfile.findUnique.mockResolvedValue(
      profile,
    );

    await expect(
      service.getProfile('user-123'),
    ).resolves.toEqual(profile);

    expect(
      prisma.userProfile.findUnique,
    ).toHaveBeenCalledWith({
      where: {
        userId: 'user-123',
      },
      select: {
        firstName: true,
        lastName: true,
        displayName: true,
        avatarObjectKey: true,
        onboardingCompletedAt: true,
      },
    });
  });

  it('rejects when the profile does not exist', async () => {
    prisma.userProfile.findUnique.mockResolvedValue(
      null,
    );

    await expect(
      service.getProfile('user-123'),
    ).rejects.toBeInstanceOf(
      NotFoundException,
    );
  });

  it('normalizes profile text before persisting it', async () => {
    prisma.userProfile.upsert.mockResolvedValue({
      firstName: 'Alex',
      lastName: null,
      displayName: 'Alex C.',
      avatarObjectKey: null,
      onboardingCompletedAt: null,
    });

    await service.updateProfile('user-123', {
      firstName: '  Alex  ',
      lastName: '   ',
      displayName: ' Alex C. ',
    });

    expect(
      prisma.userProfile.upsert,
    ).toHaveBeenCalledWith({
      where: {
        userId: 'user-123',
      },
      create: {
        userId: 'user-123',
        firstName: 'Alex',
        lastName: null,
        displayName: 'Alex C.',
      },
      update: {
        firstName: 'Alex',
        lastName: null,
        displayName: 'Alex C.',
      },
      select: {
        firstName: true,
        lastName: true,
        displayName: true,
        avatarObjectKey: true,
        onboardingCompletedAt: true,
      },
    });
  });

  it('marks onboarding complete for an active user', async () => {
    prisma.user.findUnique.mockResolvedValue({
      id: 'user-123',
      status: 'ACTIVE',
    });

    const profile = {
      firstName: 'Alex',
      lastName: 'Customer',
      displayName: 'Alex',
      avatarObjectKey: null,
      onboardingCompletedAt: new Date(),
    };

    prisma.userProfile.upsert.mockResolvedValue(
      profile,
    );

    await expect(
      service.completeOnboarding('user-123'),
    ).resolves.toEqual(profile);

    expect(
      prisma.userProfile.upsert,
    ).toHaveBeenCalledWith(
      expect.objectContaining({
        where: {
          userId: 'user-123',
        },
        update: {
          onboardingCompletedAt: expect.any(Date),
        },
      }),
    );
  });

  it('rejects onboarding completion for an inactive user', async () => {
    prisma.user.findUnique.mockResolvedValue({
      id: 'user-123',
      status: 'SUSPENDED',
    });

    await expect(
      service.completeOnboarding('user-123'),
    ).rejects.toBeInstanceOf(
      UnauthorizedException,
    );

    expect(
      prisma.userProfile.upsert,
    ).not.toHaveBeenCalled();
  });

  it('uploads an avatar image, updates profile, and deletes previous avatar file', async () => {
    const pngBuffer = Buffer.from([
      0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a,
      0x00, 0x00, 0x00, 0x0d, 0x49, 0x48, 0x44, 0x52,
      0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
      0x08, 0x02, 0x00, 0x00, 0x00, 0x90, 0x77, 0x53,
      0xde,
    ]);
    prisma.userProfile.findUnique.mockResolvedValue({
      avatarObjectKey: 'avatars/user-123/old.png',
    });
    prisma.userProfile.upsert.mockImplementation(
      async (args: { update: { avatarObjectKey: string } }) => ({
        firstName: 'Alex',
        lastName: null,
        displayName: 'Alex',
        avatarObjectKey: args.update.avatarObjectKey,
        onboardingCompletedAt: null,
      }),
    );

    const result = await service.uploadAvatar('user-123', {
      buffer: pngBuffer,
      filename: 'me.png',
      mimetype: 'image/png',
    });

    expect(storageService.storeFile).toHaveBeenCalledWith(
      pngBuffer,
      expect.stringMatching(/^avatars\/user-123\/.+\.png$/),
      'image/png',
    );
    expect(result.avatarObjectKey).toMatch(/^avatars\/user-123\/.+\.png$/);
    expect(storageService.deleteFile).toHaveBeenCalledWith(
      'avatars/user-123/old.png',
    );
  });

  it('clears avatarObjectKey and deletes stored file on deleteAvatar', async () => {
    prisma.userProfile.findUnique.mockResolvedValue({
      avatarObjectKey: 'avatars/user-123/current.png',
    });
    prisma.userProfile.upsert.mockResolvedValue({
      firstName: 'Alex',
      lastName: null,
      displayName: 'Alex',
      avatarObjectKey: null,
      onboardingCompletedAt: null,
    });

    const result = await service.deleteAvatar('user-123');

    expect(result.avatarObjectKey).toBeNull();
    expect(storageService.deleteFile).toHaveBeenCalledWith(
      'avatars/user-123/current.png',
    );
  });
});