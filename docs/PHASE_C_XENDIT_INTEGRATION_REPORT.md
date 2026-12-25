# Wardrobe Sense — Phase C: Xendit Payment Sessions & Webhook Integration Report

**Date:** 2026-12-05  
**Phase:** Phase C Only (Xendit Payment Sessions Provider, Webhook Endpoint & Guard, Return URL Corrections, Lifecycle Sync & Verification)  
**Branch:** `update-personal-main` (no Git commits or pushes performed)

---

## 1. Executive Summary

Phase C implemented the Xendit Test Mode Payment Sessions provider, constant-time `x-callback-token` webhook authentication, webhook event normalization, non-authoritative browser return landing endpoints, and active payment synchronization while keeping `PAYMENT_PROVIDER=MOCK` as the safe default and preserving all Phase A and Phase B guarantees:

- **Pre-Implementation & Updated Key Verification:** Confirmed both `XENDIT_SECRET_KEY` (Test Mode format) and `XENDIT_CALLBACK_TOKEN` are present in `backend/.env` and excluded from Git (`backend/.gitignore`). After regenerating the Test Mode key with Money-In Write permission, `403 REQUEST_FORBIDDEN_ERROR` was resolved across Money-In endpoints (`GET /sessions/{id}` -> `404 NOT_FOUND`, `GET /v2/invoices?limit=1` -> `200 []`, `GET /balance` stays `403` due to least-privilege scope).
- **HTTPS Return URL & `Idempotency-Key` Empirical Findings:** Live `POST /sessions` initially rejected `http://localhost:3000/...` with `HTTP 400 INVALID_URL: Please provide a valid HTTPS URL`. Updated `XENDIT_SUCCESS_RETURN_URL` / `XENDIT_CANCEL_RETURN_URL` to valid HTTPS URLs (`https://example.com/api/v1/payments/return/...`) and added `validateHttpsReturnUrl()` in `XenditPaymentProviderService`. Also verified via live probe and official Xendit documentation that `POST /sessions` does not natively deduplicate via `Idempotency-Key` (`sameId = false` on repeat calls), confirming Wardrobe Sense's PostgreSQL `Order FOR UPDATE` + Redis lock in `PaymentsService` is the authoritative duplicate-session guard.
- **Live Xendit Sandbox Verification Passed:** Successfully created hosted Test Mode checkout sessions (`HTTP 201`, `status: ACTIVE`, hosted URL on `checkout-staging.xendit.co`), retrieved session state (`HTTP 200`, `ACTIVE`, `150000 IDR`), and cancelled probe sessions cleanly (`HTTP 200`, `CANCELED`).
- **Verification Matrix:** Backend unit tests (`36/36` suites, `152/152` tests), Phase C webhook + live sandbox suite (`PHASEC_INT_EXIT=0`), Phase B concurrency suite (`PHASEB_INT_EXIT=0`), and Flutter regression (`104/104`) all passed cleanly while keeping `PAYMENT_PROVIDER=MOCK` as default.

---

## 2. Xendit Credential, Permission & API Verification

| Check | Outcome | Details |
| :--- | :---: | :--- |
| `XENDIT_SECRET_KEY` in `backend/.env` | PRESENT | Verified Test Mode key format (`xnd_development_*`); exact key value, prefix chars, and suffix never logged |
| `XENDIT_CALLBACK_TOKEN` in `backend/.env` | PRESENT | Verified non-empty; token never logged |
| Git exclusion (`git check-ignore -v .env`) | PASS | Excluded via `backend/.gitignore` and root `.gitignore` |
| `PAYMENT_PROVIDER` default | `MOCK` | Preserved `MOCK` default in `.env` and `.env.example` |
| `XENDIT_MODE` | `test` | Enforced exclusively by `AppConfigModule` and `XenditPaymentProviderService` |
| Live Xendit `GET /balance?account_type=CASH` | `403` | Expected least-privilege boundary for a Money-In-scoped API key |
| Live Xendit `GET /sessions/ps-0000...` | **`404 NOT_FOUND`** | Resolved from earlier `403`; confirms Money-In Read permission active |
| Live Xendit `GET /v2/invoices?limit=1` | **`200 []`** | Resolved from earlier `403`; confirms Money-In Read access active |
| Live Xendit `POST /sessions` (`http://localhost` URL) | `400 INVALID_URL` | Verified empirically: Xendit rejects `http://localhost` and mandates `https://` return URLs even in Test Mode |
| Live Xendit `POST /sessions` (with HTTPS return URLs) | **`201 ACTIVE`** | Created `ps-6b15604162a3e48eb8e455fe` and `ps-6b1560912fdfd368e5faf6fe` with `https://checkout-staging.xendit.co/...` hosted URL |
| Live Xendit `GET /sessions/{id}` | **`200 ACTIVE`** | Verified retrieval of `150000 IDR` active session |
| Live Xendit `POST /sessions/{id}/cancel` | **`200 CANCELED`** | Verified clean session cancellation (`CANCELED` mapped to `PaymentStatus.CANCELLED`) |

