import { BadRequestException } from '@nestjs/common';
import { describe, expect, it } from '@jest/globals';

import { PaymentProvider, PaymentStatus } from '../generated/prisma/client.js';

import { XenditWebhookMapper } from './xendit-webhook.mapper.js';

describe('XenditWebhookMapper', () => {
  const mapper = new XenditWebhookMapper();

  it('maps payment_session.completed to PAID with stable idempotencyKey', () => {
    const event = mapper.normalize({
      event: 'payment_session.completed',
      business_id: 'biz-1',
      created: '2026-12-05T15:00:00.000Z',
      data: {
        payment_session_id: 'ps-abc123',
        reference_id: 'WS-PAY-20261205-ABCD',
        status: 'COMPLETED',
        amount: 879000,
        currency: 'IDR',
        payment_id: 'py-999',
        payment_method: 'QRIS',
      },
    });

    expect(event.provider).toBe(PaymentProvider.XENDIT);
    expect(event.status).toBe(PaymentStatus.PAID);
    expect(event.providerSessionId).toBe('ps-abc123');
    expect(event.providerPaymentRef).toBe('py-999');
    expect(event.amount).toBe(879000);
    expect(event.currency).toBe('IDR');
    expect(event.paidAt).toBeInstanceOf(Date);
    expect(event.idempotencyKey).toBe(
      'XENDIT:payment_session.completed:py-999:2026-12-05T15:00:00.000Z',
    );
  });

  it('maps payment.failure to FAILED without setting paidAt', () => {
    const event = mapper.normalize({
      event: 'payment.failure',
      created: '2026-12-05T15:02:00.000Z',
      data: {
        payment_session_id: 'ps-abc123',
        payment_id: 'py-fail-1',
        reference_id: 'WS-PAY-20261205-ABCD',
        status: 'FAILED',
        failure_code: 'INSUFFICIENT_BALANCE',
      },
    });

    expect(event.status).toBe(PaymentStatus.FAILED);
    expect(event.failureReason).toBe('INSUFFICIENT_BALANCE');
    expect(event.paidAt).toBeNull();
  });

  it('maps payment_session.expired to EXPIRED', () => {
    const event = mapper.normalize({
      event: 'payment_session.expired',
      created: '2026-12-05T16:00:00.000Z',
      data: {
        payment_session_id: 'ps-exp1',
        reference_id: 'WS-PAY-EXP',
        status: 'EXPIRED',
      },
    });

    expect(event.status).toBe(PaymentStatus.EXPIRED);
    expect(event.paidAt).toBeNull();
  });

  it('rejects malformed or unsupported webhook payloads', () => {
    expect(() => mapper.normalize({})).toThrow(BadRequestException);
    expect(() =>
      mapper.normalize({ event: 'unknown.event', data: { status: 'WEIRD' } }),
    ).toThrow(BadRequestException);
  });
});
