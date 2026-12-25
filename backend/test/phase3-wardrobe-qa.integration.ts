import 'dotenv/config';
import assert from 'node:assert/strict';
import { ConfigService } from '@nestjs/config';
import { PrismaPg } from '@prisma/adapter-pg';
import { Pool } from 'pg';

import { PrismaClient } from '../dist/generated/prisma/client.js';
import type { PrismaService } from '../dist/database/prisma.service.js';
import { AuthService } from '../dist/auth/auth.service.js';
import type { AuthConfig } from '../dist/auth/config/auth.config.js';
import { AccessTokenService } from '../dist/auth/security/access-token.service.js';
import { PasswordService } from '../dist/auth/security/password.service.js';
import { TokenService } from '../dist/auth/security/token.service.js';
import { StorageService } from '../dist/storage/storage.service.js';
import { WardrobeService } from '../dist/wardrobe/wardrobe.service.js';
import { StylistChatService } from '../dist/ai/stylist-chat.service.js';
import { RecommendationsService } from '../dist/recommendations/recommendations.service.js';

async function main() {
  const databaseUrl = process.env.DATABASE_URL ?? '';
  assert(
    databaseUrl.includes('wardrobe_sense_phase3_qa_test'),
    `Refusing to run QA outside wardrobe_sense_phase3_qa_test. Active=${databaseUrl}`,
  );

  const pool = new Pool({ connectionString: databaseUrl });
  const adapter = new PrismaPg(pool);
  const prisma = new PrismaClient({ adapter });
  await prisma.$connect();

  const dbCheck = await prisma.$queryRaw<Array<{ db: string }>>`
    SELECT current_database() AS db
  `;
  assert.equal(dbCheck[0]?.db, 'wardrobe_sense_phase3_qa_test');

  const configService = {
    get: <T>(key: string, fallback?: T): T =>
      (({
        PORT: 3000,
        STORAGE_BASE_URL: 'http://127.0.0.1:3000',
      })[key] as T) ?? (fallback as T),
  } as unknown as ConfigService;

  const authConfig: AuthConfig = {
    accessTokenSecret: 'p'.repeat(64),
    accessTokenTtlSeconds: 900,
    refreshTokenTtlDays: 30,
    issuer: 'wardrobe-sense-api',
    audience: 'wardrobe-sense-mobile',
  };

  const authService = new AuthService(
    prisma as unknown as PrismaService,
    new PasswordService(),
    new TokenService(),
    new AccessTokenService(authConfig),
    authConfig,
  );
  const storageService = new StorageService(configService);
  const wardrobeService = new WardrobeService(
    prisma as unknown as PrismaService,
    storageService,
  );
  const recommendationsService = new RecommendationsService(
    prisma as unknown as PrismaService,
    storageService,
  );
  const stylistChatService = new StylistChatService(
    prisma as unknown as PrismaService,
    { isConfigured: false, genAi: null } as never,
    recommendationsService,
  );

  try {
    await prisma.user.deleteMany({
      where: {
        email: {
          in: [
            'alice.p3qa@wardrobesense.test',
            'bob.p3qa@wardrobesense.test',
          ],
        },
      },
    });

    const alice = await authService.register(
      'alice.p3qa@wardrobesense.test',
      'AlicePass123!',
    );
    const bob = await authService.register(
      'bob.p3qa@wardrobesense.test',
      'BobPass1234!',
    );

    // 1. Create favorite item for Alice
    const aliceItem = (await wardrobeService.create(alice.user.id, {
      name: 'Alice Wool Blazer',
      category: 'OUTERWEAR',
      primaryColor: 'charcoal',
      purchasePrice: '1200000',
      currency: 'IDR',
      isFavorite: true,
    })) as { id: string; isFavorite: boolean };
    assert.equal(aliceItem.isFavorite, true);

    const favPage = (await wardrobeService.findMany(alice.user.id, {
      isFavorite: true,
      page: 1,
      limit: 20,
      sortBy: 'createdAt',
      sortOrder: 'desc',
    })) as { items: Array<{ id: string }> };
    assert.equal(favPage.items.length, 1);

    // 2. Cross-user isolation
    await assert.rejects(() =>
      wardrobeService.findOne(bob.user.id, aliceItem.id),
    );
    await assert.rejects(() =>
      wardrobeService.recordWear(bob.user.id, aliceItem.id, {}),
    );

    // 3. Stylist critique IDOR rejection
    await assert.rejects(() =>
      stylistChatService.critiqueOutfit(bob.user.id, [aliceItem.id]),
    );
    const aliceCritique = await stylistChatService.critiqueOutfit(
      alice.user.id,
      [aliceItem.id],
    );
    assert(aliceCritique.overallScore > 0);

    // 4. Concurrent recordWear (5 parallel calls -> exact wearCount === 5)
    await Promise.all(
      Array.from({ length: 5 }, (_, idx) =>
        wardrobeService.recordWear(alice.user.id, aliceItem.id, {
          wornAt: new Date(Date.now() - (idx + 1) * 60_000).toISOString(),
        }),
      ),
    );
    // Backdated wear must not overwrite newer lastWornAt
    const newerBeforeBackdate = (await wardrobeService.findOne(
      alice.user.id,
      aliceItem.id,
    )) as { wearCount: number; lastWornAt: Date };
    assert.equal(newerBeforeBackdate.wearCount, 5);

    const backdatedAt = new Date('2025-01-01T00:00:00.000Z');
    await wardrobeService.recordWear(alice.user.id, aliceItem.id, {
      wornAt: backdatedAt.toISOString(),
    });
    const afterBackdate = (await wardrobeService.findOne(
      alice.user.id,
      aliceItem.id,
    )) as { wearCount: number; lastWornAt: Date };
    assert.equal(afterBackdate.wearCount, 6);
    assert(
      new Date(afterBackdate.lastWornAt).getTime() >=
        new Date(newerBeforeBackdate.lastWornAt).getTime(),
    );

    console.log('PHASE3_REAL_DB_QA_PASSED');
  } finally {
    await prisma.$disconnect();
    await pool.end();
  }
}

main().catch((err) => {
  console.error('PHASE3_REAL_DB_QA_FAILED', err);
  process.exit(1);
});
