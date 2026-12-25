# Wardrobe Sense — Phase D: Flutter Payment UI & Integration Report

**Date:** 2026-12-06  
**Phase:** Phase D Only (Tunnel Cleanup, Flutter Payment Architecture, Checkout & Order Integration, Backend-Authoritative Synchronization, Responsive & Live Visual QA)  
**Design System:** Light Sage Green Luxury Editorial (`#FBF9F5`, `#F2EFE9`, `#E6ECE8`, `#8FA395`, `#233329`, `#DCE2DD`, Cormorant Garamond, Plus Jakarta Sans, DM Mono)  
**Git Operations:** None (no commits or pushes performed)

---

## 1. Implementation Summary

Phase D delivered the end-to-end Flutter payment experience integrated with Wardrobe Sense's backend-authoritative Checkout and Payments APIs while keeping `PAYMENT_PROVIDER=MOCK` as the default, keeping all Xendit credentials strictly server-side, and deferring external Xendit webhook delivery to Phase E.

### Key Highlights
- **D0 — Temporary Tunnel Cleanup:** Stopped the Cloudflare Quick Tunnel (`cloudflared`) and restricted local reverse proxy (`webhook-tunnel-proxy.mjs`, retained on disk for Phase E). Restored `XENDIT_SUCCESS_RETURN_URL` and `XENDIT_CANCEL_RETURN_URL` in `backend/.env` to safe HTTPS placeholder URLs (`https://example.com/api/v1/payments/return/success` and `/cancel`), preserved `XENDIT_SECRET_KEY`, `XENDIT_CALLBACK_TOKEN`, `PAYMENT_PROVIDER=MOCK`, and webhook verification untouched, and restarted the backend daemon cleanly on port `3000`. Note: `winget uninstall` / `msiexec /x` of `Cloudflare.cloudflared` exited with Windows Installer `1603` because `C:\Program Files (x86)\cloudflared\cloudflared.exe` requires Administrator UAC elevation; no `cloudflared` process is running (`CLOUDFLARED_PROCS=0`).
- **D2 — Typed Payment Architecture:** Added `PaymentModel`, `PaymentStatus`, `PaymentProviderType`, `PaymentChannelGroup`, `DioPaymentRemoteDataSource`, `DefaultPaymentRepository`, `DefaultHostedCheckoutLauncher` (`url_launcher ^6.3.2`), and extended Freezed `OrderModel` with `paymentExpiresAt`, `paidAt`, `cancelledAt`, and `OrderPaymentSummaryModel`.
- **D3 & D6 — Payment UI & Order Integration:**
  - Extended `CheckoutScreen` Section `05` (`Payment Method`) with `PaymentChannelSelector` (`ALL`, `VA`, `QRIS`, `EWALLET`, `CARD`).
  - Replaced static `OrderConfirmationScreen` placeholder messaging with a unified state-driven `PaymentStatusScreen` supporting Payment Summary (`PAY NOW`), Hosted Checkout handoff, Pending/Processing/Paid/Failed/Expired/Cancelled/Reconciliation states, Retry eligibility gating, and manual Check Payment Status.
  - Added `OrdersScreen` (`/orders`) linked from `ProfileScreen` (`ORDERS & TRANSACTIONS` -> `My Orders & Payments`) and `OrderDetailScreen` (`/orders/:orderId`) with fulfillment timeline, attempt log, unpaid actions (`PAY NOW`, `CONTINUE PAYMENT`, `CHECK PAYMENT STATUS`, `RETRY PAYMENT`, `CANCEL UNPAID ORDER`), and strict action blocking on `PAID`/`EXPIRED`/`CANCELLED` orders.