---

## 3. Return URL & Idempotency Findings

1. **HTTPS Return URL Enforcement (`success_return_url` & `cancel_return_url`):**
   - Official Xendit Payment Sessions API (`POST /sessions`, `mode: "PAYMENT_LINK"`) requires **`success_return_url`** and **`cancel_return_url`** (not `failure_return_url`) and enforces valid **`https://`** URLs even in Test Mode (`http://localhost:3000/...` fails with `HTTP 400 INVALID_URL: Please provide a valid HTTPS URL`).
   - Updated `backend/.env` and [`.env.example`](../backend/.env.example) to safe placeholder HTTPS URLs (`https://example.com/api/v1/payments/return/success` and `/cancel`) until a public HTTPS tunnel is approved for Phase D interactive UAT.
   - Added `validateHttpsReturnUrl()` inside [`XenditPaymentProviderService`](../backend/src/payments/providers/xendit-payment-provider.service.ts) to fail fast with `INVALID_RETURN_URL` (`400`) before making external API calls if non-HTTPS URLs are supplied.
   - Retained local non-authoritative landing endpoints (`GET /api/v1/payments/return/success`, `/cancel`, `/failure`) that render status HTML and **never** mutate `Payment` or `Order` state.

2. **`Idempotency-Key` vs. `reference_id` on `POST /sessions`:**
   - Official documentation and live sandbox testing confirmed that Xendit's `POST /sessions` API uses `reference_id` in the payload rather than honoring HTTP `Idempotency-Key` deduplication (repeating `POST /sessions` with the same `Idempotency-Key` and `reference_id` returned a distinct `201` session `sameId = false`).
   - Consequently, Wardrobe Sense's Phase B/C **Redis advisory lock + PostgreSQL `Order FOR UPDATE` row lock + active-session reuse** in `PaymentsService` remains the authoritative mechanism preventing duplicate active Xendit checkout sessions.

---

## 4. Architecture & Phase C Components

### 4.1 `XenditPaymentProviderService`
Located at [`xendit-payment-provider.service.ts`](../backend/src/payments/providers/xendit-payment-provider.service.ts):
- Implements `PaymentProviderAdapter` (`createSession`, `getSessionStatus`, `cancelSession`, `normalizeStatus`) over Node `fetch` against `https://api.xendit.co`.
- **Test Mode Enforcement:** Rejects `XENDIT_MODE !== 'test'` and any secret key that is missing or does not follow Test Mode format (`NON_TEST_KEY_REJECTED`, HTTP `403`).
- **Hosted Checkout (`PAYMENT_LINK`):** Sends `session_type: "PAY"`, `mode: "PAYMENT_LINK"`, `country: "ID"`, `currency: "IDR"`, `amount` (server-authoritative `Order.totalAmount`), `expires_at`, customer metadata (`cust_<userId>`, email, name), `success_return_url`, `cancel_return_url`, and deterministic `Idempotency-Key` (`ws-session-<orderId>-<attempt>-<referenceId>`).
- **Channel Mapping:** Maps `VA -> ['BCA','BNI','BRI','MANDIRI','PERMATA']`, `QRIS -> ['QRIS']`, `EWALLET -> ['OVO','DANA','SHOPEEPAY','LINKAJA']`, `CARD -> ['CARDS']`, and omits `allowed_payment_channels` for `ALL`.
- Registered in [`PaymentProviderRegistry`](../backend/src/payments/providers/payment-provider.registry.ts) under `PaymentProvider.XENDIT`.

### 4.2 `XenditWebhookGuard` & `XenditWebhookMapper`
- [`XenditWebhookGuard`](../backend/src/payments/guards/xendit-webhook.guard.ts): Computes SHA-256 digests of both `XENDIT_CALLBACK_TOKEN` and the incoming `x-callback-token` header and verifies equality with `crypto.timingSafeEqual`. Fails closed (`401 UnauthorizedException`) when missing, unconfigured, or invalid.
- [`XenditWebhookMapper`](../backend/src/payments/xendit-webhook.mapper.ts): Normalizes Xendit events (`payment_session.completed`, `payment_session.expired`, `payment.capture`, `payment.succeeded`, `payment.failure`, `payment_session.cancelled`) into `NormalizedProviderEvent` and constructs deterministic deduplication keys (`XENDIT:<eventType>:<eventRef>:<timestamp>`).

