import { Injectable, Logger, Optional } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import { PrismaService } from '../database/prisma.service.js';
import {
  OrderStatus,
  PaymentStatus,
  WebhookProcessingStatus,
  type Prisma,
} from '../generated/prisma/client.js';

import { PaymentRepository } from './payment.repository.js';
import { canTransitionPaymentStatus } from './payment-transitions.js';
import type { NormalizedProviderEvent } from './providers/payment-provider.interface.js';

const SENSITIVE_METADATA_KEYS = new Set([
  'token',
  'secret',
  'password',
  'authorization',
  'x-callback-token',
  'callback_token',
  'api_key',
  'apikey',
  'card_number',
  'cardnumber',
  'cvv',
  'cvn',
  'pin',
  'pan',
]);

export interface EventProcessingResult {
  processed: boolean;
  deduplicated: boolean;
  requiresReconciliation: boolean;
  outOfOrderIgnored?: boolean;
  processingStatus: WebhookProcessingStatus;
  paymentId?: string;
  orderId?: string;
  orderStatus?: OrderStatus;
  paymentStatus?: PaymentStatus;
  note?: string;
}

@Injectable()
export class PaymentLifecycleService {
  private readonly logger = new Logger(PaymentLifecycleService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly paymentRepo: PaymentRepository,
    @Optional() private readonly configService?: ConfigService,
  ) {}

  sanitizeMetadata(
    input?: Record<string, unknown>,
  ): Prisma.InputJsonValue | undefined {
    if (!input) {
      return undefined;
    }

    const sanitizeValue = (value: unknown, depth: number): unknown => {
      if (depth > 4) {
        return '[TRUNCATED]';
      }
      if (value === null || value === undefined) {
        return null;
      }
      if (
        typeof value === 'string' ||
        typeof value === 'number' ||
        typeof value === 'boolean'
      ) {
        return value;
      }
      if (value instanceof Date) {
        return value.toISOString();
      }
      if (Array.isArray(value)) {
        return value.slice(0, 20).map((item) => sanitizeValue(item, depth + 1));
      }
      if (typeof value === 'object') {
        const cleanObj: Record<string, unknown> = {};
        for (const [key, val] of Object.entries(value as Record<string, unknown>)) {
          if (SENSITIVE_METADATA_KEYS.has(key.toLowerCase())) {
            continue;
          }
          cleanObj[key] = sanitizeValue(val, depth + 1);
        }
        return cleanObj;
      }
      if (typeof value === 'bigint') {
        return value.toString();
      }
      return '[UNSERIALIZABLE]';
    };

    return sanitizeValue(input, 0) as Prisma.InputJsonValue;
  }

  /**
   * Atomically expires an overdue PENDING_PAYMENT order whose reservation window closed,
   * marking active payments EXPIRED and releasing reserved stock exactly once.
   */
  async expireOrderIfOverdue(
    orderId: string,
    now = new Date(),
  ): Promise<boolean> {
    return this.prisma.$transaction(async (tx) => {
      return this.expireOrderIfOverdueInTx(tx, orderId, now);
    });
  }

  async expireOrderIfOverdueInTx(
    tx: Prisma.TransactionClient,
    orderId: string,
    now = new Date(),
  ): Promise<boolean> {
    await this.paymentRepo.lockOrderForUpdate(tx, orderId);

    const order = await this.paymentRepo.findOrderWithItemsAndPayments(
      tx,
      orderId,
    );

    if (
      !order ||
      order.status !== OrderStatus.PENDING_PAYMENT ||
      !order.paymentExpiresAt ||
      order.paymentExpiresAt.getTime() > now.getTime()
    ) {
      return false;
    }

    const transitioned = await tx.order.updateMany({
      where: {
        id: order.id,
        status: OrderStatus.PENDING_PAYMENT,
      },
      data: {
        status: OrderStatus.CANCELLED,
        cancelledAt: now,
      },
    });

    if (transitioned.count === 0) {
      return false;
    }

    await tx.payment.updateMany({
      where: {
        orderId: order.id,
        status: { in: [PaymentStatus.PENDING, PaymentStatus.PROCESSING] },
      },
      data: {
        status: PaymentStatus.EXPIRED,
        failureReason: 'Order payment window expired',
      },
    });

    await this.paymentRepo.releaseReservedStockAtomic(
      tx,
      order.id,
      order.items,
      `Order payment expired: ${order.orderNumber}`,
    );

    return true;
  }

