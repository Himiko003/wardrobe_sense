import {
  type ArgumentsHost,
  Catch,
  type ExceptionFilter,
  HttpStatus,
  Logger,
} from '@nestjs/common';

import { PaymentProviderError } from '../providers/payment-provider.interface.js';

interface HttpReplyLike {
  code?: (statusCode: number) => HttpReplyLike;
  status?: (statusCode: number) => HttpReplyLike;
  send: (body: unknown) => unknown;
}

@Catch(PaymentProviderError)
export class PaymentProviderExceptionFilter implements ExceptionFilter {
  private readonly logger = new Logger(PaymentProviderExceptionFilter.name);

  catch(exception: PaymentProviderError, host: ArgumentsHost): void {
    const response = host.switchToHttp().getResponse<HttpReplyLike>();

    const httpStatus = this.resolveHttpStatus(exception);
    const sanitizedMessage = this.sanitizeClientMessage(exception);

    this.logger.warn(
      `Provider failure (${exception.provider}, code=${exception.code}, upstreamStatus=${exception.statusCode ?? 'n/a'}, httpStatus=${httpStatus})`,
    );

    const payload = {
      statusCode: httpStatus,
      error: this.resolveHttpErrorName(httpStatus),
      code: exception.code,
      message: sanitizedMessage,
    };

    if (typeof response.code === 'function') {
      response.code(httpStatus).send(payload);
      return;
    }
    if (typeof response.status === 'function') {
      response.status(httpStatus).send(payload);
      return;
    }
    response.send(payload);
  }

  private resolveHttpStatus(exception: PaymentProviderError): number {
    if (
      exception.statusCode === 400 ||
      exception.code === 'INVALID_PAYMENT_CHANNEL' ||
      exception.code === 'INVALID_RETURN_URL'
    ) {
      return HttpStatus.BAD_REQUEST;
    }
    if (
      exception.statusCode === 403 ||
      exception.code === 'NON_TEST_KEY_REJECTED' ||
      exception.code === 'LIVE_MODE_DISABLED'
    ) {
      return HttpStatus.FORBIDDEN;
    }
    if (
      exception.statusCode === 409 ||
      exception.code === 'DUPLICATE_ERROR'
    ) {
      return HttpStatus.CONFLICT;
    }
    if (
      exception.statusCode === 429 ||
      exception.statusCode === 503 ||
      exception.code === 'NETWORK_ERROR' ||
      exception.code === 'XENDIT_KEY_MISSING'
    ) {
      return HttpStatus.SERVICE_UNAVAILABLE;
    }
    return HttpStatus.BAD_GATEWAY;
  }

  private resolveHttpErrorName(statusCode: number): string {
    switch (statusCode) {
      case HttpStatus.BAD_REQUEST:
        return 'Bad Request';
      case HttpStatus.FORBIDDEN:
        return 'Forbidden';
      case HttpStatus.CONFLICT:
        return 'Conflict';
      case HttpStatus.SERVICE_UNAVAILABLE:
        return 'Service Unavailable';
      default:
        return 'Bad Gateway';
    }
  }

  private sanitizeClientMessage(exception: PaymentProviderError): string {
    switch (exception.code) {
      case 'INVALID_PAYMENT_CHANNEL':
        return 'The selected payment channel is unavailable or not enabled on the payment gateway. Please select another payment method and try again.';
      case 'INVALID_RETURN_URL':
        return 'Payment gateway return URL configuration is invalid.';
      case 'DUPLICATE_ERROR':
        return 'Payment gateway reported a duplicate session or customer reference. Please try again.';
      case 'NON_TEST_KEY_REJECTED':
      case 'LIVE_MODE_DISABLED':
        return 'Payment gateway is restricted to Test Mode in this environment.';
      case 'XENDIT_KEY_MISSING':
        return 'Payment gateway credentials are not configured.';
      case 'NETWORK_ERROR':
        return 'Unable to reach the payment gateway right now. Please try again.';
      default:
        return 'Unable to process request with the payment gateway. Please try again.';
    }
  }
}
