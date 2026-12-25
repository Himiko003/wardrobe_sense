import { IsIn, IsOptional, IsString, MaxLength, MinLength } from 'class-validator';

export const PAYMENT_CHANNEL_GROUPS = [
  'ALL',
  'VA',
  'QRIS',
  'EWALLET',
  'CARD',
] as const;

export type PaymentChannelGroup = (typeof PAYMENT_CHANNEL_GROUPS)[number];

export class CreatePaymentDto {
  @IsOptional()
  @IsIn(PAYMENT_CHANNEL_GROUPS)
  channelGroup?: PaymentChannelGroup;

  @IsOptional()
  @IsString()
  @MinLength(1)
  @MaxLength(120)
  idempotencyKey?: string;
}
