import { PaymentProvider, PaymentStatus } from '../../generated/prisma/client.js';

export interface PaymentResponseDto {
  id: string;
  orderId: string;
  orderNumber?: string;
  provider: PaymentProvider;
  referenceId: string;
  providerSessionId: string | null;
  providerPaymentRef: string | null;
  amount: number;
  currency: string;
  status: PaymentStatus;
  attemptNumber: number;
  hostedUrl: string | null;
  channelGroup: string | null;
  paymentMethod: string | null;
  expiresAt: Date;
  paidAt: Date | null;
  failureReason: string | null;
  requiresReconciliation: boolean;
  createdAt: Date;
  updatedAt: Date;
}

export interface PaymentWithOrderRecord {
  id: string;
  orderId: string;
  provider: PaymentProvider;
  referenceId: string;
  providerSessionId: string | null;
  providerPaymentRef: string | null;
  amount: unknown;
  currency: string;
  status: PaymentStatus;
  attemptNumber: number;
  hostedUrl: string | null;
  channelGroup: string | null;
  paymentMethod: string | null;
  expiresAt: Date;
  paidAt: Date | null;
  failureReason: string | null;
  requiresReconciliation: boolean;
  createdAt: Date;
  updatedAt: Date;
  order?: {
    orderNumber: string;
  } | null;
}

export function toPaymentResponse(
  payment: PaymentWithOrderRecord,
): PaymentResponseDto {
  return {
    id: payment.id,
    orderId: payment.orderId,
    ...(payment.order?.orderNumber
      ? { orderNumber: payment.order.orderNumber }
      : {}),
    provider: payment.provider,
    referenceId: payment.referenceId,
    providerSessionId: payment.providerSessionId,
    providerPaymentRef: payment.providerPaymentRef,
    amount: Number(payment.amount),
    currency: payment.currency,
    status: payment.status,
    attemptNumber: payment.attemptNumber,
    hostedUrl: payment.hostedUrl,
    channelGroup: payment.channelGroup,
    paymentMethod: payment.paymentMethod,
    expiresAt: payment.expiresAt,
    paidAt: payment.paidAt,
    failureReason: payment.failureReason,
    requiresReconciliation: payment.requiresReconciliation,
    createdAt: payment.createdAt,
    updatedAt: payment.updatedAt,
  };
}
