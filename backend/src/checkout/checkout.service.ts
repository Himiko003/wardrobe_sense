import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { PrismaService } from '../database/prisma.service.js';
import { ShippingQuoteService } from './services/shipping-quote.service.js';
import type { ShippingQuoteDto } from './dto/shipping-quote.dto.js';
import type { CreateOrderDto } from './dto/create-order.dto.js';
import { OrderStatus, InventoryMovementType } from '../generated/prisma/client.js';

@Injectable()
export class CheckoutService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly shippingQuoteService: ShippingQuoteService,
  ) {}

  async getShippingOptions(userId: string, addressId: string) {
    const address = await this.prisma.userAddress.findFirst({
      where: { id: addressId, userId },
    });

    if (!address) {
      throw new NotFoundException(`Address not found: ${addressId}`);
    }

    const cart = await this.prisma.cart.findUnique({
      where: { userId },
      include: { items: true },
    });

    const totalWeightGrams = Math.max(500, (cart?.items.length ?? 1) * 450);

    return this.shippingQuoteService.getAvailableRates(
      address.city,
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
    const items = cart.items.map((item) => {
      const unitPrice = Number(
        item.variant.priceOverride ?? item.product.price,
      );
      const lineTotal = unitPrice * item.quantity;
      subtotal += lineTotal;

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

    const totalWeightGrams = Math.max(500, cart.items.length * 450);
    const shipping = this.shippingQuoteService.calculateShippingCost(
      address.city,
      dto.courierCode,
      dto.serviceCode,
      totalWeightGrams,
    );

    const discountAmount = 0;
    const totalAmount = subtotal + shipping.cost - discountAmount;

    return {
      subtotal,
      shippingFee: shipping.cost,
      shippingOption: shipping,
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

      // 2. Authoritative Stock Validation & Inventory Reservation
      let subtotal = 0;
      const orderItemsData = [];

      for (const item of cart.items) {
        // Refresh locked variant state
        const variant = await tx.productVariant.findUnique({
          where: { id: item.variantId },
        });

        if (!variant || !variant.isAvailable) {
          throw new BadRequestException(
            `Item ${item.product.name} (${item.variant.size}) is no longer available for purchase.`,
          );
        }

        const available = variant.inventoryQuantity - variant.reservedQuantity;
        if (available < item.quantity) {
          throw new BadRequestException(
            `Insufficient stock for ${item.product.name} (${variant.size}). Available: ${available}, Requested: ${item.quantity}.`,
          );
        }

        // Reserve stock
        await tx.productVariant.update({
          where: { id: variant.id },
          data: {
            reservedQuantity: { increment: item.quantity },
          },
        });

        const unitPrice = Number(
          variant.priceOverride ?? item.product.price,
        );
        const lineSubtotal = unitPrice * item.quantity;
        subtotal += lineSubtotal;

        const imageUrl = item.product.images[0]?.imageUrl ?? null;

        orderItemsData.push({
          productId: item.productId,
          variantId: item.variantId,
          productNameSnapshot: item.product.name,
          productSlugSnapshot: item.product.slug,
          variantSkuSnapshot: variant.sku,
          variantSizeSnapshot: variant.size,
          variantColorSnapshot: variant.color,
          unitPrice,
          quantity: item.quantity,
          subtotal: lineSubtotal,
          imageUrlSnapshot: imageUrl,
        });
      }

      // 3. Shipping Calculation
      const totalWeightGrams = Math.max(500, cart.items.length * 450);
      const shippingOption = this.shippingQuoteService.calculateShippingCost(
        address.city,
        dto.courierCode,
        dto.serviceCode,
        totalWeightGrams,
      );

      const discountAmount = 0;
      const totalAmount = subtotal + shippingOption.cost - discountAmount;

      // 4. Generate Unique Order Number
      const datePart = new Date().toISOString().slice(0, 10).replace(/-/g, '');
      const randomPart = Math.random().toString(36).substring(2, 6).toUpperCase();
      const orderNumber = `WS-${datePart}-${randomPart}`;

      // 5. Freeze Shipping Address Snapshot
      const addressSnapshot = {
        recipientName: address.recipientName,
        phoneNumber: address.phoneNumber,
        streetAddress: address.streetAddress,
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
          totalAmount,
          shippingAddressSnapshot: addressSnapshot,
          shippingProvider: dto.courierCode.toUpperCase(),
          shippingService: dto.serviceCode.toUpperCase(),
          notes: dto.notes ?? null,
          items: {
            create: orderItemsData,
          },
        },
        include: {
          items: true,
        },
      });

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

