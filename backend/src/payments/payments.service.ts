import {
  BadRequestException,
  ConflictException,
  Injectable,
  Logger,
  NotFoundException,
} from '@nestjs/common';
import * as crypto from 'node:crypto';

import { PrismaService } from '../database/prisma.service.js';
import { RedisService } from '../redis/redis.service.js';
import { OrderStatus, PaymentStatus } from '../generated/prisma/client.js';

import type { CreatePaymentDto } from './dto/create-payment.dto.js';
import {
  toPaymentResponse,
  type PaymentResponseDto,
} from './dto/payment-response.dto.js';
import type { RetryPaymentDto } from './dto/retry-payment.dto.js';
import {
  PaymentLifecycleService,
  type EventProcessingResult,
} from './payment-lifecycle.service.js';
import { PaymentRepository } from './payment.repository.js';
import {
  isActivePaymentStatus,
  isRetryablePaymentStatus,
} from './payment-transitions.js';
import {
  PaymentProviderError,
  type NormalizedProviderSession,
  type PaymentCustomerInfo,
  type PaymentProviderAdapter,
} from './providers/payment-provider.interface.js';
import { PaymentProviderRegistry } from './providers/payment-provider.registry.js';
import { XenditWebhookMapper } from './xendit-webhook.mapper.js';

const DEFAULT_ORDER_PAYMENT_TTL_MS = 24 * 60 * 60 * 1000;
const DEFAULT_SESSION_TTL_MS = 60 * 60 * 1000;

@Injectable()
export class PaymentsService {
  private readonly logger = new Logger(PaymentsService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly redisService: RedisService,
    private readonly paymentRepo: PaymentRepository,
    private readonly lifecycleService: PaymentLifecycleService,
    private readonly providerRegistry: PaymentProviderRegistry,
    private readonly webhookMapper?: XenditWebhookMapper,
  ) {}

