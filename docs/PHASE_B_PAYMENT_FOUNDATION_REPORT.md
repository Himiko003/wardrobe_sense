# Wardrobe Sense — Phase B: Payment Foundation & Backend Architecture Report

**Date:** 2026-12-05  
**Phase:** Phase B Only (Database Foundation, `PaymentsModule`, Provider Abstraction, Lifecycle & Inventory Integrity)  
**Branch:** `update-personal-main` (no Git commits or pushes performed)

---

## 1. Executive Summary

Phase B has established the complete backend payment foundation without exposing Xendit credentials, initiating live financial transactions, or altering any Flutter UI screens:

- **Environment & Stale Backend Restart (B1):** Inspected `PID 26712` listening on port `3000`, confirmed it belonged to `wardrobe_sense\backend\dist\main`, replaced it with the latest compiled Phase B build against healthy PostgreSQL (`127.0.0.1:5433`) and Redis (`127.0.0.1:6379`) containers, and verified `/api/v1/health/ready` (`200 OK`).
- **Additive Payment Schema & Backup Safety (B2–B3):** Created a verified pre-Phase-B PostgreSQL dump (`189,754` bytes), generated and audited additive migration `20261205145022_payment_foundation`, validated it on a disposable PostgreSQL database (`28` tables, exit `0`), deployed it cleanly to `wardrobe_sense`, and regenerated Prisma Client `7.10.0`.
- **Modular `PaymentsModule` & Provider Abstraction (B4–B5):** Implemented `PaymentsModule`, `PaymentsController`, `PaymentsService`, `PaymentLifecycleService`, `PaymentRepository`, `PaymentProviderAdapter`, `PaymentProviderRegistry`, and a deterministic non-production `MockPaymentProviderService` guarded against `production` environments.
- **Payment APIs & Lifecycle Safety (B6–B7):** Delivered four authenticated endpoints using server-authoritative `Order.totalAmount`, PostgreSQL `Order FOR UPDATE` row locking, Redis advisory locking, strict `PaymentStatus` transitions, atomic `reservedQuantity` → `inventoryQuantity` consumption (`FULFILLMENT`), `RELEASE` on cancellation/expiration, and late-payment reconciliation flags (`requiresReconciliation`).
- **Comprehensive Testing & Regression (B8–B9):** Expanded Jest unit tests to `33/33` suites (`141/141` passed), passed all live HTTP + PostgreSQL concurrency/race/lifecycle integration scenarios (`INT_EXIT=0`), verified clean `oxlint` (`0` errors), `tsc` (`0`), `nest build` (`0`), and Flutter regression (`104/104` passed).

---

## 2. Database Changes

Added via [`prisma/schema.prisma`](../backend/prisma/schema.prisma):

1. **New Enums:**
   - `PaymentProvider`: `MOCK`, `XENDIT`
   - `PaymentStatus`: `PENDING`, `PROCESSING`, `PAID`, `FAILED`, `EXPIRED`, `CANCELLED`
   - `WebhookProcessingStatus`: `RECEIVED`, `PROCESSED`, `IGNORED_DUPLICATE`, `RECONCILIATION_REQUIRED`, `FAILED`

2. **`Order` Additive Fields:**
   - `paymentExpiresAt DateTime?` (default 24h window set in `CheckoutService.createOrder`)
   - `paidAt DateTime?`
   - `cancelledAt DateTime?`
   - Relation `payments Payment[]` + index `@@index([status, paymentExpiresAt])`
   - Relation `payments Payment[]` added on `User`.

3. **`Payment` Table:**
   - Fields: `id` (UUID), `orderId`, `userId`, `provider`, `referenceId` (`@unique`, internal `WS-PAY-...`), `providerSessionId` (`@unique`), `providerPaymentRef` (`@unique`), `amount` (`Decimal(12,2)`), `currency` (`IDR`), `status` (`PENDING`), `attemptNumber` (`@@unique([orderId, attemptNumber])`), `hostedUrl`, `channelGroup`, `paymentMethod`, `idempotencyKey` (`@@unique([orderId, idempotencyKey])`), `expiresAt`, `paidAt`, `failureReason`, `requiresReconciliation`, `reconciliationReason`, `createdAt`, `updatedAt`.
   - Foreign keys: `Order` (`ON DELETE CASCADE`), `User` (`ON DELETE RESTRICT`).

4. **`PaymentWebhookEvent` Table:**
   - Fields: `id` (UUID), `provider`, `providerEventRef`, `idempotencyKey` (`@unique`), `eventType`, `paymentId` (`ON DELETE SET NULL`), `processingStatus` (`RECEIVED`), `receivedAt`, `processedAt`, `metadata` (sanitized JSON), `processingNote`.

