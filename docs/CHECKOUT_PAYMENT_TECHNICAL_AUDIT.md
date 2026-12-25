# WARDROBE SENSE — PHASE 1: CHECKOUT & PAYMENT TECHNICAL AUDIT

**Document Type:** Technical Audit (Read-Only Analysis)  
**Date:** 2026-12-05  
**Scope:** Existing Cart → Checkout → Order Confirmation flow, Backend Payment Readiness, Database Migration Drift, Environment Readiness, Xendit Research, and Risks/Blockers.

---

## 1. Executive Summary

Wardrobe Sense already has a functional **server-authoritative Cart, Address, Shipping Quote, Order Creation (with atomic stock reservation), and Order Confirmation** pipeline across Flutter (`mobile/`) and NestJS (`backend/`). However, **end-to-end payment execution is not implemented**:

1. **Payment Gateway Gap:** `CheckoutScreen` renders a static `"Xendit Payment Gateway"` card (`checkout_screen.dart:674-776`), while the backend has **no `PaymentsModule`**, no Xendit API client, no webhook endpoint, and no way for an order to transition from `PENDING_PAYMENT` to `PAID` (nor expire unpaid reservations).
2. **Critical Local Database Drift:** Although `npx prisma migrate status` reports `"Database schema is up to date!"` (4 applied migrations), inspecting the live PostgreSQL container (`wardrobe-sense-postgres`) via `\dt` shows **only 14 tables exist**. None of the **12 commerce models** in `prisma/schema.prisma` (`Brand`, `Category`, `Product`, `ProductImage`, `ProductVariant`, `WishlistItem`, `UserAddress`, `Cart`, `CartItem`, `Order`, `OrderItem`, `InventoryMovement`) exist in the live local database yet.
3. **Missing Order History & Tracking UI:** Backend `OrdersController` (`GET /orders`, `GET /orders/:id`, `POST /orders/:id/cancel`) and mobile `ordersListProvider` (`checkout_providers.dart:126`) already exist, but there is **no Order History / Detail / Tracking screen or GoRouter route**.
4. **Recommended Xendit Strategy:** Official Xendit documentation recommends the **Payment Sessions API (`POST /sessions` with `session_type: "PAY"`, `mode: "PAYMENT_LINK"`)** over the legacy Invoices API (`/v2/invoices`), returning `payment_link_url` for hosted checkout in Flutter + `x-callback-token` webhook verification for `payment_session.completed` / `payment_session.expired` / `payment.capture` / `payment.failure`.

---

## 2. Existing Transaction Architecture

### 2.1 Component Inventory (Cart → Order Confirmation)

