# WARDROBE SENSE — PHASE 1: CHECKOUT & XENDIT PAYMENT IMPLEMENTATION PLAN

**Document Type:** Technical Implementation Plan (Pre-Approval Blueprint)  
**Date:** 2026-12-05  
**Target Stack:** NestJS 12 + Fastify + Prisma 7.10.0 + PostgreSQL 18.6 + Redis 8.10.2 | Flutter 3.47.5 + Riverpod 3 + GoRouter  
**Design Constraint:** Preserve **Light Sage Green Luxury Editorial** (`#FBF9F5`, `#F2EFE9`, `#E6ECE8`, `#8FA395`, `#233329`, `#DCE2DD`, `Cormorant Garamond`, `Plus Jakarta Sans`, `DM Mono`)  

---

## 1. Executive Summary

This plan defines the architecture, database schema updates, Xendit Test Mode integration, security controls, Flutter UI enhancements, testing strategy, and phased rollout required to deliver a production-grade **Checkout, Xendit Payment Gateway, and Order History/Tracking** flow for Wardrobe Sense.

Core architectural mandates:
- **Use Xendit Payment Sessions API (`POST /sessions`, `mode: "PAYMENT_LINK"`)** as Xendit's current standard hosted checkout stack (replacing legacy `/v2/invoices`).
- **Backend as Single Source of Truth:** Flutter never holds Xendit secret keys, never calculates authoritative payment amounts, and never trusts client redirect URLs as proof of payment.
- **Idempotency & Stock Safety:** Combine DB-level unique constraints, Prisma transactions, Xendit `Idempotency-Key` headers, `x-callback-token` verification, and deterministic `reservedQuantity` → `inventoryQuantity` transitions.
- **Safe Non-Destructive Rollout:** Reconcile missing local commerce tables before adding payment tables—zero DB resets or data loss.

---

## 2. Xendit Integration Strategy (Test Mode & Official Docs)

### 2.1 Why Xendit Payment Sessions API (`mode: "PAYMENT_LINK"`)
Based on official Xendit documentation (`docs.xendit.co`), Xendit has positioned the **Payment Sessions API (`POST /sessions`, `GET /sessions/{payment_session_id}`)** as the modern replacement for the legacy Invoices API (`POST /v2/invoices`), which is in maintenance mode:
- **Unified Checkout Page (`payment_link_url`):** Creating a `PAY` session with `mode: "PAYMENT_LINK"` returns a Xendit-hosted checkout page (`https://checkout-staging.xendit.co/sessions/{id}` in Test Mode; `https://checkout.xendit.co/sessions/{id}` in Live Mode), keeping PCI-DSS compliance entirely off Flutter.
- **Channel Coverage (Indonesia `country: "ID"`, `currency: "IDR"`):** Supports **Virtual Account** (e.g., `BCA_VA`, `BNI_VA`, `BRI_VA`, `MANDIRI_VA`, `PERMATA_VA`), **QRIS** (`QRIS`), **E-Wallet** (`OVO`, `DANA`, `SHOPEEPAY`, `LINKAJA`), and **Credit/Debit Card** (`CREDIT_CARD`) via `allowed_payment_channels` (or all dashboard-enabled channels when omitted/curated).
- **Rich Failure & Expiry Lifecycle:** Unlike legacy invoices, Payment Sessions emits granular webhooks (`payment_session.completed`, `payment_session.expired`, `payment.capture`, `payment.failure`) and supports retry of failed attempts within an `ACTIVE` session until `expires_at` or `COMPLETED`.
- **Test Mode:** Authenticated via HTTP Basic Auth (`Base64(XENDIT_SECRET_KEY + ":")`) using a Test Mode secret key (`xnd_development_...`), triggering simulated payments with zero real funds.

