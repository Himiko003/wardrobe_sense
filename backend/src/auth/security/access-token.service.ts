import { Inject, Injectable } from '@nestjs/common';
import {
  jwtVerify,
  SignJWT,
  type JWTPayload,
} from 'jose';
import { randomUUID } from 'node:crypto';

import {
  AUTH_CONFIG,
  type AuthConfig,
} from '../config/auth.config.js';

export interface AccessTokenClaims {
  userId: string;
  sessionId: string;
  role: string;
  tokenId: string;
}

export interface VerifiedAccessToken extends JWTPayload {
  sub: string;
  sid: string;
  role: string;
  jti: string;
}

@Injectable()
export class AccessTokenService {
  private readonly secretBytes: Uint8Array;

  constructor(
    @Inject(AUTH_CONFIG)
    private readonly config: AuthConfig,
  ) {
    this.secretBytes = new TextEncoder().encode(
      this.config.accessTokenSecret,
    );
  }

  async sign(
    claims: Omit<AccessTokenClaims, 'tokenId'>,
  ): Promise<string> {
    const tokenId = randomUUID();

    return new SignJWT({
      sid: claims.sessionId,
      role: claims.role,
    })
      .setProtectedHeader({
        alg: 'HS256',
        typ: 'JWT',
      })
      .setIssuer(this.config.issuer)
      .setAudience(this.config.audience)
      .setSubject(claims.userId)
      .setJti(tokenId)
      .setIssuedAt()
      .setExpirationTime(
        Math.floor(Date.now() / 1000) +
          this.config.accessTokenTtlSeconds,
      )
      .sign(this.secretBytes);
  }

  async verify(
    token: string,
  ): Promise<VerifiedAccessToken> {
    const { payload } = await jwtVerify(
      token,
      this.secretBytes,
      {
        algorithms: ['HS256'],
        issuer: this.config.issuer,
        audience: this.config.audience,
      },
    );

    if (
      typeof payload.sub !== 'string' ||
      typeof payload.sid !== 'string' ||
      typeof payload.role !== 'string' ||
      typeof payload.jti !== 'string'
    ) {
      throw new Error('Invalid access token claims.');
    }

    return payload as VerifiedAccessToken;
  }
}