import { jest } from '@jest/globals';

import { UsersController } from './users.controller.js';

describe('UsersController', () => {
  const usersService = {
    getProfile: jest.fn(),
    updateProfile: jest.fn(),
    uploadAvatar: jest.fn(),
    deleteAvatar: jest.fn(),
    completeOnboarding: jest.fn(),
  };

  const controller = new UsersController(
    usersService as never,
  );

  const request = {
    auth: {
      userId: 'user-123',
      sessionId: 'session-123',
      role: 'CUSTOMER',
      tokenId: 'token-123',
    },
  };

  beforeEach(() => {
    jest.clearAllMocks();
  });

  it('loads the authenticated user profile', async () => {
    const expected = {
      firstName: 'Alex',
    };

    usersService.getProfile.mockResolvedValue(
      expected,
    );

    const result = await controller.getProfile(
      request as never,
    );

    expect(
      usersService.getProfile,
    ).toHaveBeenCalledWith('user-123');

    expect(result).toBe(expected);
  });

  it('updates only the authenticated user profile', async () => {
    const expected = {
      firstName: 'Alex',
    };

    usersService.updateProfile.mockResolvedValue(
      expected,
    );

    const dto = {
      firstName: 'Alex',
    };

    const result = await controller.updateProfile(
      request as never,
      dto,
    );

    expect(
      usersService.updateProfile,
    ).toHaveBeenCalledWith(
      'user-123',
      dto,
    );

    expect(result).toBe(expected);
  });

  it('completes onboarding for the authenticated user', async () => {
    const expected = {
      onboardingCompletedAt: new Date(),
    };

    usersService.completeOnboarding.mockResolvedValue(
      expected,
    );

    const result =
      await controller.completeOnboarding(
        request as never,
      );

    expect(
      usersService.completeOnboarding,
    ).toHaveBeenCalledWith('user-123');

    expect(result).toBe(expected);
  });

  it('deletes the authenticated user avatar', async () => {
    const expected = {
      avatarObjectKey: null,
    };
    usersService.deleteAvatar.mockResolvedValue(expected);

    const result = await controller.deleteAvatar(request as never);

    expect(usersService.deleteAvatar).toHaveBeenCalledWith('user-123');
    expect(result).toBe(expected);
  });
});