### 2.2 Lifecycle Mapping (Xendit ↔ Wardrobe Sense)
| Xendit Signal | Meaning | Internal `PaymentStatus` | Internal `OrderStatus` | Inventory Effect |
| :--- | :--- | :--- | :--- | :--- |
| `POST /sessions` returns `ACTIVE` | Hosted URL ready | `PENDING` | `PENDING_PAYMENT` | Keep `reservedQuantity` |
| `payment.capture` (`SUCCEEDED`) / `payment_session.completed` | Funds verified | `SUCCEEDED` | `PAID` | Atomic: `reservedQuantity -= qty`, `inventoryQuantity -= qty`, log `FULFILLMENT` |
| `payment.failure` (while session `ACTIVE`) | Attempt declined; user can retry in session | `PENDING` (log failed attempt) | `PENDING_PAYMENT` | Keep `reservedQuantity` until expiry |
| `payment_session.expired` / `expires_at` passed | Window closed unpaid | `EXPIRED` | `CANCELLED` (or expired state) | Atomic: `reservedQuantity -= qty`, log `RELEASE` |
| User cancels unpaid order (`POST /orders/:id/cancel`) | Cancelled before pay | `CANCELLED` (+ cancel Xendit session if active) | `CANCELLED` | Atomic: `reservedQuantity -= qty`, log `RELEASE` |

### 2.3 Official Documentation References
- Xendit Payment Sessions Overview & API (`POST /sessions`, `GET /sessions/{payment_session_id}`, `mode: PAYMENT_LINK`): `https://docs.xendit.co` (Payment Sessions / Hosted Checkout documentation)
- Xendit Webhooks & Security (`x-callback-token`, retry & non-sequential delivery handling, `payment.capture`, `payment.failure`, `payment_session.completed`, `payment_session.expired`): `https://docs.xendit.co` (Webhooks & Callbacks documentation)
- Xendit Idempotency (`Idempotency-Key` header on outgoing mutations): `https://docs.xendit.co` (API Idempotency documentation)

---

## 3. Proposed Payment Sequence Diagram

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant App as Flutter App
    participant API as NestJS (Checkout/Payments)
    participant DB as PostgreSQL (Prisma)
    participant Xendit as Xendit API (Test Mode)

    User->>App: Select Address, Courier, Payment Preference & tap PLACE ORDER
    App->>API: POST /api/v1/checkout/orders (Bearer JWT)
    API->>DB: Transaction: Check stock, reserve qty, create Order(PENDING_PAYMENT), clear cart
    API-->>App: 201 OrderModel (status: PENDING_PAYMENT)

    App->>API: POST /api/v1/payments/sessions {orderId, preferredChannel?} (Bearer JWT)
    API->>DB: Verify Order belongs to userId & status == PENDING_PAYMENT
    API->>DB: Check existing ACTIVE non-expired Payment for orderId
    alt Active Payment Session already exists
        DB-->>API: Existing Payment (checkoutUrl, expiresAt)
        API-->>App: 200 PaymentSessionResponse (reused, duplicate prevented)
    else Create new Payment Session
        API->>Xendit: POST /sessions (Basic Auth, Idempotency-Key, amount = DB Order.totalAmount)
        Xendit-->>API: {payment_session_id, payment_link_url, status: ACTIVE, expires_at}
        API->>DB: Persist Payment(PENDING, externalSessionId, checkoutUrl, expiresAt)
        API-->>App: 201 PaymentSessionResponse {paymentId, checkoutUrl, status, expiresAt}
    end

    App->>Xendit: Open payment_link_url (Android Custom Tabs/WebView or Web tab)
    User->>Xendit: Complete payment (VA / QRIS / E-Wallet / Card)
    Xendit-->>App: Redirect to success_return_url / failure_return_url (or user closes browser)

    Note over App,API: Client redirect NEVER marks order PAID; triggers status sync only

    par Asynchronous Webhook (Authoritative)
        Xendit->>API: POST /api/v1/payments/webhooks/xendit (Header: x-callback-token)
        API->>API: Timing-safe verify x-callback-token == XENDIT_CALLBACK_TOKEN
        API->>DB: Transaction: Insert PaymentWebhookEvent (unique eventKey -> idempotency)
        API->>DB: Update Payment -> SUCCEEDED, Order -> PAID, fulfill inventory
        API-->>Xendit: 200 OK
    and Client Polling / Sync Fallback
        App->>API: GET /api/v1/payments/:paymentId/status (or GET /orders/:id)
        API->>DB: Read authoritative Order & Payment status (optional Xendit GET /sessions/{id} sync)
        API-->>App: Authoritative status (PAID / PENDING / EXPIRED / FAILED)
    end

    App->>App: Render Payment Result / Updated Order Confirmation Dossier
