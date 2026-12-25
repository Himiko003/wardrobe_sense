import { strict as assert } from 'node:assert';
import { BadRequestException, NotFoundException } from '@nestjs/common';
import { PrismaPg } from '@prisma/adapter-pg';
import { PrismaClient } from '../src/generated/prisma/client.js';
import { AddressesService } from '../src/addresses/addresses.service.js';
import { CartService } from '../src/cart/cart.service.js';
import { CheckoutService } from '../src/checkout/checkout.service.js';
import { ShippingQuoteService } from '../src/checkout/services/shipping-quote.service.js';
import { OrdersService } from '../src/orders/orders.service.js';

async function main() {
  const databaseUrl = process.env.DATABASE_URL;
  assert(databaseUrl, 'DATABASE_URL must be set to isolated QA database');
  assert(
    databaseUrl.includes('wardrobe_sense_phase7_qa_test'),
    `Refusing to run on non-isolated database: ${databaseUrl}`,
  );

  const adapter = new PrismaPg({ connectionString: databaseUrl });
  const prisma = new PrismaClient({ adapter });

  try {
    // Clean isolated DB safely
    await prisma.paymentWebhookEvent.deleteMany();
    await prisma.payment.deleteMany();
    await prisma.inventoryMovement.deleteMany();
    await prisma.shipment.deleteMany();
    await prisma.shippingQuote.deleteMany();
    await prisma.orderItem.deleteMany();
    await prisma.order.deleteMany();
    await prisma.cartItem.deleteMany();
    await prisma.cart.deleteMany();
    await prisma.wishlistItem.deleteMany();
    await prisma.userAddress.deleteMany();
    await prisma.productVariant.deleteMany();
    await prisma.productImage.deleteMany();
    await prisma.product.deleteMany();
    await prisma.brand.deleteMany();
    await prisma.category.deleteMany();
    await prisma.user.deleteMany();

    const [userA, userB] = await Promise.all([
      prisma.user.create({
        data: {
          email: 'p7qa_a@example.com',
          passwordHash: 'hash-a',
          role: 'CUSTOMER',
        },
      }),
      prisma.user.create({
        data: {
          email: 'p7qa_b@example.com',
          passwordHash: 'hash-b',
          role: 'CUSTOMER',
        },
      }),
    ]);

    const brand = await prisma.brand.create({
      data: { name: 'P7 QA Studio', slug: 'p7-qa-studio' },
    });
    const category = await prisma.category.create({
      data: { name: 'Tops', slug: 'tops', wardrobeCategory: 'TOPS' },
    });

    const pubProd = await prisma.product.create({
      data: {
        name: 'Published Linen Shirt',
        slug: 'published-linen-shirt',
        description: 'Published',
        price: 400000,
        weightGrams: 500,
        wardrobeCategory: 'TOPS',
        primaryColor: 'white',
        status: 'PUBLISHED',
        brandId: brand.id,
        categoryId: category.id,
      },
    });
    const pubVariant = await prisma.productVariant.create({
      data: {
        productId: pubProd.id,
        sku: 'PLS-M',
        size: 'M',
        color: 'White',
        priceOverride: 450000,
        inventoryQuantity: 3,
        reservedQuantity: 1, // 2 available
        isAvailable: true,
      },
    });

    const draftProd = await prisma.product.create({
      data: {
        name: 'Draft Jacket',
        slug: 'draft-jacket',
        description: 'Draft',
        price: 700000,
        weightGrams: 800,
        wardrobeCategory: 'OUTERWEAR',
        primaryColor: 'olive',
        status: 'PUBLISHED', // added while published, later changed to DRAFT
        brandId: brand.id,
        categoryId: category.id,
      },
    });
    const draftVariant = await prisma.productVariant.create({
      data: {
        productId: draftProd.id,
        sku: 'DJ-M',
        size: 'M',
        inventoryQuantity: 5,
        reservedQuantity: 0,
        isAvailable: true,
      },
    });

    const cartSvc = new CartService(prisma as any);
    const addrSvc = new AddressesService(prisma as any);
    const quoteSvc = new ShippingQuoteService();
    const checkoutSvc = new CheckoutService(prisma as any, quoteSvc);
    const ordersSvc = new OrdersService(prisma as any, { cancelRemoteSession: async () => {} } as any);

    const addrA = await addrSvc.createAddress(userA.id, {
      label: 'Home',
      recipientName: 'User A',
      phoneNumber: '0811111111',
      streetAddress: 'Jl. Merdeka 1',
      city: 'Jakarta Selatan',
      province: 'DKI Jakarta',
      postalCode: '12190',
      country: 'ID',
    });

    // 1. Cross-user address rejection
    await assert.rejects(
      () => addrSvc.getAddressById(userB.id, addrA.id),
      NotFoundException,
    );

    // 2. Add draftProd while PUBLISHED, then change to DRAFT -> checkout rejected, 0 orders, 0 reservations, cart preserved
    await cartSvc.addItem(userA.id, {
      productId: draftProd.id,
      variantId: draftVariant.id,
      quantity: 1,
    });
    const quoteBeforeDraft = await checkoutSvc.getCheckoutQuote(userA.id, {
      addressId: addrA.id,
      courierCode: 'JNE',
      serviceCode: 'REG',
    });
    await prisma.product.update({
      where: { id: draftProd.id },
      data: { status: 'DRAFT' },
    });
    await assert.rejects(
      () =>
        checkoutSvc.createOrder(userA.id, {
          addressId: addrA.id,
          courierCode: 'JNE',
          serviceCode: 'REG',
          quoteId: quoteBeforeDraft.quoteId!,
        }),
      BadRequestException,
    );
    assert.equal(await prisma.order.count(), 0);
    assert.equal(await prisma.payment.count(), 0);
    const vDraftAfter = await prisma.productVariant.findUniqueOrThrow({
      where: { id: draftVariant.id },
    });
    assert.equal(vDraftAfter.reservedQuantity, 0);
    // Cart preserved & user can remove unavailable item
    const cartWithDraft = await cartSvc.getCart(userA.id);
    assert.equal(cartWithDraft.items.length, 1);
    assert.equal(cartWithDraft.items[0].isAvailable, false);
    await cartSvc.removeItem(userA.id, cartWithDraft.items[0].id);

    // 3. Cross-user cart item rejection
    await cartSvc.addItem(userA.id, {
      productId: pubProd.id,
      variantId: pubVariant.id,
      quantity: 2, // uses all 2 remaining available (3 - 1 = 2)
    });
    const cartA = await cartSvc.getCart(userA.id);
    await assert.rejects(
      () => cartSvc.removeItem(userB.id, cartA.items[0].id),
      NotFoundException,
    );

    // 4. Quote ownership, consumption, duplicate checkout, & authoritative total
    const quoteA = await checkoutSvc.getCheckoutQuote(userA.id, {
      addressId: addrA.id,
      courierCode: 'JNE',
      serviceCode: 'REG',
    });
    assert.equal(quoteA.subtotal, 900000); // 2 * 450000 priceOverride
    const [res1, res2] = await Promise.allSettled([
      checkoutSvc.createOrder(userA.id, {
        addressId: addrA.id,
        courierCode: 'JNE',
        serviceCode: 'REG',
        quoteId: quoteA.quoteId!,
      }),
      checkoutSvc.createOrder(userA.id, {
        addressId: addrA.id,
        courierCode: 'JNE',
        serviceCode: 'REG',
        quoteId: quoteA.quoteId!,
      }),
    ]);
    const fulfilled = [res1, res2].filter((r) => r.status === 'fulfilled');
    const rejected = [res1, res2].filter((r) => r.status === 'rejected');
    assert.equal(fulfilled.length, 1);
    assert.equal(rejected.length, 1);

    const createdOrder = (fulfilled[0] as PromiseFulfilledResult<any>).value;
    assert.equal(Number(createdOrder.subtotal), 900000);
    assert.equal(Number(createdOrder.totalAmount), 900000 + quoteA.shippingFee);

    // Quote cannot be reused
    const consumedQuote = await prisma.shippingQuote.findUniqueOrThrow({
      where: { id: quoteA.quoteId! },
    });
    assert(consumedQuote.consumedAt instanceof Date);

    // Reservation updated: 1 + 2 = 3 (no oversell)
    const vPubAfterOrder = await prisma.productVariant.findUniqueOrThrow({
      where: { id: pubVariant.id },
    });
    assert.equal(vPubAfterOrder.reservedQuantity, 3);
    assert.equal((await cartSvc.getCart(userA.id)).items.length, 0);

    // 5. Concurrent checkout across User A and User B competing for last 1 stock -> no oversell
    await prisma.productVariant.update({
      where: { id: pubVariant.id },
      data: { inventoryQuantity: 4, reservedQuantity: 3 }, // 1 available
    });
    const addrB = await addrSvc.createAddress(userB.id, {
      label: 'Home B',
      recipientName: 'User B',
      phoneNumber: '0822222222',
      streetAddress: 'Jl. Asia Afrika 2',
      city: 'Bandung',
      province: 'Jawa Barat',
      postalCode: '40111',
      country: 'ID',
    });
    await cartSvc.addItem(userA.id, { productId: pubProd.id, variantId: pubVariant.id, quantity: 1 });
    await cartSvc.addItem(userB.id, { productId: pubProd.id, variantId: pubVariant.id, quantity: 1 });
    const [qRaceA, qRaceB] = await Promise.all([
      checkoutSvc.getCheckoutQuote(userA.id, { addressId: addrA.id, courierCode: 'JNE', serviceCode: 'REG' }),
      checkoutSvc.getCheckoutQuote(userB.id, { addressId: addrB.id, courierCode: 'JNE', serviceCode: 'REG' }),
    ]);
    const raceResults = await Promise.allSettled([
      checkoutSvc.createOrder(userA.id, { addressId: addrA.id, courierCode: 'JNE', serviceCode: 'REG', quoteId: qRaceA.quoteId! }),
      checkoutSvc.createOrder(userB.id, { addressId: addrB.id, courierCode: 'JNE', serviceCode: 'REG', quoteId: qRaceB.quoteId! }),
    ]);
    assert.equal(raceResults.filter((r) => r.status === 'fulfilled').length, 1);
    assert.equal(raceResults.filter((r) => r.status === 'rejected').length, 1);
    const vAfterRace = await prisma.productVariant.findUniqueOrThrow({ where: { id: pubVariant.id } });
    assert.equal(vAfterRace.reservedQuantity, 4);
    assert(vAfterRace.inventoryQuantity - vAfterRace.reservedQuantity >= 0);

    // 6. Cancellation releases reservation & historical snapshot stays immutable after price/address edit
    await ordersSvc.cancelOrder(userA.id, createdOrder.id, 'QA release check');
    const vAfterCancel = await prisma.productVariant.findUniqueOrThrow({ where: { id: pubVariant.id } });
    assert.equal(vAfterCancel.reservedQuantity, 2);

    await prisma.productVariant.update({
      where: { id: pubVariant.id },
      data: { priceOverride: 999000 },
    });
    await addrSvc.updateAddress(userA.id, addrA.id, { streetAddress: 'Jl. Baru 99' });
    const histOrder = await prisma.order.findUniqueOrThrow({
      where: { id: createdOrder.id },
      include: { items: true },
    });
    assert.equal(Number(histOrder.items[0].unitPrice), 450000);
    assert.equal((histOrder.shippingAddressSnapshot as any).streetAddress, 'Jl. Merdeka 1');

    console.log('PHASE7_REAL_DB_QA_PASSED');
  } finally {
    await prisma.$disconnect();
  }
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
