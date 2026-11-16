import { Global, Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';

function validateEnvironment(
    config: Record<string, unknown>,
): Record<string, unknown> {
    const required = [
        'APP_ENV',
        'DATABASE_URL',
        'REDIS_URL',
    ] as const;

    for (const key of required) {
        const value = config[key];

        if (typeof value !== 'string' || value.trim().length === 0) {
            throw new Error(`Missing required environment variable: ${key}`);
        }
    }

    const port = Number(config['PORT'] ?? 3000);

    if (!Number.isInteger(port) || port < 1 || port > 65535) {
        throw new Error('PORT must be a valid TCP port.');
    }

    return {
        ...config,
        PORT: port,
    };
}

@Global()
@Module({
    imports: [
        ConfigModule.forRoot({
            isGlobal: true,
            cache: true,
            validate: validateEnvironment,
        }),
    ],
})
export class AppConfigModule { }