  async createPaymentForOrder(
    userId: string,
    orderId: string,
    dto: CreatePaymentDto,
  ): Promise<PaymentResponseDto> {
    return this.withOrderRedisLock(orderId, async () => {
      const now = new Date();
      await this.reconcileLazyExpirationsForOrder(orderId, userId, now);

      const adapter = this.providerRegistry.getAdapter();

      const prep = await this.prisma.$transaction(async (tx) => {
        await this.paymentRepo.lockOrderForUpdate(tx, orderId);

        const order = await this.paymentRepo.findOrderOwnedByUser(
          tx,
          orderId,
          userId,
        );

        if (!order) {
          throw new NotFoundException(`Order not found: ${orderId}`);
        }

        if (order.status === OrderStatus.PAID) {
          throw new ConflictException('Order has already been paid.');
        }

        if (order.status !== OrderStatus.PENDING_PAYMENT) {
          throw new BadRequestException(
            `Payments can only be created for PENDING_PAYMENT orders. Current status: ${order.status}`,
          );
        }

        if (dto.idempotencyKey) {
          const existingByKey = order.payments.find(
            (p) => p.idempotencyKey === dto.idempotencyKey,
          );
          if (existingByKey && existingByKey.providerSessionId) {
            return {
              kind: 'existing' as const,
              response: toPaymentResponse({
                ...existingByKey,
                order: { orderNumber: order.orderNumber },
              }),
            };
          }
          if (
            existingByKey &&
            !existingByKey.providerSessionId &&
            adapter.supportsReferenceLookup !== true
          ) {
            return {
              kind: 'ambiguous' as const,
              paymentId: existingByKey.id,
              referenceId: existingByKey.referenceId,
              requiresReconciliation: existingByKey.requiresReconciliation,
            };
          }
          if (existingByKey && !existingByKey.providerSessionId) {
            if (adapter.supportsReferenceLookup !== true) {
              return {
                kind: 'ambiguous' as const,
                paymentId: existingByKey.id,
                referenceId: existingByKey.referenceId,
                requiresReconciliation: existingByKey.requiresReconciliation,
              };
            }
            return {
              kind: 'intent' as const,
              recoverExisting: true,
              paymentId: existingByKey.id,
              orderId: order.id,
              orderNumber: order.orderNumber,
              referenceId: existingByKey.referenceId,
              amount: Number(order.totalAmount),
              currency: order.currency,
              attemptNumber: existingByKey.attemptNumber,
              channelGroup:
                (existingByKey.channelGroup as CreatePaymentDto['channelGroup']) ??
                dto.channelGroup ??
                'ALL',
              sessionExpiry: existingByKey.expiresAt,
              idempotencyKey: existingByKey.idempotencyKey ?? undefined,
              customer: this.extractCustomerInfo(order),
            };
          }
        }

        const alreadyPaid = order.payments.find(
          (p) => p.status === PaymentStatus.PAID,
        );
        if (alreadyPaid) {
          throw new ConflictException('Order already has a successful payment.');
        }

        const activePayment = order.payments.find(
          (p) =>
            isActivePaymentStatus(p.status) &&
            p.providerSessionId &&
            p.expiresAt.getTime() > now.getTime(),
        );
        if (activePayment) {
          return {
            kind: 'existing' as const,
            response: toPaymentResponse({
              ...activePayment,
              order: { orderNumber: order.orderNumber },
            }),
          };
        }

        const orphanedIntent = order.payments.find(
          (p) =>
            p.status === PaymentStatus.PENDING &&
            !p.providerSessionId &&
            (p.requiresReconciliation || p.expiresAt.getTime() > now.getTime()),
        );
        if (orphanedIntent) {
          if (adapter.supportsReferenceLookup !== true) {
            return {
              kind: 'ambiguous' as const,
              paymentId: orphanedIntent.id,
              referenceId: orphanedIntent.referenceId,
              requiresReconciliation: orphanedIntent.requiresReconciliation,
            };
          }
          return {
            kind: 'intent' as const,
            recoverExisting: true,
            paymentId: orphanedIntent.id,
            orderId: order.id,
            orderNumber: order.orderNumber,
            referenceId: orphanedIntent.referenceId,
            amount: Number(order.totalAmount),
            currency: order.currency,
            attemptNumber: orphanedIntent.attemptNumber,
            channelGroup:
              (orphanedIntent.channelGroup as CreatePaymentDto['channelGroup']) ??
              dto.channelGroup ??
              'ALL',
            sessionExpiry: orphanedIntent.expiresAt,
            idempotencyKey: orphanedIntent.idempotencyKey ?? undefined,
            customer: this.extractCustomerInfo(order),
          };
        }

        const amount = Number(order.totalAmount);
        if (!Number.isFinite(amount) || amount <= 0) {
          throw new BadRequestException('Order total amount must be positive.');
        }

        const effectiveOrderExpiry =
          order.paymentExpiresAt ??
          new Date(order.createdAt.getTime() + DEFAULT_ORDER_PAYMENT_TTL_MS);

        if (!order.paymentExpiresAt) {
          await tx.order.update({
            where: { id: order.id },
            data: { paymentExpiresAt: effectiveOrderExpiry },
          });
        }

        const sessionExpiry = new Date(
          Math.min(
            now.getTime() + DEFAULT_SESSION_TTL_MS,
            effectiveOrderExpiry.getTime(),
          ),
        );

        const maxAttempt = order.payments.reduce(
          (max, p) => Math.max(max, p.attemptNumber),
          0,
        );
        const attemptNumber = maxAttempt + 1;
        const paymentId = crypto.randomUUID();
        const referenceId = this.generatePaymentReference(now);
        const channelGroup = dto.channelGroup ?? 'ALL';

        await tx.payment.create({
          data: {
            id: paymentId,
            orderId: order.id,
            userId,
            provider: adapter.provider,
            referenceId,
            providerSessionId: null,
            providerPaymentRef: null,
            amount: order.totalAmount,
            currency: order.currency,
            status: PaymentStatus.PENDING,
            attemptNumber,
            hostedUrl: null,
            channelGroup,
            paymentMethod: null,
            idempotencyKey: dto.idempotencyKey ?? null,
            expiresAt: sessionExpiry,
          },
        });

        return {
          kind: 'intent' as const,
          recoverExisting: false,
          paymentId,
          orderId: order.id,
          orderNumber: order.orderNumber,
          referenceId,
          amount,
          currency: order.currency,
          attemptNumber,
          channelGroup,
          sessionExpiry,
          idempotencyKey: dto.idempotencyKey,
          customer: this.extractCustomerInfo(order),
        };
      });

      if (prep.kind === 'existing') {
        return prep.response;
      }

      if (prep.kind === 'ambiguous') {
        await this.markAmbiguousSessionReconciliation(
          prep.paymentId,
          prep.requiresReconciliation,
        );
        throw new ConflictException(
          `Payment attempt (${prep.referenceId}) has an ambiguous remote outcome and is pending reconciliation.`,
        );
      }

      return this.completeSessionCreationWithRecovery(userId, adapter, prep);
    });
  }

