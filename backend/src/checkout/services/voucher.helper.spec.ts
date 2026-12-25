import { BadRequestException } from '@nestjs/common';

import { VoucherType } from '../../generated/prisma/client.js';
import {
  evaluateVoucher,
  normalizeVoucherCode,
  type VoucherLike,
} from './voucher.helper.js';

function makeVoucher(overrides: Partial<VoucherLike> = {}): VoucherLike {
  return {
    id: 'v-1',
    code: 'WS15',
    description: '15% off up to Rp 50.000',
    type: VoucherType.PERCENT,
    value: 15,
    minSpend: 100000,
    maxDiscount: 50000,
    usageLimit: 10,
    usedCount: 0,
    perUserLimit: 1,
    startsAt: null,
    expiresAt: new Date('2099-01-01T00:00:00Z'),
    isActive: true,
    ...overrides,
  };
}

describe('Voucher Helper', () => {
  it('normalizes voucher codes by trimming, uppercasing, and stripping spaces', () => {
    expect(normalizeVoucherCode('  ws 15  ')).toBe('WS15');
    expect(normalizeVoucherCode('   ')).toBeNull();
    expect(normalizeVoucherCode(null)).toBeNull();
  });

  it('computes PERCENT discount capped by maxDiscount', () => {
    const res = evaluateVoucher(makeVoucher(), {
      code: 'WS15',
      subtotal: 1000000,
      userRedemptionCount: 0,
    });
    expect(res.discountAmount).toBe(50000);
    expect(res.voucherCode).toBe('WS15');
  });

  it('computes FIXED discount capped by subtotal', () => {
    const res = evaluateVoucher(
      makeVoucher({
        code: 'FLAT200',
        type: VoucherType.FIXED,
        value: 200000,
        minSpend: 0,
        maxDiscount: null,
      }),
      {
        code: 'FLAT200',
        subtotal: 150000,
        userRedemptionCount: 0,
      },
    );
    expect(res.discountAmount).toBe(150000);
  });

  it('rejects inactive, expired, min-spend, global quota, and per-user limit violations', () => {
    expect(() =>
      evaluateVoucher(null, {
        code: 'NOPE',
        subtotal: 500000,
        userRedemptionCount: 0,
      }),
    ).toThrow(BadRequestException);

    expect(() =>
      evaluateVoucher(makeVoucher({ isActive: false }), {
        code: 'WS15',
        subtotal: 500000,
        userRedemptionCount: 0,
      }),
    ).toThrow(BadRequestException);

    expect(() =>
      evaluateVoucher(makeVoucher({ expiresAt: new Date('2020-01-01T00:00:00Z') }), {
        code: 'WS15',
        subtotal: 500000,
        userRedemptionCount: 0,
      }),
    ).toThrow(BadRequestException);

    expect(() =>
      evaluateVoucher(makeVoucher({ minSpend: 500000 }), {
        code: 'WS15',
        subtotal: 200000,
        userRedemptionCount: 0,
      }),
    ).toThrow(BadRequestException);

    expect(() =>
      evaluateVoucher(makeVoucher({ usageLimit: 5, usedCount: 5 }), {
        code: 'WS15',
        subtotal: 500000,
        userRedemptionCount: 0,
      }),
    ).toThrow(BadRequestException);

    expect(() =>
      evaluateVoucher(makeVoucher({ perUserLimit: 1 }), {
        code: 'WS15',
        subtotal: 500000,
        userRedemptionCount: 1,
      }),
    ).toThrow(BadRequestException);
  });
});
