import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module.js';
import { DatabaseModule } from '../database/database.module.js';
import { CheckoutController } from './checkout.controller.js';
import { CheckoutService } from './checkout.service.js';
import { ShippingQuoteService } from './services/shipping-quote.service.js';

@Module({
  imports: [DatabaseModule, AuthModule],
  controllers: [CheckoutController],
  providers: [CheckoutService, ShippingQuoteService],
  exports: [CheckoutService, ShippingQuoteService],
})
export class CheckoutModule {}

