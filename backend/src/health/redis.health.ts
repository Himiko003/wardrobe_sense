import { Injectable } from '@nestjs/common';
import { HealthIndicatorService } from '@nestjs/terminus';

import { RedisService } from '../redis/redis.service.js';

@Injectable()
export class RedisHealthIndicator {
    constructor(
        private readonly healthIndicatorService: HealthIndicatorService,
        private readonly redis: RedisService,
    ) { }

    isHealthy(key: string) {
        return this.healthIndicatorService
            .check(key)
            .attempt(async () => {
                const response = await this.redis.ping();

                if (response !== 'PONG') {
                    throw new Error(`Unexpected Redis response: ${response}`);
                }

                return {
                    redis: 'ready',
                };
            })
            .withTimeout(5000);
    }
}