- **D5 — Backend-Authoritative Synchronization:** Implemented `OrderPaymentController` (`NotifierProvider.autoDispose.family`) with duplicate-tap locking (`_inFlightAction`), client-generated `idempotencyKey` per attempt, overlapping-sync coalescing (`_inFlightSync`), bounded exponential backoff polling (`[2s, 3s, 5s, 8s, 13s, 15s, 15s, 15s]`, max 8 polls), automatic `WidgetsBindingObserver` sync on `AppLifecycleState.resumed`, automatic timer cleanup on terminal states/dispose, and non-destructive transient network error handling.
- **Live Integration Fixes Discovered During QA:**
  1. Normalized Prisma `Decimal` string amounts and `*Snapshot` item keys returned by `POST /api/v1/checkout/orders` inside `DioCheckoutRemoteDataSource` so `PLACE ORDER` navigates automatically to `/order-confirmation`.
  2. Supplied `{}` (`const <String, dynamic>{}`) on empty-body `POST /payments/:id/sync`, `POST /orders/:id/cancel`, and `POST /addresses/:id/default` requests so Fastify does not reject `Content-Type: application/json` with empty body (`400 Bad Request`).
  3. Changed `ordersListProvider` to `FutureProvider.autoDispose` and added `retry: (_, _) => null` on order/payment `FutureProvider`s so Order Archive refreshes on entry and error states surface immediately.

---

## 2. Files & Screens Created and Modified

### Created (Flutter App & Tests)
- `mobile/lib/features/payments/data/models/payment_model.dart`
- `mobile/lib/features/payments/data/datasources/payment_remote_data_source.dart`
- `mobile/lib/features/payments/data/repositories/payment_repository.dart`
- `mobile/lib/features/payments/data/services/hosted_checkout_launcher.dart`
- `mobile/lib/features/payments/presentation/providers/payment_providers.dart`
- `mobile/lib/features/payments/presentation/providers/payment_sync_controller.dart`
- `mobile/lib/features/payments/presentation/widgets/payment_status_badge.dart`
- `mobile/lib/features/payments/presentation/widgets/payment_channel_selector.dart`
- `mobile/lib/features/payments/presentation/widgets/payment_dossier_cards.dart`
- `mobile/lib/features/payments/presentation/widgets/payment_action_panel.dart`
- `mobile/lib/features/payments/presentation/screens/payment_status_screen.dart`
- `mobile/lib/features/checkout/presentation/screens/orders_screen.dart`
- `mobile/lib/features/checkout/presentation/screens/order_detail_screen.dart`
- `mobile/test/features/payments/data/models/payment_model_test.dart`
- `mobile/test/features/payments/data/repositories/payment_repository_test.dart`
- `mobile/test/features/payments/data/services/hosted_checkout_launcher_test.dart`
- `mobile/test/features/payments/presentation/providers/payment_sync_controller_test.dart`
- `mobile/test/features/payments/presentation/screens/payment_status_screen_test.dart`
- `mobile/test/features/payments/presentation/screens/payment_visual_qa_test.dart`
- `mobile/test/features/checkout/presentation/screens/orders_and_detail_screen_test.dart`

### Modified
- `mobile/pubspec.yaml` & `mobile/pubspec.lock` (added `url_launcher: ^6.3.2` offline from local Pub Cache)
- `mobile/android/app/src/main/AndroidManifest.xml` (added `<queries>` `ACTION_VIEW` for `https` scheme)
- `mobile/lib/app/router/app_router.dart` (added `/orders`, `/orders/:orderId`, `/orders/:orderId/payment`)
- `mobile/lib/features/checkout/data/models/order_model.dart` (+ regenerated `.freezed.dart` / `.g.dart`)
- `mobile/lib/features/checkout/data/datasources/checkout_remote_data_source.dart`
- `mobile/lib/features/checkout/presentation/providers/checkout_providers.dart`
- `mobile/lib/features/checkout/presentation/screens/checkout_screen.dart` (channel preference pills + responsive `Row` overflow fixes at `320px @ 1.25x`)
- `mobile/lib/features/checkout/presentation/screens/order_confirmation_screen.dart` (delegates cleanly to `PaymentStatusScreen`, removed pre-existing analyzer underscore lints)
- `mobile/lib/features/profile/presentation/screens/profile_screen.dart` (added `My Orders & Payments` entry)
- `mobile/test/features/checkout/presentation/checkout_screen_test.dart`
- `backend/.env` (untracked/gitignored; restored placeholder HTTPS return URLs)

