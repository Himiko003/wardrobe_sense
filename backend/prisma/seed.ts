import 'dotenv/config';
import { PrismaPg } from '@prisma/adapter-pg';
import { PrismaClient } from '../src/generated/prisma/client.js';
import * as argon2 from 'argon2';
import { seedCatalog } from './seed-catalog.js';

const connectionString = process.env.DATABASE_URL || 'postgresql://wardrobe:wardrobe_dev_password@localhost:5433/wardrobe_sense';
const adapter = new PrismaPg({ connectionString });
const prisma = new PrismaClient({ adapter });

async function main() {
  console.log('Seeding demo capsule wardrobe with realistic imagery...');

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
      imageUrl:
        'https://images.unsplash.com/photo-1521572267360-ee0c2909d518?auto=format&fit=crop&w=800&q=80',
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
      imageUrl:
        'https://images.unsplash.com/photo-1503342217505-b0a15ec3261c?auto=format&fit=crop&w=800&q=80',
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
      imageUrl:
        'https://images.unsplash.com/photo-1583743814966-8936f5b7be1a?auto=format&fit=crop&w=800&q=80',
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
      imageUrl:
        'https://images.unsplash.com/photo-1618354691373-d851c5c3a990?auto=format&fit=crop&w=800&q=80',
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
      imageUrl:
        'https://images.unsplash.com/photo-1624378439575-d8705ad7ae80?auto=format&fit=crop&w=800&q=80',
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
      imageUrl:
        'https://images.unsplash.com/photo-1517445312882-bc9910d016b7?auto=format&fit=crop&w=800&q=80',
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
      imageUrl:
        'https://images.unsplash.com/photo-1506152983158-b4a74a01c721?auto=format&fit=crop&w=800&q=80',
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
      imageUrl:
        'https://images.unsplash.com/photo-1549298916-b41d501d3772?auto=format&fit=crop&w=800&q=80',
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
      imageUrl:
        'https://images.unsplash.com/photo-1607522370275-f14206abe5d3?auto=format&fit=crop&w=800&q=80',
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
      imageUrl:
        'https://images.unsplash.com/photo-1551028719-00167b16eac5?auto=format&fit=crop&w=800&q=80',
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
      imageUrl:
        'https://images.unsplash.com/photo-1576995853123-5a10305d93c0?auto=format&fit=crop&w=800&q=80',
    },
  ];

  for (const item of items) {
    const { imageUrl, ...itemData } = item;
    const createdItem = await prisma.wardrobeItem.create({
      data: {
        userId: user.id,
        currency: 'IDR',
        ...itemData,
      },
    });

    if (imageUrl) {
      await prisma.wardrobeItemImage.create({
        data: {
          wardrobeItemId: createdItem.id,
          objectKey: imageUrl,
          mimeType: 'image/jpeg',
          byteSize: 102400,
          width: 800,
          height: 800,
          checksumSha256: 'seed-checksum',
          isPrimary: true,
          sortOrder: 0,
        },
      });
    }
  }

  console.log(`Successfully seeded ${items.length} items with images for ${email}!`);
  console.log('Credentials:');
  console.log('Email: tester@wardrobesense.com');
  console.log('Password: password123');

  // Seed commerce catalog
  await seedCatalog();
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