```

---

## 4. Proposed Backend Architecture

Create a dedicated **`PaymentsModule`** (`wardrobe_sense/backend/src/payments/`) registered in `AppModule`:

1. **`PaymentsController` (`src/payments/payments.controller.ts`):**
   - Authenticated routes (`@UseGuards(AccessTokenGuard)`): create/reuse payment session, query payment status, trigger active sync/reconciliation, and retry expired/failed payment.
   - Public webhook route (excluded from `AccessTokenGuard`, protected by `XenditWebhookGuard`): `POST /api/v1/payments/webhooks/xendit`.
2. **`PaymentsService` (`src/payments/payments.service.ts`):**
   - Validates order ownership (`order.userId === userId`) and payable state (`PENDING_PAYMENT`).
   - Computes authoritative `amount` strictly from `Order.totalAmount` stored in PostgreSQL (never from client DTO).
   - Prevents duplicate active sessions (returns existing `ACTIVE` non-expired `Payment` or locks via Redis `payment:lock:${orderId}`).
   - Handles webhook events transactionally with idempotency log (`PaymentWebhookEvent`), status transitions, and inventory fulfillment/release.
   - Handles payment retry: creates a new `Order` / new Xendit session ONLY if previous session is `FAILED`/`EXPIRED` and stock reservation is still valid (or re-validates stock if order had expired).
3. **`XenditGatewayService` (`src/payments/services/xendit-gateway.service.ts`):**
   - Provider abstraction wrapping Xendit HTTP calls (`POST /sessions`, `GET /sessions/{id}`, `POST /sessions/{id}/cancel`) using `ConfigService` (`XENDIT_SECRET_KEY`, `XENDIT_BASE_URL`) and `Idempotency-Key` headers.
   - Keeps Xendit API details isolated so `PaymentsService` can be unit-tested cleanly with mocked gateway responses.
4. **`XenditWebhookGuard` (`src/payments/guards/xendit-webhook.guard.ts`):**
   - Validates `x-callback-token` header using constant-time comparison (`crypto.timingSafeEqual`) against `XENDIT_CALLBACK_TOKEN`. Rejects missing/mismatched tokens with `401 Unauthorized` (or `403 Forbidden`).
5. **`OrderExpirationService` (Scheduled / Lazy Reconciliation):**
   - Lazy expiry check during `getPaymentStatus`, `createPaymentSession`, and `getOrderById` + optional interval sweep (`setInterval` or `@nestjs/schedule` / BullMQ later) to expire overdue `PENDING_PAYMENT` orders (`expiresAt < now()`), cancel stale Xendit session, and release `reservedQuantity`.

---

## 5. Proposed Database Changes (Additive & Non-Destructive)

### 5.1 Pre-Requisite Migration Step
First reconcile the existing 12 unmigrated commerce tables in `schema.prisma` (`commerce_foundation`) against `wardrobe-sense-postgres`, **without dropping or resetting** the 14 existing identity/wardrobe/outfit tables.

### 5.2 New Schema Additions (`prisma/schema.prisma`)

```prisma
enum PaymentProvider {
  XENDIT
}

enum PaymentStatus {
  PENDING
  SUCCEEDED
  FAILED
  EXPIRED
  CANCELLED
}

model Payment {
  id                  String          @id @default(uuid()) @db.Uuid
  orderId             String          @db.Uuid
  userId              String          @db.Uuid
  provider            PaymentProvider @default(XENDIT)
  referenceId         String          @unique @db.VarChar(80)
  externalSessionId   String?         @unique @db.VarChar(120)
  externalPaymentId   String?         @unique @db.VarChar(120)
  checkoutUrl         String?         @db.VarChar(512)
  channelGroup        String?         @db.VarChar(40)   // e.g. ALL, VA, QRIS, EWALLET, CARD
  paymentMethod       String?         @db.VarChar(60)   // populated from webhook (e.g. BCA_VA)
  amount              Decimal         @db.Decimal(12, 2)
  currency            String          @default("IDR") @db.Char(3)
  status              PaymentStatus   @default(PENDING)
  failureReason       String?         @db.VarChar(255)
  expiresAt           DateTime
  paidAt              DateTime?
  rawSessionResponse  Json?

  order               Order           @relation(fields: [orderId], references: [id], onDelete: Cascade)
  user                User            @relation(fields: [userId], references: [id], onDelete: Restrict)
  webhookEvents       PaymentWebhookEvent[]

  createdAt           DateTime        @default(now())
  updatedAt           DateTime        @updatedAt

  @@index([orderId, status])
  @@index([userId, createdAt])
  @@index([status, expiresAt])
}

