import { jest } from '@jest/globals';

import { AuthController } from './auth.controller.js';

describe('AuthController', () => {
  const authService = {
    register: jest.fn(),
    login: jest.fn(),
    refresh: jest.fn(),
    getCurrentUser: jest.fn(),
    logout: jest.fn(),
  };

  const controller = new AuthController(
    authService as never,
  );

  beforeEach(() => {
    jest.clearAllMocks();
  });

  it('passes registration credentials to AuthService', async () => {
    const expected = {
      accessToken: 'access-token',
    };

    authService.register.mockResolvedValue(expected);

    const result = await controller.register({
      email: 'customer@example.com',
      password: 'Strong-Password-123!',
    });

    expect(authService.register).toHaveBeenCalledWith(
      'customer@example.com',
      'Strong-Password-123!',
    );

    expect(result).toBe(expected);
  });

  it('passes login credentials to AuthService', async () => {
    const expected = {
      accessToken: 'access-token',
    };

    authService.login.mockResolvedValue(expected);

    const result = await controller.login({
      email: 'customer@example.com',
      password: 'Strong-Password-123!',
    });

    expect(authService.login).toHaveBeenCalledWith(
      'customer@example.com',
      'Strong-Password-123!',
    );

    expect(result).toBe(expected);
  });

  it('passes the refresh token to AuthService', async () => {
    const expected = {
      accessToken: 'new-access-token',
    };

    authService.refresh.mockResolvedValue(expected);

    const result = await controller.refresh({
      refreshToken: 'refresh-token',
    });

    expect(authService.refresh).toHaveBeenCalledWith(
      'refresh-token',
    );

    expect(result).toBe(expected);
  });

  it('passes the authenticated user id to AuthService for /me', async () => {
    const expected = {
      id: 'user-123',
      email: 'customer@example.com',
      role: 'CUSTOMER',
      status: 'ACTIVE',
      profile: null,
    };

    authService.getCurrentUser.mockResolvedValue(expected);

    const result = await controller.me({
      auth: {
        userId: 'user-123',
        sessionId: 'session-123',
        role: 'CUSTOMER',
        tokenId: 'token-123',
      },
    } as never);

    expect(
      authService.getCurrentUser,
    ).toHaveBeenCalledWith('user-123');

    expect(result).toBe(expected);
  });

  it('revokes the authenticated session on logout', async () => {
    const result = await controller.logout({
      auth: {
        userId: 'user-123',
        sessionId: 'session-123',
        role: 'CUSTOMER',
        tokenId: 'token-123',
      },
    } as never);

    expect(
      authService.logout,
    ).toHaveBeenCalledWith('session-123');

    expect(result).toBeUndefined();
  });
});