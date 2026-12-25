import 'dotenv/config';
import assert from 'node:assert/strict';
import type { ExecutionContext } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { PrismaPg } from '@prisma/adapter-pg';
import { Pool } from 'pg';

import { PrismaClient } from '../dist/generated/prisma/client.js';
import type { PrismaService } from '../dist/database/prisma.service.js';
import { AuthService } from '../dist/auth/auth.service.js';
import type { AuthConfig } from '../dist/auth/config/auth.config.js';
import { EmailDeliveryRegistry } from '../dist/auth/email/email-delivery.registry.js';
import { MockEmailDeliveryService } from '../dist/auth/email/mock-email-delivery.service.js';
import { SmtpEmailDeliveryService } from '../dist/auth/email/smtp-email-delivery.service.js';
import { AccessTokenGuard } from '../dist/auth/security/access-token.guard.js';
import { AccessTokenService } from '../dist/auth/security/access-token.service.js';
import { AuthRateLimiterService } from '../dist/auth/security/auth-rate-limiter.service.js';
import { PasswordService } from '../dist/auth/security/password.service.js';
import { TokenService } from '../dist/auth/security/token.service.js';
import { UsersService } from '../dist/users/users.service.js';

async function main() {
  const databaseUrl = process.env.DATABASE_URL ?? '';
  assert(
    databaseUrl.includes('wardrobe_sense_phase2_qa_test'),
    `Refusing to run QA outside wardrobe_sense_phase2_qa_test. Active DATABASE_URL=${databaseUrl}`,
  );

  const pool = new Pool({ connectionString: databaseUrl });
  const adapter = new PrismaPg(pool);
  const prisma = new PrismaClient({ adapter });
  await prisma.$connect();

  const dbCheck = await prisma.$queryRaw<Array<{ db: string }>>`
    SELECT current_database() AS db
  `;
  assert.equal(dbCheck[0]?.db, 'wardrobe_sense_phase2_qa_test');

  const configService = {
    get: (key: string) =>
      ({
        APP_ENV: 'development',
        EMAIL_PROVIDER: 'MOCK',
        PASSWORD_RESET_TTL_MINUTES: '15',
        EMAIL_VERIFICATION_TTL_HOURS: '24',
      })[key],
  } as unknown as ConfigService;

  const authConfig: AuthConfig = {
    accessTokenSecret: 'p'.repeat(64),
    accessTokenTtlSeconds: 900,
    refreshTokenTtlDays: 30,
    issuer: 'wardrobe-sense-api',
    audience: 'wardrobe-sense-mobile',
  };

  const mockEmail = new MockEmailDeliveryService(configService);
  const registry = new EmailDeliveryRegistry(
    configService,
    mockEmail,
    new SmtpEmailDeliveryService(configService),
  );
  const rateLimiter = new AuthRateLimiterService();
  const passwordService = new PasswordService();
  const tokenService = new TokenService();
  const accessTokenService = new AccessTokenService(authConfig);
  const authService = new AuthService(
    prisma as unknown as PrismaService,
    passwordService,
    tokenService,
    accessTokenService,
    authConfig,
    registry,
    rateLimiter,
    configService,
  );
  const guard = new AccessTokenGuard(
    accessTokenService,
    prisma as unknown as PrismaService,
  );
  const usersService = new UsersService(prisma as unknown as PrismaService);

  async function verifyAccessTokenWithGuard(token: string) {
    const req: { headers: { authorization: string }; auth?: unknown } = {
      headers: { authorization: `Bearer ${token}` },
    };
    const ctx = {
      switchToHttp: () => ({ getRequest: () => req }),
    } as unknown as ExecutionContext;
    await guard.canActivate(ctx);
    return req.auth;
  }

  try {
    // Clean up any leftover synthetic QA users from prior runs on the isolated QA DB
    await prisma.user.deleteMany({
      where: {
        email: {
          in: ['alice.p2qa@wardrobesense.test', 'bob.p2qa@wardrobesense.test'],
        },
      },
    });

    // 1. Register two synthetic users
    const aliceReg = await authService.register(
      'alice.p2qa@wardrobesense.test',
      'InitialPass123!',
    );
    const bobReg = await authService.register(
      'bob.p2qa@wardrobesense.test',
      'BobPass1234!',
    );

    // Unverified existing user can still log in
    const aliceLogin1 = await authService.login(
      'alice.p2qa@wardrobesense.test',
      'InitialPass123!',
    );
    const meBeforeVerify = await authService.getCurrentUser(aliceReg.user.id);
    assert.equal(meBeforeVerify.emailVerifiedAt, null);

    // 2. Forgot password -> SHA-256 hash in DB -> concurrent reset race test
    mockEmail.clearSentMessagesForTest();
    const forgotRes = await authService.forgotPassword(
      'alice.p2qa@wardrobesense.test',
      '10.0.0.1',
    );
    assert(forgotRes.message.includes('If an account'));

    const sentReset = mockEmail.getSentMessagesForTest()[0];
    assert(sentReset, 'Expected reset email in MOCK delivery');
    const rawResetToken =
      sentReset.text.match(/Reset token: (\S+)/)?.[1] ?? '';
    assert(rawResetToken.length > 20);

    const dbResetRow = await prisma.passwordResetToken.findUnique({
      where: { tokenHash: tokenService.hash(rawResetToken) },
    });
    assert(dbResetRow, 'PasswordResetToken must be stored hashed');
    assert.notEqual(dbResetRow.tokenHash, rawResetToken);

    const raceResults = await Promise.allSettled([
      authService.resetPassword(rawResetToken, 'ResetPass999!', '10.0.0.1'),
      authService.resetPassword(rawResetToken, 'ResetPass999!', '10.0.0.1'),
    ]);
    const succeeded = raceResults.filter((r) => r.status === 'fulfilled');
    const rejected = raceResults.filter((r) => r.status === 'rejected');
    assert.equal(succeeded.length, 1, 'Exactly 1 concurrent reset must win');
    assert.equal(rejected.length, 1, 'Second concurrent reset must fail');

    // Old access token & old refresh token must fail after reset
    await assert.rejects(() =>
      verifyAccessTokenWithGuard(aliceLogin1.accessToken),
    );
    await assert.rejects(() => authService.refresh(aliceLogin1.refreshToken));

    // New login in the same second after reset must succeed
    const aliceLogin2 = await authService.login(
      'alice.p2qa@wardrobesense.test',
      'ResetPass999!',
    );
    await verifyAccessTokenWithGuard(aliceLogin2.accessToken);

    // 3. Email verification flow
    mockEmail.clearSentMessagesForTest();
    await authService.resendVerification(aliceReg.user.id, '10.0.0.1');
    const sentVerify = mockEmail.getSentMessagesForTest()[0];
    const rawVerifyToken =
      sentVerify.text.match(/Verification token: (\S+)/)?.[1] ?? '';
    assert(rawVerifyToken.length > 20);

    const verified = await authService.verifyEmail(rawVerifyToken, '10.0.0.1');
    assert.equal(verified.verified, true);
    const meAfterVerify = await authService.getCurrentUser(aliceReg.user.id);
    assert(meAfterVerify.emailVerifiedAt instanceof Date);

    // Reusing same verification token must fail
    await assert.rejects(() =>
      authService.verifyEmail(rawVerifyToken, '10.0.0.1'),
    );

    // 4. Multi-session + Change Password + Cross-user ownership check
    const aliceLogin3 = await authService.login(
      'alice.p2qa@wardrobesense.test',
      'ResetPass999!',
    );
    const sessionsBefore = await authService.listSessions(
      aliceReg.user.id,
      aliceLogin3.accessToken ? (await accessTokenService.verify(aliceLogin3.accessToken)).sid : '',
    );
    assert(sessionsBefore.length >= 2);

    // Bob cannot revoke Alice's session
    await assert.rejects(() =>
      authService.revokeSession(bobReg.user.id, sessionsBefore[0].id),
    );

    // Change password revokes all previous sessions and issues a new active session
    const changed = await authService.changePassword(
      aliceReg.user.id,
      'ResetPass999!',
      'ChangedPass777!',
    );
    await assert.rejects(() =>
      verifyAccessTokenWithGuard(aliceLogin2.accessToken),
    );
    await assert.rejects(() =>
      verifyAccessTokenWithGuard(aliceLogin3.accessToken),
    );
    await verifyAccessTokenWithGuard(changed.accessToken);

    // 5. Fashion Preferences + Onboarding
    const savedPrefs = await usersService.updatePreferences(aliceReg.user.id, {
      preferredStyles: ['MINIMAL', 'SMART_CASUAL'],
      preferredColors: ['Noir Void', 'Ecru Cream'],
      occasions: ['WORK', 'DAILY'],
    });
    assert.deepEqual(savedPrefs.preferredStyles, ['MINIMAL', 'SMART_CASUAL']);
    const loadedPrefs = await usersService.getPreferences(aliceReg.user.id);
    assert.deepEqual(loadedPrefs.occasions, ['WORK', 'DAILY']);
    await usersService.completeOnboarding(aliceReg.user.id);

    // 6. Role manipulation protection: DB role change invalidates stale JWT role
    await prisma.user.update({
      where: { id: bobReg.user.id },
      data: { role: 'ADMIN' },
    });
    await assert.rejects(() => verifyAccessTokenWithGuard(bobReg.accessToken));

    console.log('PHASE2_REAL_DB_QA_PASSED');
  } finally {
    await prisma.$disconnect();
    await pool.end();
  }
}

main().catch((err) => {
  console.error('PHASE2_REAL_DB_QA_FAILED', err);
  process.exit(1);
});
