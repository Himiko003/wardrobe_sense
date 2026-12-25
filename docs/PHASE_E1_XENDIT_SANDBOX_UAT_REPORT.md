# Wardrobe Sense — Phase E1: Xendit Sandbox UAT & Final Audit Report

**Date:** 2026-12-06  
**Phase:** Phase E1 (Real Xendit Test Mode Manual UAT, Channel Fixes, Inventory & Idempotency Audit, Pre-E2 Verification)  
**Environment Evaluated:** PostgreSQL 16 + Redis 7 + NestJS Backend (`127.0.0.1:3000`) + Flutter Web (`http://127.0.0.1:54321/`) with `XENDIT_MODE=test` (External webhook tunnels stopped; restored to `PAYMENT_PROVIDER=MOCK` after verification)

---

## 1. Executive Summary

Manual Xendit Test Mode UAT passed across all four primary payment channel groups (**QRIS**, **Virtual Account (BCA)**, **E-Wallet (DANA)**, and **Credit / Debit Card**) using backend-authoritative payment synchronization without external webhooks. All four completed orders (`WS-20261206-KGFE`, `WS-20261206-BHIU`, `WS-20261206-RD74`, `WS-20261206-AX94`) match live Xendit Payment Session and Payment Request records, transitioned cleanly to `PAID`, committed **exactly-once inventory fulfillment**, and exhibited zero duplicate inventory movements or synchronization anomalies under repeated `syncPaymentStatus` calls.

Previously cancelled order **`WS-20261206-INAL`** (`IDR 1,261,000`, paid remotely after local cancellation) was safely flagged via late-payment reconciliation (`requiresReconciliation = true`, `RECONCILIATION_REQUIRED`) while keeping both the order/payment `CANCELLED` and variant stock intact.

Following verification, `PAYMENT_PROVIDER=MOCK` was restored in `backend/.env` as the safe development default and the rebuilt backend was restarted cleanly.

---

## 2. Phase E1 UAT Matrix

| Channel Group | Order Number | Payment Reference | Session ID / Request Status | Captured Amount | Resolved Payment Method | Local Order / Payment Status | Inventory Result |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **QRIS** | `WS-20261206-KGFE` | `WS-PAY-20261206-F9AC19FF` | `ps-6b157865f2ce5b0d761db63b` (`COMPLETED` / `SUCCEEDED`) | `299000` `IDR` | `QRIS` | `PAID` / `PAID` | `RESERVATION (1)` -> `FULFILLMENT (1)` |
| **VA (BCA)** | `WS-20261206-BHIU` | `WS-PAY-20261206-5D47CC15` | `ps-6b157b2ecb298d85563112e5` (`COMPLETED` / `SUCCEEDED`) | `301000` `IDR` | `BCA_VIRTUAL_ACCOUNT` | `PAID` / `PAID` | `RESERVATION (1)` -> `FULFILLMENT (1)` |
| **E-Wallet (DANA)** | `WS-20261206-RD74` | `WS-PAY-20261206-99E26A24` | `ps-6b157bcccb298d8556311369` (`COMPLETED` / `SUCCEEDED`) | `1261000` `IDR` | `DANA` | `PAID` / `PAID` | `RESERVATION (1)` -> `FULFILLMENT (1)` |
| **Card** | `WS-20261206-AX94` | `WS-PAY-20261206-AE0203E3` | `ps-6b157c05cb298d85563113a3` (`COMPLETED` / `SUCCEEDED`) | `311000` `IDR` | `CARDS` | `PAID` / `PAID` | `RESERVATION (1)` -> `FULFILLMENT (1)` |
| **All Methods** *(API probe)* | *(ephemeral probe)* | `WS-PROBE-ALL-*` | `ps-6b157c901454799c938c7b95` (`201 ACTIVE` -> `200 CANCELED`) | `100000` `IDR` | `allowed_payment_channels` omitted | *(no DB record)* | *(none)* |
| **Late Capture Reconciliation** | `WS-20261206-INAL` | `WS-PAY-20261206-EAAFC4AF` | `ps-6b1573c51454799c938c7435` (`COMPLETED` / `SUCCEEDED`) | `1261000` `IDR` | `QRIS` | `CANCELLED` / `CANCELLED` (`requiresReconciliation = true`) | `RESERVATION (1)` -> `RELEASE (1)` |

