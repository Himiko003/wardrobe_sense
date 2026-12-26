import { Module } from '@nestjs/common';

import { AuthModule } from './auth/auth.module.js';
import { AppConfigModule } from './config/config.module.js';
import { DatabaseModule } from './database/database.module.js';
import { HealthModule } from './health/health.module.js';
import { OutfitsModule } from './outfits/outfits.module.js';
import { RecommendationsModule } from './recommendations/recommendations.module.js';
import { RedisModule } from './redis/redis.module.js';
import { StorageModule } from './storage/storage.module.js';
import { UsersModule } from './users/users.module.js';
import { WardrobeModule } from './wardrobe/wardrobe.module.js';
import { AiModule } from './ai/ai.module.js';
import { CatalogModule } from './catalog/catalog.module.js';
import { WishlistModule } from './wishlist/wishlist.module.js';
import { AddressesModule } from './addresses/addresses.module.js';
import { CartModule } from './cart/cart.module.js';
import { CheckoutModule } from './checkout/checkout.module.js';
import { OrdersModule } from './orders/orders.module.js';
import { PaymentsModule } from './payments/payments.module.js';
import { RegionsModule } from './regions/regions.module.js';
import { AdminModule } from './admin/admin.module.js';

@Module({
  imports: [
    AppConfigModule,
    AuthModule,
    DatabaseModule,
    RedisModule,
    HealthModule,
    RecommendationsModule,
    OutfitsModule,
    StorageModule,
    UsersModule,
    WardrobeModule,
    AiModule,
    CatalogModule,
    WishlistModule,
    AddressesModule,
    CartModule,
    CheckoutModule,
    OrdersModule,
    PaymentsModule,
    RegionsModule,
    AdminModule,
  ],
})
export class AppModule {}