  async listOrderPayments(
    userId: string,
    orderId: string,
  ): Promise<PaymentResponseDto[]> {
    const now = new Date();
    const order = await this.prisma.order.findFirst({
      where: { id: orderId, userId },
      select: { id: true },
    });

    if (!order) {
      throw new NotFoundException(`Order not found: ${orderId}`);
    }

    await this.reconcileLazyExpirationsForOrder(orderId, userId, now, false);

    const payments = await this.paymentRepo.findPaymentsForOrder(
      orderId,
      userId,
    );

    return payments.map(toPaymentResponse);
  }

  async getPaymentById(
    userId: string,
    paymentId: string,
  ): Promise<PaymentResponseDto> {
    const now = new Date();
    const existing = await this.paymentRepo.findPaymentByIdOwned(
      this.prisma,
      paymentId,
      userId,
    );

    if (!existing) {
      throw new NotFoundException(`Payment not found: ${paymentId}`);
    }

    await this.reconcileLazyExpirationsForOrder(
      existing.orderId,
      userId,
      now,
      false,
    );

    const refreshed = await this.paymentRepo.findPaymentByIdOwned(
      this.prisma,
      paymentId,
      userId,
    );

    if (!refreshed) {
      throw new NotFoundException(`Payment not found: ${paymentId}`);
    }

    return toPaymentResponse(refreshed);
  }