---

## 3. Migration & Backup Verification

- **Pre-Phase-B Backup:**  
  `C:\Users\USER\.gemini\antigravity\brain\9e442920-1727-44e7-a27d-02c8175d2578\scratch\wardrobe_sense_pre_phase_b_20261205.sql` (`189,754` bytes; verified readable with existing `Brand`, `Product`, and `User` DDL/data).
- **Migration File:** [`20261205145022_payment_foundation/migration.sql`](../backend/prisma/migrations/20261205145022_payment_foundation/migration.sql) (`112` lines, 100% additive `CREATE TYPE` / `ALTER TABLE ... ADD COLUMN` / `CREATE TABLE` / `CREATE INDEX` / `ADD CONSTRAINT`).
- **Validation Sequence:**
  1. Applied all 6 migrations to `wardrobe_sense_disposable_payment_verify` (`DISP_DEPLOY_EXIT=0`, `28` tables), then dropped disposable DB.
  2. Applied `20261205145022_payment_foundation` to live `wardrobe_sense` (`LIVE_DEPLOY_EXIT=0`).
  3. Regenerated Prisma Client `7.10.0` (`GENERATE_EXIT=0`).
  4. Verified post-test database state: `28` tables, `6` migrations applied (`Database schema is up to date!`), `User=1`, `WardrobeItem=11`, `Brand=5`, `Category=5`, `Product=12`, `ProductVariant=48` (all `inventoryQuantity=30`, `reservedQuantity=0`).

---

## 4. Payment Architecture

The NestJS modular monolith now includes [`PaymentsModule`](../backend/src/payments/payments.module.ts) imported by [`AppModule`](../backend/src/app.module.ts):

- [`PaymentsController`](../backend/src/payments/payments.controller.ts): Authenticates every route via `AccessTokenGuard`, validates UUIDs (`ParseUUIDPipe`), and rejects disallowed client fields via global `ValidationPipe`.
- [`PaymentsService`](../backend/src/payments/payments.service.ts): Orchestrates payment session creation, listing, detail retrieval, retry eligibility validation, lazy order/attempt expiration commit, and Redis advisory locking.
- [`PaymentLifecycleService`](../backend/src/payments/payment-lifecycle.service.ts): Owns the strict state machine, atomic `applyNormalizedEvent` processor, webhook metadata sanitization, late-payment reconciliation, and `expireOrderIfOverdue`.
- [`PaymentRepository`](../backend/src/payments/payment.repository.ts): Encapsulates PostgreSQL `FOR UPDATE` order row locking, guarded stock consumption/release, and event persistence.
- **Hardened Siblings:**
  - [`CheckoutService`](../backend/src/checkout/checkout.service.ts): Acquires `ProductVariant ... FOR UPDATE` row locks during `createOrder` and sets `paymentExpiresAt` (`+24h`).
  - [`OrdersService`](../backend/src/orders/orders.service.ts): Acquires `Order ... FOR UPDATE` inside `cancelOrder`, atomically guards `PENDING_PAYMENT -> CANCELLED`, cancels active `PENDING`/`PROCESSING` payments, releases stock once, and enriches order payloads with `paymentExpiresAt`, `paidAt`, and `latestPayment`.

---

## 5. Payment Provider Abstraction

- **Contract ([`payment-provider.interface.ts`](../backend/src/payments/providers/payment-provider.interface.ts)):**
  - Defines `PaymentProviderAdapter` (`createSession`, `getSessionStatus`, `cancelSession`, `normalizeStatus`), normalized session/status/event types, and `PaymentProviderError`.
- **Registry ([`payment-provider.registry.ts`](../backend/src/payments/providers/payment-provider.registry.ts)):**
  - Selects `MOCK` only in non-production environments; throws `ServiceUnavailableException` in `production` or when `PAYMENT_PROVIDER=XENDIT` is requested prior to Phase C.
- **Mock Provider ([`mock-payment-provider.service.ts`](../backend/src/payments/providers/mock-payment-provider.service.ts)):**
  - Generates deterministic `mock_sess_<sha256_prefix>` sessions with `PENDING` status and local placeholder `hostedUrl`.
  - Throws `ForbiddenException` across every method if `APP_ENV === 'production'` or `NODE_ENV === 'production'`.
  - Exposes `setSessionOutcomeForTest(...)` strictly as an internal programmatic test helper (no HTTP route or client flag exists to mark payments paid).