---

## 3. API Integration Details

All endpoints execute exclusively via authenticated `ApiClient` (`AuthInterceptor` + JWT Bearer token). Flutter never holds Xendit keys, never passes payment `amount`, and never calls `api.xendit.co` directly.

| Backend Endpoint | Method | Flutter DataSource Method | Behavior |
| :--- | :--- | :--- | :--- |
| `/api/v1/orders/:orderId/payments` | `POST` | `DioPaymentRemoteDataSource.createPaymentForOrder` | Sends optional `channelGroup` + client `idempotencyKey`; backend enforces `Order.totalAmount` and active-session dedup |
| `/api/v1/orders/:orderId/payments` | `GET` | `DioPaymentRemoteDataSource.listOrderPayments` | Retrieves ordered payment attempt history (`attemptNumber` desc) |
| `/api/v1/payments/:paymentId` | `GET` | `DioPaymentRemoteDataSource.getPaymentById` | Fetches single payment record |
| `/api/v1/payments/:paymentId/retry` | `POST` | `DioPaymentRemoteDataSource.retryPayment` | Starts new attempt only when backend allows (`FAILED`/`EXPIRED` + `PENDING_PAYMENT`) |
| `/api/v1/payments/:paymentId/sync` | `POST` | `DioPaymentRemoteDataSource.syncPaymentStatus` | Sends `{}` body for Fastify compatibility; reconciles active session with provider & updates order state atomically |
| `/api/v1/checkout/orders` | `POST` | `DioCheckoutRemoteDataSource.createOrder` | Normalizes Decimal strings & `*Snapshot` fields; preserves server price calculation |
| `/api/v1/orders` & `/api/v1/orders/:id` | `GET` | `DioCheckoutRemoteDataSource.getOrders/getOrderById` | Fetches `OrderModel` + `latestPayment` summary |
| `/api/v1/orders/:id/cancel` | `POST` | `DioCheckoutRemoteDataSource.cancelOrder` | Sends `{}` body; releases reserved stock & cancels active payments on `PENDING_PAYMENT` orders |

---

## 4. Payment Synchronization Strategy

1. **Client Redirect Untrusted:** `DefaultHostedCheckoutLauncher` validates strict `https://` scheme. Even if Xendit returns via browser redirect URL, Flutter never marks an order or payment as `PAID` on the client.
2. **Lifecycle Resume Sync:** `PaymentStatusScreen` and `OrderDetailScreen` register `WidgetsBindingObserver` and invoke `controller.onAppResumed()` on `AppLifecycleState.resumed`, immediately calling `syncNow()` whenever awaiting checkout return or while a payment is `PENDING`/`PROCESSING`.
3. **Manual Check Action:** Users can trigger `CHECK PAYMENT STATUS` or the AppBar refresh button anytime to invoke `POST /api/v1/payments/:paymentId/sync`.
4. **Bounded Backoff Polling:** Active sessions (`PENDING`/`PROCESSING` without `requiresReconciliation` and with `PENDING_PAYMENT` order) auto-poll via `PaymentPollingConfig` backoff (`2s, 3s, 5s, 8s, 13s, 15s, 15s, 15s` — max 8 checks). Polling stops immediately upon disposal, screen exit (`ref.onDispose`), cancellation, terminal status (`PAID`/`FAILED`/`EXPIRED`/`CANCELLED`), or exhaustion (surfacing a manual check prompt).
5. **Concurrency & Network Safety:** Concurrent `payOrContinue` / `retryPayment` taps share `_inFlightAction`; overlapping `syncNow` ticks/resumes share `_inFlightSync`. Transient network failures preserve existing `order` and `payment` state and display an inline retry banner.
6. **MOCK Mode Handling:** Synthetic `https://mock-checkout.wardrobesense.local/sessions/...` URLs are surfaced cleanly via a `MOCK SANDBOX SESSION` dialog (without opening an unresolvable `.local` DNS host in external browsers or rendering fake card forms), while allowing raw URL launch if explicitly requested and triggering backend status checks cleanly.

---