model PaymentWebhookEvent {
  id              String    @id @default(uuid()) @db.Uuid
  provider        PaymentProvider @default(XENDIT)
  idempotencyKey  String    @unique @db.VarChar(160) // e.g. "${event}:${externalId}"
  eventType       String    @db.VarChar(80)
  externalId      String?   @db.VarChar(120)
  paymentId       String?   @db.Uuid
  payload         Json
  processedAt     DateTime  @default(now())

  payment         Payment?  @relation(fields: [paymentId], references: [id], onDelete: SetNull)

  @@index([eventType, processedAt])
  @@index([paymentId])
}
```

And minimal additive fields on **`Order`**:
- `paymentExpiresAt DateTime?` (e.g. `createdAt + 24h` or session TTL)
- `paidAt DateTime?`
- `payments Payment[]` relation

---

## 6. Proposed API Endpoints

| Method & Path | Auth | Request / Purpose | Response |
| :--- | :--- | :--- | :--- |
| `POST /api/v1/payments/sessions` | `Bearer JWT` | `{ orderId: UUID, channelPreference?: 'ALL'\|'VA'\|'QRIS'\|'EWALLET'\|'CARD' }`. Creates or returns active non-expired Xendit Payment Session using authoritative `Order.totalAmount`. | `201/200 { paymentId, orderId, orderNumber, referenceId, externalSessionId, checkoutUrl, amount, currency, status, expiresAt }` |
| `GET /api/v1/payments/:paymentId/status` | `Bearer JWT` | Fetches payment & order status for owning user; if `PENDING`, optionally reconciles via `GET /sessions/{id}` from Xendit. | `200 { paymentId, orderId, orderStatus, paymentStatus, paymentMethod, paidAt, expiresAt, failureReason }` |
| `POST /api/v1/payments/orders/:orderId/retry` | `Bearer JWT` | Validates order is unpaid & retryable; cancels stale expired session if needed and provisions a fresh Xendit Payment Session. | `201 PaymentSessionResponse` |
| `POST /api/v1/payments/webhooks/xendit` | `x-callback-token` | Receives `payment_session.completed`, `payment_session.expired`, `payment.capture`, `payment.failure`. Verifies token, deduplicates via `PaymentWebhookEvent`, transitions order/inventory atomically. | `200 { received: true, deduplicated?: boolean }` |
| `GET /api/v1/orders` *(existing)* | `Bearer JWT` | Enhanced to include latest `paymentStatus` & `paymentExpiresAt` summary for Order History list. | `200 List<OrderSummary>` |
| `GET /api/v1/orders/:id` *(existing)* | `Bearer JWT` | Enhanced to include `latestPayment` object (checkout URL if still `PENDING`, paid timestamp, method). | `200 OrderDetail` |

---

## 7. Proposed Flutter Screens, Providers, and Routes

All new/updated UI strictly adheres to **Light Sage Green Luxury Editorial** (`#FBF9F5` Warm Ivory, `#F2EFE9` Oatmeal, `#E6ECE8` Soft Mist Sage, `#8FA395` Light Sage Green, `#233329` Deep Olive, `#DCE2DD` 1px hairlines, `Cormorant Garamond` / `Plus Jakarta Sans` / `DM Mono`).

### 7.1 Enhancements to Existing Flows
1. **Checkout Screen (`checkout_screen.dart`):**
   - Retain existing sections `01`–`07` and styling.
   - Upgrade Section `05` (`_buildPaymentMethodSection`) from static card to selectable Xendit channel preference pills (`All Methods`, `Virtual Account`, `QRIS`, `E-Wallet`, `Card` — mapped to `allowed_payment_channels` or hosted selection).
   - Optionally call `POST /cart/validate` pre-order so out-of-stock issues are surfaced gracefully.
   - On `PLACE ORDER`: create order (`POST /checkout/orders`), then immediately call `POST /payments/sessions` and navigate to `/payment-session` (or `/order-confirmation/:orderId` if session fails so user can retry).
