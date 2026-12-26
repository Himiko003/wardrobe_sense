import { randomBytes } from 'node:crypto';
import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { PrismaService } from '../database/prisma.service.js';
import { ShippingQuoteService, type CartWeightItemInput } from './services/shipping-quote.service.js';
import { evaluateVoucher, normalizeVoucherCode } from './services/voucher.helper.js';
import type { ShippingQuoteDto } from './dto/shipping-quote.dto.js';
import type { CreateOrderDto } from './dto/create-order.dto.js';
import { OrderStatus, InventoryMovementType } from '../generated/prisma/client.js';

@Injectable()
export class CheckoutService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly shippingQuoteService: ShippingQuoteService,
  ) {}

  private assertCheckoutItemPurchasable(params: {
    productId: string;
    productName: string;
    productStatus?: string | null;
    variant: {
      id: string;
      productId?: string;
      size: string;
      isAvailable: boolean;
      inventoryQuantity: number;
      reservedQuantity: number;
    } | null;
    quantity: number;
  }) {
    const { productId, productName, productStatus, variant, quantity } = params;
    if (!Number.isInteger(quantity) || quantity <= 0) {
      throw new BadRequestException(
        `Invalid quantity for ${productName}. Quantity must be a positive integer.`,
      );
    }
    if (productStatus !== 'PUBLISHED') {
      throw new BadRequestException(
        `Product ${productName} is no longer available for purchase.`,
      );
    }
    if (
      !variant ||
      (variant.productId && variant.productId !== productId) ||
      !variant.isAvailable
    ) {
      throw new BadRequestException(
        `Item ${productName} (${variant?.size ?? 'unknown'}) is no longer available for purchase.`,
      );
    }
    const available = variant.inventoryQuantity - variant.reservedQuantity;
    if (available < quantity) {
      throw new BadRequestException(
        `Insufficient stock for ${productName} (${variant.size}). Available: ${available}, Requested: ${quantity}.`,
      );
    }
  }

  async getShippingOptions(userId: string, addressId: string) {
    const address = await this.prisma.userAddress.findFirst({
      where: { id: addressId, userId },
    });

    if (!address) {
      throw new NotFoundException(`Address not found: ${addressId}`);
    }

    const cart = await this.prisma.cart.findUnique({
      where: { userId },
      include: {
        items: {
          include: {
            product: true,
            variant: true,
          },
        },
      },
    });

    let totalWeightGrams = 500;
    if (cart && cart.items.length > 0) {
      for (const item of cart.items) {
        this.assertCheckoutItemPurchasable({
          productId: item.productId,
          productName: item.product?.name ?? 'Item',
          productStatus: item.product?.status ?? null,
          variant: item.variant,
          quantity: item.quantity,
        });
      }

      const weightSummary = this.shippingQuoteService.computeCartWeightAndHash(
        cart.items.map((item) => ({
          variantId: item.variantId,
          quantity: item.quantity,
          unitPrice: Number(
            item.variant?.priceOverride ?? item.product?.price ?? 0,
          ),
          productWeightGrams: item.product?.weightGrams ?? null,
          variantWeightGrams: item.variant?.weightGrams ?? null,
        })),
      );
      totalWeightGrams = weightSummary.totalWeightGrams;
    }

    return this.shippingQuoteService.getAvailableRatesAsync(
      {
        city: address.city,
        province: address.province,
        postalCode: address.postalCode,
        country: address.country,
      },
      totalWeightGrams,
    );
  }

  async getCheckoutQuote(userId: string, dto: ShippingQuoteDto) {
    const address = await this.prisma.userAddress.findFirst({
      where: { id: dto.addressId, userId },
    });

    if (!address) {
      throw new NotFoundException(`Shipping address not found: ${dto.addressId}`);
    }

    const cart = await this.prisma.cart.findUnique({
      where: { userId },
      include: {
        items: {
          include: {
            product: {
              include: {
                brand: true,
                images: { where: { isPrimary: true }, take: 1 },
              },
            },
            variant: true,
          },
        },
      },
    });

    if (!cart || cart.items.length === 0) {
      throw new BadRequestException('Cart is empty. Cannot generate checkout quote.');
    }

    let subtotal = 0;
    const weightInputs: CartWeightItemInput[] = [];
    const items = cart.items.map((item) => {
      this.assertCheckoutItemPurchasable({
        productId: item.productId,
        productName: item.product.name,
        productStatus: item.product.status,
        variant: item.variant,
        quantity: item.quantity,
      });

      const unitPrice = Number(
        item.variant.priceOverride ?? item.product.price,
      );
      const lineTotal = unitPrice * item.quantity;
      subtotal += lineTotal;

      weightInputs.push({
        variantId: item.variantId,
        quantity: item.quantity,
        unitPrice,
        productWeightGrams: item.product.weightGrams ?? null,
        variantWeightGrams: item.variant.weightGrams ?? null,
      });

      return {
        cartItemId: item.id,
        productId: item.productId,
        productName: item.product.name,
        variantId: item.variantId,
        sku: item.variant.sku,
        size: item.variant.size,
        color: item.variant.color,
        unitPrice,
        quantity: item.quantity,
        lineTotal,
      };
    });

    const { totalWeightGrams, billableWeightKg, cartHash } =
      this.shippingQuoteService.computeCartWeightAndHash(weightInputs);

    const origin = this.shippingQuoteService.getConfiguredOrigin();
    const destination = {
      city: address.city,
      province: address.province,
      postalCode: address.postalCode,
      country: address.country,
    };

    const shipping = await this.shippingQuoteService.calculateShippingCostAsync(
      destination,
      dto.courierCode,
      dto.serviceCode,
      totalWeightGrams,
    );

    const ttlMinutes = this.shippingQuoteService.getQuoteTtlMinutes();
    const expiresAt = new Date(Date.now() + ttlMinutes * 60 * 1000);

    let quoteId: string | null = null;
    const quoteDelegate = (
      this.prisma as unknown as {
        shippingQuote?: PrismaService['shippingQuote'];
      }
    ).shippingQuote;

    if (quoteDelegate && typeof quoteDelegate.create === 'function') {
      const savedQuote = await quoteDelegate.create({
        data: {
          userId,
          addressId: address.id,
          cartId: cart.id,
          cartHash,
          provider: shipping.provider,
          isSimulated: shipping.isSimulated,
          originSnapshot: origin as unknown as object,
          destinationSnapshot: destination as unknown as object,
          courierCode: shipping.courierCode,
          serviceCode: shipping.serviceCode,
          totalWeightGrams,
          shippingFee: shipping.cost,
          etd: shipping.etd,
          expiresAt,
        },
      });
      quoteId = savedQuote.id;
    }

    let discountAmount = 0;
    let appliedVoucherCode: string | null = null;
    let appliedVoucherDescription: string | null = null;
    const requestedVoucherCode = normalizeVoucherCode(dto.voucherCode);
    const voucherDelegate = (
      this.prisma as unknown as { voucher?: PrismaService['voucher'] }
    ).voucher;
    const redemptionDelegate = (
      this.prisma as unknown as {
        voucherRedemption?: PrismaService['voucherRedemption'];
      }
    ).voucherRedemption;

    if (requestedVoucherCode && voucherDelegate) {
      const voucher = await voucherDelegate.findUnique({
        where: { code: requestedVoucherCode },
      });
      const userRedemptionCount =
        voucher && redemptionDelegate
          ? await redemptionDelegate.count({
              where: { voucherId: voucher.id, userId },
            })
          : 0;
      const evaluated = evaluateVoucher(voucher, {
        code: requestedVoucherCode,
        subtotal,
        userRedemptionCount,
      });
      discountAmount = evaluated.discountAmount;
      appliedVoucherCode = evaluated.voucherCode;
      appliedVoucherDescription = evaluated.voucherDescription;
    }

    const totalAmount = Math.max(0, subtotal + shipping.cost - discountAmount);

    return {
      quoteId,
      expiresAt: expiresAt.toISOString(),
      totalWeightGrams,
      billableWeightKg,
      isSimulated: shipping.isSimulated,
      shippingProvider: shipping.provider,
      origin,
      subtotal,
      shippingFee: shipping.cost,
      shippingOption: shipping,
      voucherCode: appliedVoucherCode,
      voucherDescription: appliedVoucherDescription,
      discountAmount,
      totalAmount,
      currency: 'IDR',
      items,
      shippingAddress: {
        id: address.id,
        recipientName: address.recipientName,
        phoneNumber: address.phoneNumber,
        streetAddress: address.streetAddress,
        city: address.city,
        province: address.province,
        postalCode: address.postalCode,
      },
    };
  }

  async createOrder(userId: string, dto: CreateOrderDto) {
    if (!dto.quoteId) {
      throw new BadRequestException(
        'Shipping quoteId is required to create an order.',
      );
    }

    const address = await this.prisma.userAddress.findFirst({
      where: { id: dto.addressId, userId },
    });

    if (!address) {
      throw new NotFoundException(`Shipping address not found: ${dto.addressId}`);
    }

    return this.prisma.$transaction(async (tx) => {
      // 1. Authoritative Cart Retrieval
      const cart = await tx.cart.findUnique({
        where: { userId },
        include: {
          items: {
            include: {
              product: {
                include: {
                  images: { where: { isPrimary: true }, take: 1 },
                },
              },
              variant: true,
            },
          },
        },
      });

      if (!cart || cart.items.length === 0) {
        throw new BadRequestException('Your cart is empty. Cannot create an order.');
      }

      // 2. Authoritative Stock, Product Status & Inventory Reservation (deterministic lock ordering)
      const sortedCartItems = [...cart.items].sort((a, b) =>
        a.variantId.localeCompare(b.variantId),
      );
      const uniqueProductIds = Array.from(
        new Set(sortedCartItems.map((i) => i.productId)),
      ).sort((a, b) => a.localeCompare(b));

      const queryRawFn = (tx as unknown as { $queryRaw?: unknown }).$queryRaw;
      if (typeof queryRawFn === 'function') {
        for (const productId of uniqueProductIds) {
          await tx.$queryRaw`
            SELECT id FROM "Product" WHERE id = ${productId}::uuid FOR SHARE
          `;
        }
      }

      let subtotal = 0;
      const orderItemsData = [];
      const weightInputs: CartWeightItemInput[] = [];

      for (const item of sortedCartItems) {
        if (typeof queryRawFn === 'function') {
          await tx.$queryRaw`
            SELECT id FROM "ProductVariant" WHERE id = ${item.variantId}::uuid FOR UPDATE
          `;
        }

        // Refresh locked variant and current product state inside transaction
        const variant = await tx.productVariant.findUnique({
          where: { id: item.variantId },
          include: {
            product: {
              include: {
                images: { where: { isPrimary: true }, take: 1 },
              },
            },
          },
        });

        const currentProduct =
          (variant as unknown as { product?: typeof item.product })?.product ??
          item.product;

        this.assertCheckoutItemPurchasable({
          productId: item.productId,
          productName: currentProduct.name,
          productStatus: currentProduct.status,
          variant,
          quantity: item.quantity,
        });

        // Reserve stock (variant is guaranteed non-null by assertCheckoutItemPurchasable)
        await tx.productVariant.update({
          where: { id: variant!.id },
          data: {
            reservedQuantity: { increment: item.quantity },
          },
        });

        const unitPrice = Number(
          variant!.priceOverride ?? currentProduct.price,
        );
        const lineSubtotal = unitPrice * item.quantity;
        subtotal += lineSubtotal;

        weightInputs.push({
          variantId: item.variantId,
          quantity: item.quantity,
          unitPrice,
          productWeightGrams: currentProduct.weightGrams ?? null,
          variantWeightGrams: variant!.weightGrams ?? item.variant.weightGrams ?? null,
        });

        const imageUrl = currentProduct.images?.[0]?.imageUrl ?? null;

        orderItemsData.push({
          productId: item.productId,
          variantId: item.variantId,
          productNameSnapshot: currentProduct.name,
          productSlugSnapshot: currentProduct.slug,
          variantSkuSnapshot: variant!.sku,
          variantSizeSnapshot: variant!.size,
          variantColorSnapshot: variant!.color,
          unitPrice,
          quantity: item.quantity,
          subtotal: lineSubtotal,
          imageUrlSnapshot: imageUrl,
        });
      }

      // 3. Authoritative Shipping Weight, Quote Validation & Calculation
      const { totalWeightGrams, cartHash } =
        this.shippingQuoteService.computeCartWeightAndHash(weightInputs);
      const origin = this.shippingQuoteService.getConfiguredOrigin();
      const destination = {
        city: address.city,
        province: address.province,
        postalCode: address.postalCode,
        country: address.country,
      };

      const shippingOption =
        await this.shippingQuoteService.calculateShippingCostAsync(
          destination,
          dto.courierCode,
          dto.serviceCode,
          totalWeightGrams,
        );

      const now = new Date();
      let validatedQuoteId: string | null = null;
      const txQuoteDelegate = (
        tx as unknown as {
          shippingQuote?: typeof tx.shippingQuote;
        }
      ).shippingQuote;

      if (dto.quoteId && txQuoteDelegate) {
        const queryRawFn = (tx as unknown as { $queryRaw?: unknown }).$queryRaw;
        if (typeof queryRawFn === 'function') {
          await tx.$queryRaw`
            SELECT id FROM "ShippingQuote" WHERE id = ${dto.quoteId}::uuid FOR UPDATE
          `;
        }

        const quote = await txQuoteDelegate.findUnique({
          where: { id: dto.quoteId },
        });

        if (!quote) {
          throw new NotFoundException(`Shipping quote not found: ${dto.quoteId}`);
        }
        if (quote.userId !== userId) {
          throw new ForbiddenException('Shipping quote does not belong to the current user.');
        }
        if (quote.consumedAt) {
          throw new BadRequestException('Shipping quote has already been consumed. Please refresh your quote.');
        }
        if (quote.expiresAt.getTime() <= now.getTime()) {
          throw new BadRequestException('Shipping quote has expired. Please refresh your shipping quote.');
        }
        if (quote.addressId !== dto.addressId) {
          throw new BadRequestException('Shipping address changed after quote was generated. Please refresh your quote.');
        }
        if (quote.cartHash !== cartHash) {
          throw new BadRequestException('Cart contents or weights changed after quote was generated. Please refresh your quote.');
        }
        if (
          quote.courierCode.toUpperCase() !== dto.courierCode.toUpperCase() ||
          quote.serviceCode.toUpperCase() !== dto.serviceCode.toUpperCase()
        ) {
          throw new BadRequestException('Selected courier or service does not match the shipping quote.');
        }
        if (Math.abs(Number(quote.shippingFee) - shippingOption.cost) > 0.01) {
          throw new BadRequestException('Shipping rate changed. Please refresh your shipping quote.');
        }

        validatedQuoteId = quote.id;
      }

      let discountAmount = 0;
      let appliedVoucherId: string | null = null;
      let appliedVoucherCode: string | null = null;
      const requestedVoucherCode = normalizeVoucherCode(dto.voucherCode);
      const txVoucherDelegate = (
        tx as unknown as { voucher?: typeof tx.voucher }
      ).voucher;
      const txRedemptionDelegate = (
        tx as unknown as { voucherRedemption?: typeof tx.voucherRedemption }
      ).voucherRedemption;

      if (requestedVoucherCode && txVoucherDelegate) {
        const candidate = await txVoucherDelegate.findUnique({
          where: { code: requestedVoucherCode },
        });
        if (candidate && typeof queryRawFn === 'function') {
          await tx.$queryRaw`
            SELECT id FROM "Voucher" WHERE id = ${candidate.id}::uuid FOR UPDATE
          `;
        }
        const lockedVoucher = candidate
          ? await txVoucherDelegate.findUnique({
              where: { id: candidate.id },
            })
          : null;
        const userRedemptionCount =
          lockedVoucher && txRedemptionDelegate
            ? await txRedemptionDelegate.count({
                where: { voucherId: lockedVoucher.id, userId },
              })
            : 0;
        const evaluated = evaluateVoucher(lockedVoucher, {
          code: requestedVoucherCode,
          subtotal,
          userRedemptionCount,
          now,
        });
        discountAmount = evaluated.discountAmount;
        appliedVoucherId = evaluated.voucherId;
        appliedVoucherCode = evaluated.voucherCode;
      }

      const totalAmount = Math.max(0, subtotal + shippingOption.cost - discountAmount);

      // 4. Generate Unique Order Number (bounded collision check)
      const datePart = new Date().toISOString().slice(0, 10).replace(/-/g, '');
      const orderFindUnique = (
        tx as unknown as { order?: { findUnique?: (args: unknown) => Promise<unknown> } }
      ).order?.findUnique;
      let orderNumber = `WS-${datePart}-${randomBytes(3).toString('hex').toUpperCase()}`;
      if (typeof orderFindUnique === 'function') {
        for (let attempt = 0; attempt < 3; attempt++) {
          const existing = await tx.order.findUnique({
            where: { orderNumber },
            select: { id: true },
          });
          if (!existing) break;
          orderNumber = `WS-${datePart}-${randomBytes(3).toString('hex').toUpperCase()}`;
        }
      }

      // 5. Freeze Shipping Address Snapshot
      const addressSnapshot = {
        recipientName: address.recipientName,
        phoneNumber: address.phoneNumber,
        streetAddress: address.streetAddress,
        subdistrict: address.subdistrict,
        district: address.district,
        city: address.city,
        province: address.province,
        postalCode: address.postalCode,
        country: address.country,
      };

      // 6. Create Order
      const order = await tx.order.create({
        data: {
          orderNumber,
          userId,
          status: OrderStatus.PENDING_PAYMENT,
          currency: 'IDR',
          subtotal,
          shippingFee: shippingOption.cost,
          discountAmount,
          voucherId: appliedVoucherId,
          voucherCode: appliedVoucherCode,
          totalAmount,
          shippingAddressSnapshot: addressSnapshot,
          shippingProvider: dto.courierCode.toUpperCase(),
          shippingService: dto.serviceCode.toUpperCase(),
          shippingWeightGrams: totalWeightGrams,
          shippingEtd: shippingOption.etd,
          shippingOriginSnapshot: origin as unknown as object,
          notes: dto.notes ?? null,
          paymentExpiresAt: new Date(Date.now() + 24 * 60 * 60 * 1000),
          items: {
            create: orderItemsData,
          },
        },
        include: {
          items: true,
        },
      });

      // 6b. Atomically consume validated ShippingQuote
      if (validatedQuoteId && txQuoteDelegate) {
        const consumed = await txQuoteDelegate.updateMany({
          where: {
            id: validatedQuoteId,
            userId,
            consumedAt: null,
          },
          data: {
            consumedAt: now,
            orderId: order.id,
          },
        });
        if (consumed.count === 0) {
          throw new BadRequestException(
            'Shipping quote was already consumed concurrently. Please refresh your quote.',
          );
        }
      }

      // 6c. Atomically redeem voucher and increment usage counter
      if (appliedVoucherId && txVoucherDelegate && txRedemptionDelegate) {
        await txVoucherDelegate.update({
          where: { id: appliedVoucherId },
          data: { usedCount: { increment: 1 } },
        });
        await txRedemptionDelegate.create({
          data: {
            voucherId: appliedVoucherId,
            userId,
            orderId: order.id,
            discountAmount,
          },
        });
      }

      // 7. Record Inventory Movements
      for (const item of orderItemsData) {
        await tx.inventoryMovement.create({
          data: {
            variantId: item.variantId,
            orderId: order.id,
            type: InventoryMovementType.RESERVATION,
            quantity: item.quantity,
            reason: `Order created: ${orderNumber}`,
          },
        });
      }

      // 8. Clear Active Cart Items
      await tx.cartItem.deleteMany({
        where: { cartId: cart.id },
      });

      return order;
    });
  }
}
