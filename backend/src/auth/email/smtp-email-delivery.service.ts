import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { randomUUID } from 'node:crypto';
import * as net from 'node:net';

import type {
  EmailDeliveryAdapter,
  EmailDeliveryResult,
  EmailMessage,
} from './email-delivery.interface.js';

@Injectable()
export class SmtpEmailDeliveryService implements EmailDeliveryAdapter {
  readonly provider = 'SMTP' as const;

  constructor(private readonly configService: ConfigService) {}

  async send(message: EmailMessage): Promise<EmailDeliveryResult> {
    const host =
      this.configService.get<string>('SMTP_HOST')?.trim() || '127.0.0.1';
    const portRaw = this.configService.get<string>('SMTP_PORT')?.trim() || '1025';
    const port = Number(portRaw);
    const from =
      this.configService.get<string>('EMAIL_FROM')?.trim() ||
      'no-reply@wardrobesense.local';

    if (!Number.isInteger(port) || port <= 0 || port > 65535) {
      throw new Error('Invalid SMTP_PORT configuration.');
    }

    const messageId = `<${randomUUID()}@wardrobesense.local>`;
    const rawEmail = [
      `From: ${from}`,
      `To: ${message.to}`,
      `Subject: ${message.subject}`,
      `Message-ID: ${messageId}`,
      'MIME-Version: 1.0',
      'Content-Type: text/plain; charset=utf-8',
      '',
      message.text,
      '.',
    ].join('\r\n');

    await this.sendSmtpTransaction(host, port, from, message.to, rawEmail);

    return {
      provider: this.provider,
      messageId,
      accepted: true,
    };
  }

  private sendSmtpTransaction(
    host: string,
    port: number,
    from: string,
    to: string,
    dataBlock: string,
  ): Promise<void> {
    return new Promise((resolve, reject) => {
      const socket = net.createConnection({ host, port });
      socket.setTimeout(5000);

      let step = 0;
      let buffer = '';
      let settled = false;

      const finish = (err?: Error) => {
        if (settled) {
          return;
        }
        settled = true;
        socket.destroy();
        if (err) {
          reject(err);
        } else {
          resolve();
        }
      };

      const commands = [
        `EHLO localhost\r\n`,
        `MAIL FROM:<${from}>\r\n`,
        `RCPT TO:<${to}>\r\n`,
        `DATA\r\n`,
        `${dataBlock}\r\n`,
        `QUIT\r\n`,
      ];

      const expectedCodes = ['220', '250', '250', '250', '354', '250', '221'];

      socket.on('timeout', () => finish(new Error('SMTP connection timed out.')));
      socket.on('error', (err) => finish(err));

      socket.on('data', (chunk) => {
        buffer += chunk.toString('utf8');
        const lines = buffer.split('\r\n');
        buffer = lines.pop() ?? '';

        for (const line of lines) {
          if (!line) continue;
          // Multi-line SMTP response continues when char 3 is '-'
          if (line.length >= 4 && line[3] === '-') {
            continue;
          }
          const code = line.slice(0, 3);
          const expected = expectedCodes[step];
          if (code !== expected) {
            finish(new Error(`SMTP error at step ${step}: ${code}`));
            return;
          }

          if (step < commands.length) {
            socket.write(commands[step]);
            step += 1;
          } else {
            finish();
            return;
          }
        }
      });
    });
  }
}
