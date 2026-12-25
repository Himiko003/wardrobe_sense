import { ForbiddenException, Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as crypto from 'node:crypto';

import { PaymentProvider, PaymentStatus } from '../../generated/prisma/client.js';

import {
  PaymentProviderError,
  type CancelPaymentSessionRequest,
  type CreatePaymentSessionRequest,
  type NormalizedPaymentStatus,
  type NormalizedProviderEvent,
  type NormalizedProviderSession,
  type PaymentProviderAdapter,
} from './payment-provider.interface.js';

interface MockSessionRecord {
  providerSessionId: string;
  providerPaymentRef: string | null;
  referenceId: string;
  amount: number;
  currency: string;
  status: PaymentStatus;
  hostedUrl: string;
  expiresAt: Date;
  paymentMethod: string | null;
  paidAt: Date | null;
  failureReason: string | null;
  rawStatus: string;
}

@Injectable()
export class MockPaymentProviderService implements PaymentProviderAdapter {
  readonly provider = PaymentProvider.MOCK;
  readonly supportsCancellation = true;
  readonly supportsReferenceLookup = true;

  private readonly sessions = new Map<string, MockSessionRecord>();

  constructor(private readonly configService: ConfigService) {}

  isProductionEnvironment(): boolean {
    const appEnv = this.configService.get<string>('APP_ENV')?.trim().toLowerCase();
    const nodeEnv =
      this.configService.get<string>('NODE_ENV')?.trim().toLowerCase() ??
      process.env.NODE_ENV?.trim().toLowerCase();

    return appEnv === 'production' || nodeEnv === 'production';
  }

  assertNonProduction(): void {
    if (this.isProductionEnvironment()) {
      throw new ForbiddenException(
        'Mock payment provider is strictly disabled in production environments.',
      );
    }
  }

  async createSession(
    input: CreatePaymentSessionRequest,
  ): Promise<NormalizedProviderSession> {
    this.assertNonProduction();

    const deterministicHash = crypto
      .createHash('sha256')
      .update(`${input.referenceId}:${input.attemptNumber}:${input.orderId}`)
      .digest('hex')
      .slice(0, 16);

    const providerSessionId = `mock_sess_${deterministicHash}`;
    const hostedUrl = `https://mock-checkout.wardrobesense.local/sessions/${providerSessionId}`;

    const record: MockSessionRecord = {
      providerSessionId,
      providerPaymentRef: null,
      referenceId: input.referenceId,
      amount: input.amount,
      currency: input.currency,
      status: PaymentStatus.PENDING,
      hostedUrl,
      expiresAt: input.expiresAt,
      paymentMethod: null,
      paidAt: null,
      failureReason: null,
      rawStatus: 'ACTIVE',
    };

    this.sessions.set(providerSessionId, record);

    return {
      provider: PaymentProvider.MOCK,
      providerSessionId,
      providerPaymentRef: null,
      status: record.status,
      hostedUrl: record.hostedUrl,
      expiresAt: record.expiresAt,
      paymentMethod: null,
      rawStatus: record.rawStatus,
    };
  }

  async getSessionStatus(
    providerSessionId: string,
  ): Promise<NormalizedPaymentStatus> {
    this.assertNonProduction();

    const existing = this.sessions.get(providerSessionId);
    if (!existing) {
      return {
        provider: PaymentProvider.MOCK,
        providerSessionId,
        providerPaymentRef: null,
        status: PaymentStatus.PENDING,
        paymentMethod: null,
        paidAt: null,
        failureReason: null,
        rawStatus: 'ACTIVE',
      };
    }

    if (
      (existing.status === PaymentStatus.PENDING ||
        existing.status === PaymentStatus.PROCESSING) &&
      existing.expiresAt.getTime() <= Date.now()
    ) {
      existing.status = PaymentStatus.EXPIRED;
      existing.rawStatus = 'EXPIRED';
      existing.failureReason = 'Mock session expired';
    }

    return {
      provider: PaymentProvider.MOCK,
      providerSessionId: existing.providerSessionId,
      providerPaymentRef: existing.providerPaymentRef,
      status: existing.status,
      amount: existing.amount,
      currency: existing.currency,
      paymentMethod: existing.paymentMethod,
      paidAt: existing.paidAt,
      failureReason: existing.failureReason,
      rawStatus: existing.rawStatus,
    };
  }

  async findSessionByReference(
    referenceId: string,
  ): Promise<NormalizedProviderSession | null> {
    this.assertNonProduction();

    for (const session of this.sessions.values()) {
      if (session.referenceId === referenceId) {
        return {
          provider: PaymentProvider.MOCK,
          providerSessionId: session.providerSessionId,
          providerPaymentRef: session.providerPaymentRef,
          status: session.status,
          hostedUrl: session.hostedUrl,
          expiresAt: session.expiresAt,
          paymentMethod: session.paymentMethod,
          rawStatus: session.rawStatus,
        };
      }
    }
    return null;
  }

  async cancelSession(
    input: CancelPaymentSessionRequest,
  ): Promise<NormalizedPaymentStatus> {
    this.assertNonProduction();

    const existing = this.sessions.get(input.providerSessionId);
    if (existing) {
      if (existing.status === PaymentStatus.PAID) {
        throw new PaymentProviderError(
          PaymentProvider.MOCK,
          'SESSION_ALREADY_PAID',
          'Cannot cancel an already paid session.',
          false,
          409,
        );
      }

      existing.status = PaymentStatus.CANCELLED;
      existing.rawStatus = 'CANCELLED';
      existing.failureReason = input.reason ?? 'Cancelled';
    }

    return {
      provider: PaymentProvider.MOCK,
      providerSessionId: input.providerSessionId,
      providerPaymentRef: existing?.providerPaymentRef ?? null,
      status: PaymentStatus.CANCELLED,
      amount: existing?.amount ?? null,
      currency: existing?.currency ?? null,
      paymentMethod: existing?.paymentMethod ?? null,
      paidAt: null,
      failureReason: input.reason ?? 'Cancelled',
      rawStatus: 'CANCELLED',
    };
  }

  normalizeStatus(rawStatus: string): PaymentStatus {
    switch (rawStatus.trim().toUpperCase()) {
      case 'ACTIVE':
      case 'PENDING':
      case 'REQUIRES_ACTION':
        return PaymentStatus.PENDING;
      case 'PROCESSING':
      case 'AUTHORIZED':
        return PaymentStatus.PROCESSING;
      case 'COMPLETED':
      case 'SUCCEEDED':
      case 'CAPTURED':
      case 'PAID':
        return PaymentStatus.PAID;
      case 'FAILED':
      case 'DECLINED':
        return PaymentStatus.FAILED;
      case 'EXPIRED':
        return PaymentStatus.EXPIRED;
      case 'CANCELLED':
      case 'CANCELED':
      case 'VOIDED':
        return PaymentStatus.CANCELLED;
      default:
        throw new PaymentProviderError(
          PaymentProvider.MOCK,
          'UNKNOWN_PROVIDER_STATUS',
          `Unsupported provider status: ${rawStatus}`,
        );
    }
  }

  /**
   * Controlled non-production helper for automated tests to transition an in-memory mock session
   * and construct a deterministic normalized webhook event. Never exposed via HTTP endpoints.
   */
  setSessionOutcomeForTest(
    providerSessionId: string,
    status: PaymentStatus,
    options?: {
      paymentMethod?: string;
      failureReason?: string;
      paidAt?: Date;
      providerPaymentRef?: string;
      eventId?: string;
      amount?: number;
      currency?: string;
    },
  ): NormalizedProviderEvent {
    this.assertNonProduction();

    const existing = this.sessions.get(providerSessionId);
    const paidAt =
      status === PaymentStatus.PAID ? (options?.paidAt ?? new Date()) : null;
    const providerPaymentRef =
      options?.providerPaymentRef ??
      existing?.providerPaymentRef ??
      (status === PaymentStatus.PAID
        ? `mock_pay_${crypto.randomBytes(6).toString('hex')}`
        : null);

    if (existing) {
      existing.status = status;
      existing.rawStatus = status;
      existing.paymentMethod =
        options?.paymentMethod ?? existing.paymentMethod ?? 'MOCK_VA';
      existing.failureReason = options?.failureReason ?? null;
      existing.paidAt = paidAt;
      existing.providerPaymentRef = providerPaymentRef;
    }

    const eventId =
      options?.eventId ?? `mock_evt_${crypto.randomBytes(8).toString('hex')}`;
    const eventType = `mock.payment.${status.toLowerCase()}`;

    return {
      provider: PaymentProvider.MOCK,
      providerEventRef: eventId,
      idempotencyKey: `MOCK:${eventType}:${eventId}`,
      eventType,
      providerSessionId,
      providerPaymentRef,
      referenceId: existing?.referenceId ?? null,
      status,
      amount: options?.amount ?? existing?.amount ?? null,
      currency: options?.currency ?? existing?.currency ?? 'IDR',
      paymentMethod: options?.paymentMethod ?? 'MOCK_VA',
      paidAt,
      failureReason: options?.failureReason ?? null,
      sanitizedMetadata: {
        simulated: true,
        rawStatus: status,
      },
    };
  }
}
