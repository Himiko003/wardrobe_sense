import { type ExecutionContext, UnauthorizedException } from '@nestjs/common';
import type { ConfigService } from '@nestjs/config';
import { describe, expect, it } from '@jest/globals';

import { XenditWebhookGuard } from './xendit-webhook.guard.js';

function makeContext(headers: Record<string, string | undefined>): ExecutionContext {
  return {
    switchToHttp: () => ({
      getRequest: () => ({ headers }),
    }),
  } as unknown as ExecutionContext;
}

describe('XenditWebhookGuard', () => {
  it('accepts matching x-callback-token using constant-time digest verification', () => {
    const guard = new XenditWebhookGuard({
      get: (k: string) => (k === 'XENDIT_CALLBACK_TOKEN' ? 'test-cb-token-123' : undefined),
    } as unknown as ConfigService);

    expect(guard.canActivate(makeContext({ 'x-callback-token': 'test-cb-token-123' }))).toBe(true);
  });

  it('rejects missing, empty, or mismatched callback tokens with 401', () => {
    const guard = new XenditWebhookGuard({
      get: (k: string) => (k === 'XENDIT_CALLBACK_TOKEN' ? 'test-cb-token-123' : undefined),
    } as unknown as ConfigService);

    expect(() => guard.canActivate(makeContext({}))).toThrow(UnauthorizedException);
    expect(() =>
      guard.canActivate(makeContext({ 'x-callback-token': 'wrong-token' })),
    ).toThrow(UnauthorizedException);
  });

  it('fails closed when XENDIT_CALLBACK_TOKEN is unconfigured', () => {
    const guard = new XenditWebhookGuard({
      get: () => '',
    } as unknown as ConfigService);

    expect(() =>
      guard.canActivate(makeContext({ 'x-callback-token': 'anything' })),
    ).toThrow(UnauthorizedException);
  });
});
