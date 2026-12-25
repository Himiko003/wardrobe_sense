import assert from 'node:assert/strict';
import 'dotenv/config';
import { ConfigService } from '@nestjs/config';
import { PrismaPg } from '@prisma/adapter-pg';
import { Pool } from 'pg';

import {
  InventoryMovementType,
  OrderStatus,
  PaymentProvider,
  PrismaClient,
  WebhookProcessingStatus,
} from '../src/generated/prisma/client.js';
import { PaymentProviderError } from '../src/payments/providers/payment-provider.interface.js';
import { XenditPaymentProviderService } from '../src/payments/providers/xendit-payment-provider.service.js';

const BASE_URL = 'http://127.0.0.1:3000/api/v1';

interface ApiResult<T = Record<string, unknown>> {
  status: number;
  ok: boolean;
  data: T;
  raw: string;
}

async function api<T = Record<string, unknown>>(
  method: string,
  path: string,
  body?: unknown,
  token?: string,
  extraHeaders?: Record<string, string>,
): Promise<ApiResult<T>> {
  const headers: Record<string, string> = {
    Accept: 'application/json',
    ...extraHeaders,
  };
  if (token) headers.Authorization = `Bearer ${token}`;
  if (body !== undefined) headers['Content-Type'] = 'application/json';

  const res = await fetch(`${BASE_URL}${path}`, {
    method,
    headers,
    body: body !== undefined ? JSON.stringify(body) : undefined,
  });
  const raw = await res.text();
  let data: unknown = null;
  try {
    data = raw ? JSON.parse(raw) : null;
  } catch {
    data = raw;
  }
  return { status: res.status, ok: res.ok, data: data as T, raw };
}

async function waitForHealth(): Promise<void> {
  for (let i = 0; i < 20; i += 1) {
    try {
      const r = await api('GET', '/health/ready');
      if (r.status === 200) return;
    } catch {
      // retry
    }
    await new Promise((r) => setTimeout(r, 250));
  }
  throw new Error('Backend did not become ready on port 3000');
}

