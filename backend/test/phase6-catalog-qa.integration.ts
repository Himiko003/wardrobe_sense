import { strict as assert } from 'node:assert';
import { BadRequestException, NotFoundException } from '@nestjs/common';
import { PrismaPg } from '@prisma/adapter-pg';
import { PrismaClient } from '../src/generated/prisma/client.js';
import { CatalogService } from '../src/catalog/catalog.service.js';
import { ProductCompatibilityEngine } from '../src/catalog/engine/product-compatibility.engine.js';
import { ProductSortOption } from '../src/catalog/dto/get-products.dto.js';
import { RecommendationsService } from '../src/recommendations/recommendations.service.js';
import { WishlistService } from '../src/wishlist/wishlist.service.js';
import { CartService } from '../src/cart/cart.service.js';

async function main() {
  const databaseUrl = process.env.DATABASE_URL;
  assert(databaseUrl, 'DATABASE_URL must be set to isolated QA database');
  assert(
    databaseUrl.includes('wardrobe_sense_phase6_qa_test'),
    `Refusing to run on non-isolated database: ${databaseUrl}`,
  );

  const adapter = new PrismaPg({ connectionString: databaseUrl });
  const prisma = new PrismaClient({ adapter });

  try {
    // Clean isolated DB safely
    await prisma.cartItem.deleteMany();
    await prisma.cart.deleteMany();
    await prisma.wishlistItem.deleteMany();
    await prisma.productVariant.deleteMany();
    await prisma.productImage.deleteMany();
    await prisma.product.deleteMany();
    await prisma.brand.deleteMany();
    await prisma.category.deleteMany();
    await prisma.wardrobeItemImage.deleteMany();
    await prisma.wardrobeItem.deleteMany();
    await prisma.userStylePreference.deleteMany();
    await prisma.userProfile.deleteMany();
    await prisma.user.deleteMany();

    const alice = await prisma.user.create({
      data: {
        email: 'p6_qa_alice@example.com',
        passwordHash: 'hash',
        profile: { create: { displayName: 'Alice P6' } },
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
        email: 'p6_qa_bob@example.com',
        passwordHash: 'hash',
        profile: { create: { displayName: 'Bob P6' } },
      },
    });

    const catTops = await prisma.category.create({
      data: { name: 'Tops', slug: 'tops', displayOrder: 1 },
    });
    const catFootwear = await prisma.category.create({
      data: { name: 'Footwear', slug: 'footwear', displayOrder: 2 },
    });

    const brandMinimal = await prisma.brand.create({
      data: { name: 'Studio Minimal', slug: 'studio-minimal' },
    });
    const brandUrban = await prisma.brand.create({
      data: { name: 'Urban Craft', slug: 'urban-craft' },
    });

    const pubTop = await prisma.product.create({
      data: {
        name: 'Crisp White Shirt',
        slug: 'crisp-white-shirt',
        description: 'Tailored cotton shirt',
        price: 450000,
        currency: 'IDR',
        brandId: brandMinimal.id,
        categoryId: catTops.id,
        wardrobeCategory: 'TOPS',
        primaryColor: 'white',
        style: 'MINIMAL',
        status: 'PUBLISHED',
        publishedAt: new Date(),
        variants: {
          create: [
            {
              sku: 'P6-TOP-M',
              size: 'M',
              color: 'White',
              priceOverride: 495000,
              inventoryQuantity: 5,
              reservedQuantity: 2,
              isAvailable: true,
            },
            {
              sku: 'P6-TOP-L',
              size: 'L',
              color: 'White',
              inventoryQuantity: 3,
              reservedQuantity: 3, // Fully reserved -> availableStock = 0
              isAvailable: true,
            },
          ],
        },
      },
      include: { variants: true },
    });

    const pubShoe = await prisma.product.create({
      data: {
        name: 'Navy Leather Loafers',
        slug: 'navy-leather-loafers',
        description: 'Handcrafted loafers',
        price: 950000,
        currency: 'IDR',
        brandId: brandUrban.id,
        categoryId: catFootwear.id,
        wardrobeCategory: 'FOOTWEAR',
        primaryColor: 'navy',
        style: 'MINIMAL',
        status: 'PUBLISHED',
        publishedAt: new Date(),
        variants: {
          create: [
            {
              sku: 'P6-SHOE-42',
              size: '42',
              color: 'Navy',
              inventoryQuantity: 0,
              reservedQuantity: 0,
              isAvailable: false,
            },
          ],
        },
      },
      include: { variants: true },
    });

    const draftProd = await prisma.product.create({
      data: {
        name: 'Secret Draft Coat',
        slug: 'secret-draft-coat',
        description: 'Not published yet',
        price: 1200000,
        currency: 'IDR',
        brandId: brandMinimal.id,
        categoryId: catTops.id,
        wardrobeCategory: 'OUTERWEAR',
        primaryColor: 'black',
        style: 'MINIMAL',
        status: 'DRAFT',
        variants: {
          create: [
            {
              sku: 'P6-DRAFT-M',
              size: 'M',
              inventoryQuantity: 10,
              reservedQuantity: 0,
              isAvailable: true,
            },
          ],
        },
      },
      include: { variants: true },
    });

    await prisma.wardrobeItem.create({
      data: {
        userId: alice.id,
        name: 'Alice Navy Trousers',
        category: 'BOTTOMS',
        primaryColor: 'navy',
        pattern: 'SOLID',
        style: 'MINIMAL',
        status: 'ACTIVE',
      },
    });
    const aliceArchived = await prisma.wardrobeItem.create({
      data: {
        userId: alice.id,
        name: 'Alice Archived Jacket',
        category: 'OUTERWEAR',
        primaryColor: 'black',
        pattern: 'SOLID',
        style: 'MINIMAL',
        status: 'ARCHIVED',
      },
    });

    const recsService = new RecommendationsService(prisma as any);
    const catalog = new CatalogService(
      prisma as any,
      new ProductCompatibilityEngine(),
      recsService,
    );
    const wishlist = new WishlistService(prisma as any);
    const cart = new CartService(prisma as any);

    // 1. Only PUBLISHED products appear in catalog listing
    const listAll = await catalog.getProducts({ page: 1, limit: 10 }, alice.id);
    assert.equal(listAll.items.length, 2);
    assert(listAll.items.every((p: any) => p.status === 'PUBLISHED'));

    // 2. Category alias ('shoes' -> FOOTWEAR) & invalid category rejection
    const shoesList = await catalog.getProducts({ category: 'shoes', page: 1, limit: 10 });
    assert.equal(shoesList.items.length, 1);
    assert.equal(shoesList.items[0].id, pubShoe.id);

    await assert.rejects(
      () => catalog.getProducts({ category: 'invalid_xyz' }),
      (e) => e instanceof BadRequestException,
    );

    // 3. Price range, brand, & sorting
    const filtered = await catalog.getProducts({
      brand: 'studio-minimal',
      minPrice: 400000,
      maxPrice: 500000,
      sort: ProductSortOption.PRICE_ASC,
    });
    assert.equal(filtered.items.length, 1);
    assert.equal(filtered.items[0].id, pubTop.id);

    // 4. DRAFT product blocked on detail, compatibility, wishlist, and cart
    await assert.rejects(
      () => catalog.getProductByIdOrSlug(draftProd.slug),
      (e) => e instanceof NotFoundException,
    );
    await assert.rejects(
      () => catalog.getProductCompatibility(draftProd.id, alice.id),
      (e) => e instanceof NotFoundException,
    );
    await assert.rejects(
      () => wishlist.addToWishlist(alice.id, draftProd.id),
      (e) => e instanceof NotFoundException,
    );
    await assert.rejects(
      () =>
        cart.addItem(alice.id, {
          productId: draftProd.id,
          variantId: draftProd.variants[0].id,
          quantity: 1,
        }),
      (e) => e instanceof NotFoundException,
    );

    // 5. Wishlist duplicate prevention & cross-user isolation
    await wishlist.addToWishlist(alice.id, pubTop.id);
    await wishlist.addToWishlist(alice.id, pubTop.id); // idempotent upsert
    const aliceWish = await wishlist.getUserWishlist(alice.id);
    const bobWish = await wishlist.getUserWishlist(bob.id);
    assert.equal(aliceWish.length, 1);
    assert.equal(bobWish.length, 0);

    // 6. Compatibility excludes ARCHIVED wardrobe items & handles empty Bob wardrobe
    const aliceCompat = await catalog.getProductCompatibility(pubTop.id, alice.id);
    assert(!aliceCompat.pairedItemIds.includes(aliceArchived.id));
    const bobCompat = await catalog.getProductCompatibility(pubTop.id, bob.id);
    assert.equal(bobCompat.overallScore, 75);
    assert.equal(bobCompat.pairedItemIds.length, 0);

    // 7. Cart availableStock: reserved-out variant L (3 - 3 = 0) rejected, variant M (5 - 2 = 3) succeeds up to 3
    const varL = pubTop.variants.find((v) => v.size === 'L')!;
    const varM = pubTop.variants.find((v) => v.size === 'M')!;
    await assert.rejects(
      () =>
        cart.addItem(alice.id, {
          productId: pubTop.id,
          variantId: varL.id,
          quantity: 1,
        }),
      (e) => e instanceof BadRequestException,
    );
    const addedCart = await cart.addItem(alice.id, {
      productId: pubTop.id,
      variantId: varM.id,
      quantity: 2,
    });
    assert.equal(addedCart.items.length, 1);

    console.log('PHASE6_REAL_DB_QA_PASSED');
  } finally {
    await prisma.$disconnect();
  }
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