  async retryPayment(
    userId: string,
    paymentId: string,
    dto: RetryPaymentDto,
  ): Promise<PaymentResponseDto> {
    const ownedPayment = await this.paymentRepo.findPaymentByIdOwned(
      this.prisma,
      paymentId,
      userId,
    );

    if (!ownedPayment) {
      throw new NotFoundException(`Payment not found: ${paymentId}`);
    }

    return this.withOrderRedisLock(ownedPayment.orderId, async () => {
      const now = new Date();
      await this.reconcileLazyExpirationsForOrder(
        ownedPayment.orderId,
        userId,
        now,
      );

      const adapter = this.providerRegistry.getAdapter();

      const prep = await this.prisma.$transaction(async (tx) => {
        await this.paymentRepo.lockOrderForUpdate(tx, ownedPayment.orderId);

        const order = await this.paymentRepo.findOrderOwnedByUser(
          tx,
          ownedPayment.orderId,
          userId,
        );

        if (!order) {
          throw new NotFoundException(
            `Order not found: ${ownedPayment.orderId}`,
          );
        }

        if (order.status === OrderStatus.PAID) {
          throw new ConflictException('Order has already been paid.');
        }

        if (order.status !== OrderStatus.PENDING_PAYMENT) {
          throw new BadRequestException(
            `Cannot retry payment for order in status ${order.status}.`,
          );
        }

        const targetPayment = order.payments.find((p) => p.id === paymentId);
        if (!targetPayment) {
          throw new NotFoundException(`Payment not found: ${paymentId}`);
        }

        if (targetPayment.status === PaymentStatus.PAID) {
          throw new ConflictException('Payment is already PAID.');
        }

        if (dto.idempotencyKey) {
          const existingByKey = order.payments.find(
            (p) => p.idempotencyKey === dto.idempotencyKey,
          );
          if (existingByKey && existingByKey.providerSessionId) {
            return {
              kind: 'existing' as const,
              response: toPaymentResponse({
                ...existingByKey,
                order: { orderNumber: order.orderNumber },
              }),
            };
          }
          if (
            existingByKey &&
            !existingByKey.providerSessionId &&
            adapter.supportsReferenceLookup !== true
          ) {
            return {
              kind: 'ambiguous' as const,
              paymentId: existingByKey.id,
              referenceId: existingByKey.referenceId,
              requiresReconciliation: existingByKey.requiresReconciliation,
            };
          }
        }

        const activeSibling = order.payments.find(
          (p) =>
            isActivePaymentStatus(p.status) &&
            (p.providerSessionId || p.requiresReconciliation) &&
            p.expiresAt.getTime() > now.getTime(),
        );
        if (activeSibling) {
          throw new ConflictException(
            `An active or unresolved payment attempt (${activeSibling.referenceId}) already exists for this order.`,
          );
        }

        if (!isRetryablePaymentStatus(targetPayment.status)) {
          throw new BadRequestException(
            `Payment in status ${targetPayment.status} is not eligible for retry.`,
          );
        }

        const maxAttempt = order.payments.reduce(
          (max, p) => Math.max(max, p.attemptNumber),
          0,
        );
        const attemptNumber = maxAttempt + 1;
        const newPaymentId = crypto.randomUUID();
        const referenceId = this.generatePaymentReference(now);
        const effectiveOrderExpiry =
          order.paymentExpiresAt ??
          new Date(order.createdAt.getTime() + DEFAULT_ORDER_PAYMENT_TTL_MS);

        const sessionExpiry = new Date(
          Math.min(
            now.getTime() + DEFAULT_SESSION_TTL_MS,
            effectiveOrderExpiry.getTime(),
          ),
        );
        const channelGroup =
          dto.channelGroup ??
          (targetPayment.channelGroup as CreatePaymentDto['channelGroup']) ??
          'ALL';

        await tx.payment.create({
          data: {
            id: newPaymentId,
            orderId: order.id,
            userId,
            provider: adapter.provider,
            referenceId,
            providerSessionId: null,
            providerPaymentRef: null,
            amount: order.totalAmount,
            currency: order.currency,
            status: PaymentStatus.PENDING,
            attemptNumber,
            hostedUrl: null,
            channelGroup,
            paymentMethod: null,
            idempotencyKey: dto.idempotencyKey ?? null,
            expiresAt: sessionExpiry,
          },
        });

        return {
          kind: 'intent' as const,
          recoverExisting: false,
          paymentId: newPaymentId,
          orderId: order.id,
          orderNumber: order.orderNumber,
          referenceId,
          amount: Number(order.totalAmount),
          currency: order.currency,
          attemptNumber,
          channelGroup,
          sessionExpiry,
          idempotencyKey: dto.idempotencyKey,
          customer: this.extractCustomerInfo(order),
        };
      });

      if (prep.kind === 'existing') {
        return prep.response;
      }

      if (prep.kind === 'ambiguous') {
        await this.markAmbiguousSessionReconciliation(
          prep.paymentId,
          prep.requiresReconciliation,
        );
        throw new ConflictException(
          `Payment attempt (${prep.referenceId}) has an ambiguous remote outcome and is pending reconciliation.`,
        );
      }

      return this.completeSessionCreationWithRecovery(userId, adapter, prep);
    });
  }

