import { IsIn, IsOptional, IsString, MaxLength, MinLength } from 'class-validator';

import {
  PAYMENT_CHANNEL_GROUPS,
  type PaymentChannelGroup,
} from './create-payment.dto.js';

export class RetryPaymentDto {
  @IsOptional()
  @IsIn(PAYMENT_CHANNEL_GROUPS)
  channelGroup?: PaymentChannelGroup;

  @IsOptional()
  @IsString()
  @MinLength(1)
  @MaxLength(120)
  idempotencyKey?: string;
}