---

## 6. Payment State Transition Diagram

```mermaid
stateDiagram-v2
    [*] --> PENDING: Session Created (Order stays PENDING_PAYMENT)
    PENDING --> PROCESSING: Provider Processing Event
    PENDING --> PAID: Verified Capture (Order -> PAID, Stock Fulfilled)
    PENDING --> FAILED: Attempt Failed (Reservation Kept, Retryable)
    PENDING --> EXPIRED: TTL Elapsed (Attempt Expired; Order Released if Window Closed)
    PENDING --> CANCELLED: User Cancelled Order (Stock Released)

    PROCESSING --> PAID: Verified Capture (Order -> PAID, Stock Fulfilled)
    PROCESSING --> FAILED: Attempt Failed (Reservation Kept, Retryable)
    PROCESSING --> EXPIRED: TTL Elapsed
    PROCESSING --> CANCELLED: User Cancelled Order (Stock Released)

    FAILED --> [*]: Retry via POST /payments/:id/retry creates Attempt N+1
    EXPIRED --> [*]: Retryable if Order.paymentExpiresAt > now
    CANCELLED --> [*]
    PAID --> [*]
```

Note: Out-of-order late events targeting already terminal attempts (e.g., `FAILED` after `PAID`) are logged as `IGNORED_DUPLICATE`. Any late `PAID` signal arriving after `Order = CANCELLED`, `Payment = EXPIRED/CANCELLED`, or sibling `PAID` is preserved with `requiresReconciliation = true` and `WebhookProcessingStatus.RECONCILIATION_REQUIRED` without mutating order status or inventory.

---

## 7. API Endpoints & Contracts

All endpoints require `Authorization: Bearer <accessToken>` (`AccessTokenGuard`). Unowned IDs return `404 Not Found`.

| Method & Route | Request Body | Behavior | Status Codes |
| :--- | :--- | :--- | :--- |
| `POST /api/v1/orders/:orderId/payments` | `{ channelGroup?: "ALL"\|"VA"\|"QRIS"\|"EWALLET"\|"CARD", idempotencyKey?: string }` | Creates attempt `#N` using DB `Order.totalAmount`, or returns existing active/idempotent payment. Rejects spoofed fields (`amount`/`status`). | `201`, `400`, `401`, `404`, `409` |
| `GET /api/v1/orders/:orderId/payments` | None | Lists all payment attempts for owned order (`attemptNumber DESC`) after lazy expiry reconciliation. | `200`, `401`, `404` |
| `GET /api/v1/payments/:paymentId` | None | Retrieves single owned payment attempt after lazy expiry check. | `200`, `401`, `404` |
| `POST /api/v1/payments/:paymentId/retry` | `{ channelGroup?: ..., idempotencyKey?: string }` | Validates retry eligibility (`FAILED` or `EXPIRED` attempt, `Order == PENDING_PAYMENT`, no active attempt, window open), creates `attemptNumber + 1`. | `201`, `400`, `401`, `404`, `409` |

**Example Sanitized Payment Response:**

```json
{
  "id": "f6b6c174-9c44-4b23-882a-8284a9fd66c1",
  "orderId": "c1f95a1e-4429-4a1a-b9cb-37c20a2f4318",
  "orderNumber": "WS-20261205-ABCD",
  "provider": "MOCK",
  "referenceId": "WS-PAY-20261205-9E442920",
  "providerSessionId": "mock_sess_7a1b2c3d4e5f6789",
  "providerPaymentRef": null,
  "amount": 879000,
  "currency": "IDR",
  "status": "PENDING",
  "attemptNumber": 1,
  "hostedUrl": "https://mock-checkout.wardrobesense.local/sessions/mock_sess_7a1b2c3d4e5f6789",
  "channelGroup": "QRIS",
  "paymentMethod": null,
  "expiresAt": "2026-12-05T15:59:00.000Z",
  "paidAt": null,
  "failureReason": null,
  "requiresReconciliation": false,
  "createdAt": "2026-12-05T14:59:00.000Z",
  "updatedAt": "2026-12-05T14:59:00.000Z"
}
```

---

## 8. Inventory Lifecycle