  async reconcileExpiredOrders(now = new Date()): Promise<number> {
    const overdueOrders = await this.paymentRepo.findOverduePendingOrders(now);
    let expiredCount = 0;

    for (const order of overdueOrders) {
      const didExpire = await this.lifecycleService.expireOrderIfOverdue(
        order.id,
        now,
      );
      if (didExpire) {
        expiredCount += 1;
      }
    }

    return expiredCount;
  }

  async syncPaymentStatus(
    userId: string,
    paymentId: string,
  ): Promise<PaymentResponseDto> {
    const existing = await this.paymentRepo.findPaymentByIdOwned(
      this.prisma,
      paymentId,
      userId,
    );

    if (!existing) {
      throw new NotFoundException(`Payment not found: ${paymentId}`);
    }

    const now = new Date();
    await this.reconcileLazyExpirationsForOrder(
      existing.orderId,
      userId,
      now,
      false,
    );

    const current = await this.paymentRepo.findPaymentByIdOwned(
      this.prisma,
      paymentId,
      userId,
    );

    if (!current) {
      throw new NotFoundException(`Payment not found: ${paymentId}`);
    }

    if (!current.providerSessionId || current.status === PaymentStatus.PAID) {
      return toPaymentResponse(current);
    }

    const active = isActivePaymentStatus(current.status);
    const isPendingCancelReconciliation =
      current.status === PaymentStatus.CANCELLED &&
      current.requiresReconciliation &&
      (current.reconciliationReason?.toLowerCase().includes('cancellation') ??
        false);

    if (!active && current.requiresReconciliation && !isPendingCancelReconciliation) {
      return toPaymentResponse(current);
    }

    const adapter = this.providerRegistry.getAdapter(current.provider);
    const providerStatus = await adapter.getSessionStatus(
      current.providerSessionId,
    );

    if (providerStatus.isUnknownStatus) {
      this.logger.warn(
        `Received unknown remote status "${providerStatus.rawStatus}" for payment ${current.referenceId}; skipping state mutation.`,
      );
      return toPaymentResponse(current);
    }

    if (isPendingCancelReconciliation) {
      if (
        providerStatus.status === PaymentStatus.PENDING ||
        providerStatus.status === PaymentStatus.PROCESSING
      ) {
        if (adapter.supportsCancellation && adapter.cancelSession) {
          try {
            const cancelResult = await adapter.cancelSession({
              providerSessionId: current.providerSessionId,
              referenceId: current.referenceId,
              reason: `Reconciling deferred cancellation for ${current.referenceId}`,
            });
            if (
              cancelResult.status === PaymentStatus.CANCELLED ||
              cancelResult.status === PaymentStatus.EXPIRED
            ) {
              await this.clearPaymentReconciliation(current.id);
            } else if (cancelResult.status === PaymentStatus.PAID) {
              await this.applySyncEvent(current, cancelResult);
            }
          } catch (error) {
            this.logger.warn(
              `Cancellation reconciliation retry failed for ${current.referenceId}: ${error instanceof Error ? error.message : String(error)}`,
            );
          }
        }
      } else if (
        providerStatus.status === PaymentStatus.CANCELLED ||
        providerStatus.status === PaymentStatus.EXPIRED
      ) {
        await this.clearPaymentReconciliation(current.id);
      } else if (providerStatus.status === PaymentStatus.PAID) {
        await this.applySyncEvent(current, providerStatus);
      }

      const refreshedAfterCancelSync = await this.paymentRepo.findPaymentByIdOwned(
        this.prisma,
        paymentId,
        userId,
      );
      return toPaymentResponse(refreshedAfterCancelSync ?? current);
    }

    const shouldApplyEvent = active
      ? providerStatus.status !== current.status
      : providerStatus.status === PaymentStatus.PAID;

    if (shouldApplyEvent) {
      await this.applySyncEvent(current, providerStatus);
    }

    const updated = await this.paymentRepo.findPaymentByIdOwned(
      this.prisma,
      paymentId,
      userId,
    );

    return toPaymentResponse(updated ?? current);
  }

