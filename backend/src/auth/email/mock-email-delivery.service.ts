import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { randomUUID } from 'node:crypto';

import type {
  EmailDeliveryAdapter,
  EmailDeliveryResult,
  EmailMessage,
} from './email-delivery.interface.js';

export interface RecordedMockEmail {
  messageId: string;
  to: string;
  subject: string;
  text: string;
  html?: string;
  sentAt: Date;
}

@Injectable()
export class MockEmailDeliveryService implements EmailDeliveryAdapter {
  readonly provider = 'MOCK' as const;
  private readonly maxRecorded = 50;
  private readonly recorded: RecordedMockEmail[] = [];

  constructor(private readonly configService: ConfigService) {}

  async send(message: EmailMessage): Promise<EmailDeliveryResult> {
    const messageId = `mock-email-${randomUUID()}`;
    const appEnv =
      this.configService.get<string>('APP_ENV')?.trim().toLowerCase() ??
      'development';

    // Never retain raw token-bearing emails in production memory.
    if (appEnv !== 'production') {
      this.recorded.push({
        messageId,
        to: message.to,
        subject: message.subject,
        text: message.text,
        html: message.html,
        sentAt: new Date(),
      });

      if (this.recorded.length > this.maxRecorded) {
        this.recorded.shift();
      }
    }

    return {
      provider: this.provider,
      messageId,
      accepted: true,
    };
  }

  getSentMessagesForTest(): readonly RecordedMockEmail[] {
    const appEnv =
      this.configService.get<string>('APP_ENV')?.trim().toLowerCase() ??
      'development';
    if (appEnv === 'production') {
      return [];
    }
    return [...this.recorded];
  }

  clearSentMessagesForTest(): void {
    this.recorded.length = 0;
  }
}