1. **Order Created (`PENDING_PAYMENT`):** `ProductVariant.reservedQuantity += qty`; `InventoryMovement(RESERVATION)` created; `Order.paymentExpiresAt = now + 24h`.
2. **Retryable Failure (`Payment -> FAILED`):** `Order` remains `PENDING_PAYMENT`; `reservedQuantity` stays locked so the customer cannot be oversold out from under their retry window.
3. **Verified Payment (`Payment -> PAID`):** Inside `Order FOR UPDATE` transaction, `updateMany` validates `inventoryQuantity >= qty AND reservedQuantity >= qty`, atomically decrements both `inventoryQuantity -= qty` and `reservedQuantity -= qty`, logs `InventoryMovement(FULFILLMENT)`, and transitions `Order -> PAID`.
4. **User Cancel or Order Window Expiry (`Order -> CANCELLED`):** Atomically guards `Order.status = PENDING_PAYMENT -> CANCELLED`, cancels active payments (`CANCELLED`/`EXPIRED`), decrements `reservedQuantity -= qty` (`reservedQuantity >= qty`), and logs `InventoryMovement(RELEASE)` once.

---

## 9. Security & Authorization

- **Zero Public Mark-Paid Route:** No HTTP route accepts payment outcome transitions from mobile/web clients.
- **Server-Authoritative Pricing:** Amount and currency are copied strictly from `Order.totalAmount` and `Order.currency`; `ValidationPipe` (`forbidNonWhitelisted: true`) rejects spoofed `amount` or `status` with `400`.
- **Mandatory Auth & Ownership:** `AccessTokenGuard` + `userId` scoping on every order and payment query returns `404` on cross-user access.
- **Metadata Sanitization:** `PaymentLifecycleService.sanitizeMetadata()` strips sensitive keys (`token`, `secret`, `password`, `authorization`, `card_number`, `cvv`, `pan`, etc.) before writing `PaymentWebhookEvent.metadata`.
- **Production Isolation:** `MockPaymentProviderService` & `PaymentProviderRegistry` refuse `MOCK` whenever `APP_ENV=production` or `NODE_ENV=production`.

---

## 10. Idempotency & Concurrency Strategy

- **API Request Idempotency & Single Active Attempt:** `PaymentsService` acquires an order-scoped Redis lock (`lock:payment:order:${orderId}`, `NX PX 10000` with short contention retry), then locks the `"Order"` row in PostgreSQL (`SELECT id FROM "Order" WHERE id = $1::uuid FOR UPDATE`), returning existing active/idempotent payments cleanly (`@@unique([orderId, attemptNumber])`, `@@unique([orderId, idempotencyKey])`).
- **Event Deduplication:** `PaymentWebhookEvent.idempotencyKey` (`@unique`) is checked before starting work and backed by PostgreSQL unique violation (`P2002`) catch handling.
- **Race Protection:** `applyNormalizedEvent`, `OrdersService.cancelOrder`, and `expireOrderIfOverdue` all serialize on `Order FOR UPDATE`, ensuring payment confirmation vs user cancellation resolves deterministically with exactly one winner and manual reconciliation flagging on losing late captures.

---

## 11. Test Results & Regression Verification

| Suite / Command | Result | Details |
| :--- | :---: | :--- |
| Prisma Schema Validation (`npx prisma validate --config prisma7.config.ts`) | PASS | Exit `0` |
| Prisma Migration Status (`npx prisma migrate status --config prisma7.config.ts`) | PASS | Exit `0`; 6 migrations applied, up to date |
| Backend Lint (`npm run lint`) | PASS | Exit `0`; `0` errors across `137` files (`12` pre-existing `unbound-method` warnings in non-payment mock specs; `0` warnings in Phase B files) |
| TypeScript Build Check (`npx tsc -p tsconfig.build.json --noEmit`) | PASS | Exit `0` |
| Backend Build (`npm run build`) | PASS | Exit `0` |
| Backend Unit Tests (`npm test`) | PASS | Exit `0`; **`33/33` suites passed, `141/141` tests passed** (includes `mock-payment-provider.service.spec.ts`, `payment-lifecycle.service.spec.ts`, `payments.service.spec.ts`, `payments.controller.spec.ts`, updated `orders.service.spec.ts`) |
| Live Integration Suite (`npx jiti test/payments-live.integration.ts`) | PASS | Exit `0`; `4` multi-step live suites covering HTTP `401`/`400`/`404`/`409`, 5-way concurrent `POST` deduplication, `FAILED -> Retry -> PROCESSING -> PAID -> FULFILLMENT`, duplicate & out-of-order events, live `Cancel vs PAID` race, overdue expiry `RELEASE`, and synthetic cleanup |
| Flutter Static Analysis (`flutter analyze --no-pub`) | INFO (exit `1`) | `0` errors, `0` warnings; `2` pre-existing `info` hints (`unnecessary_underscores` in `order_confirmation_screen.dart:222`) |
| Flutter Widget & Unit Tests (`NO_PROXY=127.0.0.1,localhost flutter test --no-pub`) | PASS | Exit `0`; **`104/104` tests passed** |