## 5. Live Visual QA & Screenshots

Visual QA was executed in two complementary modes:
1. **Automated Responsive Layout Verification (`payment_visual_qa_test.dart`):** Verified zero `RenderFlex` overflow across `390x844` and narrow `320x640` at `1.25x` text scale across `CheckoutScreen`, `PaymentStatusScreen`, `OrdersScreen`, and `OrderDetailScreen`.
2. **Live Flutter Web Runtime QA (`http://127.0.0.1:54321` -> `http://127.0.0.1:3000/api/v1`, `412x892` mobile viewport):** Authenticated as `tester@wardrobesense.com`, verified Profile -> Order Archive, Shop -> Bag -> Checkout -> `PLACE ORDER` -> `PAYMENT & CONFIRMATION` -> `PAY NOW` (`MOCK SANDBOX SESSION`) -> `CHECK PAYMENT STATUS` (`200 OK`) -> `OrderDetailScreen` -> `CANCEL UNPAID ORDER` (`201` + `ORDER CANCELLED`). Verified PostgreSQL restored to `0` reserved variants and all `48` variants at `30` stock (`non_30_stock = 0`).

### Captured UI Screenshots
- [01_checkout_channel_selection.png](screenshots/phase_d/01_checkout_channel_selection.png) — Checkout Section `05` Xendit Gateway & Preferred Channel pills
- [02_payment_summary_ready.png](screenshots/phase_d/02_payment_summary_ready.png) — Payment Summary & Dossier (`READY FOR PAYMENT`)
- [03_payment_ledger_pay_now.png](screenshots/phase_d/03_payment_ledger_pay_now.png) — Financial Ledger, hosted checkout disclaimer & `PAY NOW` CTA
- [04_mock_sandbox_dialog.png](screenshots/phase_d/04_mock_sandbox_dialog.png) — `MOCK SANDBOX SESSION` non-form dialog in `PAYMENT_PROVIDER=MOCK` mode
- [05_payment_awaiting_sync.png](screenshots/phase_d/05_payment_awaiting_sync.png) — Active pending payment actions (`CONTINUE PAYMENT`, `CHECK PAYMENT STATUS`) after `200 OK` sync
- [06_order_detail_attempts.png](screenshots/phase_d/06_order_detail_attempts.png) — `OrderDetailScreen` showing Destination Dispatch, Ledger, Payment Attempts (`#1`), and actions
- [07_orders_archive.png](screenshots/phase_d/07_orders_archive.png) — `ORDER ARCHIVE` auto-loaded list from Profile
- [08_order_cancelled.png](screenshots/phase_d/08_order_cancelled.png) — Terminal `ORDER CANCELLED` state after confirmed cancellation & stock release

*(Minor pre-existing note observed on Flutter Web startup: `drift_worker.js` `404` / `sqlite3.wasm` web worker warning from `AppDatabase` and Shopping Bag thumbnail placeholder styling; unrelated to Phase D payment flows.)*

---

## 6. Test Results

| Check | Scope | Result | Details |
| :--- | :--- | :---: | :--- |
| `flutter analyze --no-pub` | Full `mobile/` codebase | **PASS** | `0` issues found (`FINAL_FLUTTER_ANALYZE_EXIT=0`, after final edit) |
| `flutter test --no-pub` | Full Flutter unit + widget + responsive suite | **PASS** | **`129/129` tests passed** (`FINAL_FLUTTER_TEST_EXIT=0`, includes `25` new Phase D model, repo, launcher, sync controller, payment UI, order archive/detail, and responsive overflow tests + `104` existing tests) |
| `flutter build web --no-pub` | Web bundle with `API_BASE_URL=http://127.0.0.1:3000/api/v1` | **PASS** | `WEB_REBUILD_EXIT=0`, built `build\web` cleanly |
| `npm test` (Backend) | Full NestJS Jest suite | **PASS** | **`36/36` suites, `152/152` tests passed** (`FINAL_BACKEND_TEST_EXIT=0`, `MOCK` default preserved) |
| Live Flutter Web <-> Backend UAT | `127.0.0.1:54321` <-> `127.0.0.1:3000` (`MOCK`) | **PASS** | Verified real auth, order archive auto-load, `POST /checkout/orders` (`201` + auto-nav), `POST /orders/:id/payments` (`201`), `POST /payments/:id/sync` (`200`), `POST /orders/:id/cancel` (`201` + `0` reserved stock) |
| Postgres Stock & Order Integrity | `wardrobe-sense-postgres` (`127.0.0.1:5433`) | **PASS** | `reserved_variants = 0`, `non_30_stock = 0` after test order cleanup |

