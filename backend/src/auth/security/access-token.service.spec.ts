import {
  AccessTokenService,
} from './access-token.service.js';

import type { AuthConfig } from '../config/auth.config.js';

describe('AccessTokenService', () => {
  const config: AuthConfig = {
    accessTokenSecret: 'S'.repeat(64),
    accessTokenTtlSeconds: 900,
    refreshTokenTtlDays: 30,
    issuer: 'wardrobe-sense-api',
    audience: 'wardrobe-sense-mobile',
  };

  it('signs and verifies an access token', async () => {
    const service = new AccessTokenService(config);

    const token = await service.sign({
      userId: 'user-123',
      sessionId: 'session-456',
      role: 'CUSTOMER',
    });

    const claims = await service.verify(token);

    expect(claims.sub).toBe('user-123');
    expect(claims.sid).toBe('session-456');
    expect(claims.role).toBe('CUSTOMER');
    expect(claims.jti).toEqual(expect.any(String));
    expect(claims.iss).toBe('wardrobe-sense-api');
    expect(claims.aud).toBe('wardrobe-sense-mobile');
    expect(claims.exp).toEqual(expect.any(Number));
    expect(claims.iat).toEqual(expect.any(Number));
  });

  it('rejects a tampered token', async () => {
    const service = new AccessTokenService(config);

    const token = await service.sign({
      userId: 'user-123',
      sessionId: 'session-456',
      role: 'CUSTOMER',
    });

    const tamperedToken = `${token}tampered`;

    await expect(
      service.verify(tamperedToken),
    ).rejects.toThrow();
  });

  it('rejects a token signed for a different audience', async () => {
    const service = new AccessTokenService(config);

    const differentConfig: AuthConfig = {
      ...config,
      audience: 'different-client',
    };

    const differentService =
      new AccessTokenService(differentConfig);

    const token = await differentService.sign({
      userId: 'user-123',
      sessionId: 'session-456',
      role: 'CUSTOMER',
    });

    await expect(
      service.verify(token),
    ).rejects.toThrow();
  });
});