| Layer | Domain | Files & Symbols Verified |
| :--- | :--- | :--- |
| **Flutter Screens & Widgets** | Cart | `lib/features/cart/presentation/screens/cart_screen.dart` (`CartScreen`, `_CartItemTile`) |
| | Checkout | `lib/features/checkout/presentation/screens/checkout_screen.dart` (`CheckoutScreen`, `_CourierOptionTile`, `_buildVoucherCard`, `_buildPaymentMethodSection`, `_buildSummaryCard`) |
| | Address Modal | `lib/features/checkout/presentation/widgets/add_address_sheet.dart` (`AddAddressSheet`) |
| | Confirmation | `lib/features/checkout/presentation/screens/order_confirmation_screen.dart` (`OrderConfirmationScreen`) |
| **Flutter State (Riverpod)** | Cart | `lib/features/cart/presentation/providers/cart_providers.dart` (`cartNotifierProvider`, `cartItemCountProvider`) |
| | Checkout & Orders | `lib/features/checkout/presentation/providers/checkout_providers.dart` (`addressesProvider`, `selectedAddressIdProvider`, `shippingOptionsProvider`, `selectedShippingOptionProvider`, `checkoutQuoteProvider`, `ordersListProvider`) |
| **Flutter Data & Models** | Cart | `cart_remote_data_source.dart` (`DioCartRemoteDataSource`), `cart_repository.dart`, `cart_model.dart`, `cart_item_model.dart` |
| | Checkout & Orders | `checkout_remote_data_source.dart` (`DioCheckoutRemoteDataSource`), `checkout_repository.dart`, `user_address_model.dart`, `shipping_quote_model.dart`, `checkout_quote_model.dart`, `order_model.dart` (`OrderModel`, `OrderItemModel`) |
| **Flutter Routing** | GoRouter | `lib/app/router/app_router.dart`: `/cart` (`CartScreen`), `/checkout` (`CheckoutScreen`), `/order-confirmation` (`OrderConfirmationScreen(order: state.extra as OrderModel?)`) |
| **Backend Controllers** | Cart | `src/cart/cart.controller.ts` (`GET /cart`, `POST /cart/items`, `PATCH /cart/items/:id`, `DELETE /cart/items/:id`, `DELETE /cart`, `POST /cart/validate`) |
| | Addresses | `src/addresses/addresses.controller.ts` (`GET`, `GET :id`, `POST`, `PATCH :id`, `POST :id/default`, `DELETE :id`) |
| | Checkout | `src/checkout/checkout.controller.ts` (`GET /checkout/shipping-options/:addressId`, `POST /checkout/quote`, `POST /checkout/orders`) |
| | Orders | `src/orders/orders.controller.ts` (`GET /orders`, `GET /orders/:id`, `POST /orders/:id/cancel`) |
| **Backend Services & DTOs** | Business Logic | `cart.service.ts`, `addresses.service.ts`, `checkout.service.ts`, `shipping-quote.service.ts`, `orders.service.ts` |
| | DTOs | `add-cart-item.dto.ts`, `update-cart-item.dto.ts`, `shipping-quote.dto.ts`, `create-order.dto.ts`, `create-address.dto.ts`, `update-address.dto.ts` |
| **Database Models** | Prisma | `UserAddress`, `Cart`, `CartItem`, `Product`, `ProductVariant`, `Order`, `OrderItem`, `InventoryMovement`, enums `OrderStatus` & `InventoryMovementType` (`prisma/schema.prisma`) |

---

## 3. Current Checkout Sequence Diagram

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant App as Flutter (Cart/Checkout/Confirm)
    participant API as NestJS (Cart/Addresses/Checkout)
    participant DB as PostgreSQL (Prisma)

    User->>App: Tap "PROCEED TO CHECKOUT" in CartScreen
    App->>API: GET /api/v1/addresses (Bearer JWT)
    API->>DB: Query UserAddress by userId
    DB-->>API: Address list
    API-->>App: List<UserAddressModel>

    Note over App: Auto-selects default address (selectedAddressIdProvider)

    App->>API: GET /api/v1/checkout/shipping-options/:addressId
    API->>DB: Verify address ownership + cart item count
    API->>API: ShippingQuoteService.getAvailableRates(city, weight)
    API-->>App: List<ShippingQuoteModel> (JNE / SiCepat / GoSend)

    Note over App: Auto-selects first courier (selectedShippingOptionProvider)

    App->>API: POST /api/v1/checkout/quote {addressId, courierCode, serviceCode}
    API->>DB: Load Cart + ProductVariant prices
    API->>API: Recalculate subtotal + shippingFee (discountAmount = 0)
    API-->>App: CheckoutQuoteModel (authoritative totalAmount)

    User->>App: Tap "PLACE ORDER" in CheckoutScreen
    App->>API: POST /api/v1/checkout/orders {addressId, courierCode, serviceCode, notes}
    API->>DB: BEGIN TRANSACTION
    DB->>DB: Validate variant availability & (inventoryQuantity - reservedQuantity >= qty)
    DB->>DB: Increment ProductVariant.reservedQuantity
    DB->>DB: Create Order (status = PENDING_PAYMENT) + OrderItem snapshots
    DB->>DB: Create InventoryMovement (type = RESERVATION)
    DB->>DB: Delete CartItems for Cart
    API->>DB: COMMIT TRANSACTION
    API-->>App: 201 Created (OrderModel)

    App->>App: Refresh CartNotifier & pushReplacement('/order-confirmation', extra: order)
    Note over User,App: Order stops at PENDING_PAYMENT (no payment session launched)
