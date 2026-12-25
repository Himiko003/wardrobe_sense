import {
  Injectable,
  ServiceUnavailableException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import { PaymentProvider } from '../../generated/prisma/client.js';

import type { PaymentProviderAdapter } from './payment-provider.interface.js';
import { MockPaymentProviderService } from './mock-payment-provider.service.js';
import { XenditPaymentProviderService } from './xendit-payment-provider.service.js';

@Injectable()
export class PaymentProviderRegistry {
  constructor(
    private readonly configService: ConfigService,
    private readonly mockProvider: MockPaymentProviderService,
    private readonly xenditProvider: XenditPaymentProviderService,
  ) {}

  getDefaultProvider(): PaymentProvider {
    const configured = this.configService
      .get<string>('PAYMENT_PROVIDER')
      ?.trim()
      .toUpperCase();

    if (configured === PaymentProvider.XENDIT) {
      return PaymentProvider.XENDIT;
    }

    if (this.mockProvider.isProductionEnvironment()) {
      return PaymentProvider.XENDIT;
    }

    return PaymentProvider.MOCK;
  }

  getAdapter(provider?: PaymentProvider): PaymentProviderAdapter {
    const resolved = provider ?? this.getDefaultProvider();

    if (resolved === PaymentProvider.MOCK) {
      this.mockProvider.assertNonProduction();
      return this.mockProvider;
    }

    if (resolved === PaymentProvider.XENDIT) {
      return this.xenditProvider;
    }

    throw new ServiceUnavailableException(
      `Unsupported payment provider: ${String(resolved)}`,
    );
  }
}
