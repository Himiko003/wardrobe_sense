import { PaymentProvider, PaymentStatus } from '../../generated/prisma/client.js';

import type { PaymentChannelGroup } from '../dto/create-payment.dto.js';

export interface PaymentCustomerInfo {
  referenceId: string;
  email: string;
  givenNames?: string | null;
  surname?: string | null;
  mobileNumber?: string | null;
}

export interface CreatePaymentSessionRequest {
  paymentId: string;
  orderId: string;
  orderNumber: string;
  referenceId: string;
  amount: number;
  currency: string;
  attemptNumber: number;
  channelGroup?: PaymentChannelGroup;
  expiresAt: Date;
  idempotencyKey?: string;
  customer?: PaymentCustomerInfo;
  successReturnUrl?: string;
  cancelReturnUrl?: string;
}

export interface NormalizedProviderSession {
  provider: PaymentProvider;
  providerSessionId: string;
  providerPaymentRef: string | null;
  status: PaymentStatus;
  hostedUrl: string;
  expiresAt: Date;
  paymentMethod: string | null;
  rawStatus: string;
}

export interface NormalizedPaymentStatus {
  provider: PaymentProvider;
  providerSessionId: string;
  providerPaymentRef: string | null;
  status: PaymentStatus;
  amount?: number | null;
  currency?: string | null;
  isUnknownStatus?: boolean;
  paymentMethod: string | null;
  paidAt: Date | null;
  failureReason: string | null;
  rawStatus: string;
}

export interface CancelPaymentSessionRequest {
  providerSessionId: string;
  referenceId: string;
  reason?: string;
}

export interface NormalizedProviderEvent {
  provider: PaymentProvider;
  providerEventRef: string;
  idempotencyKey: string;
  eventType: string;
  internalPaymentId?: string | null;
  providerSessionId?: string | null;
  providerPaymentRef?: string | null;
  referenceId?: string | null;
  businessId?: string | null;
  status: PaymentStatus;
  amount?: number | null;
  currency?: string | null;
  paymentMethod?: string | null;
  paidAt?: Date | null;
  failureReason?: string | null;
  sanitizedMetadata?: Record<string, unknown>;
}

export class PaymentProviderError extends Error {
  constructor(
    public readonly provider: PaymentProvider,
    public readonly code: string,
    message: string,
    public readonly retryable = false,
    public readonly statusCode?: number,
  ) {
    super(message);
    this.name = 'PaymentProviderError';
  }
}

export interface PaymentProviderAdapter {
  readonly provider: PaymentProvider;
  readonly supportsCancellation: boolean;
  readonly supportsReferenceLookup?: boolean;
  createSession(
    input: CreatePaymentSessionRequest,
  ): Promise<NormalizedProviderSession>;
  getSessionStatus(
    providerSessionId: string,
  ): Promise<NormalizedPaymentStatus>;
  findSessionByReference?(
    referenceId: string,
  ): Promise<NormalizedProviderSession | null>;
  cancelSession?(
    input: CancelPaymentSessionRequest,
  ): Promise<NormalizedPaymentStatus>;
  normalizeStatus(rawStatus: string): PaymentStatus;
}
