import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import { PaymentProvider, PaymentStatus } from '../../generated/prisma/client.js';
import type { PaymentChannelGroup } from '../dto/create-payment.dto.js';

import {
  PaymentProviderError,
  type CancelPaymentSessionRequest,
  type CreatePaymentSessionRequest,
  type NormalizedPaymentStatus,
  type NormalizedProviderSession,
  type PaymentProviderAdapter,
} from './payment-provider.interface.js';

export interface XenditSessionApiResponse {
  payment_session_id: string;
  reference_id: string;
  status: string;
  amount: number;
  currency: string;
  country?: string;
  expires_at?: string;
  payment_link_url?: string;
  payment_id?: string | null;
  payment_request_id?: string | null;
  payment_method?: string | null;
  updated?: string;
  created?: string;
}

export type FetchLike = (
  input: string,
  init?: RequestInit,
) => Promise<Response>;

const CHANNEL_GROUP_MAP: Readonly<
  Record<Exclude<PaymentChannelGroup, 'ALL'>, readonly string[]>
> = {
  VA: [
    'BCA_VIRTUAL_ACCOUNT',
    'BNI_VIRTUAL_ACCOUNT',
    'BRI_VIRTUAL_ACCOUNT',
    'MANDIRI_VIRTUAL_ACCOUNT',
    'PERMATA_VIRTUAL_ACCOUNT',
  ],
  QRIS: ['QRIS'],
  EWALLET: ['OVO', 'DANA', 'SHOPEEPAY', 'LINKAJA'],
  CARD: ['CARDS'],
};

@Injectable()
export class XenditPaymentProviderService implements PaymentProviderAdapter {
  readonly provider = PaymentProvider.XENDIT;
  readonly supportsCancellation = true;
  readonly supportsReferenceLookup = false;

  private readonly logger = new Logger(XenditPaymentProviderService.name);
  private fetchImpl: FetchLike;
  private readonly customerIdCache = new Map<string, string>();

  constructor(private readonly configService: ConfigService) {
    this.fetchImpl = globalThis.fetch.bind(globalThis);
  }

  setFetchImpl(fetchFn: FetchLike): void {
    this.fetchImpl = fetchFn;
  }

  private getBaseUrl(): string {
    const raw =
      this.configService.get<string>('XENDIT_BASE_URL')?.trim() ||
      'https://api.xendit.co';
    return raw.replace(/\/+$/, '');
  }

  private getTestModeAuthHeader(): string {
    const mode = (
      this.configService.get<string>('XENDIT_MODE')?.trim() || 'test'
    ).toLowerCase();
    if (mode !== 'test') {
      throw new PaymentProviderError(
        PaymentProvider.XENDIT,
        'LIVE_MODE_DISABLED',
        'Xendit provider is restricted to Test Mode in Phase C.',
        false,
        403,
      );
    }

    const secretKey =
      this.configService.get<string>('XENDIT_SECRET_KEY')?.trim() || '';
    if (!secretKey) {
      throw new PaymentProviderError(
        PaymentProvider.XENDIT,
        'XENDIT_KEY_MISSING',
        'XENDIT_SECRET_KEY is not configured.',
        false,
        503,
      );
    }

    if (
      secretKey.startsWith('xnd_production_') ||
      !secretKey.startsWith('xnd_development_')
    ) {
      throw new PaymentProviderError(
        PaymentProvider.XENDIT,
        'NON_TEST_KEY_REJECTED',
        'Xendit provider requires a Test Mode secret key (xnd_development_*).',
        false,
        403,
      );
    }

    const encoded = Buffer.from(`${secretKey}:`, 'utf8').toString('base64');
    return `Basic ${encoded}`;
  }

  private mapAllowedChannels(
    channelGroup?: PaymentChannelGroup,
  ): string[] | undefined {
    if (!channelGroup || channelGroup === 'ALL') {
      return undefined;
    }
    return [...CHANNEL_GROUP_MAP[channelGroup]];
  }

