import { ConfigService } from '@nestjs/config';

export const AUTH_CONFIG = Symbol('AUTH_CONFIG');

export interface AuthConfig {
  accessTokenSecret: string;
  accessTokenTtlSeconds: number;
  refreshTokenTtlDays: number;
  issuer: string;
  audience: string;
}

function readInteger(
  configService: ConfigService,
  key: string,
  minimum: number,
  maximum: number,
): number {
  const rawValue = configService.getOrThrow<string>(key);
  const value = Number(rawValue);

  if (
    !Number.isInteger(value) ||
    value < minimum ||
    value > maximum
  ) {
    throw new Error(
      `${key} must be an integer between ${minimum} and ${maximum}.`,
    );
  }

  return value;
}

export function createAuthConfig(
  configService: ConfigService,
): AuthConfig {
  const accessTokenSecret =
    configService.getOrThrow<string>('AUTH_ACCESS_TOKEN_SECRET');

  if (accessTokenSecret.length < 64) {
    throw new Error(
      'AUTH_ACCESS_TOKEN_SECRET must be at least 64 characters long.',
    );
  }

  const issuer =
    configService.getOrThrow<string>('AUTH_TOKEN_ISSUER').trim();

  const audience =
    configService.getOrThrow<string>('AUTH_TOKEN_AUDIENCE').trim();

  if (!issuer) {
    throw new Error('AUTH_TOKEN_ISSUER must not be empty.');
  }

  if (!audience) {
    throw new Error('AUTH_TOKEN_AUDIENCE must not be empty.');
  }

  return {
    accessTokenSecret,
    accessTokenTtlSeconds: readInteger(
      configService,
      'AUTH_ACCESS_TOKEN_TTL_SECONDS',
      60,
      3600,
    ),
    refreshTokenTtlDays: readInteger(
      configService,
      'AUTH_REFRESH_TOKEN_TTL_DAYS',
      1,
      90,
    ),
    issuer,
    audience,
  };
}