*(Also cleared 3 stale `reservedQuantity = 3` artifacts left by pre-Phase-B aborted Phase A test runs so all `48` seeded catalog variants stand at `inventoryQuantity = 30`, `reservedQuantity = 0`.)*

---

## 12. Modified & Created Files

- **Created:**
  - `wardrobe_sense/backend/prisma/migrations/20261205145022_payment_foundation/migration.sql`
  - `wardrobe_sense/backend/src/payments/payments.module.ts`
  - `wardrobe_sense/backend/src/payments/payments.controller.ts`
  - `wardrobe_sense/backend/src/payments/payments.service.ts`
  - `wardrobe_sense/backend/src/payments/payment.repository.ts`
  - `wardrobe_sense/backend/src/payments/payment-lifecycle.service.ts`
  - `wardrobe_sense/backend/src/payments/payment-transitions.ts`
  - `wardrobe_sense/backend/src/payments/dto/create-payment.dto.ts`
  - `wardrobe_sense/backend/src/payments/dto/retry-payment.dto.ts`
  - `wardrobe_sense/backend/src/payments/dto/payment-response.dto.ts`
  - `wardrobe_sense/backend/src/payments/providers/payment-provider.interface.ts`
  - `wardrobe_sense/backend/src/payments/providers/mock-payment-provider.service.ts`
  - `wardrobe_sense/backend/src/payments/providers/payment-provider.registry.ts`
  - `wardrobe_sense/backend/src/payments/providers/mock-payment-provider.service.spec.ts`
  - `wardrobe_sense/backend/src/payments/payment-lifecycle.service.spec.ts`
  - `wardrobe_sense/backend/src/payments/payments.service.spec.ts`
  - `wardrobe_sense/backend/src/payments/payments.controller.spec.ts`
  - `wardrobe_sense/backend/test/payments-live.integration.ts`
  - `wardrobe_sense/docs/PHASE_B_PAYMENT_FOUNDATION_REPORT.md`
- **Modified:**
  - `wardrobe_sense/backend/prisma/schema.prisma`
  - `wardrobe_sense/backend/src/app.module.ts`
  - `wardrobe_sense/backend/src/checkout/checkout.service.ts`
  - `wardrobe_sense/backend/src/orders/orders.service.ts`
  - `wardrobe_sense/backend/src/orders/orders.service.spec.ts`
- **Regenerated:** `wardrobe_sense/backend/src/generated/prisma/`, `wardrobe_sense/backend/dist/`

---

## 13. Remaining Blockers

1. **Xendit Sandbox / Test Credentials & Public Webhook Tunnel:** Actual Test Mode keys (`XENDIT_SECRET_KEY`, `XENDIT_CALLBACK_TOKEN`, return URLs) and HTTPS webhook tunneling (`ngrok` / `cloudflared`) remain required when entering Phase C.
2. **Background Expiry Sweep Trigger:** `PaymentsService.reconcileExpiredOrders()` and lazy per-request expiry are implemented; wiring a periodic background cron/interval sweep (e.g., every 5–15 minutes) can be added cleanly in Phase C alongside Xendit config.
3. **Order Cancellation Provider Sync:** Cancelling an order currently cancels internal active `Payment` rows (`CANCELLED`) atomically in PostgreSQL; once `XenditGatewayService.cancelSession` is added in Phase C, `OrdersService` or a listener should best-effort cancel any external active Xendit session after commit.

---

## 14. Phase C Xendit Integration Readiness

`PaymentsModule` is ready for Phase C Xendit Payment Sessions integration with minimal, clean extension points:

1. Implement `XenditPaymentProviderService` implementing `PaymentProviderAdapter` (`POST /sessions`, `GET /sessions/{id}`, `POST /sessions/{id}/cancel`, `normalizeStatus`) and register `PaymentProvider.XENDIT` in `PaymentProviderRegistry`.
2. Add `XenditWebhookGuard` (`crypto.timingSafeEqual` on `x-callback-token`) and `POST /api/v1/payments/webhooks/xendit`, mapping Xendit webhook payloads directly into `PaymentLifecycleService.applyNormalizedEvent(normalizedEvent)`.
3. Configure `XENDIT_*` keys in `backend/.env` / `.env.example` and enable `PAYMENT_PROVIDER=XENDIT`, leaving core order, inventory, idempotency, concurrency, and reconciliation guarantees unchanged.