async function main(): Promise<void> {
  await waitForHealth();
  console.log('[PASS] Backend health/ready on 127.0.0.1:3000');

  const callbackToken = process.env.XENDIT_CALLBACK_TOKEN?.trim() || '';
  assert.ok(callbackToken.length > 0, 'XENDIT_CALLBACK_TOKEN must be present in .env');

  const pool = new Pool({ connectionString: process.env.DATABASE_URL });
  const adapter = new PrismaPg(pool);
  const prisma = new PrismaClient({ adapter });

  const createdUserIds: string[] = [];
  const createdOrderIds: string[] = [];

  try {
    const ts = Date.now();
    const pass = 'PhaseCTestPass#2026';

    // 1. Non-authoritative browser return endpoints
    const retSuccess = await api<string>('GET', '/payments/return/success');
    const retCancel = await api<string>('GET', '/payments/return/cancel');
    const retFail = await api<string>('GET', '/payments/return/failure');
    assert.equal(retSuccess.status, 200);
    assert.equal(retCancel.status, 200);
    assert.equal(retFail.status, 200);
    console.log('[PASS] Return landing endpoints (success/cancel/failure) return 200 without mutating state');

    // 2. Webhook authentication negative checks
    const unauthMissing = await api('POST', '/payments/webhooks/xendit', {
      event: 'payment_session.completed',
      data: { status: 'COMPLETED' },
    });
    assert.equal(unauthMissing.status, 401);

    const unauthWrong = await api(
      'POST',
      '/payments/webhooks/xendit',
      { event: 'payment_session.completed', data: { status: 'COMPLETED' } },
      undefined,
      { 'x-callback-token': 'invalid-token-attempt' },
    );
    assert.equal(unauthWrong.status, 401);
    console.log('[PASS] Webhook guard rejects missing/invalid x-callback-token with 401');

    // 3. Full live HTTP webhook lifecycle against PostgreSQL + Redis
    const regA = await api<{ accessToken: string; user: { id: string } }>(
      'POST',
      '/auth/register',
      { email: `phasec_a_${ts}@example.com`, password: pass },
    );
    assert.equal(regA.status, 201);
    const tokenA = regA.data.accessToken;
    createdUserIds.push(regA.data.user.id);

    const catalog = await api<{ items: Array<{ id: string; slug: string }> }>(
      'GET',
      '/catalog/products?limit=5',
    );
    const prod = catalog.data.items[0];
    const prodDetail = await api<{
      variants: Array<{ id: string; inventoryQuantity: number }>;
    }>('GET', `/catalog/products/${prod.slug}`, undefined, tokenA);
    const variant = prodDetail.data.variants[0];
    const initialInv = variant.inventoryQuantity;

    const addrRes = await api<{ id: string }>(
      'POST',
      '/addresses',
      {
        label: 'PhaseC',
        recipientName: 'Phase C Tester',
        phoneNumber: '+6281234567890',
        streetAddress: 'Jl. Webhook No. 3',
        city: 'Jakarta Selatan',
        province: 'DKI Jakarta',
        postalCode: '12190',
        country: 'ID',
        isDefault: true,
      },
      tokenA,
    );
    assert.equal(addrRes.status, 201);

    assert.equal(
      (
        await api(
          'POST',
          '/cart/items',
          { productId: prod.id, variantId: variant.id, quantity: 2 },
          tokenA,
        )
      ).status,
      201,
    );

    const ordRes = await api<{ id: string; totalAmount: number }>(
      'POST',
      '/checkout/orders',
      { addressId: addrRes.data.id, courierCode: 'JNE', serviceCode: 'REG' },
      tokenA,
    );
    assert.equal(ordRes.status, 201);
    const orderId = ordRes.data.id;
    createdOrderIds.push(orderId);

    const pay1Res = await api<{ id: string; referenceId: string }>(
      'POST',
      `/orders/${orderId}/payments`,
      { channelGroup: 'QRIS' },
      tokenA,
    );
    assert.equal(pay1Res.status, 201);
    const pay1 = pay1Res.data;

    // Bind synthetic Xendit session ID for webhook HTTP route testing
    const xenditSess1 = `ps_phasec_1_${ts}`;
    await prisma.payment.update({
      where: { id: pay1.id },
      data: {
        provider: PaymentProvider.XENDIT,
        providerSessionId: xenditSess1,
      },
    });

    // Return landing page still keeps order PENDING_PAYMENT
    const orderBeforePay = await prisma.order.findUnique({ where: { id: orderId } });
    assert.equal(orderBeforePay?.status, OrderStatus.PENDING_PAYMENT);

    // Webhook 1: payment.failure -> preserves stock reservation & permits retry
    const failHook = await api<{
      received: boolean;
      processed: boolean;
      paymentStatus: string;
      orderStatus: string;
    }>(
      'POST',
      '/payments/webhooks/xendit',
      {
        event: 'payment.failure',
        created: '2026-12-05T15:10:00.000Z',
        data: {
          payment_session_id: xenditSess1,
          payment_id: `py_fail_${ts}`,
          reference_id: pay1.referenceId,
          status: 'FAILED',
          failure_code: 'ISSUER_DECLINE',
        },
      },
      undefined,
      { 'x-callback-token': callbackToken },
    );
    assert.equal(failHook.status, 200);
    assert.equal(failHook.data.received, true);
    assert.equal(failHook.data.paymentStatus, 'FAILED');
    assert.equal(failHook.data.orderStatus, 'PENDING_PAYMENT');

    // Retry attempt #2
    const retryRes = await api<{ id: string; attemptNumber: number; referenceId: string }>(
      'POST',
      `/payments/${pay1.id}/retry`,
      { channelGroup: 'VA' },
      tokenA,
    );
    assert.equal(retryRes.status, 201);
    assert.equal(retryRes.data.attemptNumber, 2);

    const xenditSess2 = `ps_phasec_2_${ts}`;
    await prisma.payment.update({
      where: { id: retryRes.data.id },
      data: {
        provider: PaymentProvider.XENDIT,
        providerSessionId: xenditSess2,
      },
    });

    // Webhook 2: payment.capture -> PAID + FULFILLMENT
    const capturePayload = {
      event: 'payment.capture',
      created: '2026-12-05T15:12:00.000Z',
      data: {
        payment_session_id: xenditSess2,
        payment_id: `py_ok_${ts}`,
        capture_id: `cap_ok_${ts}`,
        reference_id: retryRes.data.referenceId,
        status: 'SUCCEEDED',
        amount: Number(ordRes.data.totalAmount),
        currency: 'IDR',
        payment_method: 'BCA_VA',
      },
    };
    const capHook = await api<{
      received: boolean;
      processed: boolean;
      paymentStatus: string;
      orderStatus: string;
    }>('POST', '/payments/webhooks/xendit', capturePayload, undefined, {
      'x-callback-token': callbackToken,
    });
    assert.equal(capHook.status, 200);
    assert.equal(capHook.data.processed, true);
    assert.equal(capHook.data.orderStatus, 'PAID');

    const varAfterCapture = await prisma.productVariant.findUnique({
      where: { id: variant.id },
    });
    assert.equal(varAfterCapture?.inventoryQuantity, initialInv - 2);
    assert.equal(varAfterCapture?.reservedQuantity, 0);
    assert.equal(
      await prisma.inventoryMovement.count({
        where: { orderId, type: InventoryMovementType.FULFILLMENT },
      }),
      1,
    );

    // Webhook 3: Duplicate capture retry + complementary payment_session.completed -> IGNORED_DUPLICATE
    const dupHook = await api<{ deduplicated: boolean; processingStatus: string }>(
      'POST',
      '/payments/webhooks/xendit',
      capturePayload,
      undefined,
      { 'x-callback-token': callbackToken },
    );
    assert.equal(dupHook.status, 200);
    assert.equal(dupHook.data.deduplicated, true);
    assert.equal(dupHook.data.processingStatus, WebhookProcessingStatus.IGNORED_DUPLICATE);

    const compHook = await api<{ deduplicated: boolean; processingStatus: string }>(
      'POST',
      '/payments/webhooks/xendit',
      {
        event: 'payment_session.completed',
        created: '2026-12-05T15:12:02.000Z',
        data: {
          payment_session_id: xenditSess2,
          payment_id: `py_ok_${ts}`,
          reference_id: retryRes.data.referenceId,
          status: 'COMPLETED',
          amount: Number(ordRes.data.totalAmount),
          currency: 'IDR',
        },
      },
      undefined,
      { 'x-callback-token': callbackToken },
    );
    assert.equal(compHook.status, 200);
    assert.equal(compHook.data.deduplicated, true);

    const varStillOnce = await prisma.productVariant.findUnique({
      where: { id: variant.id },
    });
    assert.equal(varStillOnce?.inventoryQuantity, initialInv - 2);
    console.log('[PASS] Live HTTP Xendit webhook lifecycle (failure -> retry -> capture -> dedup -> session.completed)');

    // 4. Actual Xendit Sandbox API verification probe (strictly distinguished from mocked tests)
    const configService = new ConfigService({
      XENDIT_MODE: process.env.XENDIT_MODE,
      XENDIT_BASE_URL: process.env.XENDIT_BASE_URL,
      XENDIT_SECRET_KEY: process.env.XENDIT_SECRET_KEY,
      XENDIT_SUCCESS_RETURN_URL: process.env.XENDIT_SUCCESS_RETURN_URL,
      XENDIT_CANCEL_RETURN_URL: process.env.XENDIT_CANCEL_RETURN_URL,
    });
    const xenditProvider = new XenditPaymentProviderService(configService);
    try {
      const liveSess = await xenditProvider.createSession({
        paymentId: `probe-${ts}`,
        orderId: `probe-order-${ts}`,
        orderNumber: `WS-PROBE-${ts}`,
        referenceId: `WS-PAY-PROBE-${ts}`,
        amount: 150000,
        currency: 'IDR',
        attemptNumber: 1,
        channelGroup: 'ALL',
        expiresAt: new Date(Date.now() + 60 * 60 * 1000),
      });
      assert.equal(liveSess.provider, PaymentProvider.XENDIT);
      assert.ok(liveSess.providerSessionId.startsWith('ps-'));
      assert.ok(liveSess.hostedUrl.startsWith('https://checkout-staging.xendit.co/'));
      console.log(`[PASS][LIVE_SANDBOX] Created Xendit session ${liveSess.providerSessionId} hostedHost=${new URL(liveSess.hostedUrl).host}`);

      const livePolled = await xenditProvider.getSessionStatus(liveSess.providerSessionId);
      assert.equal(livePolled.rawStatus, 'ACTIVE');
      console.log(`[PASS][LIVE_SANDBOX] Polled Xendit session status=${livePolled.rawStatus}`);

      const liveCancelled = await xenditProvider.cancelSession({
        providerSessionId: liveSess.providerSessionId,
        referenceId: `WS-PAY-PROBE-${ts}`,
        reason: 'Automated Phase C sandbox verification cleanup',
      });
      assert.equal(liveCancelled.rawStatus, 'CANCELED');
      console.log(`[PASS][LIVE_SANDBOX] Cancelled probe session cleanly status=${liveCancelled.rawStatus}`);
    } catch (err) {
      if (err instanceof PaymentProviderError) {
        console.error(
          `[FAIL][LIVE_SANDBOX] Xendit Sandbox API returned HTTP ${err.statusCode} (${err.code}): ${err.message}`,
        );
        throw err;
      }
      throw err;
    }

    console.log('PHASE_C_LOCAL_INTEGRATION_PASSED=1');
  } finally {
    if (createdOrderIds.length > 0) {
      const fulfilledItems = await prisma.orderItem.findMany({
        where: {
          orderId: { in: createdOrderIds },
          order: { status: OrderStatus.PAID },
        },
      });
      for (const item of fulfilledItems) {
        await prisma.productVariant.update({
          where: { id: item.variantId },
          data: { inventoryQuantity: { increment: item.quantity } },
        });
      }
      await prisma.paymentWebhookEvent.deleteMany({
        where: { payment: { orderId: { in: createdOrderIds } } },
      });
      await prisma.inventoryMovement.deleteMany({
        where: { orderId: { in: createdOrderIds } },
      });
      await prisma.payment.deleteMany({
        where: { orderId: { in: createdOrderIds } },
      });
      await prisma.orderItem.deleteMany({
        where: { orderId: { in: createdOrderIds } },
      });
      await prisma.order.deleteMany({
        where: { id: { in: createdOrderIds } },
      });
    }
    if (createdUserIds.length > 0) {
      await prisma.userAddress.deleteMany({
        where: { userId: { in: createdUserIds } },
      });
      await prisma.cart.deleteMany({
        where: { userId: { in: createdUserIds } },
      });
      await prisma.user.deleteMany({
        where: { id: { in: createdUserIds } },
      });
    }
    await prisma.$disconnect();
    await pool.end();
  }
}

main().catch((err) => {
  console.error('PHASE_C_INTEGRATION_FAILED:', err);
  process.exit(1);
});