  private validateHttpsReturnUrl(url: string, label: string): string {
    let parsed: URL;
    try {
      parsed = new URL(url);
    } catch {
      throw new PaymentProviderError(
        PaymentProvider.XENDIT,
        'INVALID_RETURN_URL',
        `${label} must be a valid HTTPS URL for Xendit Payment Sessions.`,
        false,
        400,
      );
    }

    if (parsed.protocol !== 'https:') {
      throw new PaymentProviderError(
        PaymentProvider.XENDIT,
        'INVALID_RETURN_URL',
        `${label} must use HTTPS (http:// and localhost URLs are rejected by Xendit POST /sessions).`,
        false,
        400,
      );
    }

    return parsed.toString();
  }

  async createSession(
    input: CreatePaymentSessionRequest,
  ): Promise<NormalizedProviderSession> {
    const allowedChannels = this.mapAllowedChannels(input.channelGroup);
    const rawSuccessReturnUrl =
      input.successReturnUrl ||
      this.configService.get<string>('XENDIT_SUCCESS_RETURN_URL')?.trim() ||
      'https://example.com/api/v1/payments/return/success';
    const rawCancelReturnUrl =
      input.cancelReturnUrl ||
      this.configService.get<string>('XENDIT_CANCEL_RETURN_URL')?.trim() ||
      this.configService.get<string>('XENDIT_FAILURE_RETURN_URL')?.trim() ||
      'https://example.com/api/v1/payments/return/cancel';

    const successReturnUrl = this.validateHttpsReturnUrl(
      rawSuccessReturnUrl,
      'XENDIT_SUCCESS_RETURN_URL',
    );
    const cancelReturnUrl = this.validateHttpsReturnUrl(
      rawCancelReturnUrl,
      'XENDIT_CANCEL_RETURN_URL',
    );

    const body: Record<string, unknown> = {
      reference_id: input.referenceId,
      session_type: 'PAY',
      mode: 'PAYMENT_LINK',
      amount: input.amount,
      currency: input.currency,
      country: 'ID',
      expires_at: input.expiresAt.toISOString(),
      description: `Wardrobe Sense Order ${input.orderNumber}`,
      success_return_url: successReturnUrl,
      cancel_return_url: cancelReturnUrl,
      metadata: {
        orderId: input.orderId,
        orderNumber: input.orderNumber,
        paymentId: input.paymentId,
        referenceId: input.referenceId,
        attemptNumber: String(input.attemptNumber),
      },
    };

    if (allowedChannels && allowedChannels.length > 0) {
      body.allowed_payment_channels = allowedChannels;
    }

    if (input.customer) {
      const cachedCustomerId = this.customerIdCache.get(input.customer.referenceId);
      if (cachedCustomerId) {
        body.customer_id = cachedCustomerId;
      } else {
        body.customer = {
          reference_id: input.customer.referenceId,
          type: 'INDIVIDUAL',
          email: input.customer.email,
          ...(input.customer.mobileNumber
            ? { mobile_number: input.customer.mobileNumber }
            : {}),
          individual_detail: {
            given_names: input.customer.givenNames || 'Wardrobe Sense',
            ...(input.customer.surname
              ? { surname: input.customer.surname }
              : {}),
          },
        };
      }
    }

    const idempotencyKey =
      input.idempotencyKey ||
      `ws-session-${input.orderId}-${input.attemptNumber}-${input.referenceId}`;

    let data: XenditSessionApiResponse;
    try {
      data = await this.requestJson<XenditSessionApiResponse>(
        'POST',
        '/sessions',
        body,
        { 'Idempotency-Key': idempotencyKey },
      );
    } catch (error) {
      if (
        input.customer &&
        body.customer !== undefined &&
        this.isDuplicateCustomerError(error)
      ) {
        const existingCustomerId = await this.lookupCustomerIdByReference(
          input.customer.referenceId,
        );
        if (existingCustomerId) {
          this.customerIdCache.set(
            input.customer.referenceId,
            existingCustomerId,
          );
          delete body.customer;
          body.customer_id = existingCustomerId;
          data = await this.requestJson<XenditSessionApiResponse>(
            'POST',
            '/sessions',
            body,
            { 'Idempotency-Key': `${idempotencyKey}-cust` },
          );
        } else {
          throw error;
        }
      } else {
        throw error;
      }
    }

    if (!data.payment_session_id || !data.payment_link_url) {
      throw new PaymentProviderError(
        PaymentProvider.XENDIT,
        'INVALID_SESSION_RESPONSE',
        'Xendit did not return payment_session_id and payment_link_url.',
        true,
        502,
      );
    }

    return {
      provider: PaymentProvider.XENDIT,
      providerSessionId: data.payment_session_id,
      providerPaymentRef: data.payment_id ?? null,
      status: this.normalizeStatus(data.status ?? 'ACTIVE'),
      hostedUrl: data.payment_link_url,
      expiresAt: data.expires_at ? new Date(data.expires_at) : input.expiresAt,
      paymentMethod: data.payment_method ?? null,
      rawStatus: data.status ?? 'ACTIVE',
    };
  }

