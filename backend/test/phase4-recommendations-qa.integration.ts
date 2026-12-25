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
import { UsersService } from '../dist/users/users.service.js';
import { RecommendationsService } from '../dist/recommendations/recommendations.service.js';
import { OutfitsService } from '../dist/outfits/outfits.service.js';

async function main() {
  const databaseUrl = process.env.DATABASE_URL ?? '';
  assert(
    databaseUrl.includes('wardrobe_sense_phase4_qa_test'),
    `Refusing to run QA outside wardrobe_sense_phase4_qa_test. Active=${databaseUrl}`,
  );

  const pool = new Pool({ connectionString: databaseUrl });
  const adapter = new PrismaPg(pool);
  const prisma = new PrismaClient({ adapter });
  await prisma.$connect();

  const dbCheck = await prisma.$queryRaw<Array<{ db: string }>>`
    SELECT current_database() AS db
  `;
  assert.equal(dbCheck[0]?.db, 'wardrobe_sense_phase4_qa_test');

  const configService = {
    get: <T>(key: string, fallback?: T): T =>
      (({ PORT: 3000, STORAGE_BASE_URL: 'http://127.0.0.1:3000' })[key] as T) ??
      (fallback as T),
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
  const usersService = new UsersService(prisma as unknown as PrismaService);
  const recommendationsService = new RecommendationsService(
    prisma as unknown as PrismaService,
    storageService,
  );
  const outfitsService = new OutfitsService(
    prisma as unknown as PrismaService,
    storageService,
  );

  try {
    await prisma.user.deleteMany({
      where: {
        email: {
          in: [
            'alice.p4qa@wardrobesense.test',
            'bob.p4qa@wardrobesense.test',
          ],
        },
      },
    });

    const alice = await authService.register(
      'alice.p4qa@wardrobesense.test',
      'AlicePass123!',
    );
    const bob = await authService.register(
      'bob.p4qa@wardrobesense.test',
      'BobPass1234!',
    );

    // 1. Create Alice's wardrobe items
    const topMin = (await wardrobeService.create(alice.user.id, {
      name: 'Minimal Blue Shirt',
      category: 'TOPS',
      primaryColor: 'blue',
      style: 'MINIMAL',
      formality: 2,
      occasions: ['WORK', 'CASUAL'],
    })) as { id: string };
    const bot = (await wardrobeService.create(alice.user.id, {
      name: 'White Minimal Trousers',
      category: 'BOTTOMS',
      primaryColor: 'white',
      style: 'MINIMAL',
      formality: 2,
      occasions: ['WORK', 'CASUAL'],
    })) as { id: string };
    const topStr = (await wardrobeService.create(alice.user.id, {
      name: 'Olive Street Hoodie',
      category: 'TOPS',
      primaryColor: 'olive',
      style: 'STREETWEAR',
      formality: 2,
      occasions: ['PARTY', 'CASUAL'],
    })) as { id: string };
    await wardrobeService.create(alice.user.id, {
      name: 'White Cargo Pants',
      category: 'BOTTOMS',
      primaryColor: 'white',
      style: 'STREETWEAR',
      formality: 2,
      occasions: ['PARTY', 'CASUAL'],
    });
    const shoe = (await wardrobeService.create(alice.user.id, {
      name: 'White Leather Sneakers',
      category: 'FOOTWEAR',
      primaryColor: 'white',
      style: 'CASUAL',
      formality: 2,
      occasions: ['WORK', 'PARTY', 'CASUAL'],
    })) as { id: string };

    // 2. Persist STREETWEAR preference -> STREETWEAR top ranks first
    await usersService.updatePreferences(alice.user.id, {
      preferredStyles: ['STREETWEAR'],
      preferredColors: ['olive'],
      occasions: ['PARTY'],
    });
    const streetRecs = await recommendationsService.generateOutfits(
      alice.user.id,
      { limit: 2 },
    );
    assert(streetRecs.recommendations.length > 0);
    assert(
      streetRecs.recommendations[0]!.items.some((i) => i.id === topStr.id),
    );

    // 3. Update preference to MINIMAL -> MINIMAL top ranks first
    await usersService.updatePreferences(alice.user.id, {
      preferredStyles: ['MINIMAL'],
      preferredColors: ['blue'],
      occasions: ['WORK'],
    });
    const minRecs = await recommendationsService.generateOutfits(
      alice.user.id,
      { limit: 2 },
    );
    assert(minRecs.recommendations[0]!.items.some((i) => i.id === topMin.id));

    // 4. Bob has empty wardrobe -> 0 recommendations (no cross-user leakage)
    const bobRecs = await recommendationsService.generateOutfits(bob.user.id, {
      limit: 3,
    });
    assert.equal(bobRecs.recommendations.length, 0);

    // 5. Concurrent duplicate save prevention -> exactly 1 succeeds, 1 ConflictException
    const saveResults = await Promise.allSettled([
      outfitsService.save(alice.user.id, {
        name: 'Work Minimal Look',
        signature: 'tampered-client-sig',
        score: 90,
        items: [
          { itemId: topMin.id, slot: 'TOPS' },
          { itemId: bot.id, slot: 'BOTTOMS' },
          { itemId: shoe.id, slot: 'FOOTWEAR' },
        ],
      }),
      outfitsService.save(alice.user.id, {
        name: 'Work Minimal Look Reordered',
        signature: 'another-client-sig',
        score: 90,
        items: [
          { itemId: shoe.id, slot: 'FOOTWEAR' },
          { itemId: topMin.id, slot: 'TOPS' },
          { itemId: bot.id, slot: 'BOTTOMS' },
        ],
      }),
    ]);
    const savedOk = saveResults.filter((r) => r.status === 'fulfilled');
    const savedErr = saveResults.filter((r) => r.status === 'rejected');
    assert.equal(savedOk.length, 1, 'Only 1 concurrent save must succeed');
    assert.equal(savedErr.length, 1, 'Duplicate concurrent save must fail');

    const savedOutfit = (savedOk[0] as PromiseFulfilledResult<{ id: string; signature: string }>).value;
    const expectedSig = [topMin.id, bot.id, shoe.id].sort().join('|');
    assert.equal(savedOutfit.signature, expectedSig);

    // 6. Cross-user outfit access rejected
    await assert.rejects(() =>
      outfitsService.findOne(bob.user.id, savedOutfit.id),
    );
    await assert.rejects(() =>
      outfitsService.delete(bob.user.id, savedOutfit.id),
    );

    // 7. Record wear works while items ACTIVE
    const worn = await outfitsService.recordWear(alice.user.id, savedOutfit.id, {});
    assert.equal(worn.wearCount, 1);

    // 8. Archive one item -> saved outfit still readable with ARCHIVED status, recordWear rejected
    await wardrobeService.archive(alice.user.id, topMin.id);
    const fetchedWithArchived = await outfitsService.findOne(
      alice.user.id,
      savedOutfit.id,
    );
    assert(
      fetchedWithArchived.items.some(
        (i: { id: string; status: string }) =>
          i.id === topMin.id && i.status === 'ARCHIVED',
      ),
    );
    await assert.rejects(() =>
      outfitsService.recordWear(alice.user.id, savedOutfit.id, {}),
    );

    console.log('PHASE4_REAL_DB_QA_PASSED');
  } finally {
    await prisma.$disconnect();
    await pool.end();
  }
}

main().catch((err) => {
  console.error('PHASE4_REAL_DB_QA_FAILED', err);
  process.exit(1);
});