  /**
   * Processes a normalized payment lifecycle event transactionally with idempotency,
   * order row-locking, out-of-order protection, late-payment reconciliation, and atomic
   * inventory fulfillment/release.
   */
  async applyNormalizedEvent(
    event: NormalizedProviderEvent,
    now = new Date(),
  ): Promise<EventProcessingResult> {
    const existingEvent = await this.prisma.paymentWebhookEvent.findUnique({
      where: { idempotencyKey: event.idempotencyKey },
    });

    if (existingEvent) {
      return {
        processed: false,
        deduplicated: true,
        requiresReconciliation:
          existingEvent.processingStatus ===
          WebhookProcessingStatus.RECONCILIATION_REQUIRED,
        processingStatus: WebhookProcessingStatus.IGNORED_DUPLICATE,
        paymentId: existingEvent.paymentId ?? undefined,
        note: 'Duplicate event ignored via idempotencyKey',
      };
    }

    try {
      return await this.prisma.$transaction(async (tx) => {
        const paymentLookup = await this.paymentRepo.findPaymentForEvent(tx, {
          internalPaymentId: event.internalPaymentId,
          providerSessionId: event.providerSessionId,
          providerPaymentRef: event.providerPaymentRef,
          referenceId: event.referenceId,
        });

        const sanitizedMetadata = this.sanitizeMetadata(event.sanitizedMetadata);

        const webhookEvent = await this.paymentRepo.createWebhookEvent(tx, {
          provider: event.provider,
          providerEventRef: event.providerEventRef,
          idempotencyKey: event.idempotencyKey,
          eventType: event.eventType,
          paymentId: paymentLookup?.id ?? null,
          processingStatus: WebhookProcessingStatus.RECEIVED,
          metadata: sanitizedMetadata,
        });

        if (!paymentLookup) {
          const note = 'Associated payment record not found';
          await tx.paymentWebhookEvent.update({
            where: { id: webhookEvent.id },
            data: {
              processingStatus: WebhookProcessingStatus.RECONCILIATION_REQUIRED,
              processedAt: now,
              processingNote: note,
            },
          });

          return {
            processed: false,
            deduplicated: false,
            requiresReconciliation: true,
            processingStatus: WebhookProcessingStatus.RECONCILIATION_REQUIRED,
            note,
          };
        }

        await this.paymentRepo.lockOrderForUpdate(tx, paymentLookup.orderId);

        const order = await this.paymentRepo.findOrderWithItemsAndPayments(
          tx,
          paymentLookup.orderId,
        );
        const payment = await tx.payment.findUnique({
          where: { id: paymentLookup.id },
        });

        if (!order || !payment) {
          const note = 'Order or payment disappeared during locked transaction';
          await tx.paymentWebhookEvent.update({
            where: { id: webhookEvent.id },
            data: {
              processingStatus: WebhookProcessingStatus.RECONCILIATION_REQUIRED,
              processedAt: now,
              processingNote: note,
            },
          });
          return {
            processed: false,
            deduplicated: false,
            requiresReconciliation: true,
            processingStatus: WebhookProcessingStatus.RECONCILIATION_REQUIRED,
            paymentId: paymentLookup.id,
            orderId: paymentLookup.orderId,
            note,
          };
        }

        const expectedBusinessId =
          this.configService?.get<string>('XENDIT_BUSINESS_ID')?.trim() ||
          process.env.XENDIT_BUSINESS_ID?.trim() ||
          null;
        if (
          expectedBusinessId &&
          event.businessId &&
          event.businessId !== expectedBusinessId
        ) {
          const reason = `Webhook business_id mismatch: expected ${expectedBusinessId}, got ${event.businessId}`;
          await tx.payment.update({
            where: { id: payment.id },
            data: {
              requiresReconciliation: true,
              reconciliationReason: reason,
            },
          });
          await tx.paymentWebhookEvent.update({
            where: { id: webhookEvent.id },
            data: {
              processingStatus: WebhookProcessingStatus.RECONCILIATION_REQUIRED,
              processedAt: now,
              processingNote: reason,
            },
          });
          return {
            processed: false,
            deduplicated: false,
            requiresReconciliation: true,
            processingStatus: WebhookProcessingStatus.RECONCILIATION_REQUIRED,
            paymentId: payment.id,
            orderId: order.id,
            orderStatus: order.status,
            paymentStatus: payment.status,
            note: reason,
          };
        }

        if (
          payment.providerSessionId &&
          event.providerSessionId &&
          payment.providerSessionId !== event.providerSessionId
        ) {
          const reason = `Conflicting remote payment_session_id: expected ${payment.providerSessionId}, got ${event.providerSessionId}`;
          await tx.payment.update({
            where: { id: payment.id },
            data: {
              requiresReconciliation: true,
              reconciliationReason: reason,
            },
          });
          await tx.paymentWebhookEvent.update({
            where: { id: webhookEvent.id },
            data: {
              processingStatus: WebhookProcessingStatus.RECONCILIATION_REQUIRED,
              processedAt: now,
              processingNote: reason,
            },
          });
          return {
            processed: false,
            deduplicated: false,
            requiresReconciliation: true,
            processingStatus: WebhookProcessingStatus.RECONCILIATION_REQUIRED,
            paymentId: payment.id,
            orderId: order.id,
            orderStatus: order.status,
            paymentStatus: payment.status,
            note: reason,
          };
        }

        const boundSessionId =
          payment.providerSessionId ?? event.providerSessionId ?? undefined;

        // Case 1: Order already moved out of PENDING_PAYMENT (PAID / CANCELLED / REFUNDED / etc.)
        if (order.status !== OrderStatus.PENDING_PAYMENT) {
          if (event.status === PaymentStatus.PAID) {
            if (payment.status === PaymentStatus.PAID) {
              const note = 'Payment and order are already PAID';
              await tx.paymentWebhookEvent.update({
                where: { id: webhookEvent.id },
                data: {
                  processingStatus: WebhookProcessingStatus.IGNORED_DUPLICATE,
                  processedAt: now,
                  processingNote: note,
                },
              });
              return {
                processed: false,
                deduplicated: true,
                requiresReconciliation: false,
                processingStatus: WebhookProcessingStatus.IGNORED_DUPLICATE,
                paymentId: payment.id,
                orderId: order.id,
                orderStatus: order.status,
                paymentStatus: payment.status,
                note,
              };
            }

            const reason =
              order.status === OrderStatus.CANCELLED ||
              order.status === OrderStatus.REFUNDED
                ? `Late successful payment received after order was ${order.status}`
                : `Duplicate successful payment received for order already in status ${order.status}`;

            await tx.payment.update({
              where: { id: payment.id },
              data: {
                ...(boundSessionId ? { providerSessionId: boundSessionId } : {}),
                requiresReconciliation: true,
                reconciliationReason: reason,
                providerPaymentRef:
                  event.providerPaymentRef ?? payment.providerPaymentRef,
                paymentMethod: event.paymentMethod ?? payment.paymentMethod,
              },
            });

            await tx.paymentWebhookEvent.update({
              where: { id: webhookEvent.id },
              data: {
                processingStatus: WebhookProcessingStatus.RECONCILIATION_REQUIRED,
                processedAt: now,
                processingNote: reason,
              },
            });

            this.logger.warn(
              `Reconciliation required for payment ${payment.referenceId}: ${reason}`,
            );

            return {
              processed: false,
              deduplicated: false,
              requiresReconciliation: true,
              processingStatus: WebhookProcessingStatus.RECONCILIATION_REQUIRED,
              paymentId: payment.id,
              orderId: order.id,
              orderStatus: order.status,
              paymentStatus: payment.status,
              note: reason,
            };
          }

          const outOfOrderNote = `Out-of-order ${event.status} event ignored while order is ${order.status}`;
          await tx.paymentWebhookEvent.update({
            where: { id: webhookEvent.id },
            data: {
              processingStatus: WebhookProcessingStatus.IGNORED_DUPLICATE,
              processedAt: now,
              processingNote: outOfOrderNote,
            },
          });

          return {
            processed: false,
            deduplicated: true,
            requiresReconciliation: false,
            outOfOrderIgnored: true,
            processingStatus: WebhookProcessingStatus.IGNORED_DUPLICATE,
            paymentId: payment.id,
            orderId: order.id,
            orderStatus: order.status,
            paymentStatus: payment.status,
            note: outOfOrderNote,
          };
        }

        // Case 2: Order is PENDING_PAYMENT, inspect payment state & transitions
        if (event.status === PaymentStatus.PAID) {
          const alreadyPaidSibling = order.payments.find(
            (p) => p.status === PaymentStatus.PAID && p.id !== payment.id,
          );

          if (alreadyPaidSibling) {
            const reason = `Duplicate successful payment attempt detected; sibling ${alreadyPaidSibling.referenceId} already PAID`;
            await tx.payment.update({
              where: { id: payment.id },
              data: {
                requiresReconciliation: true,
                reconciliationReason: reason,
              },
            });
            await tx.paymentWebhookEvent.update({
              where: { id: webhookEvent.id },
              data: {
                processingStatus: WebhookProcessingStatus.RECONCILIATION_REQUIRED,
                processedAt: now,
                processingNote: reason,
              },
            });
            return {
              processed: false,
              deduplicated: false,
              requiresReconciliation: true,
              processingStatus: WebhookProcessingStatus.RECONCILIATION_REQUIRED,
              paymentId: payment.id,
              orderId: order.id,
              orderStatus: order.status,
              paymentStatus: payment.status,
              note: reason,
            };
          }

          if (
            payment.status === PaymentStatus.EXPIRED ||
            payment.status === PaymentStatus.CANCELLED
          ) {
            const reason = `Late successful payment on ${payment.status} payment attempt`;
            await tx.payment.update({
              where: { id: payment.id },
              data: {
                requiresReconciliation: true,
                reconciliationReason: reason,
              },
            });
            await tx.paymentWebhookEvent.update({
              where: { id: webhookEvent.id },
              data: {
                processingStatus: WebhookProcessingStatus.RECONCILIATION_REQUIRED,
                processedAt: now,
                processingNote: reason,
              },
            });
            return {
              processed: false,
              deduplicated: false,
              requiresReconciliation: true,
              processingStatus: WebhookProcessingStatus.RECONCILIATION_REQUIRED,
              paymentId: payment.id,
              orderId: order.id,
              orderStatus: order.status,
              paymentStatus: payment.status,
              note: reason,
            };
          }

          const eventAmount =
            event.amount == null ? null : Number(event.amount);
          const expectedPaymentAmount = Number(payment.amount);
          const expectedOrderAmount =
            order.totalAmount != null
              ? Number(order.totalAmount)
              : expectedPaymentAmount;
          const eventCurrency = event.currency?.trim().toUpperCase() ?? null;
          const expectedCurrency = payment.currency.toUpperCase();
          const expectedOrderCurrency = (
            order.currency ?? payment.currency
          ).toUpperCase();

          let validationReason: string | null = null;
          if (
            eventAmount === null ||
            !Number.isFinite(eventAmount) ||
            eventAmount <= 0 ||
            !eventCurrency
          ) {
            validationReason =
              'Missing captured amount or currency from provider on PAID event';
          } else if (
            eventCurrency !== expectedCurrency ||
            eventCurrency !== expectedOrderCurrency
          ) {
            validationReason = `Provider currency mismatch: expected ${expectedOrderCurrency}, got ${eventCurrency}`;
          } else if (
            Math.abs(eventAmount - expectedPaymentAmount) > 0.01 ||
            Math.abs(eventAmount - expectedOrderAmount) > 0.01
          ) {
            const diffType =
              eventAmount < expectedOrderAmount ? 'underpayment' : 'overpayment';
            validationReason = `Provider ${diffType} mismatch: expected ${expectedOrderAmount}, got ${eventAmount}`;
          }

          if (validationReason) {
            await tx.payment.update({
              where: { id: payment.id },
              data: {
                ...(boundSessionId ? { providerSessionId: boundSessionId } : {}),
                requiresReconciliation: true,
                reconciliationReason: validationReason,
                providerPaymentRef:
                  event.providerPaymentRef ?? payment.providerPaymentRef,
                paymentMethod: event.paymentMethod ?? payment.paymentMethod,
              },
            });
            await tx.paymentWebhookEvent.update({
              where: { id: webhookEvent.id },
              data: {
                processingStatus: WebhookProcessingStatus.RECONCILIATION_REQUIRED,
                processedAt: now,
                processingNote: validationReason,
              },
            });
            return {
              processed: false,
              deduplicated: false,
              requiresReconciliation: true,
              processingStatus: WebhookProcessingStatus.RECONCILIATION_REQUIRED,
              paymentId: payment.id,
              orderId: order.id,
              orderStatus: order.status,
              paymentStatus: payment.status,
              note: validationReason,
            };
          }

          const effectivePaidAt = event.paidAt ?? now;
          if (
            order.paymentExpiresAt &&
            effectivePaidAt.getTime() > order.paymentExpiresAt.getTime()
          ) {
            const reason = 'Late payment captured after order payment expiration window';
            await tx.payment.update({
              where: { id: payment.id },
              data: {
                requiresReconciliation: true,
                reconciliationReason: reason,
              },
            });
            await tx.paymentWebhookEvent.update({
              where: { id: webhookEvent.id },
              data: {
                processingStatus: WebhookProcessingStatus.RECONCILIATION_REQUIRED,
                processedAt: now,
                processingNote: reason,
              },
            });
            return {
              processed: false,
              deduplicated: false,
              requiresReconciliation: true,
              processingStatus: WebhookProcessingStatus.RECONCILIATION_REQUIRED,
              paymentId: payment.id,
              orderId: order.id,
              orderStatus: order.status,
              paymentStatus: payment.status,
              note: reason,
            };
          }
        }

        if (payment.status === event.status) {
          const note = `Payment already in status ${payment.status}`;
          await tx.paymentWebhookEvent.update({
            where: { id: webhookEvent.id },
            data: {
              processingStatus: WebhookProcessingStatus.IGNORED_DUPLICATE,
              processedAt: now,
              processingNote: note,
            },
          });
          return {
            processed: false,
            deduplicated: true,
            requiresReconciliation: false,
            processingStatus: WebhookProcessingStatus.IGNORED_DUPLICATE,
            paymentId: payment.id,
            orderId: order.id,
            orderStatus: order.status,
            paymentStatus: payment.status,
            note,
          };
        }

        if (!canTransitionPaymentStatus(payment.status, event.status)) {
          const note = `Out-of-order transition ignored: ${payment.status} -> ${event.status}`;
          await tx.paymentWebhookEvent.update({
            where: { id: webhookEvent.id },
            data: {
              processingStatus: WebhookProcessingStatus.IGNORED_DUPLICATE,
              processedAt: now,
              processingNote: note,
            },
          });
          return {
            processed: false,
            deduplicated: true,
            requiresReconciliation: false,
            outOfOrderIgnored: true,
            processingStatus: WebhookProcessingStatus.IGNORED_DUPLICATE,
            paymentId: payment.id,
            orderId: order.id,
            orderStatus: order.status,
            paymentStatus: payment.status,
            note,
          };
        }

        // Execute valid state transition + inventory updates atomically
        if (event.status === PaymentStatus.PAID) {
          const paidTimestamp = event.paidAt ?? now;

          await this.paymentRepo.consumeReservedStockAtomic(
            tx,
            order.id,
            order.orderNumber,
            order.items,
          );

          await tx.payment.update({
            where: { id: payment.id },
            data: {
              ...(boundSessionId ? { providerSessionId: boundSessionId } : {}),
              status: PaymentStatus.PAID,
              paidAt: paidTimestamp,
              providerPaymentRef:
                event.providerPaymentRef ?? payment.providerPaymentRef,
              paymentMethod: event.paymentMethod ?? payment.paymentMethod,
              failureReason: null,
              requiresReconciliation: false,
              reconciliationReason: null,
            },
          });

          await tx.order.update({
            where: { id: order.id },
            data: {
              status: OrderStatus.PAID,
              paidAt: paidTimestamp,
            },
          });

          await this.paymentRepo.cancelActivePaymentsForOrder(
            tx,
            order.id,
            payment.id,
            'Superseded by confirmed PAID attempt',
          );

          await tx.paymentWebhookEvent.update({
            where: { id: webhookEvent.id },
            data: {
              processingStatus: WebhookProcessingStatus.PROCESSED,
              processedAt: now,
              processingNote: 'Payment confirmed and inventory fulfilled',
            },
          });

          return {
            processed: true,
            deduplicated: false,
            requiresReconciliation: false,
            processingStatus: WebhookProcessingStatus.PROCESSED,
            paymentId: payment.id,
            orderId: order.id,
            orderStatus: OrderStatus.PAID,
            paymentStatus: PaymentStatus.PAID,
          };
        }

        if (event.status === PaymentStatus.PROCESSING) {
          await tx.payment.update({
            where: { id: payment.id },
            data: {
              ...(boundSessionId ? { providerSessionId: boundSessionId } : {}),
              status: PaymentStatus.PROCESSING,
              paymentMethod: event.paymentMethod ?? payment.paymentMethod,
            },
          });

          await tx.paymentWebhookEvent.update({
            where: { id: webhookEvent.id },
            data: {
              processingStatus: WebhookProcessingStatus.PROCESSED,
              processedAt: now,
              processingNote: 'Payment marked PROCESSING',
            },
          });

          return {
            processed: true,
            deduplicated: false,
            requiresReconciliation: false,
            processingStatus: WebhookProcessingStatus.PROCESSED,
            paymentId: payment.id,
            orderId: order.id,
            orderStatus: order.status,
            paymentStatus: PaymentStatus.PROCESSING,
          };
        }

        if (event.status === PaymentStatus.FAILED) {
          await tx.payment.update({
            where: { id: payment.id },
            data: {
              status: PaymentStatus.FAILED,
              failureReason:
                event.failureReason ?? 'Payment attempt failed',
              paymentMethod: event.paymentMethod ?? payment.paymentMethod,
            },
          });

          await tx.paymentWebhookEvent.update({
            where: { id: webhookEvent.id },
            data: {
              processingStatus: WebhookProcessingStatus.PROCESSED,
              processedAt: now,
              processingNote:
                'Retryable failure recorded; order reservation preserved',
            },
          });

          return {
            processed: true,
            deduplicated: false,
            requiresReconciliation: false,
            processingStatus: WebhookProcessingStatus.PROCESSED,
            paymentId: payment.id,
            orderId: order.id,
            orderStatus: OrderStatus.PENDING_PAYMENT,
            paymentStatus: PaymentStatus.FAILED,
          };
        }

        if (event.status === PaymentStatus.EXPIRED) {
          await tx.payment.update({
            where: { id: payment.id },
            data: {
              ...(boundSessionId ? { providerSessionId: boundSessionId } : {}),
              status: PaymentStatus.EXPIRED,
              failureReason: event.failureReason ?? 'Payment session expired',
              requiresReconciliation: false,
              reconciliationReason: null,
            },
          });

          let nextOrderStatus: OrderStatus = order.status;
          if (
            order.paymentExpiresAt &&
            order.paymentExpiresAt.getTime() <= now.getTime()
          ) {
            await tx.order.update({
              where: { id: order.id },
              data: {
                status: OrderStatus.CANCELLED,
                cancelledAt: now,
              },
            });

            await this.paymentRepo.releaseReservedStockAtomic(
              tx,
              order.id,
              order.items,
              `Order expired via payment timeout: ${order.orderNumber}`,
            );

            nextOrderStatus = OrderStatus.CANCELLED;
          }

          await tx.paymentWebhookEvent.update({
            where: { id: webhookEvent.id },
            data: {
              processingStatus: WebhookProcessingStatus.PROCESSED,
              processedAt: now,
              processingNote:
                nextOrderStatus === OrderStatus.CANCELLED
                  ? 'Payment and order expired; stock released'
                  : 'Payment attempt expired; order remains retryable until order deadline',
            },
          });

          return {
            processed: true,
            deduplicated: false,
            requiresReconciliation: false,
            processingStatus: WebhookProcessingStatus.PROCESSED,
            paymentId: payment.id,
            orderId: order.id,
            orderStatus: nextOrderStatus,
            paymentStatus: PaymentStatus.EXPIRED,
          };
        }

        // CANCELLED
        await tx.payment.update({
          where: { id: payment.id },
          data: {
            ...(boundSessionId ? { providerSessionId: boundSessionId } : {}),
            status: PaymentStatus.CANCELLED,
            failureReason: event.failureReason ?? 'Payment cancelled',
            requiresReconciliation: false,
            reconciliationReason: null,
          },
        });

        await tx.paymentWebhookEvent.update({
          where: { id: webhookEvent.id },
          data: {
            processingStatus: WebhookProcessingStatus.PROCESSED,
            processedAt: now,
            processingNote: 'Payment attempt cancelled',
          },
        });

        return {
          processed: true,
          deduplicated: false,
          requiresReconciliation: false,
          processingStatus: WebhookProcessingStatus.PROCESSED,
          paymentId: payment.id,
          orderId: order.id,
          orderStatus: order.status,
          paymentStatus: PaymentStatus.CANCELLED,
        };
      });
    } catch (error) {
      if (this.isUniqueConstraintError(error)) {
        return {
          processed: false,
          deduplicated: true,
          requiresReconciliation: false,
          processingStatus: WebhookProcessingStatus.IGNORED_DUPLICATE,
          note: 'Concurrent duplicate event caught by unique idempotency constraint',
        };
      }
      throw error;
    }
  }

  private isUniqueConstraintError(error: unknown): boolean {
    return (
      typeof error === 'object' &&
      error !== null &&
      'code' in error &&
      (error as { code?: unknown }).code === 'P2002'
    );
  }
}
