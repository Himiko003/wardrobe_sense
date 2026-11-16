import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { AuthModule } from '../auth/auth.module.js';
import { DatabaseModule } from '../database/database.module.js';
import { RecommendationsModule } from '../recommendations/recommendations.module.js';
import { GeminiClientService } from './gemini-client.service.js';
import { ClothingAnalyzerService } from './clothing-analyzer.service.js';
import { StylistChatService } from './stylist-chat.service.js';
import { AiController } from './ai.controller.js';

@Module({
  imports: [ConfigModule, DatabaseModule, RecommendationsModule, AuthModule],
  controllers: [AiController],
  providers: [
    GeminiClientService,
    ClothingAnalyzerService,
    StylistChatService,
  ],
  exports: [
    GeminiClientService,
    ClothingAnalyzerService,
    StylistChatService,
  ],
})
export class AiModule {}

