import { Module } from '@nestjs/common';

import { AuthModule } from '../auth/auth.module.js';
import { DatabaseModule } from '../database/database.module.js';
import { RedisModule } from '../redis/redis.module.js';

import { XenditWebhookGuard } from './guards/xendit-webhook.guard.js';
import { PaymentLifecycleService } from './payment-lifecycle.service.js';
import { PaymentRepository } from './payment.repository.js';
import { PaymentsController } from './payments.controller.js';
import { PaymentsService } from './payments.service.js';
import { MockPaymentProviderService } from './providers/mock-payment-provider.service.js';
import { PaymentProviderRegistry } from './providers/payment-provider.registry.js';
import { XenditPaymentProviderService } from './providers/xendit-payment-provider.service.js';
import { XenditWebhookMapper } from './xendit-webhook.mapper.js';

@Module({
  imports: [DatabaseModule, AuthModule, RedisModule],
  controllers: [PaymentsController],
  providers: [
    PaymentRepository,
    PaymentLifecycleService,
    MockPaymentProviderService,
    XenditPaymentProviderService,
    PaymentProviderRegistry,
    XenditWebhookGuard,
    XenditWebhookMapper,
    PaymentsService,
  ],
  exports: [
    PaymentsService,
    PaymentLifecycleService,
    PaymentRepository,
    MockPaymentProviderService,
    XenditPaymentProviderService,
    PaymentProviderRegistry,
    XenditWebhookMapper,
  ],
})
export class PaymentsModule {}