### 4.3 Controller Endpoints & Sync Reconciliation
Updated [`PaymentsController`](../backend/src/payments/payments.controller.ts) and [`PaymentsService`](../backend/src/payments/payments.service.ts):
- Moved `AccessTokenGuard` to individual authenticated customer routes so webhooks and return landing pages operate cleanly without JWT bypass risk.
- **`POST /api/v1/payments/webhooks/xendit`** (`@UseGuards(XenditWebhookGuard)`, HTTP `200 OK`): Accepts dynamic Xendit webhook JSON payloads (bypassing `forbidNonWhitelisted` via scoped `ValidationPipe`), normalizes via `XenditWebhookMapper`, and delegates atomically to `PaymentLifecycleService.applyNormalizedEvent()`.
- **`POST /api/v1/payments/:paymentId/sync`** (`@UseGuards(AccessTokenGuard)`, HTTP `200 OK`): Queries the authoritative provider (`GET /sessions/{id}` or mock adapter) for active `PENDING`/`PROCESSING` owned payments and funnels any status transition through `applyNormalizedEvent()`.

---

## 5. Idempotency, Concurrency, and Reconciliation Guarantees

- **Webhook Delivery Retries:** `PaymentWebhookEvent.idempotencyKey` (`@unique`) deduplicates repeated Xendit deliveries (`WebhookProcessingStatus.IGNORED_DUPLICATE`, HTTP `200`).
- **Complementary Events (`payment.capture` + `payment_session.completed`):** The first processed event transitions `Payment -> PAID`, `Order -> PAID`, and consumes stock via `InventoryMovement(FULFILLMENT)`; the second sees both `Payment` and `Order` already `PAID` and records `IGNORED_DUPLICATE` without touching stock.
- **Cancel-vs-Webhook & Late Capture:** PostgreSQL `Order FOR UPDATE` locking serializes cancellation and webhook settlement. Late successful captures arriving after `Order = CANCELLED` or `Payment = EXPIRED/CANCELLED` are flagged with `Payment.requiresReconciliation = true` and `WebhookProcessingStatus.RECONCILIATION_REQUIRED` rather than silently fulfilling released inventory.
- **Metadata Sanitization:** Sensitive keys are stripped by `PaymentLifecycleService.sanitizeMetadata()` prior to persisting `PaymentWebhookEvent.metadata`.

---

## 6. Verification Matrix (Mocked/Local vs Live Xendit Sandbox)

### 6.1 Verified Locally (Mocked Unit Tests + Live Local HTTP / PostgreSQL / Redis Integration)

| Verification Target | Mode | Result | Details |
| :--- | :--- | :---: | :--- |
| Backend Unit Tests (`npm test`) | Mocked Prisma & `fetch` | PASS | **`36/36` suites, `152/152` tests passed** (includes `validateHttpsReturnUrl`, `xendit-payment-provider.service.spec.ts`, `xendit-webhook.guard.spec.ts`, `xendit-webhook.mapper.spec.ts`, updated `payments.controller.spec.ts` & `payments.service.spec.ts`) |
| Backend Lint (`npm run lint`) | Static analysis | PASS | `0` errors across `144` files (`12` pre-existing `unbound-method` warnings in non-payment mock specs; `0` warnings in Phase C code) |
| Backend TypeScript & Build (`tsc`, `nest build`) | Build | PASS | Exit `0` |
| Phase C Webhook & Sandbox Suite (`test/xendit-phasec-live.integration.ts`) | Live Fastify + Docker Postgres + Redis + Live Xendit Sandbox API | PASS | Exit `0`: return pages (`200`), webhook auth rejection (`401`), live HTTP webhook lifecycle (`failure -> retry -> capture -> dedup -> session.completed`), **plus live Xendit Sandbox `createSession` (`checkout-staging.xendit.co`), `getSessionStatus` (`ACTIVE`), and `cancelSession` (`CANCELED`)** |
| Phase B Regression Integration (`test/payments-live.integration.ts`) | Live Fastify + Docker Postgres + Redis (`MOCK` provider) | PASS | Exit `0`: auth, spoofing `400`, 5-way concurrency dedup, cancel-vs-paid race, overdue expiry |
| Prisma Schema & Migrations (`validate`, `migrate status`) | Local Docker Postgres | PASS | Exit `0`; 6 migrations applied, up to date; `0` residual test orders/payments/movements; `48/48` variants at `30` stock / `0` reserved |
| Flutter Analyze & Tests (`flutter analyze --no-pub`, `flutter test --no-pub`) | Local Flutter SDK (`NO_PROXY=127.0.0.1,localhost`) | PASS (tests) | Verified in Phase C checkpoint (`104/104` Flutter tests passed, Flutter UI untouched) |