---

## 3. Direct Xendit Transaction & Database Verification

### 3.1 Transaction Details (`GET /sessions/{id}` & `GET /v3/payment_requests/{id}`)

| Order | Xendit Session ID | Xendit Payment ID | Xendit Payment Request ID | `channel_code` | Amount / Currency | `paidAt` (`UTC`) | `PaymentWebhookEvent` (`idempotencyKey`) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `WS-20261206-KGFE` | `ps-6b157865f2ce5b0d761db63b` | `py-9b6aa1bb-f21e-4cb1-ac19-afa0ff28f105` | `pr-4ebf4494-14aa-4401-90dc-1502ad010e47` | `QRIS` | `299000` `IDR` | `2026-12-06T15:00:32.867Z` | `SYNC:XENDIT:ps-6b157865f2ce5b0d761db63b:PAID` (`PROCESSED`) |
| `WS-20261206-BHIU` | `ps-6b157b2ecb298d85563112e5` | `py-d7376c71-a4b0-4bf8-88ef-a66d50dee0ff` | `pr-f09f9262-3838-4ae0-a68e-ddbd777ca09d` | `BCA_VIRTUAL_ACCOUNT` | `301000` `IDR` | `2026-12-06T15:13:10.423Z` | `SYNC:XENDIT:ps-6b157b2ecb298d85563112e5:PAID` (`PROCESSED`) |
| `WS-20261206-RD74` | `ps-6b157bcccb298d8556311369` | `py-1aa28cca-452d-4eff-a3e2-e1589a4aa0a7` | `pr-e0fba2df-4596-4f48-9a77-0388585d5253` | `DANA` | `1261000` `IDR` | `2026-12-06T15:14:31.363Z` | `SYNC:XENDIT:ps-6b157bcccb298d8556311369:PAID` (`PROCESSED`) |
| `WS-20261206-AX94` | `ps-6b157c05cb298d85563113a3` | `py-fd7c0b79-933c-8542-8ae5-a97b113fbc6c` | `pr-fd7c0b79-933c-8542-8ae5-a97b113fbc6c` | `CARDS` | `311000` `IDR` | `2026-12-06T15:15:52.322Z` | `SYNC:XENDIT:ps-6b157c05cb298d85563113a3:PAID` (`PROCESSED`) |
| `WS-20261206-INAL` | `ps-6b1573c51454799c938c7435` | `py-63a87e2d-6e85-4274-831d-fc3f5013c4a7` | `pr-33e018f0-aadc-461d-a960-0a7a4c2ed270` | `QRIS` | `1261000` `IDR` | `null` *(Order cancelled locally at `14:40:33.25Z`; remote capture at `14:48:02.991Z`)* | `SYNC:XENDIT:ps-6b1573c51454799c938c7435:PAID` (`RECONCILIATION_REQUIRED`) |

### 3.2 Repeated Synchronization Idempotency

Calling `PaymentsService.syncPaymentStatus(userId, paymentId)` twice sequentially against all five payments (`KGFE`, `BHIU`, `RD74`, `AX94`, `INAL`) returned identical DTOs across both invocations (`sync1 === sync2`), emitted zero duplicate webhook/sync events, and created zero duplicate inventory movements.

---

## 4. Inventory Fulfillment & Reservation Audit

### 4.1 UAT SKU Movements & Balances

