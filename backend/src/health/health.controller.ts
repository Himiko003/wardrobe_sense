import { Controller, Get } from '@nestjs/common';
import {
    HealthCheck,
    HealthCheckService,
} from '@nestjs/terminus';

import { DatabaseHealthIndicator } from './database.health.js';
import { RedisHealthIndicator } from './redis.health.js';

@Controller('health')
export class HealthController {
    constructor(
        private readonly health: HealthCheckService,
        private readonly database: DatabaseHealthIndicator,
        private readonly redis: RedisHealthIndicator,
    ) { }

    @Get()
    liveness() {
        return {
            status: 'ok',
            service: 'wardrobe-sense-api',
            timestamp: new Date().toISOString(),
        };
    }

    @Get('ready')
    @HealthCheck()
    readiness() {
        return this.health.check([
            () => this.database.isHealthy('database'),
            () => this.redis.isHealthy('redis'),
        ]);
    }
}