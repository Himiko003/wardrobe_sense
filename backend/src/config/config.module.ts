import { Global, Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';

export const DEFAULT_GEMINI_MODEL = 'gemini-3.5-flash-lite';
export const DEFAULT_GEMINI_TIMEOUT_MS = 15_000;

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

    const rawProvider = config['PAYMENT_PROVIDER'];
    const paymentProvider =
        typeof rawProvider === 'string' && rawProvider.trim().length > 0
            ? rawProvider.trim().toUpperCase()
            : 'MOCK';
    if (paymentProvider !== 'MOCK' && paymentProvider !== 'XENDIT') {
        throw new Error('PAYMENT_PROVIDER must be either MOCK or XENDIT.');
    }

    const rawXenditMode = config['XENDIT_MODE'];
    const xenditMode =
        typeof rawXenditMode === 'string' && rawXenditMode.trim().length > 0
            ? rawXenditMode.trim().toLowerCase()
            : 'test';
    if (xenditMode !== 'test') {
        throw new Error('XENDIT_MODE must remain "test" for Test Mode exclusivity.');
    }

    const xenditSecret = typeof config['XENDIT_SECRET_KEY'] === 'string'
        ? config['XENDIT_SECRET_KEY'].trim()
        : '';
    if (xenditSecret.length > 0 && !xenditSecret.startsWith('xnd_development_')) {
        throw new Error(
            'XENDIT_SECRET_KEY must be a Xendit Test Mode key (starting with xnd_development_). Live keys are blocked.',
        );
    }

    const rawGeminiModel = config['GEMINI_MODEL'];
    const geminiModel =
        typeof rawGeminiModel === 'string' && rawGeminiModel.trim().length > 0
            ? rawGeminiModel.trim()
            : DEFAULT_GEMINI_MODEL;

    const rawGeminiTimeout = config['GEMINI_TIMEOUT_MS'];
    const geminiTimeoutMs =
        typeof rawGeminiTimeout === 'number'
            ? rawGeminiTimeout
            : typeof rawGeminiTimeout === 'string' &&
                rawGeminiTimeout.trim().length > 0
              ? Number(rawGeminiTimeout.trim())
              : DEFAULT_GEMINI_TIMEOUT_MS;
    if (
        !Number.isInteger(geminiTimeoutMs) ||
        geminiTimeoutMs < 1000 ||
        geminiTimeoutMs > 120_000
    ) {
        throw new Error(
            'GEMINI_TIMEOUT_MS must be an integer between 1000 and 120000.',
        );
    }

    return {
        ...config,
        PORT: port,
        PAYMENT_PROVIDER: paymentProvider,
        XENDIT_MODE: xenditMode,
        GEMINI_MODEL: geminiModel,
        GEMINI_TIMEOUT_MS: geminiTimeoutMs,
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