| SKU | Variant ID | Product | Paid Orders Fulfilled | Cancelled Orders Released | Current `inventoryQuantity` | Current `reservedQuantity` | Movement Breakdown |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| `HEAVYWEI-MIN-M` | `56b6d1b7-ec8b-4584-a96f-b4f22254921a` | Heavyweight Stone Oversized Tee (`M`) | 2 (`KGFE`, `BHIU`) | 1 (`KBPA`) | `28` | `2` | Exactly 1 `RESERVATION` + 1 `FULFILLMENT` per paid order; `reservedQuantity = 2` matches unpaid `GA31` + `RPK8` |
| `BLACK-MI-MAT-40` | `cbf13d9d-69bf-4209-b382-519d0b488531` | Black Minimalist Chrono Watch (`40mm`) | 1 (`RD74`) | 1 (`INAL`) | `29` | `0` | `INAL` released; `RD74` reserved & fulfilled once |
| `BROWN-VE-RIC-85` | `2e9c05a6-a4fe-4ed5-952d-9ffb865bb34d` | Brown Vegetable-Tanned Leather Belt (`85cm`) | 1 (`AX94`) | 0 | `29` | `0` | `AX94` reserved (`1`) & fulfilled (`1`) |

- **Global Invariant Query Result:** Checking all `ProductVariant` rows for `reservedQuantity !== SUM(PENDING_PAYMENT/PROCESSING OrderItem.quantity)`, negative `inventoryQuantity`, or negative `reservedQuantity` returned **`0` mismatched rows**.

### 4.2 Outstanding Test Orders & Reservations (Preserved Uncleaned)

| Order Number | Status | Total (`IDR`) | SKU (`Qty`) | Expiry (`UTC`) | Local Payment State |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `WS-20261206-RPK8` | `PENDING_PAYMENT` | `309000.00` | `HEAVYWEI-MIN-M` (`1`) | `2026-12-07 14:51:05.505` | `NO_PAYMENT_ROW` |
| `WS-20261206-29N8` | `PENDING_PAYMENT` | `473000.00` | `CHARCOAL-CHA-S` (`1`) | `2026-12-07 14:50:15.783` | `NO_PAYMENT_ROW` |
| `WS-20261206-9QBF` | `PENDING_PAYMENT` | `473000.00` | `CHARCOAL-CHA-L` (`1`) | `2026-12-07 14:43:34.581` | `NO_PAYMENT_ROW` |
| `WS-20261206-GA31` | `PENDING_PAYMENT` | `324000.00` | `HEAVYWEI-MIN-M` (`1`) | `2026-12-07 14:30:38.804` | `MOCK:PENDING` (`mock_sess_532177bf2c933a53`) |

All 4 `PAID` orders (`2,172,000.00` IDR total), 4 `CANCELLED` orders (`2,644,000.00` IDR total), and 4 `PENDING_PAYMENT` orders (`1,579,000.00` IDR total) remain preserved in PostgreSQL for audit evidence until cleanup is requested.

---

## 5. Issues Resolved During Phase E1 & Edge-Case Review

### 5.1 Fixes Implemented & Verified
1. **Virtual Account Channel Codes (`CHANNEL_GROUP_MAP.VA`):** Updated `['BCA','BNI','BRI','MANDIRI','PERMATA']` to `['BCA_VIRTUAL_ACCOUNT','BNI_VIRTUAL_ACCOUNT','BRI_VIRTUAL_ACCOUNT','MANDIRI_VIRTUAL_ACCOUNT','PERMATA_VIRTUAL_ACCOUNT']` in `XenditPaymentProviderService`, eliminating Xendit `400 INVALID_PAYMENT_CHANNEL`.
2. **Duplicate Customer Reference Handling (`409 DUPLICATE_ERROR`):** Reusing `customer.reference_id = cust_<userId>` on subsequent orders previously failed with Xendit `409 DUPLICATE_ERROR`. `XenditPaymentProviderService.createSession` now caches resolved `customer_id`s, queries `GET /customers?reference_id=...` upon `409 DUPLICATE_ERROR`, replaces inline `customer` with `customer_id`, and retries cleanly.
3. **Structured Gateway Error Mapping (`PaymentProviderExceptionFilter`):** Maps `PaymentProviderError` to sanitized HTTP `400`, `403`, `409`, `503`, or `502` responses without leaking raw upstream errors or secrets instead of throwing HTTP `500`.
4. **Payment Method Enrichment (`getSessionStatus`):** Falls back to `GET /v3/payment_requests/{payment_request_id}` (`api-version: 2024-11-11`) to extract `channel_code` (`QRIS`, `BCA_VIRTUAL_ACCOUNT`, `DANA`, `CARDS`) when `GET /sessions/{id}` returns `payment_method: null`.
5. **Late-Capture Sync Reconciliation (`PaymentsService.syncPaymentStatus`):** Checks remote Xendit status for non-active non-`PAID` payments when `requiresReconciliation === false`, surfacing late captures safely without re-opening cancelled orders.
6. **Best-Effort Remote Cancellation (`OrdersService.cancelOrder`):** Attempts remote `adapter.cancelSession` after local DB transaction commit and exposes `requiresReconciliation` on order `latestPayment` payloads.
7. **Lint Hygiene:** Fixed the four Phase E1 test lint warnings (`no-base-to-string`, `no-unsafe-optional-chaining`) in `xendit-payment-provider.service.spec.ts` and corrected the `EventProcessingResult` mock in `payments.service.spec.ts`.

