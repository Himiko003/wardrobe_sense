import { BadRequestException, Injectable, Optional } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import { MockShippingProviderService } from './mock-shipping-provider.service.js';
import type { ShippingProviderAdapter } from './shipping-provider.interface.js';

@Injectable()
export class ShippingProviderRegistry {
  constructor(
    @Optional() private readonly configService: ConfigService | undefined,
    private readonly mockProvider: MockShippingProviderService,
  ) {}

  getActiveProviderCode(): string {
    const raw =
      this.configService?.get<string>('SHIPPING_PROVIDER')?.trim() ||
      process.env.SHIPPING_PROVIDER?.trim() ||
      'MOCK';
    return raw.toUpperCase();
  }

  getAdapter(providerCode?: string): ShippingProviderAdapter {
    const resolved = (providerCode ?? this.getActiveProviderCode())
      .trim()
      .toUpperCase();

    if (resolved === 'MOCK') {
      return this.mockProvider;
    }

    throw new BadRequestException(
      `Unsupported SHIPPING_PROVIDER "${resolved}". Only MOCK is enabled in this build.`,
    );
  }
}
