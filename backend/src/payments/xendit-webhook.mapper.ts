import { BadRequestException, Injectable } from '@nestjs/common';
import * as crypto from 'node:crypto';

import { PaymentProvider, PaymentStatus } from '../generated/prisma/client.js';

import type { NormalizedProviderEvent } from './providers/payment-provider.interface.js';

function asString(value: unknown): string | null {
  return typeof value === 'string' && value.trim().length > 0
    ? value.trim()
    : null;
}

function asNumber(value: unknown): number | null {
  if (typeof value === 'number' && Number.isFinite(value)) {
    return value;
  }
  if (typeof value === 'string' && value.trim().length > 0) {
    const parsed = Number(value);
    return Number.isFinite(parsed) ? parsed : null;
  }
  return null;
}

function asRecord(value: unknown): Record<string, unknown> | null {
  return typeof value === 'object' && value !== null && !Array.isArray(value)
    ? (value as Record<string, unknown>)
    : null;
}

@Injectable()
export class XenditWebhookMapper {
  normalize(rawPayload: unknown): NormalizedProviderEvent {
    const payload = asRecord(rawPayload);
    if (!payload) {
      throw new BadRequestException('Invalid webhook payload object.');
    }

    const eventType = asString(payload.event);
    const data = asRecord(payload.data);

    if (!eventType || !data) {
      throw new BadRequestException(
        'Webhook payload must include "event" and "data".',
      );
    }

    const status = this.mapEventAndStatus(eventType, asString(data.status));

    const providerSessionId = asString(data.payment_session_id);
    const captures = Array.isArray(data.captures) ? data.captures : [];
    const firstCapture = captures.length > 0 ? asRecord(captures[0]) : null;
    const captureId =
      asString(data.capture_id) ?? asString(firstCapture?.capture_id);
    const paymentId = asString(data.payment_id);
    const providerPaymentRef = paymentId ?? captureId;
    const internalPaymentId = asString(asRecord(data.metadata)?.paymentId);
    const referenceId =
      asString(data.reference_id) ??
      asString(asRecord(data.metadata)?.referenceId);
    const businessId =
      asString(payload.business_id) ?? asString(data.business_id);

    const amount =
      asNumber(data.amount) ??
      asNumber(firstCapture?.capture_amount) ??
      asNumber(data.request_amount);

    const rawEventId =
      asString(payload.id) ??
      asString(data.id) ??
      captureId ??
      paymentId ??
      providerSessionId ??
      referenceId;

    const createdAtStr = asString(payload.created) ?? asString(data.updated);
    const fallbackDigest = crypto
      .createHash('sha256')
      .update(
        JSON.stringify({
          eventType,
          providerSessionId,
          providerPaymentRef,
          referenceId,
          status: asString(data.status),
          createdAtStr,
        }),
      )
      .digest('hex')
      .slice(0, 16);

    const providerEventRef = rawEventId ?? `evt_${fallbackDigest}`;
    const idempotencyKey =
      createdAtStr && rawEventId
        ? `XENDIT:${eventType}:${rawEventId}:${createdAtStr}`
        : `XENDIT:${eventType}:${providerEventRef}`;

    const paymentMethod =
      asString(data.payment_method) ??
      asString(data.channel_code) ??
      asString(asRecord(data.payment_method)?.type);

    const failureReason =
      asString(data.failure_reason) ??
      asString(data.failure_code) ??
      (status === PaymentStatus.FAILED ? 'Payment failed at provider' : null);

    const paidAt =
      status === PaymentStatus.PAID
        ? new Date(createdAtStr ?? Date.now())
        : null;

    return {
      provider: PaymentProvider.XENDIT,
      providerEventRef,
      idempotencyKey,
      eventType,
      internalPaymentId,
      providerSessionId,
      providerPaymentRef,
      referenceId,
      businessId,
      status,
      amount,
      currency: asString(data.currency),
      paymentMethod,
      paidAt:
        status === PaymentStatus.PAID
          ? paidAt && !Number.isNaN(paidAt.getTime())
            ? paidAt
            : new Date()
          : null,
      failureReason,
      sanitizedMetadata: {
        eventType,
        rawStatus: asString(data.status),
        country: asString(data.country),
        sessionType: asString(data.session_type),
        businessId: asString(payload.business_id),
        created: createdAtStr,
      },
    };
  }

  private mapEventAndStatus(
    eventType: string,
    rawStatus: string | null,
  ): PaymentStatus {
    const normalizedEvent = eventType.trim().toLowerCase();
    const upperStatus = rawStatus?.trim().toUpperCase();

    if (
      normalizedEvent === 'payment_session.completed' ||
      normalizedEvent === 'payment.capture' ||
      normalizedEvent === 'payment.succeeded'
    ) {
      if (upperStatus === 'AUTHORIZED') {
        return PaymentStatus.PROCESSING;
      }
      if (upperStatus === 'FAILED' || upperStatus === 'DECLINED') {
        return PaymentStatus.FAILED;
      }
      return PaymentStatus.PAID;
    }

    if (normalizedEvent === 'payment_session.expired') {
      return PaymentStatus.EXPIRED;
    }

    if (
      normalizedEvent === 'payment.failure' ||
      normalizedEvent === 'payment.failed'
    ) {
      return PaymentStatus.FAILED;
    }

    if (normalizedEvent === 'payment_session.cancelled') {
      return PaymentStatus.CANCELLED;
    }

    switch (upperStatus) {
      case 'COMPLETED':
      case 'SUCCEEDED':
      case 'CAPTURED':
      case 'PAID':
        return PaymentStatus.PAID;
      case 'AUTHORIZED':
      case 'PROCESSING':
        return PaymentStatus.PROCESSING;
      case 'FAILED':
      case 'DECLINED':
        return PaymentStatus.FAILED;
      case 'EXPIRED':
        return PaymentStatus.EXPIRED;
      case 'CANCELLED':
      case 'CANCELED':
        return PaymentStatus.CANCELLED;
      case 'ACTIVE':
      case 'PENDING':
        return PaymentStatus.PENDING;
      default:
        throw new BadRequestException(
          `Unsupported Xendit webhook event: ${eventType}`,
        );
    }
  }
}
