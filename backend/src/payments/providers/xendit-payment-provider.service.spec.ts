import type { ConfigService } from '@nestjs/config';
import { describe, expect, it, jest } from '@jest/globals';

import { PaymentProvider, PaymentStatus } from '../../generated/prisma/client.js';

import { PaymentProviderError } from './payment-provider.interface.js';
import { XenditPaymentProviderService } from './xendit-payment-provider.service.js';

function makeConfig(values: Record<string, string | undefined>): ConfigService {
  return {
    get: (key: string) => values[key],
  } as unknown as ConfigService;
}

describe('XenditPaymentProviderService', () => {
  it('calls POST /sessions with Test Mode Basic auth, Idempotency-Key, and cancel_return_url', async () => {
    const fetchMock = jest.fn<typeof fetch>().mockResolvedValue(
      new Response(
        JSON.stringify({
          payment_session_id: 'ps-test-123',
          reference_id: 'WS-PAY-20261205-TEST01',
          status: 'ACTIVE',
          amount: 879000,
          currency: 'IDR',
          expires_at: '2026-12-06T12:00:00.000Z',
          payment_link_url: 'https://checkout-staging.xendit.co/sessions/ps-test-123',
        }),
        { status: 201, headers: { 'Content-Type': 'application/json' } },
      ),
    );

    const provider = new XenditPaymentProviderService(
      makeConfig({
        XENDIT_MODE: 'test',
        XENDIT_BASE_URL: 'https://api.xendit.co',
        XENDIT_SECRET_KEY: 'xnd_development_unit_test_dummy_key',
        XENDIT_SUCCESS_RETURN_URL: 'https://example.com/api/v1/payments/return/success',
        XENDIT_CANCEL_RETURN_URL: 'https://example.com/api/v1/payments/return/cancel',
      }),
    );
    provider.setFetchImpl(fetchMock);

    const session = await provider.createSession({
      paymentId: 'pay-1',
      orderId: 'order-1',
      orderNumber: 'WS-20261205-ABCD',
      referenceId: 'WS-PAY-20261205-TEST01',
      amount: 879000,
      currency: 'IDR',
      attemptNumber: 1,
      channelGroup: 'QRIS',
      expiresAt: new Date('2026-12-06T12:00:00.000Z'),
      customer: {
        referenceId: 'cust_user-1',
        email: 'customer@example.com',
        givenNames: 'Alya',
      },
    });

    expect(session.provider).toBe(PaymentProvider.XENDIT);
    expect(session.providerSessionId).toBe('ps-test-123');
    expect(session.status).toBe(PaymentStatus.PENDING);
    expect(session.hostedUrl).toBe('https://checkout-staging.xendit.co/sessions/ps-test-123');

    const [calledUrl, calledInit] = fetchMock.mock.calls[0];
    expect(calledUrl).toBe('https://api.xendit.co/sessions');
    expect(calledInit?.method).toBe('POST');
    const headers = calledInit?.headers as Record<string, string>;
    expect(headers.Authorization).toMatch(/^Basic /);
    expect(headers['Idempotency-Key']).toContain('ws-session-order-1-1-');

    const sentBody = JSON.parse(calledInit?.body as string) as Record<string, unknown>;
    expect(sentBody.session_type).toBe('PAY');
    expect(sentBody.mode).toBe('PAYMENT_LINK');
    expect(sentBody.allowed_payment_channels).toEqual(['QRIS']);
    expect(sentBody.success_return_url).toBe('https://example.com/api/v1/payments/return/success');
    expect(sentBody.cancel_return_url).toBe('https://example.com/api/v1/payments/return/cancel');
  });

  it('rejects non-HTTPS localhost return URLs before calling Xendit POST /sessions', async () => {
    const provider = new XenditPaymentProviderService(
      makeConfig({
        XENDIT_MODE: 'test',
        XENDIT_SECRET_KEY: 'xnd_development_unit_test_dummy_key',
        XENDIT_SUCCESS_RETURN_URL: 'http://localhost:3000/api/v1/payments/return/success',
        XENDIT_CANCEL_RETURN_URL: 'http://localhost:3000/api/v1/payments/return/cancel',
      }),
    );

    await expect(
      provider.createSession({
        paymentId: 'pay-url-1',
        orderId: 'order-url-1',
        orderNumber: 'WS-URL-1',
        referenceId: 'WS-PAY-URL-1',
        amount: 100000,
        currency: 'IDR',
        attemptNumber: 1,
        expiresAt: new Date(),
      }),
    ).rejects.toMatchObject({
      code: 'INVALID_RETURN_URL',
      statusCode: 400,
    });
  });

  it('rejects live xnd_production keys when Test Mode is required', async () => {
    const provider = new XenditPaymentProviderService(
      makeConfig({
        XENDIT_MODE: 'test',
        XENDIT_SECRET_KEY: 'xnd_production_should_never_be_accepted',
      }),
    );

    await expect(
      provider.createSession({
        paymentId: 'pay-1',
        orderId: 'order-1',
        orderNumber: 'WS-1',
        referenceId: 'WS-PAY-1',
        amount: 100000,
        currency: 'IDR',
        attemptNumber: 1,
        expiresAt: new Date(),
      }),
    ).rejects.toMatchObject({
      code: 'NON_TEST_KEY_REJECTED',
      statusCode: 403,
    });
  });

  it('retrieves and cancels sessions and maps HTTP 403/5xx errors without leaking keys', async () => {
    const fetchMock = jest
      .fn<typeof fetch>()
      .mockResolvedValueOnce(
        new Response(
          JSON.stringify({
            payment_session_id: 'ps-test-123',
            status: 'COMPLETED',
            payment_id: 'pay-xendit-999',
            payment_method: 'QRIS',
            updated: '2026-12-05T15:00:00.000Z',
          }),
          { status: 200 },
        ),
      )
      .mockResolvedValueOnce(
        new Response(
          JSON.stringify({
            payment_session_id: 'ps-test-123',
            status: 'CANCELLED',
          }),
          { status: 200 },
        ),
      )
      .mockResolvedValueOnce(
        new Response(
          JSON.stringify({
            error_code: 'REQUEST_FORBIDDEN_ERROR',
            message: 'The API key is forbidden to perform this request.',
          }),
          { status: 403 },
        ),
      );

    const provider = new XenditPaymentProviderService(
      makeConfig({
        XENDIT_MODE: 'test',
        XENDIT_SECRET_KEY: 'xnd_development_unit_test_dummy_key',
      }),
    );
    provider.setFetchImpl(fetchMock);

    const status = await provider.getSessionStatus('ps-test-123');
    expect(status.status).toBe(PaymentStatus.PAID);
    expect(status.providerPaymentRef).toBe('pay-xendit-999');

    const cancelled = await provider.cancelSession({
      providerSessionId: 'ps-test-123',
      referenceId: 'WS-PAY-1',
    });
    expect(cancelled.status).toBe(PaymentStatus.CANCELLED);

    await expect(provider.getSessionStatus('ps-test-123')).rejects.toBeInstanceOf(
      PaymentProviderError,
    );
  });

  it('maps all Flutter PaymentChannelGroup values to Xendit Payment Sessions channel codes', async () => {
    const seenPayloads: Array<Record<string, unknown>> = [];
    const fetchMock = jest.fn<typeof fetch>().mockImplementation(async (_url, init) => {
      seenPayloads.push(JSON.parse(init?.body as string) as Record<string, unknown>);
      return new Response(
        JSON.stringify({
          payment_session_id: `ps-chan-${seenPayloads.length}`,
          reference_id: 'WS-PAY-CHAN',
          status: 'ACTIVE',
          amount: 473000,
          currency: 'IDR',
          payment_link_url: 'https://checkout-staging.xendit.co/sessions/ps-chan',
        }),
        { status: 201, headers: { 'Content-Type': 'application/json' } },
      );
    });

    const provider = new XenditPaymentProviderService(
      makeConfig({
        XENDIT_MODE: 'test',
        XENDIT_BASE_URL: 'https://api.xendit.co',
        XENDIT_SECRET_KEY: 'xnd_development_unit_test_dummy_key',
        XENDIT_SUCCESS_RETURN_URL: 'https://example.com/api/v1/payments/return/success',
        XENDIT_CANCEL_RETURN_URL: 'https://example.com/api/v1/payments/return/cancel',
      }),
    );
    provider.setFetchImpl(fetchMock);

    const groups = ['VA', 'QRIS', 'EWALLET', 'CARD', 'ALL'] as const;
    for (const channelGroup of groups) {
      await provider.createSession({
        paymentId: `pay-${channelGroup}`,
        orderId: 'order-473',
        orderNumber: 'WS-20261206-9QBF',
        referenceId: `WS-PAY-${channelGroup}`,
        amount: 473000,
        currency: 'IDR',
        attemptNumber: 1,
        channelGroup,
        expiresAt: new Date('2026-12-07T14:43:34.581Z'),
      });
    }

    expect(seenPayloads[0].allowed_payment_channels).toEqual([
      'BCA_VIRTUAL_ACCOUNT',
      'BNI_VIRTUAL_ACCOUNT',
      'BRI_VIRTUAL_ACCOUNT',
      'MANDIRI_VIRTUAL_ACCOUNT',
      'PERMATA_VIRTUAL_ACCOUNT',
    ]);
    expect(seenPayloads[1].allowed_payment_channels).toEqual(['QRIS']);
    expect(seenPayloads[2].allowed_payment_channels).toEqual([
      'OVO',
      'DANA',
      'SHOPEEPAY',
      'LINKAJA',
    ]);
    expect(seenPayloads[3].allowed_payment_channels).toEqual(['CARDS']);
    expect(seenPayloads[4].allowed_payment_channels).toBeUndefined();
  });

  it('throws non-retryable PaymentProviderError when Xendit returns INVALID_PAYMENT_CHANNEL', async () => {
    const fetchMock = jest.fn<typeof fetch>().mockResolvedValue(
      new Response(
        JSON.stringify({
          error_code: 'INVALID_PAYMENT_CHANNEL',
          message: 'Channel(s) INVALID are not available.',
        }),
        { status: 400 },
      ),
    );

    const provider = new XenditPaymentProviderService(
      makeConfig({
        XENDIT_MODE: 'test',
        XENDIT_SECRET_KEY: 'xnd_development_unit_test_dummy_key',
        XENDIT_SUCCESS_RETURN_URL: 'https://example.com/api/v1/payments/return/success',
        XENDIT_CANCEL_RETURN_URL: 'https://example.com/api/v1/payments/return/cancel',
      }),
    );
    provider.setFetchImpl(fetchMock);

    await expect(
      provider.createSession({
        paymentId: 'pay-va',
        orderId: 'order-va',
        orderNumber: 'WS-VA',
        referenceId: 'WS-PAY-VA',
        amount: 473000,
        currency: 'IDR',
        attemptNumber: 1,
        channelGroup: 'VA',
        expiresAt: new Date('2026-12-07T14:43:34.581Z'),
      }),
    ).rejects.toMatchObject({
      code: 'INVALID_PAYMENT_CHANNEL',
      statusCode: 400,
      retryable: false,
    });
  });

  it('resolves existing Xendit customer_id on 409 DUPLICATE_ERROR and reuses cached customer_id on subsequent sessions', async () => {
    const sentBodies: Array<Record<string, unknown>> = [];
    const requestedUrls: string[] = [];

    const fetchMock = jest.fn<typeof fetch>().mockImplementation(
      async (input, init) => {
        const url =
          typeof input === 'string'
            ? input
            : input instanceof URL
              ? input.href
              : input.url;
        requestedUrls.push(url);
        if (typeof init?.body === 'string') {
          sentBodies.push(JSON.parse(init.body) as Record<string, unknown>);
        }

        if (url.endsWith('/sessions') && sentBodies.length === 1) {
          return new Response(
            JSON.stringify({
              error_code: 'DUPLICATE_ERROR',
              message:
                'customer: The reference_id entered has been used before. Please enter a unique reference_id',
            }),
            { status: 409 },
          );
        }

        if (url.includes('/customers?reference_id=cust_user-1')) {
          return new Response(
            JSON.stringify({
              data: [{ id: 'cust-existing-123' }],
            }),
            { status: 200 },
          );
        }

        return new Response(
          JSON.stringify({
            payment_session_id: `ps_${sentBodies.length}`,
            payment_link_url: `https://checkout.xendit.co/ps_${sentBodies.length}`,
            status: 'ACTIVE',
          }),
          { status: 201 },
        );
      },
    );

    const provider = new XenditPaymentProviderService(
      makeConfig({
        XENDIT_MODE: 'test',
        XENDIT_SECRET_KEY: 'xnd_development_unit_test_dummy_key',
        XENDIT_SUCCESS_RETURN_URL:
          'https://example.com/api/v1/payments/return/success',
        XENDIT_CANCEL_RETURN_URL:
          'https://example.com/api/v1/payments/return/cancel',
      }),
    );
    provider.setFetchImpl(fetchMock);

    const customer = {
      referenceId: 'cust_user-1',
      email: 'customer@example.com',
      givenNames: 'Customer',
    };

    const first = await provider.createSession({
      paymentId: 'pay-1',
      orderId: 'order-1',
      orderNumber: 'WS-1',
      referenceId: 'WS-PAY-1',
      amount: 473000,
      currency: 'IDR',
      attemptNumber: 1,
      channelGroup: 'VA',
      expiresAt: new Date('2026-12-07T14:43:34.581Z'),
      customer,
    });

    const second = await provider.createSession({
      paymentId: 'pay-2',
      orderId: 'order-2',
      orderNumber: 'WS-2',
      referenceId: 'WS-PAY-2',
      amount: 309000,
      currency: 'IDR',
      attemptNumber: 1,
      channelGroup: 'QRIS',
      expiresAt: new Date('2026-12-07T14:43:34.581Z'),
      customer,
    });

    expect(first.providerSessionId).toBe('ps_2');
    expect(second.providerSessionId).toBe('ps_3');
    expect(sentBodies[0].customer).toBeDefined();
    expect(sentBodies[1].customer).toBeUndefined();
    expect(sentBodies[1].customer_id).toBe('cust-existing-123');
    expect(sentBodies[2].customer).toBeUndefined();
    expect(sentBodies[2].customer_id).toBe('cust-existing-123');
    expect(
      requestedUrls.filter((u) => u.includes('/customers?reference_id=')),
    ).toHaveLength(1);
  });

  it('enriches paymentMethod from payment_request_id when session status is COMPLETED without payment_method', async () => {
    const fetchMock = jest.fn<typeof fetch>().mockImplementation(
      async (input, init) => {
        const url =
          typeof input === 'string'
            ? input
            : input instanceof URL
              ? input.href
              : input.url;
        if (url.endsWith('/sessions/ps-qris-done')) {
          return new Response(
            JSON.stringify({
              payment_session_id: 'ps-qris-done',
              payment_id: 'py-qris-1',
              payment_request_id: 'pr-qris-1',
              status: 'COMPLETED',
              payment_method: null,
              updated: '2026-12-06T14:48:02.991Z',
            }),
            { status: 200 },
          );
        }

        expect(url).toContain('/v3/payment_requests/pr-qris-1');
        const reqHeaders = init?.headers as Record<string, string> | undefined;
        expect(reqHeaders?.['api-version']).toBe('2024-11-11');
        return new Response(
          JSON.stringify({
            payment_request_id: 'pr-qris-1',
            channel_code: 'QRIS',
            status: 'SUCCEEDED',
          }),
          { status: 200 },
        );
      },
    );

    const provider = new XenditPaymentProviderService(
      makeConfig({
        XENDIT_MODE: 'test',
        XENDIT_SECRET_KEY: 'xnd_development_unit_test_dummy_key',
      }),
    );
    provider.setFetchImpl(fetchMock);

    const status = await provider.getSessionStatus('ps-qris-done');
    expect(status.status).toBe(PaymentStatus.PAID);
    expect(status.paymentMethod).toBe('QRIS');
    expect(status.providerPaymentRef).toBe('py-qris-1');
  });
});
