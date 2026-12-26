import { Injectable, Logger, OnModuleDestroy } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Redis } from 'ioredis';

@Injectable()
export class RedisService implements OnModuleDestroy {
    private readonly logger = new Logger(RedisService.name);
    private readonly client: Redis;

    constructor(configService: ConfigService) {
        const redisUrl = configService.getOrThrow<string>('REDIS_URL');

        this.client = new Redis(redisUrl, {
            lazyConnect: true,
            maxRetriesPerRequest: 1,
            enableOfflineQueue: false,
            connectTimeout: 10_000,
        });

        this.client.on('error', (error: unknown) => {
            const message =
                error instanceof Error ? error.message : String(error);
            this.logger.warn(`Redis client error: ${message}`);
        });
    }

    private async ensureConnected(): Promise<void> {
        const status = this.client.status;

        if (status === 'ready') {
            return;
        }

        if (status === 'wait') {
            await this.client.connect();
            return;
        }

        throw new Error(
            `Redis is not ready. Current status: ${status}`,
        );
    }

    async ping(): Promise<string> {
        await this.ensureConnected();

        return this.client.ping();
    }

    getClient(): Redis {
        return this.client;
    }

    async onModuleDestroy(): Promise<void> {
        const status = this.client.status;

        if (status === 'end' || status === 'wait') {
            return;
        }

        await this.client.quit();
    }
}