import { Module } from '@nestjs/common';
import { DatabaseModule } from '../database/database.module.js';
import { AuthModule } from '../auth/auth.module.js';
import { RecommendationsModule } from '../recommendations/recommendations.module.js';
import { StorageModule } from '../storage/storage.module.js';
import { CatalogService } from './catalog.service.js';
import { CatalogController } from './catalog.controller.js';
import { ProductCompatibilityEngine } from './engine/product-compatibility.engine.js';

@Module({
  imports: [DatabaseModule, AuthModule, RecommendationsModule, StorageModule],
  controllers: [CatalogController],
  providers: [CatalogService, ProductCompatibilityEngine],
  exports: [CatalogService, ProductCompatibilityEngine],
})
export class CatalogModule {}

