import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import type { EmailDeliveryAdapter } from './email-delivery.interface.js';
import { MockEmailDeliveryService } from './mock-email-delivery.service.js';
import { SmtpEmailDeliveryService } from './smtp-email-delivery.service.js';

@Injectable()
export class EmailDeliveryRegistry {
  constructor(
    private readonly configService: ConfigService,
    private readonly mockEmailDelivery: MockEmailDeliveryService,
    private readonly smtpEmailDelivery: SmtpEmailDeliveryService,
  ) {}

  getAdapter(): EmailDeliveryAdapter {
    const provider =
      this.configService.get<string>('EMAIL_PROVIDER')?.trim().toUpperCase() ||
      'MOCK';

    if (provider === 'MOCK') {
      return this.mockEmailDelivery;
    }

    if (provider === 'SMTP') {
      return this.smtpEmailDelivery;
    }

    throw new Error(`Unsupported EMAIL_PROVIDER: ${provider}`);
  }
}