  async getSessionStatus(
    providerSessionId: string,
  ): Promise<NormalizedPaymentStatus> {
    const data = await this.requestJson<XenditSessionApiResponse>(
      'GET',
      `/sessions/${encodeURIComponent(providerSessionId)}`,
    );

    let normalized: PaymentStatus = PaymentStatus.PENDING;
    let isUnknownStatus = false;
    try {
      normalized = this.normalizeStatus(data.status);
    } catch (error) {
      if (
        error instanceof PaymentProviderError &&
        error.code === 'UNKNOWN_PROVIDER_STATUS'
      ) {
        isUnknownStatus = true;
        this.logger.warn(
          `Unknown Xendit session status "${data.status}" for ${providerSessionId}; preserving local state for reconciliation.`,
        );
      } else {
        throw error;
      }
    }

    let paymentMethod = data.payment_method ?? null;
    if (
      !isUnknownStatus &&
      normalized === PaymentStatus.PAID &&
      !paymentMethod &&
      data.payment_request_id
    ) {
      paymentMethod = await this.lookupPaymentRequestChannelCode(
        data.payment_request_id,
      );
    }

    return {
      provider: PaymentProvider.XENDIT,
      providerSessionId: data.payment_session_id || providerSessionId,
      providerPaymentRef: data.payment_id ?? null,
      status: normalized,
      amount:
        typeof data.amount === 'number' && Number.isFinite(data.amount)
          ? data.amount
          : null,
      currency:
        typeof data.currency === 'string' && data.currency.trim().length > 0
          ? data.currency.trim().toUpperCase()
          : null,
      isUnknownStatus,
      paymentMethod,
      paidAt:
        !isUnknownStatus && normalized === PaymentStatus.PAID && data.updated
          ? new Date(data.updated)
          : null,
      failureReason: null,
      rawStatus: data.status,
    };
  }

  private isDuplicateCustomerError(error: unknown): boolean {
    return (
      error instanceof PaymentProviderError &&
      error.code === 'DUPLICATE_ERROR' &&
      /customer/i.test(error.message)
    );
  }

  private async lookupCustomerIdByReference(
    referenceId: string,
  ): Promise<string | null> {
    try {
      const result = await this.requestJson<{
        data?: Array<{ id?: string }>;
      }>('GET', `/customers?reference_id=${encodeURIComponent(referenceId)}`);
      const id = result.data?.[0]?.id;
      return typeof id === 'string' && id.trim().length > 0 ? id.trim() : null;
    } catch {
      return null;
    }
  }

  private async lookupPaymentRequestChannelCode(
    paymentRequestId: string,
  ): Promise<string | null> {
    try {
      const result = await this.requestJson<{ channel_code?: string }>(
        'GET',
        `/v3/payment_requests/${encodeURIComponent(paymentRequestId)}`,
        undefined,
        { 'api-version': '2024-11-11' },
      );
      return typeof result.channel_code === 'string' &&
        result.channel_code.trim().length > 0
        ? result.channel_code.trim()
        : null;
    } catch {
      return null;
    }
  }

