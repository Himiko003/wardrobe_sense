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

  const service = new UsersService(
    prisma as never,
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
});