```

---

## 4. Feature Gap Analysis (Checkout & Payment Flow)

| Capability | Current State | Classification | Evidence / Gap Details |
| :--- | :--- | :--- | :--- |
| **Cart Management** | Implemented | **Functional** | `CartService` enforces `availableStock = inventoryQuantity - reservedQuantity` on `addItem` & `updateItem`. |
| **Cart Validation** | Partial | **Partially Implemented** | `POST /cart/validate` exists in backend & `CartRemoteDataSource`, but is not invoked automatically prior to checkout submission in `CheckoutScreen`. |
| **Shipping Address** | Implemented | **Functional** | Full CRUD + default toggling (`AddressesModule` + `AddAddressSheet` + modal selector). |
| **Shipping Method & Rates** | Mocked | **Mocked (Rule-Based)** | `ShippingQuoteService` uses static regex (`jakarta|bogor|depok|tangerang|bekasi`) + hardcoded rates (`JNE`, `SICEPAT`, `GOSEND`). |
| **Checkout Quote** | Implemented | **Functional** | `POST /checkout/quote` recalculates subtotal, shipping, and total server-side. |
| **Voucher & Discount** | Hardcoded / UI-Only | **Mocked / Missing** | `checkout.service.ts` hardcodes `discountAmount = 0`; `_buildVoucherCard` (`checkout_screen.dart:589`) displays a static `"MEMBER PRIVILEGE STATUS / STANDARD"` badge with no voucher input/API. |
| **Create Order** | Implemented | **Functional** | Atomic `$transaction` locks/checks stock, increments `reservedQuantity`, snapshots address & line items, logs `InventoryMovement(RESERVATION)`, clears cart. *Note:* `orderNumber` uses `Math.random()` (`WS-YYYYMMDD-XXXX`) without retry on unique collision. |
| **Order Confirmation** | Implemented | **Functional** | `OrderConfirmationScreen` renders `OrderModel` dossier. *Caveat:* relies solely on `state.extra`—deep-linking or web page refresh loses `order` unless fetched by ID (`GET /orders/:id`). |
| **Order Status & History** | Backend Ready / UI Missing | **Partially Implemented** | Backend `OrdersController` (`GET /orders`, `GET /orders/:id`, `POST /orders/:id/cancel`) works and releases `reservedQuantity` on cancel. Mobile `ordersListProvider` exists, **but zero UI screens/routes exist** to list, view, or track orders. |
| **Payment Session & Gateway** | UI Placeholder Only | **Missing** | `_buildPaymentMethodSection()` shows static `"Xendit Payment Gateway"`; no backend `PaymentsModule`, no Xendit API client, no `Payment` table, no webhook callback endpoint. |
| **Payment Expiration & Stock Release** | Missing | **Missing** | Unpaid `PENDING_PAYMENT` orders hold `reservedQuantity` indefinitely until manually cancelled; no `expiresAt` field or scheduled expiry job. |

---

## 5. Backend Payment Readiness Assessment

### 5.1 Architecture Compatibility
The NestJS modular monolith (`AppModule`) is **well-prepared** to host a dedicated `PaymentsModule`:
- **Auth Guarding:** `AccessTokenGuard` cleanly injects `req.auth.userId` across authenticated endpoints, while webhook endpoints can remain unguarded by JWT and instead validate Xendit's `x-callback-token` header via a dedicated `XenditWebhookGuard`.
- **Global Validation & Fastify:** `main.ts` uses `FastifyAdapter` with `ValidationPipe({ whitelist: true, forbidNonWhitelisted: true, transform: true })` and global prefix `api/v1`. Raw/JSON request handling works cleanly on Fastify.
- **Transactional Integrity:** `CheckoutService` and `OrdersService` already establish the pattern of using `prisma.$transaction(async (tx) => ...)` and recording `InventoryMovement` audit rows.
- **Redis Availability:** `RedisService` (`ioredis`) is already global/available (`127.0.0.1:6379`) and healthy for distributed payment-session creation locks or webhook deduplication caching alongside DB-level unique constraints.

### 5.2 Inventory & Concurrency Observations
- `CheckoutService.createOrder` currently queries `tx.productVariant.findUnique` before `tx.productVariant.update({ data: { reservedQuantity: { increment: item.quantity } } })`. Under high concurrency, two parallel checkouts could read the same `reservedQuantity` before either increments. Using an atomic conditional update (`updateMany` where `inventoryQuantity - reservedQuantity >= qty` or raw row-level `SELECT ... FOR UPDATE`) should be noted for hardening.
- Currently, `OrdersService.cancelOrder` only allows cancelling `PENDING_PAYMENT` orders and releases `reservedQuantity` (`RELEASE`). When a payment succeeds (`PAID`), `reservedQuantity` should be decremented **and** `inventoryQuantity` decremented (with `InventoryMovementType.FULFILLMENT`), rather than leaving stock permanently in `reservedQuantity`.

### 5.3 Xendit References in Existing Codebase
A repository-wide search found **zero** backend Xendit implementations or environment variables:
- `backend/.env` and `backend/.env.example` contain `APP_ENV`, `PORT`, `DATABASE_URL`, `REDIS_URL`, `AUTH_*`, `GEMINI_*` — **no `XENDIT_*` keys**.
- `backend/package.json` contains **no Xendit SDK** (official REST calls via Node `fetch` / `@nestjs/axios` or `xendit-node` are options; native `fetch` on Node 24 avoids SDK version churn with the newer Payment Sessions API).
- Mobile references exist only as a static label in `checkout_screen.dart:700` (`'Xendit Payment Gateway'`).

---

## 6. Database & Migration Safety Audit (Non-Destructive)

### 6.1 Actual Database Inspection Findings
Non-destructive checks run on `wardrobe_sense/backend`:
1. **`npx prisma migrate status`:**
   - Reported: `4 migrations found in prisma/migrations` → `Database schema is up to date!`
2. **`docker exec wardrobe-sense-postgres psql -U wardrobe -d wardrobe_sense -c "\dt"`:**
   - Only **14 tables** exist in PostgreSQL (`_prisma_migrations`, `User`, `UserProfile`, `Session`, `RefreshToken`, `EmailVerificationToken`, `PasswordResetToken`, `WardrobeItem`, `WardrobeItemImage`, `WearHistory`, `Outfit`, `OutfitItem`, `OutfitWearHistory`, `UserStylePreference`).
   - `_prisma_migrations` contains exactly the 4 non-commerce migrations from `20260928`–`20261005`.
3. **Root Cause of Drift:**
   - All **12 commerce tables** (`Brand`, `Category`, `Product`, `ProductImage`, `ProductVariant`, `WishlistItem`, `UserAddress`, `Cart`, `CartItem`, `Order`, `OrderItem`, `InventoryMovement`) and enums (`OrderStatus`, `InventoryMovementType`) were added to `prisma/schema.prisma` and `prisma generate` was run, **but no Prisma migration was ever generated or applied to the local Docker database.**
   - **Runtime Consequence:** Currently, any backend API request to `/catalog`, `/wishlist`, `/cart`, `/addresses`, `/checkout`, or `/orders` against the local PostgreSQL container will fail with a relation-does-not-exist error.

### 6.2 Safe Migration Strategy (Zero Data Loss)
- **Never run `prisma migrate reset` or `prisma db push --force-reset`** (would wipe existing `User`, `WardrobeItem`, `Outfit` data).
- **Step 1 (Reconcile Commerce Baseline):** Create a non-destructive migration (`npx prisma migrate dev --name commerce_foundation --create-only` or inspect SQL via `prisma migrate diff`) and verify the generated SQL **only contains `CREATE TYPE` / `CREATE TABLE` / `CREATE INDEX` / `ADD CONSTRAINT`** with zero `DROP` statements, then apply with `npx prisma migrate deploy` (or `migrate dev`).
- **Step 2 (Seed Commerce Catalog):** Run `prisma/seed-catalog.ts` to populate the 5 brands, 5 categories, and 12 products into the newly created tables.
- **Step 3 (Payment Schema Migration):** Add Payment models/fields to `schema.prisma` and generate a dedicated additive migration (`add_payment_sessions_and_expiry`), preserving all existing rows.

---

## 7. Environment Readiness & Blocker Analysis

| Component | Observed Status | Details & Blockers |
| :--- | :--- | :--- |
| **PostgreSQL Container** | **Running & Healthy** | `wardrobe-sense-postgres` (`postgres:18.6-alpine`), `127.0.0.1:5433->5432`, volume `wardrobe-sense_wardrobe_sense_postgres_data`. **Blocker:** Missing 12 commerce tables in DB. |
| **Redis Container** | **Running & Healthy** | `wardrobe-sense-redis` (`redis:8.10.2-alpine`), `127.0.0.1:6379->6379`, volume `wardrobe-sense_wardrobe_sense_redis_data`. |
| **Backend Env Config** | **Partial** | `wardrobe_sense/backend/.env` has DB, Redis, Auth JWT, and Gemini keys configured. **Missing:** `XENDIT_SECRET_KEY`, `XENDIT_CALLBACK_TOKEN`, `XENDIT_BASE_URL`, `XENDIT_SUCCESS_RETURN_URL`, `XENDIT_FAILURE_RETURN_URL`. Note: duplicate `.env` exists at `new_ui_projek_akhir/.env`. |
| **Local Backend Host** | **Stopped** | Port `3000` is currently free; NestJS starts on `0.0.0.0:3000` with UDP broadcast responder (`WARDROBE_SENSE_DISCOVER`). |
| **Flutter API Base URL** | **Configured** | `AppConfig.discoverBestHost()` supports Chrome (`localhost:3000`), Android (`127.0.0.1:3000` via `adb reverse`, `10.0.2.2:3000` emulator, LAN UDP auto-discovery). `AndroidManifest.xml` has `usesCleartextTraffic="true"`. |
| **Flutter Packages & Web** | **Gaps Found** | Missing `url_launcher` / `webview_flutter` in `pubspec.yaml` for hosted Xendit checkout. `mobile/web/` lacks `sqlite3.wasm` & `drift_worker.js` (non-blocking for checkout/payment, but disables Drift on Web). |
| **Webhook Dev Testing** | **Tunnel Required** | Xendit Test Mode webhooks cannot reach `http://localhost:3000` directly. Local webhook testing requires a tunnel (`ngrok`, `cloudflared`, or VS Code Port Forwarding) exposing `/api/v1/payments/webhooks/xendit`. |
| **Proxy / `flutter test`** | **Env Issue** | Local `http_proxy=http://127.0.0.1:57946` without `NO_PROXY=127.0.0.1,localhost` causes `flutter test` WebSocket `HTTP 403`; bypassed cleanly with `$env:NO_PROXY="127.0.0.1,localhost"`. |