  private async applySyncEvent(
    current: {
      id: string;
      provider: import('../generated/prisma/client.js').PaymentProvider;
      providerSessionId: string | null;
      referenceId: string;
    },
    providerStatus: import('./providers/payment-provider.interface.js').NormalizedPaymentStatus,
  ): Promise<void> {
    if (!current.providerSessionId) {
      return;
    }

    await this.lifecycleService.applyNormalizedEvent({
      provider: current.provider,
      providerEventRef: `sync_${current.providerSessionId}_${providerStatus.status}`,
      idempotencyKey: `SYNC:${current.provider}:${current.providerSessionId}:${providerStatus.status}`,
      eventType: `sync.payment.${providerStatus.status.toLowerCase()}`,
      internalPaymentId: current.id,
      providerSessionId: current.providerSessionId,
      providerPaymentRef: providerStatus.providerPaymentRef,
      referenceId: current.referenceId,
      status: providerStatus.status,
      amount: providerStatus.amount ?? null,
      currency: providerStatus.currency ?? null,
      paymentMethod: providerStatus.paymentMethod,
      paidAt: providerStatus.paidAt,
      failureReason: providerStatus.failureReason,
      sanitizedMetadata: {
        source: 'active_sync',
        rawStatus: providerStatus.rawStatus,
      },
    });
  }

  private async clearPaymentReconciliation(paymentId: string): Promise<void> {
    const updateFn = (
      this.prisma.payment as unknown as { update?: unknown }
    ).update;
    if (typeof updateFn === 'function') {
      await this.prisma.payment.update({
        where: { id: paymentId },
        data: {
          requiresReconciliation: false,
          reconciliationReason: null,
        },
      });
    }
  }

