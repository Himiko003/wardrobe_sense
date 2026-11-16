import 'dotenv/config';
import { PrismaPg } from '@prisma/adapter-pg';
import * as argon2 from 'argon2';

import { PrismaClient } from '../generated/prisma/client.js';

const connectionString =
  process.env.DATABASE_URL ||
  'postgresql://wardrobe:wardrobe_secret@localhost:5433/wardrobe_sense?schema=public';

const adapter = new PrismaPg({ connectionString });
const prisma = new PrismaClient({ adapter });

async function main() {
  console.log('Seeding demo capsule wardrobe...');

  const email = 'tester@wardrobesense.com';
  const passwordHash = await argon2.hash('password123', {
    type: argon2.argon2id,
  });

  const user = await prisma.user.upsert({
    where: { email },
    update: {
      passwordHash,
      status: 'ACTIVE',
    },
    create: {
      email,
      passwordHash,
      role: 'CUSTOMER',
      status: 'ACTIVE',
      profile: {
        create: {
          firstName: 'Alex',
          lastName: 'Morgan',
          displayName: 'Alex Morgan',
          onboardingCompletedAt: new Date(),
        },
      },
      stylePreference: {
        create: {
          preferredStyles: ['CASUAL', 'STREETWEAR'],
          preferredColors: ['black', 'white', 'beige', 'olive'],
          occasions: ['CASUAL', 'CAMPUS', 'DAILY'],
        },
      },
    },
    include: { profile: true },
  });

  if (user.profile && !user.profile.onboardingCompletedAt) {
    await prisma.userProfile.update({
      where: { userId: user.id },
      data: { onboardingCompletedAt: new Date() },
    });
  }

  // Clear existing items for clean demo state
  await prisma.wardrobeItem.deleteMany({
    where: { userId: user.id },
  });

  const items = [
    // 4 Black T-Shirts
    {
      name: 'Classic Black Crew Tee',
      category: 'TOPS' as const,
      subcategory: 'T-shirt',
      primaryColor: 'black',
      pattern: 'SOLID' as const,
      material: 'Cotton',
      style: 'CASUAL' as const,
      formality: 1,
      seasons: ['SPRING', 'SUMMER'] as any,
      occasions: ['CASUAL', 'CAMPUS', 'DAILY'] as any,
    },
    {
      name: 'Oversized Heavyweight Black Tee',
      category: 'TOPS' as const,
      subcategory: 'T-shirt',
      primaryColor: 'black',
      pattern: 'SOLID' as const,
      material: 'Heavyweight Cotton',
      style: 'STREETWEAR' as const,
      formality: 1,
      seasons: ['SPRING', 'SUMMER', 'AUTUMN'] as any,
      occasions: ['CASUAL', 'CAMPUS'] as any,
    },
    {
      name: 'Washed Black Boxy Tee',
      category: 'TOPS' as const,
      subcategory: 'T-shirt',
      primaryColor: 'black',
      pattern: 'SOLID' as const,
      material: 'Organic Cotton',
      style: 'CASUAL' as const,
      formality: 1,
      seasons: ['SPRING', 'SUMMER'] as any,
      occasions: ['CASUAL', 'DAILY'] as any,
    },
    {
      name: 'Essential Black Pocket Tee',
      category: 'TOPS' as const,
      subcategory: 'T-shirt',
      primaryColor: 'black',
      pattern: 'SOLID' as const,
      material: 'Cotton Blend',
      style: 'CASUAL' as const,
      formality: 1,
      seasons: ['ALL_SEASON'] as any,
      occasions: ['CASUAL', 'CAMPUS'] as any,
    },

    // 3 Cargo Pants
    {
      name: 'Relaxed Black Cargo Pants',
      category: 'BOTTOMS' as const,
      subcategory: 'Cargo Pants',
      primaryColor: 'black',
      pattern: 'SOLID' as const,
      material: 'Ripstop Cotton',
      style: 'STREETWEAR' as const,
      formality: 2,
      seasons: ['ALL_SEASON'] as any,
      occasions: ['CASUAL', 'CAMPUS', 'DAILY'] as any,
    },
    {
      name: 'Khaki Beige Utility Cargoes',
      category: 'BOTTOMS' as const,
      subcategory: 'Cargo Pants',
      primaryColor: 'beige',
      pattern: 'SOLID' as const,
      material: 'Cotton Twill',
      style: 'STREETWEAR' as const,
      formality: 2,
      seasons: ['ALL_SEASON'] as any,
      occasions: ['CASUAL', 'CAMPUS'] as any,
    },
    {
      name: 'Olive Military Cargo Trousers',
      category: 'BOTTOMS' as const,
      subcategory: 'Cargo Pants',
      primaryColor: 'olive',
      pattern: 'SOLID' as const,
      material: 'Cotton',
      style: 'STREETWEAR' as const,
      formality: 2,
      seasons: ['ALL_SEASON'] as any,
      occasions: ['CASUAL', 'OUTDOOR', 'DAILY'] as any,
    },

    // 2 White Sneakers
    {
      name: 'Minimal White Leather Court Sneakers',
      category: 'FOOTWEAR' as const,
      subcategory: 'Sneakers',
      primaryColor: 'white',
      pattern: 'SOLID' as const,
      material: 'Leather',
      style: 'MINIMAL' as const,
      formality: 2,
      seasons: ['ALL_SEASON'] as any,
      occasions: ['CASUAL', 'CAMPUS', 'DAILY'] as any,
    },
    {
      name: 'Vintage White Canvas Low Tops',
      category: 'FOOTWEAR' as const,
      subcategory: 'Sneakers',
      primaryColor: 'white',
      pattern: 'SOLID' as const,
      material: 'Canvas',
      style: 'CASUAL' as const,
      formality: 2,
      seasons: ['SPRING', 'SUMMER'] as any,
      occasions: ['CASUAL', 'CAMPUS'] as any,
    },

    // 2 Casual Jackets
    {
      name: 'Classic Black MA-1 Bomber Jacket',
      category: 'OUTERWEAR' as const,
      subcategory: 'Bomber',
      primaryColor: 'black',
      pattern: 'SOLID' as const,
      material: 'Nylon',
      style: 'STREETWEAR' as const,
      formality: 2,
      seasons: ['AUTUMN', 'WINTER'] as any,
      occasions: ['CASUAL', 'DAILY'] as any,
    },
    {
      name: 'Washed Indigo Denim Trucker Jacket',
      category: 'OUTERWEAR' as const,
      subcategory: 'Denim Jacket',
      primaryColor: 'blue',
      pattern: 'SOLID' as const,
      material: 'Denim',
      style: 'CASUAL' as const,
      formality: 2,
      seasons: ['SPRING', 'AUTUMN'] as any,
      occasions: ['CASUAL', 'DAILY'] as any,
    },
  ];

  for (const item of items) {
    await prisma.wardrobeItem.create({
      data: {
        userId: user.id,
        currency: 'IDR',
        ...item,
      },
    });
  }

  console.log(`Successfully seeded ${items.length} items for ${email}!`);
  console.log('Login credentials:');
  console.log('Email: tester@wardrobesense.com');
  console.log('Password: password123');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