---

## 7. Remaining Blockers & Limitations

1. **External Xendit Webhook Delivery Deferred to Phase E:** Because Xendit Dashboard rejected `*.trycloudflare.com` Quick Tunnel hostnames (`"URL may contain private or local IPs"`), external end-to-end callback delivery from Xendit Test Mode servers to `POST /api/v1/payments/webhooks/xendit` and browser return redirect completion on `checkout-staging.xendit.co` were not exercised in Phase D.
2. **Android Physical/Emulator Browser Custom Tab UAT Deferred to Phase E:** Live QA ran against Flutter Web (`412x892` Chrome mobile viewport) + unit/widget tests for `DefaultHostedCheckoutLauncher` and `AppLifecycleState.resumed`. Interactive Custom Tabs launch + Android app-resume UAT with live Xendit `PAYMENT_PROVIDER=XENDIT` awaits a Xendit-compatible public HTTPS tunnel in Phase E.
3. **`cloudflared` Elevated Uninstall Note:** All `cloudflared` processes are stopped (`CLOUDFLARED_PROCS=0`), but removing `C:\Program Files (x86)\cloudflared\cloudflared.exe` returned Windows Installer `1603` in a non-elevated shell; run `winget uninstall --id Cloudflare.cloudflared` in an Administrator terminal if full binary removal is desired.

---

## 8. Deferred External Webhook Testing Checklist (Phase E)

- [ ] Provision a Xendit-compatible public HTTPS endpoint (e.g., approved `ngrok` tunnel, Cloudflare Named Tunnel on a custom domain, Hookdeck CLI, or staging server) targeting the restricted reverse proxy (`scripts/webhook-tunnel-proxy.mjs` on `127.0.0.1:3900`).
- [ ] Update `backend/.env` `XENDIT_SUCCESS_RETURN_URL` and `XENDIT_CANCEL_RETURN_URL` to the Phase E HTTPS host and switch `PAYMENT_PROVIDER=XENDIT` in `.env` during controlled UAT.
- [ ] Save `https://<public-host>/api/v1/payments/webhooks/xendit` in Xendit Test Mode Dashboard across **Payment Session Completed** (`payment_session.completed`), **Payment Session Expired** (`payment_session.expired`), and **Payment Request Status** (`payment.capture`, `payment.failure`).
- [ ] Run Flutter with `PAYMENT_PROVIDER=XENDIT`, tap `PAY NOW` -> complete Test Mode payment on `checkout-staging.xendit.co` -> confirm redirect to `/api/v1/payments/return/success` -> verify webhook delivery (`x-callback-token` `200 OK`), automatic app-resume sync, `Order.status = PAID`, and `InventoryMovement(FULFILLMENT)`.
- [ ] Test Xendit Test Mode simulated **Failure**, **Retry**, **Expiry**, **User Cancel-vs-Late-Capture Reconciliation** (`requiresReconciliation = true`), and duplicate webhook delivery idempotency end-to-end.

---

## 9. Readiness Assessment for Phase E

**Status: READY FOR PHASE E (External Webhook & Live Xendit Checkout UAT).**  
Backend commerce/payment APIs, idempotency, webhook authentication, Flutter payment architecture, backend-authoritative synchronization, responsive UI, automated test coverage (`129/129` Flutter + `152/152` Backend), and live local integration are all verified cleanly. Once an approved public HTTPS webhook URL is configured for Xendit Dashboard in Phase E, end-to-end live Test Mode checkout UAT can begin immediately without further Flutter architectural changes.