  private async completeSessionCreationWithRecovery(
    userId: string,
    adapter: PaymentProviderAdapter,
    prep: {
      recoverExisting: boolean;
      paymentId: string;
      orderId: string;
      orderNumber: string;
      referenceId: string;
      amount: number;
      currency: string;
      attemptNumber: number;
      channelGroup: CreatePaymentDto['channelGroup'];
      sessionExpiry: Date;
      idempotencyKey?: string;
      customer?: PaymentCustomerInfo;
    },
  ): Promise<PaymentResponseDto> {
    let session: NormalizedProviderSession | null = null;

    if (prep.recoverExisting && adapter.supportsReferenceLookup === true && adapter.findSessionByReference) {
      session = await adapter.findSessionByReference(prep.referenceId);
    }

    if (!session) {
      try {
        session = await adapter.createSession({
          paymentId: prep.paymentId,
          orderId: prep.orderId,
          orderNumber: prep.orderNumber,
          referenceId: prep.referenceId,
          amount: prep.amount,
          currency: prep.currency,
          attemptNumber: prep.attemptNumber,
          channelGroup: prep.channelGroup ?? 'ALL',
          expiresAt: prep.sessionExpiry,
          idempotencyKey: prep.idempotencyKey,
          customer: prep.customer,
        });
      } catch (error) {
        if (
          adapter.supportsReferenceLookup === true &&
          adapter.findSessionByReference
        ) {
          const recovered = await adapter.findSessionByReference(
            prep.referenceId,
          );
          if (recovered) {
            this.logger.log(
              `Recovered remote payment session ${recovered.providerSessionId} for reference ${prep.referenceId} after gateway failure.`,
            );
            session = recovered;
          }
        }

        if (!session) {
          const updateFn = (
            this.prisma.payment as unknown as { update?: unknown }
          ).update;
          if (typeof updateFn === 'function') {
            const msg =
              error instanceof Error ? error.message : 'Session creation failed';
            const definitiveRejection =
              adapter.supportsReferenceLookup === true ||
              this.isDefinitiveCreateRejection(error);

            if (definitiveRejection) {
              await this.prisma.payment.update({
                where: { id: prep.paymentId },
                data: {
                  status: PaymentStatus.FAILED,
                  failureReason: msg.slice(0, 250),
                  requiresReconciliation: false,
                  reconciliationReason: null,
                },
              });
            } else {
              await this.prisma.payment.update({
                where: { id: prep.paymentId },
                data: {
                  status: PaymentStatus.PENDING,
                  requiresReconciliation: true,
                  reconciliationReason:
                    `Ambiguous remote session creation outcome; awaiting webhook or reconciliation: ${msg}`.slice(
                      0,
                      255,
                    ),
                },
              });
            }
          }
          throw error;
        }
      }
    }

    const updated = await this.prisma.$transaction(async (tx) => {
      await this.paymentRepo.lockOrderForUpdate(tx, prep.orderId);

      const updateFn = (tx.payment as unknown as { update?: unknown }).update;
      if (typeof updateFn === 'function') {
        return tx.payment.update({
          where: { id: prep.paymentId },
          data: {
            provider: session.provider,
            providerSessionId: session.providerSessionId,
            providerPaymentRef: session.providerPaymentRef,
            hostedUrl: session.hostedUrl,
            paymentMethod: session.paymentMethod,
            expiresAt: session.expiresAt,
          },
          include: {
            order: { select: { orderNumber: true } },
          },
        });
      }

      return {
        id: prep.paymentId,
        orderId: prep.orderId,
        userId,
        provider: session.provider,
        referenceId: prep.referenceId,
        providerSessionId: session.providerSessionId,
        providerPaymentRef: session.providerPaymentRef,
        amount: prep.amount,
        currency: prep.currency,
        status: session.status,
        attemptNumber: prep.attemptNumber,
        hostedUrl: session.hostedUrl,
        channelGroup: prep.channelGroup ?? 'ALL',
        paymentMethod: session.paymentMethod,
        idempotencyKey: prep.idempotencyKey ?? null,
        expiresAt: session.expiresAt,
        paidAt: null,
        failureReason: null,
        requiresReconciliation: false,
        reconciliationReason: null,
        createdAt: new Date(),
        updatedAt: new Date(),
        order: { orderNumber: prep.orderNumber },
      };
    });

    if (session.status !== PaymentStatus.PENDING) {
      return this.syncPaymentStatus(userId, prep.paymentId);
    }

    return toPaymentResponse(updated as never);
  }

  async handleXenditWebhook(
    rawPayload: unknown,
  ): Promise<{ received: true } & EventProcessingResult> {
    const mapper = this.webhookMapper ?? new XenditWebhookMapper();
    const normalizedEvent = mapper.normalize(rawPayload);
    const result =
      await this.lifecycleService.applyNormalizedEvent(normalizedEvent);

    return {
      received: true,
      ...result,
    };
  }

  private extractCustomerInfo(order: {
    userId: string;
    user?: {
      id: string;
      email: string;
      profile?: {
        firstName?: string | null;
        lastName?: string | null;
        displayName?: string | null;
      } | null;
    } | null;
  }): PaymentCustomerInfo | undefined {
    if (!order.user?.email) {
      return undefined;
    }
    const givenNames =
      order.user.profile?.firstName ??
      order.user.profile?.displayName ??
      'Wardrobe Sense';
    return {
      referenceId: `cust_${order.user.id}`,
      email: order.user.email,
      givenNames,
      surname: order.user.profile?.lastName ?? null,
    };
  }