2. **Hosted Payment Session Screen (`payment_session_screen.dart` — route `/payment-session`):**
   - **Android:** Opens `checkoutUrl` inside an in-app browser (`webview_flutter` or Chrome Custom Tabs via `url_launcher` with custom return scheme `wardrobesense://payment-return`) OR embedded WebView intercepting `success_return_url` / `failure_return_url`.
   - **Chrome (Web):** Opens `checkoutUrl` via `url_launcher` (`webOnlyWindowName: '_self'` or `'_blank'` + focus/return listener) and navigates/polls `/payment-status/:paymentId` since `webview_flutter` is mobile-centric.
   - **Critical Rule:** On redirect or browser close, transition directly to **Payment Status Verification** (`GET /payments/:paymentId/status` polling with backoff) before showing Success/Pending/Failed/Expired.
3. **Payment Status / Result Views (integrated cleanly into `OrderConfirmationScreen` + `PaymentStatusScreen` `/payment-status/:orderId`):**
   - **Pending Payment:** Shows Soft Mist Sage `PENDING PAYMENT` badge, expiry countdown (`DM Mono`), `"COMPLETE PAYMENT"` CTA (re-opens active `checkoutUrl`), and `"CHECK STATUS"` refresh button.
   - **Payment Success:** Shows Deep Olive check monogram, paid method & timestamp, `"VIEW ORDER DETAILS"` CTA, and `"CONTINUE SHOPPING"`.
   - **Payment Failed:** Shows muted terracotta/danger notice, failure reason, and `"RETRY PAYMENT"` CTA (`POST /payments/orders/:orderId/retry`).
   - **Payment Expired:** Shows `EXPIRED` dossier badge, inventory release note, and `"REORDER FROM SHOP"` / `"RETURN TO SHOP"`.
4. **Order History & Order Detail (`orders_screen.dart` `/orders` & `order_detail_screen.dart` `/orders/:orderId`):**
   - Reuse existing `ordersListProvider` & `CheckoutRepository.getOrderById(id)`.
   - Linked from **`ProfileScreen`** (new `"My Orders & Tracking"` row under Commerce / Identity) and from `OrderConfirmationScreen`.
   - `OrderDetailScreen` shows status timeline (`PENDING_PAYMENT` → `PAID` → `PROCESSING` → `SHIPPED` → `DELIVERED`), item snapshots, shipping courier & address, financial ledger, `"PAY NOW"` / `"RETRY PAYMENT"` for unpaid orders, and `"CANCEL ORDER"` for `PENDING_PAYMENT`.

### 7.2 Cross-Platform Compatibility (Android & Chrome)
- Add `url_launcher` (supports both Android Custom Tabs / external browser and Chrome Web) and optionally `webview_flutter` (guarded by `!kIsWeb`) to `pubspec.yaml`.
- Register Android deep link intent-filter (`wardrobesense://payment-return`) in `android/app/src/main/AndroidManifest.xml`, and configure backend `XENDIT_SUCCESS_RETURN_URL` / `XENDIT_FAILURE_RETURN_URL` to route cleanly for both mobile deep links and web return pages.

---

## 8. Security Considerations

1. **Zero Client Secret Exposure:** `XENDIT_SECRET_KEY` and `XENDIT_CALLBACK_TOKEN` live exclusively in `backend/.env` / server secrets, never bundled into Flutter `--dart-define` or assets.
2. **Server-Authoritative Amount & Currency:** `PaymentsService` reads `amount` and `currency` (`IDR`) solely from `Order` in PostgreSQL. Any client-supplied amount is ignored/rejected by DTO validation (`whitelist: true, forbidNonWhitelisted: true`).
3. **Strict Ownership Authorization:** Every order & payment endpoint enforces `AccessTokenGuard` and filters queries by `userId: req.auth.userId`. Accessing another user's `orderId` or `paymentId` returns `404`/`403`.
4. **Webhook Authenticity:** `XenditWebhookGuard` validates `x-callback-token` via `crypto.timingSafeEqual` against `XENDIT_CALLBACK_TOKEN`.
5. **Webhook Idempotency & Out-of-Order Protection:**
   - `PaymentWebhookEvent.idempotencyKey` has a `@unique` DB constraint so duplicate webhook retries return `200 { received: true, deduplicated: true }` without double-fulfilling inventory.
   - Terminal states (`SUCCEEDED`, `CANCELLED`, `EXPIRED`) are guarded with state-machine checks so out-of-order late `payment.failure` webhooks cannot overwrite an already `PAID` order.
