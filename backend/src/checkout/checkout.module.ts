import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module.js';
import { DatabaseModule } from '../database/database.module.js';
import { CheckoutController } from './checkout.controller.js';
import { CheckoutService } from './checkout.service.js';
import { MockShippingProviderService } from './providers/mock-shipping-provider.service.js';
import { ShippingProviderRegistry } from './providers/shipping-provider.registry.js';
import { ShippingQuoteService } from './services/shipping-quote.service.js';

@Module({
  imports: [DatabaseModule, AuthModule],
  controllers: [CheckoutController],
  providers: [
    CheckoutService,
    ShippingQuoteService,
    MockShippingProviderService,
    ShippingProviderRegistry,
  ],
  exports: [
    CheckoutService,
    ShippingQuoteService,
    MockShippingProviderService,
    ShippingProviderRegistry,
  ],
})
export class CheckoutModule {}