### 5.2 Remaining Architectural Limitations (For Phase E2 / Production Hardening)
- **External Webhooks Deferred:** Webhook delivery could not be verified live because Xendit rejected Cloudflare Quick Tunnel hostnames (`ENOTFOUND`/private-IP check). Phase E2 requires a custom domain / Cloud Run / permanent VPS TLS endpoint pointed at `POST /api/v1/payments/webhooks/xendit`.
- **Ambiguous Session Creation on Post-Gateway DB Failure:** `PaymentsService.createPaymentForOrder` calls `adapter.createSession` before `tx.payment.create`. If Xendit creates a session (`201`) and PostgreSQL commit or response fails before local persistence, the transaction rolls back without calling `cancelSession` on the newly created remote session (preventing ghost local payments, though an orphaned remote session can remain live until expiry).
- **Best-Effort Remote Cancel on Local Expiration:** `OrdersService.cancelOrder` invokes `adapter.cancelSession` best-effort after commit (tolerating transient gateway failures), while `expireOrderIfOverdue` marks overdue sessions `EXPIRED` locally without remotely cancelling hosted sessions on Xendit; late payments on either still reconcile safely via `RECONCILIATION_REQUIRED`.
- **Placeholder HTTPS Return URLs:** Return URLs remain on `https://example.com/api/v1/payments/return/{success,cancel}` until a publicly hosted redirect domain is provisioned in Phase E2.

---

## 6. Final Verification Summary

| Check | Outcome | Details |
| :--- | :---: | :--- |
| Backend Lint (`npm run lint`) | **PASS** | `LINT_EXIT=0`, `0` errors (`12` pre-existing `unbound-method` warnings in unrelated specs; `0` Phase E1 warnings) |
| Backend Typecheck (`npx tsc -p tsconfig.build.json --noEmit`) | **PASS** | `TSC_BUILD_EXIT=0` *(Note: full-project `tsc --noEmit` without `tsconfig.build.json` reports pre-existing strict mock typing issues in older specs and missing `supertest/types` in `test/app.e2e-spec.ts`)* |
| Backend Build (`npm run build`) | **PASS** | `BUILD_EXIT=0` |
| Backend Jest Suite (`npm test`) | **PASS** | `TEST_EXIT=0` — **37/37 suites passed, 161/161 tests passed** |
| Flutter Static Analysis (`flutter analyze`) | **PASS** | `ANALYZE_EXIT=0` — **No issues found** |
| Flutter Test Suite (`flutter test`) | **PASS** | `FLUTTER_TEST_EXIT=0` — **129/129 tests passed** |
| Git & Secret Hygiene | **PASS** | `backend/.env` and `.env` ignored (`git check-ignore`); no secret keys or customer PII logged in reports or outputs |
| Development Default Restored | **PASS** | `PAYMENT_PROVIDER=MOCK` restored in `backend/.env`; backend restarted cleanly on port `3000`; `cloudflared=0`, `port3900=0` |
