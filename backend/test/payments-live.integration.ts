import assert from 'node:assert/strict';
import 'dotenv/config';
import { ConfigService } from '@nestjs/config';
import { PrismaPg } from '@prisma/adapter-pg';
import { Pool } from 'pg';

import {
  InventoryMovementType,
  OrderStatus,
  PaymentStatus,
  PrismaClient,
  WebhookProcessingStatus,
} from '../src/generated/prisma/client.js';
import { OrdersService } from '../src/orders/orders.service.js';
import { PaymentLifecycleService } from '../src/payments/payment-lifecycle.service.js';
import { PaymentRepository } from '../src/payments/payment.repository.js';
import { MockPaymentProviderService } from '../src/payments/providers/mock-payment-provider.service.js';

const BASE_URL = 'http://127.0.0.1:3000/api/v1';

interface ApiResult<T = unknown> {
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
): Promise<ApiResult<T>> {
  const headers: Record<string, string> = { Accept: 'application/json' };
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
      // retry until ready
    }
    await new Promise((r) => setTimeout(r, 250));
  }
  throw new Error('Backend did not become ready on port 3000');
}

async function main(): Promise<void> {
  await waitForHealth();
  console.log('[PASS] Health ready on 127.0.0.1:3000');

  const pool = new Pool({ connectionString: process.env.DATABASE_URL });
  const adapter = new PrismaPg(pool);
  const prisma = new PrismaClient({ adapter });

  const config = new ConfigService({ APP_ENV: 'development', NODE_ENV: 'test' });
  const mockProvider = new MockPaymentProviderService(config);
  const repo = new PaymentRepository(prisma as never);
  const lifecycle = new PaymentLifecycleService(prisma as never, repo);
  const ordersService = new OrdersService(prisma as never);

  const createdUserIds: string[] = [];
  const createdOrderIds: string[] = [];

  try {
    const ts = Date.now();
    const pass = 'PhaseBTestPass#2026';

    const regA = await api<{ accessToken: string; user: { id: string } }>(
      'POST',
      '/auth/register',
      { email: `phaseb_a_${ts}@example.com`, password: pass },
    );
    assert.equal(regA.status, 201);
    const tokenA = regA.data.accessToken;
    const userAId = regA.data.user.id;
    createdUserIds.push(userAId);

    const regB = await api<{ accessToken: string; user: { id: string } }>(
      'POST',
      '/auth/register',
      { email: `phaseb_b_${ts}@example.com`, password: pass },
    );
    assert.equal(regB.status, 201);
    const tokenB = regB.data.accessToken;
    createdUserIds.push(regB.data.user.id);

    const catalog = await api<{ items: Array<{ id: string; slug: string }> }>(
      'GET',
      '/catalog/products?limit=5',
    );
    assert.equal(catalog.status, 200);
    const prod = catalog.data.items[0];
    const prodDetail = await api<{
      variants: Array<{ id: string; inventoryQuantity: number }>;
    }>('GET', `/catalog/products/${prod.slug}`, undefined, tokenA);
    assert.equal(prodDetail.status, 200);
    const variant = prodDetail.data.variants[0];
    const initialInv = variant.inventoryQuantity;

    const addrRes = await api<{ id: string }>(
      'POST',
      '/addresses',
      {
        label: 'Test',
        recipientName: 'Phase B Tester',
        phoneNumber: '+6281234567890',
        streetAddress: 'Jl. Test 1',
        city: 'Jakarta Selatan',
        province: 'DKI Jakarta',
        postalCode: '12190',
        country: 'ID',
        isDefault: true,
      },
      tokenA,
    );
    assert.equal(addrRes.status, 201);
    const addressId = addrRes.data.id;

    const createOrderWithQty = async (qty: number) => {
      const addCart = await api(
        'POST',
        '/cart/items',
        { productId: prod.id, variantId: variant.id, quantity: qty },
        tokenA,
      );
      assert.equal(addCart.status, 201);

      const ordRes = await api<{
        id: string;
        status: string;
        totalAmount: string | number;
      }>(
        'POST',
        '/checkout/orders',
        {
          addressId,
          courierCode: 'JNE',
          serviceCode: 'REG',
          notes: 'Phase B integration test',
        },
        tokenA,
      );
      assert.equal(ordRes.status, 201);
      createdOrderIds.push(ordRes.data.id);
      return ordRes.data;
    };

    // 1. Auth, spoofing rejection, server amount, cross-user, failure->retry->PAID->dedup->OOO
    const order1 = await createOrderWithQty(2);
    assert.equal(order1.status, 'PENDING_PAYMENT');

    assert.equal((await api('POST', `/orders/${order1.id}/payments`, {})).status, 401);
    assert.equal((await api('GET', `/orders/${order1.id}/payments`)).status, 401);

    const spoof = await api(
      'POST',
      `/orders/${order1.id}/payments`,
      { amount: 100, status: 'PAID' },
      tokenA,
    );
    assert.equal(spoof.status, 400);

    const pay1Res = await api<{
      id: string;
      amount: number;
      provider: string;
      status: string;
      attemptNumber: number;
      providerSessionId: string;
    }>(
      'POST',
      `/orders/${order1.id}/payments`,
      { channelGroup: 'QRIS', idempotencyKey: `idem-1-${ts}` },
      tokenA,
    );
    assert.equal(pay1Res.status, 201);
    const pay1 = pay1Res.data;
    assert.equal(pay1.amount, Number(order1.totalAmount));
    assert.equal(pay1.provider, 'MOCK');
    assert.equal(pay1.status, 'PENDING');
    assert.equal(pay1.attemptNumber, 1);

    // Cross-user isolation
    assert.equal((await api('GET', `/orders/${order1.id}/payments`, undefined, tokenB)).status, 404);
    assert.equal((await api('GET', `/payments/${pay1.id}`, undefined, tokenB)).status, 404);
    assert.equal((await api('POST', `/payments/${pay1.id}/retry`, {}, tokenB)).status, 404);
    assert.equal((await api('POST', `/orders/${order1.id}/payments`, {}, tokenB)).status, 404);

    // Duplicate POST returns active payment idempotently
    const pay1Dup = await api<{ id: string }>(
      'POST',
      `/orders/${order1.id}/payments`,
      {},
      tokenA,
    );
    assert.equal(pay1Dup.data.id, pay1.id);
    assert.equal(
      await prisma.payment.count({ where: { orderId: order1.id } }),
      1,
    );

    // Active attempt cannot be retried
    assert.equal(
      (await api('POST', `/payments/${pay1.id}/retry`, {}, tokenA)).status,
      409,
    );

    // Retryable failure preserves reservation
    const failEvt = mockProvider.setSessionOutcomeForTest(
      pay1.providerSessionId,
      PaymentStatus.FAILED,
      { failureReason: 'Simulated decline', paymentMethod: 'MOCK_QRIS' },
    );
    const failApply = await lifecycle.applyNormalizedEvent(failEvt);
    assert.equal(failApply.paymentStatus, PaymentStatus.FAILED);
    assert.equal(failApply.orderStatus, OrderStatus.PENDING_PAYMENT);

    const varAfterFail = await prisma.productVariant.findUnique({
      where: { id: variant.id },
    });
    assert.equal(varAfterFail?.inventoryQuantity, initialInv);
    assert.equal(varAfterFail?.reservedQuantity, 2);

    // Retry creates attempt #2
    const retryRes = await api<{
      id: string;
      attemptNumber: number;
      status: string;
      providerSessionId: string;
    }>('POST', `/payments/${pay1.id}/retry`, { channelGroup: 'VA' }, tokenA);
    assert.equal(retryRes.status, 201);
    const pay2 = retryRes.data;
    assert.equal(pay2.attemptNumber, 2);
    assert.equal(pay2.status, 'PENDING');

    // PROCESSING -> PAID consumes stock atomically
    const procEvt = mockProvider.setSessionOutcomeForTest(
      pay2.providerSessionId,
      PaymentStatus.PROCESSING,
      { paymentMethod: 'MOCK_VA' },
    );
    assert.equal(
      (await lifecycle.applyNormalizedEvent(procEvt)).paymentStatus,
      PaymentStatus.PROCESSING,
    );

    const paidEvt = mockProvider.setSessionOutcomeForTest(
      pay2.providerSessionId,
      PaymentStatus.PAID,
      {
        paymentMethod: 'MOCK_VA',
        amount: Number(order1.totalAmount),
        currency: 'IDR',
      },
    );
    const paidApply = await lifecycle.applyNormalizedEvent(paidEvt);
    assert.equal(paidApply.orderStatus, OrderStatus.PAID);
    assert.equal(paidApply.paymentStatus, PaymentStatus.PAID);

    const varAfterPaid = await prisma.productVariant.findUnique({
      where: { id: variant.id },
    });
    assert.equal(varAfterPaid?.inventoryQuantity, initialInv - 2);
    assert.equal(varAfterPaid?.reservedQuantity, 0);
    assert.equal(
      await prisma.inventoryMovement.count({
        where: { orderId: order1.id, type: InventoryMovementType.FULFILLMENT },
      }),
      1,
    );

    // Duplicate PAID & Out-of-order FAILED
    const dupPaid = await lifecycle.applyNormalizedEvent(paidEvt);
    assert.equal(dupPaid.deduplicated, true);
    assert.equal(
      dupPaid.processingStatus,
      WebhookProcessingStatus.IGNORED_DUPLICATE,
    );

    const oooFail = await lifecycle.applyNormalizedEvent(
      mockProvider.setSessionOutcomeForTest(
        pay2.providerSessionId,
        PaymentStatus.FAILED,
        { eventId: `ooo_fail_${ts}` },
      ),
    );
    assert.equal(oooFail.outOfOrderIgnored, true);

    assert.equal((await api('POST', `/orders/${order1.id}/payments`, {}, tokenA)).status, 409);
    assert.equal((await api('POST', `/payments/${pay2.id}/retry`, {}, tokenA)).status, 409);
    assert.equal((await api('POST', `/orders/${order1.id}/cancel`, {}, tokenA)).status, 400);
    console.log('[PASS] Test 1: Lifecycle FAILED -> Retry -> PROCESSING -> PAID -> Dedup -> OOO');

    // 2. Concurrent payment creation (5 parallel HTTP POSTs)
    const order2 = await createOrderWithQty(1);
    const concReqs = await Promise.all(
      Array.from({ length: 5 }, (_, idx) =>
        api(
          'POST',
          `/orders/${order2.id}/payments`,
          { channelGroup: 'ALL', idempotencyKey: `conc-${idx}-${ts}` },
          tokenA,
        ),
      ),
    );
    assert.equal(
      await prisma.payment.count({ where: { orderId: order2.id } }),
      1,
    );
    assert.ok(concReqs.every((r) => [200, 201, 409].includes(r.status)));

    const cancel2 = await api<{ status: string }>(
      'POST',
      `/orders/${order2.id}/cancel`,
      {},
      tokenA,
    );
    assert.equal(cancel2.status, 201);
    assert.equal(cancel2.data.status, 'CANCELLED');
    const payAfterCancel2 = await prisma.payment.findFirst({
      where: { orderId: order2.id },
    });
    assert.equal(payAfterCancel2?.status, PaymentStatus.CANCELLED);

    // Late PAID after cancellation -> RECONCILIATION_REQUIRED
    const latePaid = await lifecycle.applyNormalizedEvent(
      mockProvider.setSessionOutcomeForTest(
        payAfterCancel2!.providerSessionId!,
        PaymentStatus.PAID,
        { eventId: `late_cancel_${ts}` },
      ),
    );
    assert.equal(latePaid.requiresReconciliation, true);
    assert.equal(
      latePaid.processingStatus,
      WebhookProcessingStatus.RECONCILIATION_REQUIRED,
    );
    const order2Final = await prisma.order.findUnique({ where: { id: order2.id } });
    assert.equal(order2Final?.status, OrderStatus.CANCELLED);
    console.log('[PASS] Test 2: Concurrency (5 parallel POSTs), Cancel cleanup, Late PAID reconciliation');

    // 3. Cancel vs PAID race against PostgreSQL FOR UPDATE locks
    const order3 = await createOrderWithQty(1);
    const pay3Res = await api<{ id: string; providerSessionId: string }>(
      'POST',
      `/orders/${order3.id}/payments`,
      {},
      tokenA,
    );
    assert.equal(pay3Res.status, 201);
    const pay3 = pay3Res.data;
    const raceEvt = mockProvider.setSessionOutcomeForTest(
      pay3.providerSessionId,
      PaymentStatus.PAID,
      {
        eventId: `race_evt_${ts}`,
        amount: Number(order3.totalAmount),
        currency: 'IDR',
      },
    );

    const invBeforeRace = (await prisma.productVariant.findUnique({
      where: { id: variant.id },
    }))!;
    const [raceCancel, racePay] = await Promise.allSettled([
      ordersService.cancelOrder(userAId, order3.id),
      lifecycle.applyNormalizedEvent(raceEvt),
    ]);

    const order3Final = (await prisma.order.findUnique({ where: { id: order3.id } }))!;
    const varFinalRace = (await prisma.productVariant.findUnique({
      where: { id: variant.id },
    }))!;
    const pay3Final = (await prisma.payment.findUnique({ where: { id: pay3.id } }))!;

    assert.equal(varFinalRace.reservedQuantity, 0);
    assert.ok(varFinalRace.inventoryQuantity >= 0);

    if (order3Final.status === OrderStatus.PAID) {
      assert.equal(racePay.status, 'fulfilled');
      assert.equal(raceCancel.status, 'rejected');
      assert.equal(
        varFinalRace.inventoryQuantity,
        invBeforeRace.inventoryQuantity - 1,
      );
    } else {
      assert.equal(order3Final.status, OrderStatus.CANCELLED);
      assert.equal(raceCancel.status, 'fulfilled');
      assert.equal(
        varFinalRace.inventoryQuantity,
        invBeforeRace.inventoryQuantity,
      );
      assert.equal(pay3Final.requiresReconciliation, true);
    }
    console.log(`[PASS] Test 3: Live Cancel vs PAID race safe (winner=${order3Final.status})`);

    // 4. Overdue order expiration & release
    const order4 = await createOrderWithQty(1);
    await api('POST', `/orders/${order4.id}/payments`, {}, tokenA);
    await prisma.order.update({
      where: { id: order4.id },
      data: { paymentExpiresAt: new Date(Date.now() - 60_000) },
    });
    assert.equal((await api('POST', `/orders/${order4.id}/payments`, {}, tokenA)).status, 400);
    const order4Final = await prisma.order.findUnique({ where: { id: order4.id } });
    assert.equal(order4Final?.status, OrderStatus.CANCELLED);
    const varAfterExp = await prisma.productVariant.findUnique({
      where: { id: variant.id },
    });
    assert.equal(varAfterExp?.reservedQuantity, 0);
    console.log('[PASS] Test 4: Overdue order expiration & reservation release');

    console.log('ALL_PHASE_B_LIVE_INTEGRATION_TESTS_PASSED=1');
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
  console.error('INTEGRATION_TEST_FAILED:', err);
  process.exit(1);
});