---

## 8. Existing Failing Backend Tests Impact Analysis

Running `npm test` in `wardrobe_sense/backend` produced **117 passed, 4 failed** across 29 suites:
1. **`src/auth/auth.service.spec.ts` (2 failures):** Hardcoded `absoluteExpiry = new Date('2026-10-28T12:00:00.000Z')` at line 277 is in the past relative to current date `2026-12-05`.  
   - **Impact on Checkout/Payment:** **None at runtime** (`AuthService` calculates expiry dynamically from `AUTH_REFRESH_TOKEN_TTL_DAYS`), **but** breaks backend CI test gates until updated to use dynamic relative dates.
2. **`src/wardrobe/wardrobe.service.spec.ts` (2 failures):** `update` and `recordWear` mock assertions expect old Prisma calls without `include: { images: ... }` and `currency: undefined`.  
   - **Impact on Checkout/Payment:** **None at runtime** (`checkout.service.spec.ts` and `orders.service.spec.ts` both pass 100%), **but** `npx tsc --noEmit` also fails on `wardrobe.service.spec.ts` mock types, blocking strict repo-wide typechecks.

---

## 9. Summary of Risks & Blockers

1. **[HIGH BLOCKER] Unmigrated Commerce Tables in Local Postgres:** Must safely apply commerce schema migration + seed catalog before testing checkout/payment locally.
2. **[HIGH] Webhook Reachability in Local Dev:** Testing real Xendit Test Mode callbacks requires HTTPS public tunneling to `localhost:3000` + Xendit Dashboard webhook configuration.
3. **[HIGH] Concurrent Stock Overselling & Fulfillment Transition:** Current `createOrder` reads `variant` before `update` increment (needs atomic guard), and `PAID` transition must convert `reservedQuantity` → `inventoryQuantity` deduction (`FULFILLMENT`).
4. **[MEDIUM] Mobile Browser/Deep-Link Handling:** Android & Chrome require different hosted-checkout return handling (Android custom scheme / App Links vs Chrome web return URL + polling/refresh).
5. **[MEDIUM] Duplicate Order Numbers & Unpaid Order Expiry:** `Math.random()` order numbers lack retry on collision; unpaid `PENDING_PAYMENT` orders hold stock forever without expiry handling.
