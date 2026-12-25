import type { ArgumentsHost } from '@nestjs/common';
import { describe, expect, it, jest } from '@jest/globals';

import { PaymentProvider } from '../../generated/prisma/client.js';
import { PaymentProviderError } from '../providers/payment-provider.interface.js';

import { PaymentProviderExceptionFilter } from './payment-provider-exception.filter.js';

describe('PaymentProviderExceptionFilter', () => {
  const filter = new PaymentProviderExceptionFilter();

  function makeHost() {
    const send = jest.fn();
    const code = jest.fn().mockReturnValue({ send });
    const host = {
      switchToHttp: () => ({
        getResponse: () => ({ code, send }),
      }),
    } as unknown as ArgumentsHost;
    return { host, code, send };
  }

  it('maps INVALID_PAYMENT_CHANNEL 400 error to sanitized HTTP 400 Bad Request', () => {
    const { host, code, send } = makeHost();
    filter.catch(
      new PaymentProviderError(
        PaymentProvider.XENDIT,
        'INVALID_PAYMENT_CHANNEL',
        'Channel(s) BCA are not available',
        false,
        400,
      ),
      host,
    );

    expect(code).toHaveBeenCalledWith(400);
    expect(send).toHaveBeenCalledWith({
      statusCode: 400,
      error: 'Bad Request',
      code: 'INVALID_PAYMENT_CHANNEL',
      message:
        'The selected payment channel is unavailable or not enabled on the payment gateway. Please select another payment method and try again.',
    });
  });

  it('maps upstream 429/NETWORK_ERROR to HTTP 503 and unknown provider errors to HTTP 502', () => {
    const h1 = makeHost();
    filter.catch(
      new PaymentProviderError(
        PaymentProvider.XENDIT,
        'NETWORK_ERROR',
        'socket hang up secret_key',
        true,
        503,
      ),
      h1.host,
    );
    expect(h1.code).toHaveBeenCalledWith(503);
    expect(h1.send).toHaveBeenCalledWith(
      expect.objectContaining({
        statusCode: 503,
        code: 'NETWORK_ERROR',
      }),
    );

    const h2 = makeHost();
    filter.catch(
      new PaymentProviderError(
        PaymentProvider.XENDIT,
        'INTERNAL_SERVER_ERROR',
        'Raw Xendit internal failure',
        true,
        500,
      ),
      h2.host,
    );
    expect(h2.code).toHaveBeenCalledWith(502);
    expect(h2.send).toHaveBeenCalledWith(
      expect.objectContaining({
        statusCode: 502,
        code: 'INTERNAL_SERVER_ERROR',
      }),
    );
  });

  it('maps 409 DUPLICATE_ERROR to HTTP 409 Conflict with sanitized message', () => {
    const { host, code, send } = makeHost();
    filter.catch(
      new PaymentProviderError(
        PaymentProvider.XENDIT,
        'DUPLICATE_ERROR',
        'customer: The reference_id entered has been used before',
        false,
        409,
      ),
      host,
    );

    expect(code).toHaveBeenCalledWith(409);
    expect(send).toHaveBeenCalledWith({
      statusCode: 409,
      error: 'Conflict',
      code: 'DUPLICATE_ERROR',
      message:
        'Payment gateway reported a duplicate session or customer reference. Please try again.',
    });
  });
});