  /**
   * Commits any overdue order expiration or overdue individual payment-attempt expiration
   * before transactional checks so state changes persist even if a subsequent validation throws.
   */
  private async reconcileLazyExpirationsForOrder(
    orderId: string,
    userId: string,
    now: Date,
    throwIfOrderExpired = true,
  ): Promise<void> {
    const order = await this.prisma.order.findFirst({
      where: { id: orderId, userId },
      include: { payments: true },
    });

    if (!order) {
      return;
    }

    if (
      order.status === OrderStatus.PENDING_PAYMENT &&
      order.paymentExpiresAt &&
      order.paymentExpiresAt.getTime() <= now.getTime()
    ) {
      await this.lifecycleService.expireOrderIfOverdue(order.id, now);
      if (throwIfOrderExpired) {
        throw new BadRequestException(
          'Order payment window has expired and reserved inventory has been released.',
        );
      }
      return;
    }

    const overdueAttempts = order.payments.filter(
      (p) =>
        isActivePaymentStatus(p.status) && p.expiresAt.getTime() <= now.getTime(),
    );

    if (overdueAttempts.length > 0) {
      await this.prisma.payment.updateMany({
        where: {
          id: { in: overdueAttempts.map((p) => p.id) },
          status: { in: [PaymentStatus.PENDING, PaymentStatus.PROCESSING] },
        },
        data: {
          status: PaymentStatus.EXPIRED,
          failureReason: 'Payment attempt expired',
        },
      });
    }
  }

  private generatePaymentReference(now: Date): string {
    const datePart = now.toISOString().slice(0, 10).replace(/-/g, '');
    const suffix = crypto.randomBytes(4).toString('hex').toUpperCase();
    return `WS-PAY-${datePart}-${suffix}`;
  }

  private async withOrderRedisLock<T>(
    orderId: string,
    fn: () => Promise<T>,
  ): Promise<T> {
    const lockKey = `lock:payment:order:${orderId}`;
    const lockToken = crypto.randomUUID();
    let acquired = false;

    try {
      const client = this.redisService.getClient();
      if (client.status === 'ready') {
        for (let attempt = 0; attempt < 4; attempt += 1) {
          const result = await client.set(lockKey, lockToken, 'PX', 10000, 'NX');
          if (result === 'OK') {
            acquired = true;
            break;
          }
          await new Promise((resolve) => setTimeout(resolve, 40));
        }
        if (!acquired) {
          throw new ConflictException(
            'Another payment operation is already in progress for this order. Please retry shortly.',
          );
        }
      }
    } catch (error) {
      if (error instanceof ConflictException) {
        throw error;
      }
      this.logger.debug(
        `Redis advisory lock skipped for order ${orderId}; falling back to PostgreSQL row lock.`,
      );
    }

    try {
      return await fn();
    } finally {
      if (acquired) {
        try {
          const client = this.redisService.getClient();
          const current = await client.get(lockKey);
          if (current === lockToken) {
            await client.del(lockKey);
          }
        } catch {
          // Lock has automatic 10s PX expiry
        }
      }
    }
  }

  private async markAmbiguousSessionReconciliation(
    paymentId: string,
    alreadyFlagged: boolean,
  ): Promise<void> {
    if (alreadyFlagged) {
      return;
    }
    const updateFn = (
      this.prisma.payment as unknown as { update?: unknown }
    ).update;
    if (typeof updateFn === 'function') {
      await this.prisma.payment.update({
        where: { id: paymentId },
        data: {
          requiresReconciliation: true,
          reconciliationReason:
            'Ambiguous remote session creation outcome; awaiting webhook or reconciliation',
        },
      });
    }
  }

  private isDefinitiveCreateRejection(error: unknown): boolean {
    if (!(error instanceof PaymentProviderError)) {
      return false;
    }
    if (error.retryable) {
      return false;
    }
    const status = error.statusCode;
    return (
      status !== undefined &&
      status >= 400 &&
      status < 500 &&
      status !== 408 &&
      status !== 409 &&
      status !== 429
    );
  }
}