6. **Duplicate Payment Prevention:** `POST /payments/sessions` checks for an existing `PENDING` non-expired `Payment` for the same `orderId` (protected by a short Redis lock + DB check) and returns the existing `checkoutUrl` rather than spawning multiple live Xendit sessions.
7. **Untrusted Redirects:** Return URLs (`success_return_url`, `failure_return_url`) only trigger a `GET /payments/:id/status` refresh; order status changes **only** via verified webhook or authenticated server-side `GET /sessions/{id}` reconciliation.

---

## 9. Testing Strategy

### 9.1 Backend Tests (NestJS / Jest)
- **Unit Tests (`payments.service.spec.ts`, `xendit-webhook.guard.spec.ts`, `checkout.service.spec.ts`):**
  - Payment session creation uses `Order.totalAmount` from DB (rejects non-`PENDING_PAYMENT` orders).
  - Duplicate payment session request returns existing active session instead of calling Xendit twice.
  - Webhook guard rejects missing/invalid `x-callback-token` (`401`) and accepts valid token.
  - Successful webhook (`payment.capture` / `payment_session.completed`) transitions `Payment -> SUCCEEDED`, `Order -> PAID`, decrements `reservedQuantity` & `inventoryQuantity`, and records `InventoryMovement(FULFILLMENT)`.
  - Duplicate webhook delivery (same `idempotencyKey`) is ignored safely without double stock deduction.
  - Failed payment attempt keeps session retryable while active; expired webhook transitions `Payment -> EXPIRED`, `Order -> CANCELLED`, and decrements `reservedQuantity` (`RELEASE`).
  - Unauthorized order/payment access (`user-b` requesting `user-a`'s order) throws `NotFoundException`/`ForbiddenException`.
  - Payment retry creates new session when previous is `FAILED`/`EXPIRED` and stock is valid.
  - Atomic stock check prevents overselling on concurrent checkout.
- **Integration / E2E Tests (`test/checkout-payment.e2e-spec.ts`):**
  - Supertest against Test Postgres + mocked `XenditGatewayService`: Cart → Quote → Create Order → Create Payment Session → Webhook Callback → Verify `Order.status == PAID` & `ProductVariant.inventoryQuantity` decremented.
- **Pre-existing Test Debt Remediation:** Fix `auth.service.spec.ts` hardcoded date (`2026-10-28`) and `wardrobe.service.spec.ts` stale mock assertions so full `npm test` runs green before/after payment work.

### 9.2 Flutter Tests (`flutter test`)
- **Repository & Provider Tests:** `PaymentRepository` / `CheckoutRepository` session creation, status polling, retry, and order history parsing.
- **Widget Tests:**
  - `CheckoutScreen`: channel selection + `PLACE ORDER` invokes order creation & payment session creation.
  - `PaymentStatusView` / `OrderConfirmationScreen`: renders `PENDING_PAYMENT`, `PAID`, `FAILED` (+ retry CTA), and `EXPIRED` states cleanly under Light Sage theme.
  - `OrdersScreen` & `OrderDetailScreen`: loading, empty, error, list rendering, cancel action for `PENDING_PAYMENT`.

---

## 10. Implementation Phases

1. **Phase A — Baseline Stabilization & Database Migration Safety:**
   - Reconcile the 12 unmigrated commerce tables safely into `prisma/migrations/commerce_foundation` and seed catalog items (`seed-catalog.ts`).
   - Fix the 4 existing failing Jest tests (`auth.service.spec.ts`, `wardrobe.service.spec.ts`), `storage.service.ts` lint, and `order_confirmation_screen.dart:222` analyzer lints.
2. **Phase B — Payment Schema & Backend `PaymentsModule`:**
   - Add `Payment` & `PaymentWebhookEvent` models + `Order` expiry fields via additive Prisma migration.
   - Implement `XenditGatewayService` (Test Mode `POST /sessions`, `GET /sessions/{id}`, `cancel`), `XenditWebhookGuard`, `PaymentsService`, `PaymentsController`, atomic stock hardening in `CheckoutService`, and `FULFILLMENT`/`RELEASE` inventory lifecycle.
   - Configure `backend/.env` with `XENDIT_*` Test Mode keys & test webhooks via HTTPS tunnel.
3. **Phase C — Flutter Payment Flow & Order History UI:**
   - Add `url_launcher` (and `webview_flutter` for mobile) + Android deep-link intent config.
   - Extend `CheckoutRemoteDataSource` / `CheckoutRepository` / providers with payment models (`PaymentSessionModel`, `PaymentStatusModel`).
   - Enhance `CheckoutScreen`, build `PaymentSessionScreen` & `PaymentStatusScreen` (or enhanced `OrderConfirmationScreen` states), and build `OrdersScreen` + `OrderDetailScreen` linked from `ProfileScreen` & `AppRouter` (preserving Light Sage Green Luxury Editorial).
4. **Phase D — End-to-End Verification & UAT:**
   - Execute full backend Jest + E2E tests, Flutter analyzer + widget tests (with `NO_PROXY=127.0.0.1,localhost`), and live Test Mode payment walkthrough on Android & Chrome across Success, Pending, Failed, Expired, Cancel, and Retry paths.

---

## 11. File-by-File Modification Plan

| Area | File Path | Action | Responsibility |
| :--- | :--- | :--- | :--- |
| **Backend DB** | `backend/prisma/schema.prisma` | Modify | Add `PaymentProvider`, `PaymentStatus`, `Payment`, `PaymentWebhookEvent`, `Order.paymentExpiresAt`, `Order.paidAt` |
| | `backend/prisma/migrations/...` | Create (via Prisma) | 1) Baseline `commerce_foundation`, 2) `add_payments_module` |
| **Backend Config** | `backend/.env.example`, `backend/src/config/config.module.ts` | Modify | Document & optionally validate `XENDIT_SECRET_KEY`, `XENDIT_CALLBACK_TOKEN`, `XENDIT_*_RETURN_URL` |
| **Backend Payments** | `backend/src/payments/payments.module.ts` | Create | Wire controller, service, gateway, guard |
| | `backend/src/payments/payments.controller.ts` | Create | Session, status, retry, and `/webhooks/xendit` endpoints |
| | `backend/src/payments/payments.service.ts` | Create | Idempotent payment creation, webhook state machine, inventory fulfillment, expiry/retry |
| | `backend/src/payments/services/xendit-gateway.service.ts` | Create | Xendit `/sessions` HTTP client (`xnd_development_` Test Mode) |
| | `backend/src/payments/guards/xendit-webhook.guard.ts` | Create | Constant-time `x-callback-token` verification |
| | `backend/src/payments/dto/*.dto.ts` | Create | `CreatePaymentSessionDto`, `XenditWebhookPayloadDto` |
| **Backend Checkout/Orders** | `backend/src/app.module.ts` | Modify | Import `PaymentsModule` |
| | `backend/src/checkout/checkout.service.ts` | Modify | Atomic stock reservation check, order number collision retry, set `paymentExpiresAt` |
| | `backend/src/orders/orders.service.ts` | Modify | Include `latestPayment` summary & `paymentExpiresAt` in order responses |
| **Flutter Config & Router** | `mobile/pubspec.yaml`, `mobile/android/app/src/main/AndroidManifest.xml` | Modify | Add `url_launcher` (+ optional `webview_flutter`) & custom return URL intent filter |
| | `mobile/lib/app/router/app_router.dart` | Modify | Add `/orders`, `/orders/:orderId`, `/payment-session`, `/payment-status/:orderId` |
| **Flutter Checkout & Orders** | `mobile/lib/features/checkout/data/models/payment_session_model.dart` | Create | Typed models for Payment Session & Payment Status |
| | `mobile/lib/features/checkout/data/models/order_model.dart` | Modify | Add optional `paymentStatus`, `paymentExpiresAt`, `paidAt`, `checkoutUrl` |
| | `mobile/lib/features/checkout/data/datasources/checkout_remote_data_source.dart` & `checkout_repository.dart` | Modify | Add `createPaymentSession`, `getPaymentStatus`, `retryPayment` |
| | `mobile/lib/features/checkout/presentation/providers/checkout_providers.dart` | Modify | Add payment session/status/order detail providers |
| | `mobile/lib/features/checkout/presentation/screens/checkout_screen.dart` | Modify | Channel preference selector + invoke payment session after `createOrder` |
| | `mobile/lib/features/checkout/presentation/screens/payment_session_screen.dart` | Create | Hosted Xendit checkout launcher/WebView + return interception |
| | `mobile/lib/features/checkout/presentation/screens/order_confirmation_screen.dart` | Modify | Support Pending / Paid / Failed / Expired status + Retry / Pay Now CTAs (fix line 222 lint) |
| | `mobile/lib/features/checkout/presentation/screens/orders_screen.dart` & `order_detail_screen.dart` | Create | Light Sage editorial Order History & Order Detail/Tracking screens |
| | `mobile/lib/features/profile/presentation/screens/profile_screen.dart` | Modify | Add `"My Orders & Tracking"` navigation item |
| **Tests** | `backend/src/payments/*.spec.ts`, `backend/src/auth/auth.service.spec.ts`, `backend/src/wardrobe/wardrobe.service.spec.ts` | Create / Fix | Payment unit/webhook tests + fix 4 stale specs |
| | `mobile/test/features/checkout/...` | Create / Modify | Checkout payment, status views, and order history widget tests |

