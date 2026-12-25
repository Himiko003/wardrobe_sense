import { BadRequestException } from '@nestjs/common';

import { VoucherType } from '../../generated/prisma/client.js';

export interface VoucherLike {
  id: string;
  code: string;
  description: string | null;
  type: VoucherType;
  value: unknown;
  minSpend: unknown;
  maxDiscount: unknown;
  usageLimit: number | null;
  usedCount: number;
  perUserLimit: number;
  startsAt: Date | null;
  expiresAt: Date | null;
  isActive: boolean;
}

export interface VoucherEvaluationResult {
  voucherId: string;
  voucherCode: string;
  voucherDescription: string | null;
  discountAmount: number;
}

export function normalizeVoucherCode(raw?: string | null): string | null {
  if (!raw) return null;
  const normalized = raw.trim().toUpperCase().replace(/\s+/g, '');
  return normalized.length > 0 ? normalized : null;
}

export function evaluateVoucher(
  voucher: VoucherLike | null,
  params: {
    code: string;
    subtotal: number;
    userRedemptionCount: number;
    now?: Date;
  },
): VoucherEvaluationResult {
  const { code, subtotal, userRedemptionCount } = params;
  const now = params.now ?? new Date();

  if (!voucher) {
    throw new BadRequestException(`Voucher code "${code}" was not found.`);
  }
  if (!voucher.isActive) {
    throw new BadRequestException(`Voucher "${voucher.code}" is currently inactive.`);
  }
  if (voucher.startsAt && voucher.startsAt.getTime() > now.getTime()) {
    throw new BadRequestException(`Voucher "${voucher.code}" is not active yet.`);
  }
  if (voucher.expiresAt && voucher.expiresAt.getTime() <= now.getTime()) {
    throw new BadRequestException(`Voucher "${voucher.code}" has expired.`);
  }
  if (voucher.usageLimit !== null && voucher.usedCount >= voucher.usageLimit) {
    throw new BadRequestException(`Voucher "${voucher.code}" has reached its usage limit.`);
  }
  if (userRedemptionCount >= voucher.perUserLimit) {
    throw new BadRequestException(
      `You have already used voucher "${voucher.code}" the maximum number of times.`,
    );
  }

  const minSpend = Number(voucher.minSpend ?? 0);
  if (subtotal < minSpend) {
    const formatted = Math.round(minSpend).toLocaleString('id-ID');
    throw new BadRequestException(
      `Minimum spend of Rp ${formatted} is required for voucher "${voucher.code}".`,
    );
  }

  const rawValue = Number(voucher.value);
  let discount = 0;
  if (voucher.type === VoucherType.PERCENT) {
    discount = Math.round((subtotal * rawValue) / 100);
    const maxDiscount =
      voucher.maxDiscount !== null && voucher.maxDiscount !== undefined
        ? Number(voucher.maxDiscount)
        : null;
    if (maxDiscount !== null && discount > maxDiscount) {
      discount = Math.round(maxDiscount);
    }
  } else {
    discount = Math.round(rawValue);
  }

  if (!Number.isFinite(discount) || discount < 0) {
    discount = 0;
  }
  if (discount > subtotal) {
    discount = Math.round(subtotal);
  }

  return {
    voucherId: voucher.id,
    voucherCode: voucher.code,
    voucherDescription: voucher.description,
    discountAmount: discount,
  };
}
