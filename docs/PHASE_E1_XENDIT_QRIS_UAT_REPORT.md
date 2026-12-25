# Wardrobe Sense — Phase E1: Real Xendit Test Mode QRIS UAT Report

**Date:** 2026-12-06  
**Phase:** Phase E1 (Real Xendit Test Mode Manual UAT via Flutter Web & Backend Active Synchronization)  
**Environment:** `PAYMENT_PROVIDER=XENDIT`, `XENDIT_MODE=test`, Local Backend (`http://127.0.0.1:3000`), Flutter Web (`http://127.0.0.1:54321/`), External Tunnels Stopped (`cloudflared=0`, `port3900=0`)

---

## 1. Executive Summary

Manual Xendit Test Mode QRIS end-to-end UAT succeeded on order **`WS-20261206-KGFE`** (`IDR 299,000`) without external webhooks:

- Hosted Xendit checkout opened via backend `POST /sessions` (`ps-6b157865f2ce5b0d761db63b`) after automatic `409 DUPLICATE_ERROR` customer lookup (`customer_id` resolution & retry).
- Simulated QRIS payment succeeded remotely (`COMPLETED` / `SUCCEEDED`, `py-9b6aa1bb-f21e-4cb1-ac19-afa0ff28f105`, `QRIS`, `299000 IDR`).
- Wardrobe Sense active synchronization (`POST /api/v1/payments/:paymentId/sync`) verified Xendit status authoritatively, enriched `paymentMethod = QRIS` from `/v3/payment_requests/{id}`, transitioned both `Order` and `Payment` to `PAID`, committed **exactly-once inventory fulfillment**, and left zero duplicate movements.
- Previous cancelled order **`WS-20261206-INAL`** (`IDR 1,261,000`, `ps-6b1573c51454799c938c7435`, paid remotely after local cancellation) was safely flagged via late-payment reconciliation (`requiresReconciliation = true`, `RECONCILIATION_REQUIRED`) without mutating its `CANCELLED` status or releasing/re-deducting inventory.

---

## 2. Successful Order Verification — `WS-20261206-KGFE`

### 2.1 Xendit Transaction State (Live Test Mode API)

| Field | Verified Value |
| :--- | :--- |
| Session ID (`GET /sessions/{id}`) | `ps-6b157865f2ce5b0d761db63b` (`HTTP 200`) |
| Session Status | `COMPLETED` |
| Payment Reference ID | `WS-PAY-20261206-F9AC19FF` |
| Captured Amount / Currency | `299000` `IDR` |
| Xendit Payment ID | `py-9b6aa1bb-f21e-4cb1-ac19-afa0ff28f105` |
| Xendit Payment Request ID | `pr-4ebf4494-14aa-4401-90dc-1502ad010e47` |
| Payment Request (`GET /v3/payment_requests/{id}`) | `HTTP 200`, `status: SUCCEEDED`, `channel_code: QRIS`, `request_amount: 299000` `IDR` |
| Remote Completion Timestamp | `2026-12-06T15:00:32.867Z` |

### 2.2 PostgreSQL Order, Payment & Audit State

| Table | Verified Record Details |
| :--- | :--- |
| `Order` | `id = 9d182e4c-9b33-4474-a92a-cb02c222760d`, `orderNumber = WS-20261206-KGFE`, `status = PAID`, `subtotal = 289000.00`, `shippingFee = 10000.00`, `totalAmount = 299000.00`, `paidAt = 2026-12-06 15:00:32.867` |
| `Payment` | `id = ef7fadc2-1dfb-4052-8f84-cd7d182fe843`, `provider = XENDIT`, `channelGroup = QRIS`, `status = PAID`, `amount = 299000.00`, `currency = IDR`, `providerSessionId = ps-6b157865f2ce5b0d761db63b`, `providerPaymentRef = py-9b6aa1bb-f21e-4cb1-ac19-afa0ff28f105`, `paymentMethod = QRIS`, `requiresReconciliation = false`, `paidAt = 2026-12-06 15:00:32.867` |
| `PaymentWebhookEvent` | 1 row (`9d04580b-00da-448c-be1a-e4f509174665`), `eventType = sync.payment.paid`, `idempotencyKey = SYNC:XENDIT:ps-6b157865f2ce5b0d761db63b:PAID`, `processingStatus = PROCESSED`, `processingNote = Payment confirmed and inventory fulfilled` |

