export interface EmailMessage {
  to: string;
  subject: string;
  text: string;
  html?: string;
}

export interface EmailDeliveryResult {
  provider: 'MOCK' | 'SMTP';
  messageId: string;
  accepted: boolean;
}

export interface EmailDeliveryAdapter {
  readonly provider: 'MOCK' | 'SMTP';
  send(message: EmailMessage): Promise<EmailDeliveryResult>;
}