  async cancelSession(
    input: CancelPaymentSessionRequest,
  ): Promise<NormalizedPaymentStatus> {
    const data = await this.requestJson<XenditSessionApiResponse>(
      'POST',
      `/sessions/${encodeURIComponent(input.providerSessionId)}/cancel`,
      {},
      { 'Idempotency-Key': `ws-cancel-${input.referenceId}` },
    );

    return {
      provider: PaymentProvider.XENDIT,
      providerSessionId: data.payment_session_id || input.providerSessionId,
      providerPaymentRef: data.payment_id ?? null,
      status: this.normalizeStatus(data.status || 'CANCELLED'),
      amount:
        typeof data.amount === 'number' && Number.isFinite(data.amount)
          ? data.amount
          : null,
      currency:
        typeof data.currency === 'string' && data.currency.trim().length > 0
          ? data.currency.trim().toUpperCase()
          : null,
      paymentMethod: data.payment_method ?? null,
      paidAt: null,
      failureReason: input.reason ?? 'Session cancelled',
      rawStatus: data.status || 'CANCELLED',
    };
  }

  normalizeStatus(rawStatus: string): PaymentStatus {
    switch (rawStatus.trim().toUpperCase()) {
      case 'ACTIVE':
      case 'PENDING':
      case 'REQUIRES_ACTION':
        return PaymentStatus.PENDING;
      case 'AUTHORIZED':
      case 'PROCESSING':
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
          PaymentProvider.XENDIT,
          'UNKNOWN_PROVIDER_STATUS',
          `Unsupported Xendit session status: ${rawStatus}`,
          false,
        );
    }
  }

  private async requestJson<T>(
    method: 'GET' | 'POST',
    endpoint: string,
    body?: Record<string, unknown>,
    extraHeaders?: Record<string, string>,
  ): Promise<T> {
    const authHeader = this.getTestModeAuthHeader();
    const url = `${this.getBaseUrl()}${endpoint}`;
    const headers: Record<string, string> = {
      Authorization: authHeader,
      Accept: 'application/json',
      ...(body !== undefined ? { 'Content-Type': 'application/json' } : {}),
      ...extraHeaders,
    };

    let response: Response;
    try {
      response = await this.fetchImpl(url, {
        method,
        headers,
        body: body !== undefined ? JSON.stringify(body) : undefined,
        signal: AbortSignal.timeout(15000),
      });
    } catch (error) {
      const msg = error instanceof Error ? error.message : 'Network error';
      this.logger.warn(`Xendit API request failed (${method} ${endpoint}): ${msg}`);
      throw new PaymentProviderError(
        PaymentProvider.XENDIT,
        'NETWORK_ERROR',
        `Xendit API request failed: ${msg}`,
        true,
        503,
      );
    }

    const rawText = await response.text();
    let parsed: Record<string, unknown> | null = null;
    if (rawText) {
      try {
        parsed = JSON.parse(rawText) as Record<string, unknown>;
      } catch {
        parsed = null;
      }
    }

    if (!response.ok) {
      const errorCode =
        typeof parsed?.error_code === 'string'
          ? parsed.error_code
          : `HTTP_${response.status}`;
      const errorMsg =
        typeof parsed?.message === 'string'
          ? parsed.message
          : `Xendit API error HTTP ${response.status}`;
      const retryable = response.status === 429 || response.status >= 500;

      this.logger.warn(
        `Xendit API error (${method} ${endpoint}): status=${response.status}, code=${errorCode}`,
      );

      throw new PaymentProviderError(
        PaymentProvider.XENDIT,
        errorCode,
        errorMsg,
        retryable,
        response.status,
      );
    }

    if (!parsed) {
      throw new PaymentProviderError(
        PaymentProvider.XENDIT,
        'EMPTY_RESPONSE',
        'Xendit API returned an invalid or empty JSON response.',
        true,
        502,
      );
    }

    return parsed as unknown as T;
  }
}
