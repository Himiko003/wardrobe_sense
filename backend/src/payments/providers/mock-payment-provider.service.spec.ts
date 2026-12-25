import { ForbiddenException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { describe, expect, it } from '@jest/globals';

import { PaymentProvider, PaymentStatus } from '../../generated/prisma/client.js';

import { MockPaymentProviderService } from './mock-payment-provider.service.js';
import { PaymentProviderError } from './payment-provider.interface.js';
import { PaymentProviderRegistry } from './payment-provider.registry.js';
import { XenditPaymentProviderService } from './xendit-payment-provider.service.js';

function makeConfig(values: Record<string, string | undefined>): ConfigService {
  return {
    get: (key: string) => values[key],
  } as unknown as ConfigService;
}

describe('MockPaymentProviderService & PaymentProviderRegistry', () => {
  it('creates deterministic PENDING hosted sessions in non-production', async () => {
    const provider = new MockPaymentProviderService(
      makeConfig({ APP_ENV: 'development', NODE_ENV: 'test' }),
    );

    const session = await provider.createSession({
      paymentId: 'pay-1',
      orderId: 'order-1',
      orderNumber: 'WS-20261205-TEST',
      referenceId: 'WS-PAY-20261205-AAAABBBB',
      amount: 879000,
      currency: 'IDR',
      attemptNumber: 1,
      channelGroup: 'QRIS',
      expiresAt: new Date(Date.now() + 60 * 60 * 1000),
    });

    expect(session.provider).toBe(PaymentProvider.MOCK);
    expect(session.status).toBe(PaymentStatus.PENDING);
    expect(session.providerSessionId).toMatch(/^mock_sess_[a-f0-9]{16}$/);
    expect(session.hostedUrl).toBe(
      `https://mock-checkout.wardrobesense.local/sessions/${session.providerSessionId}`,
    );

    const polled = await provider.getSessionStatus(session.providerSessionId);
    expect(polled.status).toBe(PaymentStatus.PENDING);
  });

  it('supports controlled FAILED, PAID, EXPIRED, and CANCELLED outcomes in tests', async () => {
    const provider = new MockPaymentProviderService(
      makeConfig({ APP_ENV: 'development', NODE_ENV: 'test' }),
    );

    const session = await provider.createSession({
      paymentId: 'pay-2',
      orderId: 'order-2',
      orderNumber: 'WS-20261205-2222',
      referenceId: 'WS-PAY-20261205-22222222',
      amount: 500000,
      currency: 'IDR',
      attemptNumber: 1,
      expiresAt: new Date(Date.now() + 60 * 60 * 1000),
    });

    const failEvt = provider.setSessionOutcomeForTest(
      session.providerSessionId,
      PaymentStatus.FAILED,
      { failureReason: 'Insufficient bank balance', paymentMethod: 'MOCK_VA' },
    );
    expect(failEvt.status).toBe(PaymentStatus.FAILED);
    expect(failEvt.failureReason).toBe('Insufficient bank balance');

    const paidEvt = provider.setSessionOutcomeForTest(
      session.providerSessionId,
      PaymentStatus.PAID,
      { paymentMethod: 'MOCK_QRIS' },
    );
    expect(paidEvt.status).toBe(PaymentStatus.PAID);
    expect(paidEvt.providerPaymentRef).toMatch(/^mock_pay_/);

    await expect(
      provider.cancelSession({
        providerSessionId: session.providerSessionId,
        referenceId: 'WS-PAY-20261205-22222222',
      }),
    ).rejects.toBeInstanceOf(PaymentProviderError);
  });

  it('normalizes provider raw statuses cleanly', () => {
    const provider = new MockPaymentProviderService(
      makeConfig({ APP_ENV: 'development' }),
    );

    expect(provider.normalizeStatus('ACTIVE')).toBe(PaymentStatus.PENDING);
    expect(provider.normalizeStatus('AUTHORIZED')).toBe(PaymentStatus.PROCESSING);
    expect(provider.normalizeStatus('COMPLETED')).toBe(PaymentStatus.PAID);
    expect(provider.normalizeStatus('DECLINED')).toBe(PaymentStatus.FAILED);
    expect(provider.normalizeStatus('EXPIRED')).toBe(PaymentStatus.EXPIRED);
    expect(provider.normalizeStatus('VOIDED')).toBe(PaymentStatus.CANCELLED);
    expect(() => provider.normalizeStatus('BOGUS')).toThrow(
      PaymentProviderError,
    );
  });

  it('strictly disables mock provider when APP_ENV or NODE_ENV is production', async () => {
    const prodAppProvider = new MockPaymentProviderService(
      makeConfig({ APP_ENV: 'production', NODE_ENV: 'development' }),
    );
    const prodNodeProvider = new MockPaymentProviderService(
      makeConfig({ APP_ENV: 'staging', NODE_ENV: 'production' }),
    );

    await expect(
      prodAppProvider.createSession({
        paymentId: 'pay-p1',
        orderId: 'order-p1',
        orderNumber: 'WS-PROD-1',
        referenceId: 'WS-PAY-PROD-1',
        amount: 100000,
        currency: 'IDR',
        attemptNumber: 1,
        expiresAt: new Date(Date.now() + 60000),
      }),
    ).rejects.toBeInstanceOf(ForbiddenException);

    await expect(
      prodNodeProvider.getSessionStatus('mock_sess_123'),
    ).rejects.toBeInstanceOf(ForbiddenException);

    expect(() =>
      prodAppProvider.setSessionOutcomeForTest('mock_sess_123', PaymentStatus.PAID),
    ).toThrow(ForbiddenException);

    const prodXendit = new XenditPaymentProviderService(
      makeConfig({ APP_ENV: 'production' }),
    );
    const registry = new PaymentProviderRegistry(
      makeConfig({ APP_ENV: 'production' }),
      prodAppProvider,
      prodXendit,
    );
    expect(registry.getDefaultProvider()).toBe(PaymentProvider.XENDIT);
    expect(() => registry.getAdapter(PaymentProvider.MOCK)).toThrow(
      ForbiddenException,
    );
  });

  it('resolves XENDIT adapter when PAYMENT_PROVIDER is XENDIT', () => {
    const config = makeConfig({ APP_ENV: 'development', PAYMENT_PROVIDER: 'XENDIT' });
    const mockProvider = new MockPaymentProviderService(config);
    const xenditProvider = new XenditPaymentProviderService(config);
    const registry = new PaymentProviderRegistry(
      config,
      mockProvider,
      xenditProvider,
    );

    expect(registry.getDefaultProvider()).toBe(PaymentProvider.XENDIT);
    expect(registry.getAdapter()).toBe(xenditProvider);
  });
});