---

## 12. Risks, Dependencies, and Blockers

- **Blocker 1 (Database Drift):** Commerce tables do not exist in `wardrobe-sense-postgres` yet. Must run safe additive migration + `seed-catalog.ts` first.
- **Risk 1 (Local Webhook Tunneling):** Xendit Test Mode servers require a public HTTPS endpoint (`ngrok` / `cloudflared`) to deliver webhook events to `localhost:3000`.
- **Risk 2 (Web vs Android Return Flow):** Chrome Web cannot rely on custom mobile schemes (`wardrobesense://`); backend must accept a platform-appropriate `returnPlatform` or serve a lightweight HTTPS redirect/fallback page + rely on status polling on return.
- **Risk 3 (Concurrent Checkout Race):** Without atomic conditional updates (`inventoryQuantity - reservedQuantity >= qty`) in `CheckoutService`, simultaneous checkouts can oversell low-stock variants.
- **Dependency:** Requires valid Xendit Dashboard **Test Mode** account credentials (`XENDIT_SECRET_KEY` starting with `xnd_development_`, `XENDIT_CALLBACK_TOKEN`) before Phase D live UAT.

---

## 13. Acceptance Criteria

1. **Zero Data Loss Migration:** Local Postgres contains all 14 existing tables + 12 commerce tables + `Payment` & `PaymentWebhookEvent` tables with `prisma migrate status` clean and existing user/wardrobe data intact.
2. **Authoritative Checkout & Payment:** Creating an order generates a Xendit Test Mode Payment Session using `Order.totalAmount` from PostgreSQL; no Xendit secret key exists in Flutter code/config.
3. **All Channel Types Supported in Test Mode:** Hosted Xendit session successfully processes Test Mode payments for Virtual Account, QRIS, E-Wallet, and Card.
4. **Secure Webhook & Idempotency:** Invalid `x-callback-token` returns `401/403`; duplicate valid webhooks return `200` without double inventory deduction; `PAID` webhook atomically converts `reservedQuantity` → `inventoryQuantity` deduction (`FULFILLMENT`).
5. **Failure, Expiry & Retry Paths:** Unpaid expired sessions release `reservedQuantity` (`RELEASE`); retry provisions a valid new session; cancelled `PENDING_PAYMENT` orders release stock cleanly.
6. **Flutter Cross-Platform & Design Fidelity:** Works smoothly on both Android and Chrome; Order History & Order Detail screens are accessible from Profile; **Light Sage Green Luxury Editorial** palette, typography, and spacing are preserved consistently.
7. **Green Test Suites:** Both `backend` Jest + E2E tests and `mobile` `flutter analyze` + `flutter test` pass 100%.