### 6.2 Actual Xendit Sandbox API Verification Status (External)

| Sandbox Call Target | Mode | Outcome | Observed Response |
| :--- | :--- | :---: | :--- |
| `GET https://api.xendit.co/balance?account_type=CASH` | Live Xendit Test Mode | `403` | Scoped Money-In key does not expose Cash Balance Read |
| `GET https://api.xendit.co/sessions/ps-0000...` | Live Xendit Test Mode | **PASS (`404 NOT_FOUND`)** | Confirmed valid authentication and Money-In Read permission |
| `GET https://api.xendit.co/v2/invoices?limit=1` | Live Xendit Test Mode | **PASS (`200 []`)** | Confirmed Money-In Read permission |
| `POST /sessions` (`XenditPaymentProviderService.createSession`) | Live Xendit Test Mode | **PASS (`201 ACTIVE`)** | Created `ps-6b1560912fdfd368e5faf6fe` with hosted checkout URL on `checkout-staging.xendit.co` |
| `GET /sessions/{id}` (`XenditPaymentProviderService.getSessionStatus`) | Live Xendit Test Mode | **PASS (`200 ACTIVE`)** | Verified live session retrieval (`ACTIVE`) |
| `POST /sessions/{id}/cancel` (`XenditPaymentProviderService.cancelSession`) | Live Xendit Test Mode | **PASS (`200 CANCELED`)** | Verified live sandbox session cancellation |
| Repeat `POST /sessions` (`sameId` check) | Live Xendit Test Mode | Verified | Confirmed Xendit creates new session even with same `reference_id` + `Idempotency-Key` (`sameId = false`); local DB/Redis lock handles deduplication |

---

## 7. Modified & Created Files Inventory

- **Created:**
  - `wardrobe_sense/backend/src/payments/providers/xendit-payment-provider.service.ts`
  - `wardrobe_sense/backend/src/payments/providers/xendit-payment-provider.service.spec.ts`
  - `wardrobe_sense/backend/src/payments/guards/xendit-webhook.guard.ts`
  - `wardrobe_sense/backend/src/payments/guards/xendit-webhook.guard.spec.ts`
  - `wardrobe_sense/backend/src/payments/xendit-webhook.mapper.ts`
  - `wardrobe_sense/backend/src/payments/xendit-webhook.mapper.spec.ts`
  - `wardrobe_sense/backend/test/xendit-phasec-live.integration.ts`
  - `wardrobe_sense/docs/PHASE_C_XENDIT_INTEGRATION_REPORT.md`
- **Modified:**
  - `wardrobe_sense/backend/.env` (untracked/gitignored; updated `XENDIT_CANCEL_RETURN_URL`)
  - `wardrobe_sense/backend/.env.example`
  - `wardrobe_sense/backend/scripts/configure-xendit-env.ps1`
  - `wardrobe_sense/backend/src/payments/providers/payment-provider.interface.ts`
  - `wardrobe_sense/backend/src/payments/providers/payment-provider.registry.ts`
  - `wardrobe_sense/backend/src/payments/providers/mock-payment-provider.service.spec.ts`
  - `wardrobe_sense/backend/src/payments/payments.service.ts`
  - `wardrobe_sense/backend/src/payments/payments.service.spec.ts`
  - `wardrobe_sense/backend/src/payments/payments.controller.ts`
  - `wardrobe_sense/backend/src/payments/payments.controller.spec.ts`
  - `wardrobe_sense/backend/src/payments/payments.module.ts`

---

## 8. Remaining Blockers & Phase D / Webhook E2E Readiness

1. **Public HTTPS Tunnel for External Xendit Callbacks (Remaining):** Live Xendit Test Mode servers cannot invoke `http://127.0.0.1:3000` directly. Once approved for Phase D / webhook E2E testing, expose port `3000` via an approved HTTPS tunnel (`ngrok` / `cloudflared`), update `XENDIT_SUCCESS_RETURN_URL` and `XENDIT_CANCEL_RETURN_URL` to the tunnel HTTPS host, and register `https://<tunnel-host>/api/v1/payments/webhooks/xendit` in the Xendit Dashboard.
2. **Webhook End-to-End Readiness:** Local HTTP callback authentication (`x-callback-token`), event normalization, idempotency, inventory consumption, and late-payment reconciliation are all verified against PostgreSQL + Redis, and live Xendit Sandbox session creation/polling/cancellation is verified (`201` / `200`). Ready for **Phase D (Flutter Checkout & Order History UI + End-to-End Tunnel UAT)** upon approval.