### 2.3 Exactly-Once Inventory Fulfillment

- **Purchased Item:** `Heavyweight Stone Oversized Tee` (`sku = HEAVYWEI-MIN-M`, `variantId = 56b6d1b7-ec8b-4584-a96f-b4f22254921a`, `ordered_qty = 1`)
- **`InventoryMovement` rows for `WS-20261206-KGFE` (exactly 2 rows, zero duplicates):**
  1. `RESERVATION` (`quantity = 1`, `2026-12-06 14:59:44.293`) — created at checkout
  2. `FULFILLMENT` (`quantity = 1`, `2026-12-06 15:00:40.206`) — committed on payment confirmation
- **`ProductVariant` (`HEAVYWEI-MIN-M`) post-fulfillment balance:**
  - `inventoryQuantity = 29` (correctly decremented by `1` from `30`)
  - `reservedQuantity = 2` (correctly released `KGFE`'s reservation of `1`, leaving only the `2` active `PENDING_PAYMENT` reservations for `WS-20261206-GA31` and `WS-20261206-RPK8`)

---

## 3. Idempotency & Late-Payment Reconciliation Verification

### 3.1 Repeated Payment Synchronization Idempotency

Executing `PaymentsService.syncPaymentStatus` repeatedly against both `WS-20261206-KGFE` and `WS-20261206-INAL` produced identical outputs across consecutive invocations (`kgfe1 == kgfe2`, `inal1 == inal2`), created **0** duplicate `PaymentWebhookEvent` rows, and created **0** duplicate `InventoryMovement` rows.

### 3.2 Cancelled Order Late Capture — `WS-20261206-INAL`

| Layer | Verified Result |
| :--- | :--- |
| Xendit Remote Session | `ps-6b1573c51454799c938c7435` (`status = COMPLETED`, `amount = 1261000` `IDR`, `payment_id = py-63a87e2d-6e85-4274-831d-fc3f5013c4a7`, `pr-33e018f0-aadc-461d-a960-0a7a4c2ed270` `channel_code = QRIS`) |
| `Order` (`WS-20261206-INAL`) | Preserved safely as `status = CANCELLED`, `cancelledAt = 2026-12-06 14:40:33.25`, `paidAt = null` |
| `Payment` (`413f49d7-...`) | Preserved as `status = CANCELLED` while surfacing **`requiresReconciliation = true`**, `providerPaymentRef = py-63a87e2d-6e85-4274-831d-fc3f5013c4a7`, `paymentMethod = QRIS` |
| `PaymentWebhookEvent` | 1 row (`58d3c691-d0f3-43b7-9bc9-177a451eec8c`), `idempotencyKey = SYNC:XENDIT:ps-6b1573c51454799c938c7435:PAID`, `processingStatus = RECONCILIATION_REQUIRED`, `processingNote = Late successful payment received after order was CANCELLED` |
| `InventoryMovement` & Variant (`BLACK-MI-MAT-40`) | Exactly `RESERVATION (1)` + `RELEASE (1)`; `inventoryQuantity = 30`, `reservedQuantity = 0` (no double deduction or negative reservation) |

---

## 4. Environment & Next Channel Readiness

- **Unit & Integration Test Suite (Latest Backend Build):** `BUILD_EXIT=0`, `LINT_EXIT=0` (`0` errors), `37/37` suites passed (`161/161` tests).
- **Active Services Preserved for Next Channel UAT (`VA`, `EWALLET`, `CARD`):**
  - Backend: `http://127.0.0.1:3000/api/v1/health/ready` (`HTTP 200`, `PAYMENT_PROVIDER=XENDIT`, `XENDIT_MODE=test`)
  - Flutter Web: `http://127.0.0.1:54321/` (`HTTP 200`)
  - `cloudflared` & port `3900` proxy: stopped
- `WS-20261206-KGFE` and `WS-20261206-INAL` remain preserved in PostgreSQL for inspection and continued Phase E1 testing.
