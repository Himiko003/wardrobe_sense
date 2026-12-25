import { strict as assert } from 'node:assert';
import { NotFoundException } from '@nestjs/common';
import { PrismaPg } from '@prisma/adapter-pg';
import { PrismaClient } from '../src/generated/prisma/client.js';
import { StylistChatService } from '../src/ai/stylist-chat.service.js';
import { GeminiClientService } from '../src/ai/gemini-client.service.js';
import { RecommendationsService } from '../src/recommendations/recommendations.service.js';

async function main() {
  const databaseUrl = process.env.DATABASE_URL;
  assert(databaseUrl, 'DATABASE_URL must be set to isolated QA database');
  assert(
    databaseUrl.includes('wardrobe_sense_phase5_qa_test'),
    `Refusing to run on non-isolated database: ${databaseUrl}`,
  );

  const adapter = new PrismaPg({ connectionString: databaseUrl });
  const prisma = new PrismaClient({ adapter });

  try {
    // Clean test tables safely in isolated DB
    await prisma.outfitWearHistory.deleteMany();
    await prisma.outfitItem.deleteMany();
    await prisma.outfit.deleteMany();
    await prisma.wearHistory.deleteMany();
    await prisma.wardrobeItemImage.deleteMany();
    await prisma.wardrobeItem.deleteMany();
    await prisma.userStylePreference.deleteMany();
    await prisma.userProfile.deleteMany();
    await prisma.user.deleteMany();

    const alice = await prisma.user.create({
      data: {
        email: 'p5_qa_alice@example.com',
        passwordHash: 'hash',
        profile: { create: { displayName: 'Alice QA' } },
        stylePreference: {
          create: {
            preferredStyles: ['MINIMAL'],
            preferredColors: ['white', 'navy'],
            occasions: ['WORK'],
          },
        },
      },
    });

    const bob = await prisma.user.create({
      data: {
        email: 'p5_qa_bob@example.com',
        passwordHash: 'hash',
        profile: { create: { displayName: 'Bob QA' } },
      },
    });

    const aliceShirt = await prisma.wardrobeItem.create({
      data: {
        userId: alice.id,
        name: 'Alice Crisp Shirt',
        category: 'TOPS',
        primaryColor: 'white',
        pattern: 'SOLID',
        style: 'MINIMAL',
        formality: 3,
        seasons: ['ALL_SEASON'],
        occasions: ['WORK'],
        status: 'ACTIVE',
      },
    });

    const aliceArchived = await prisma.wardrobeItem.create({
      data: {
        userId: alice.id,
        name: 'Alice Archived Blazer',
        category: 'OUTERWEAR',
        primaryColor: 'navy',
        pattern: 'SOLID',
        style: 'MINIMAL',
        formality: 4,
        seasons: ['ALL_SEASON'],
        occasions: ['WORK'],
        status: 'ARCHIVED',
      },
    });

    const bobJacket = await prisma.wardrobeItem.create({
      data: {
        userId: bob.id,
        name: 'Bob Secret Jacket',
        category: 'OUTERWEAR',
        primaryColor: 'black',
        pattern: 'SOLID',
        style: 'STREETWEAR',
        formality: 2,
        seasons: ['ALL_SEASON'],
        occasions: ['CASUAL'],
        status: 'ACTIVE',
      },
    });

    let capturedSystemInstruction = '';
    const mockGemini: Partial<GeminiClientService> = {
      isConfigured: true,
      genAi: {} as any,
      generateContent: async ({ config }: any) => {
        if (config?.systemInstruction) {
          capturedSystemInstruction = String(config.systemInstruction);
          // Simulate model mentioning Alice's active item, archived item, AND Bob's item
          return {
            text: `Wear [Item: Alice Crisp Shirt]. Ignore Alice Archived Blazer and Bob Secret Jacket.`,
            candidates: [{ finishReason: 'STOP' }],
          } as any;
        }
        return {
          text: 'Crisp minimalist pairing with strong tonal cohesion.',
          candidates: [{ finishReason: 'STOP' }],
        } as any;
      },
    };

    const recommendationsService = new RecommendationsService(prisma as any);
    const stylistChat = new StylistChatService(
      prisma as any,
      mockGemini as GeminiClientService,
      recommendationsService,
    );

    // 1. Chat context: only Alice's ACTIVE items & preferences, never archived or Bob's items
    const chatRes = await stylistChat.chat(alice.id, 'What should I wear to work?');
    assert(capturedSystemInstruction.includes('Alice Crisp Shirt'));
    assert(capturedSystemInstruction.includes('MINIMAL'));
    assert(!capturedSystemInstruction.includes('Alice Archived Blazer'));
    assert(!capturedSystemInstruction.includes('Bob Secret Jacket'));
    assert.deepEqual(chatRes.suggestedItemIds, [aliceShirt.id]);

    // 2. Critique outfit: valid active item succeeds with Alice's persisted preferences
    const critiqueOk = await stylistChat.critiqueOutfit(alice.id, [aliceShirt.id], 'WORK', 24);
    assert(critiqueOk.overallScore > 0);

    // 3. Cross-user critique rejection (Bob requesting Alice's item)
    await assert.rejects(
      () => stylistChat.critiqueOutfit(bob.id, [aliceShirt.id], 'WORK', 24),
      (err) => err instanceof NotFoundException,
    );

    // 4. Archived item critique rejection (Alice requesting her own archived item)
    await assert.rejects(
      () => stylistChat.critiqueOutfit(alice.id, [aliceArchived.id], 'WORK', 24),
      (err) => err instanceof NotFoundException,
    );

    // 5. Mixed-owner critique rejection
    await assert.rejects(
      () => stylistChat.critiqueOutfit(alice.id, [aliceShirt.id, bobJacket.id], 'WORK', 24),
      (err) => err instanceof NotFoundException,
    );

    console.log('PHASE5_REAL_DB_QA_PASSED');
  } finally {
    await prisma.$disconnect();
  }
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
