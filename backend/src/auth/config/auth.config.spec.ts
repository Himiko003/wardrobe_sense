import { ConfigService } from '@nestjs/config';

import {
  createAuthConfig,
} from './auth.config.js';

describe('createAuthConfig', () => {
  it('loads and validates authentication configuration', () => {
    const configService = new ConfigService({
      AUTH_ACCESS_TOKEN_SECRET:
        'A'.repeat(64),
      AUTH_ACCESS_TOKEN_TTL_SECONDS: '900',
      AUTH_REFRESH_TOKEN_TTL_DAYS: '30',
      AUTH_TOKEN_ISSUER: 'wardrobe-sense-api',
      AUTH_TOKEN_AUDIENCE: 'wardrobe-sense-mobile',
    });

    expect(createAuthConfig(configService)).toEqual({
      accessTokenSecret: 'A'.repeat(64),
      accessTokenTtlSeconds: 900,
      refreshTokenTtlDays: 30,
      issuer: 'wardrobe-sense-api',
      audience: 'wardrobe-sense-mobile',
    });
  });

  it('rejects a short access-token secret', () => {
    const configService = new ConfigService({
      AUTH_ACCESS_TOKEN_SECRET: 'too-short',
      AUTH_ACCESS_TOKEN_TTL_SECONDS: '900',
      AUTH_REFRESH_TOKEN_TTL_DAYS: '30',
      AUTH_TOKEN_ISSUER: 'wardrobe-sense-api',
      AUTH_TOKEN_AUDIENCE: 'wardrobe-sense-mobile',
    });

    expect(() => createAuthConfig(configService)).toThrow(
      'AUTH_ACCESS_TOKEN_SECRET must be at least 64 characters long.',
    );
  });

  it('rejects an invalid access-token TTL', () => {
    const configService = new ConfigService({
      AUTH_ACCESS_TOKEN_SECRET:
        'A'.repeat(64),
      AUTH_ACCESS_TOKEN_TTL_SECONDS: '0',
      AUTH_REFRESH_TOKEN_TTL_DAYS: '30',
      AUTH_TOKEN_ISSUER: 'wardrobe-sense-api',
      AUTH_TOKEN_AUDIENCE: 'wardrobe-sense-mobile',
    });

    expect(() => createAuthConfig(configService)).toThrow(
      'AUTH_ACCESS_TOKEN_TTL_SECONDS must be an integer between 60 and 3600.',
    );
  });
});