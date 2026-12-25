# PHASE E2 — PAYMENT HARDENING & RECOVERY REPORT

**Tanggal:** 12 Desember 2026  
**Proyek:** Wardrobe Sense (`Chrizzy-Slatt/wardrobe_sense`, branch `feature/wardrobe-redesign`)  
**Lingkup:** Backend NestJS (`payments/`, `orders/`) & Integritas Data PostgreSQL  
**Status Phase E2:** **SELESAI (Mock & Unit/Integration Logic Verified; Live Webhook & Android UAT Tertunda ke E3)**  

---

## 1. Executive Summary

Phase E2 memperkuat keandalan, idempotensi, dan konsistensi transaksi pembayaran pada backend NestJS tanpa mengubah UI Flutter, design system, skema migrasi destruktif, maupun konfigurasi environment aktif (`PAYMENT_PROVIDER=MOCK`, `XENDIT_MODE=test`). Seluruh mekanisme *payment session recovery*, *durable cancellation tracking*, validasi ketat *amount* & *currency*, penanganan status remote tak dikenal, serta pencegahan *duplicate inventory restoration* telah diimplementasikan dan diverifikasi melalui **16 skenario uji terotomasi baru (`E2-TC01` s.d. `E2-TC16`)** menggunakan *mocked provider* dan *in-memory stateful database mock*, dengan total **177/177 backend tests lulus** dan **158/158 Flutter tests lulus** (**335/335 total**).

---

## 2. Initial Technical Audit

Berdasarkan inspeksi langsung terhadap `PaymentsService`, `PaymentLifecycleService`, `PaymentRepository`, `OrdersService`, `XenditPaymentProviderService`, `MockPaymentProviderService`, dan `prisma/schema.prisma`, ditemukan lima celah nyata pada kode sebelum Phase E2:
1. **HTTP Call di Dalam Database Transaction:** `PaymentsService.createPaymentForOrder` dan `retryPayment` memanggil `await adapter.createSession(...)` di dalam `this.prisma.$transaction(...)`, menahan lock database selama menunggu HTTP gateway dan menghilangkan jejak `referenceId` apabila response timeout setelah Xendit membuat session.
2. **Remote Cancellation Tidak Persisten Saat Gagal:** `OrdersService.cancelOrder` hanya mencatat `logger.warn` jika `adapter.cancelSession` gagal atau timeout, tanpa menandai `Payment.requiresReconciliation` di PostgreSQL.
3. **Validasi Amount & Currency Saat Sync Menggunakan Data Lokal:** `PaymentsService.syncPaymentStatus` mengirim `current.amount` dan `current.currency` (nilai DB lokal) ke `applyNormalizedEvent`, bukan nominal dan mata uang aktual dari provider; serta `applyNormalizedEvent` tidak menolak `PAID` ketika `amount`/`currency` dari provider hilang (`null`) dan belum membandingkan terhadap `order.totalAmount`.
4. **Status Remote Tidak Dikenal Menyebabkan Error Sync:** `XenditPaymentProviderService.getSessionStatus` melempar `UNKNOWN_PROVIDER_STATUS` saat menerima status baru dari gateway, alih-alih mempertahankan state lokal secara aman.
5. **Release Stok pada `OrdersService.cancelOrder` Belum Mengecek `InventoryMovement`:** Belum ada pengecekan `InventoryMovement` (`RELEASE`/`FULFILLMENT`) untuk mencegah restorasi stok ganda pada level repository/service.

---

## 3. Existing Payment Architecture

- **Authoritative Source:** Backend NestJS memegang kendali penuh atas pembuatan order, reservasi stok (`ProductVariant.reservedQuantity`), pembuatan session pembayaran, sinkronisasi (`POST /payments/:paymentId/sync`), webhook (`POST /payments/webhooks/xendit`), dan lifecycle `Order` ↔ `Payment` ↔ `InventoryMovement`.
- **Provider Abstraction:** `PaymentProviderRegistry` memilih `MockPaymentProviderService` (`PAYMENT_PROVIDER=MOCK`) atau `XenditPaymentProviderService` (`PAYMENT_PROVIDER=XENDIT`, terkunci `XENDIT_MODE=test` dan `xnd_development_*` di `AppConfigModule`).
- **Locking & Idempotency:** Redis advisory lock per `orderId` (`lock:payment:order:{orderId}`), PostgreSQL row-level lock (`SELECT id FROM "Order" ... FOR UPDATE`), serta constraint unik `PaymentWebhookEvent.idempotencyKey` dan `Payment(orderId, idempotencyKey)`.

---

## 4. Identified Risks & Issues

| ID | Risiko | Dampak Sebelum Perbaikan |
| --- | --- | --- |
| R-E2-1 | Timeout setelah `POST /sessions` berhasil di Xendit | Transaksi DB rollback; retry berikutnya membuat `referenceId` baru dan session aktif ganda di gateway. |
| R-E2-2 | `cancelSession` gagal/timeout atau backend restart | Order lokal `CANCELLED`, session remote tetap `ACTIVE` tanpa jejak `requiresReconciliation`. |
| R-E2-3 | `syncPaymentStatus` mengirim `current.amount` lokal | Ketidakcocokan nominal/mata uang dari Xendit tidak terdeteksi saat sinkronisasi manual/polling. |
| R-E2-4 | `PAID` event tanpa `amount`/`currency` | Berisiko meloloskan konfirmasi `PAID` tanpa bukti nominal/mata uang tervalidasi. |
| R-E2-5 | Status remote tak dikenal saat sync | Memicu error `UNKNOWN_PROVIDER_STATUS` pada polling status. |

---

## 5. Implemented Fixes

1. **`backend/src/payments/providers/payment-provider.interface.ts`:**
   - Menambahkan `amount?: number | null`, `currency?: string | null`, dan `isUnknownStatus?: boolean` pada `NormalizedPaymentStatus`.
   - Menambahkan kontrak opsional `findSessionByReference?(referenceId: string): Promise<NormalizedProviderSession | null>` pada `PaymentProviderAdapter`.
2. **`backend/src/payments/providers/xendit-payment-provider.service.ts`:**
   - Mengisi `amount` dan `currency` dari respons `GET /sessions/{id}` dan `POST /sessions/{id}/cancel`.
   - Menangani `UNKNOWN_PROVIDER_STATUS` pada `getSessionStatus` dengan mengembalikan `isUnknownStatus: true` dan `status: PaymentStatus.PENDING` tanpa memutus polling.
   - Mengimplementasikan `findSessionByReference(referenceId)` via `GET /sessions?reference_id=...`.
3. **`backend/src/payments/providers/mock-payment-provider.service.ts`:**
   - Mengisi `amount` dan `currency` pada `getSessionStatus` & `cancelSession`, serta mengimplementasikan `findSessionByReference(referenceId)` untuk simulasi recovery.
4. **`backend/src/payments/payment.repository.ts`:**
   - Memperkuat `consumeReservedStockAtomic` dan `releaseReservedStockAtomic` dengan pemeriksaan `InventoryMovement` (`FULFILLMENT` & `RELEASE`) di dalam transaksi terkunci agar bersifat idempotent dan mencegah restorasi stok ganda.
5. **`backend/src/payments/payment-lifecycle.service.ts`:**
   - Memperketat validasi `PAID` event: menolak `amount` hilang/`<= 0`, `currency` hilang, *currency mismatch*, *underpayment*, dan *overpayment* terhadap `payment.amount` dan `order.totalAmount`, lalu menandai `requiresReconciliation = true` & `RECONCILIATION_REQUIRED`.
6. **`backend/src/payments/payments.service.ts`:**
   - Memisahkan pembuatan session menjadi **3 tahap** (`Tx 1: Intent` → `Remote HTTP + Recovery` → `Tx 2: Finalize`) melalui `completeSessionCreationWithRecovery`, sehingga tidak ada transaksi DB yang ditahan selama HTTP request.
   - Mengarahkan `syncPaymentStatus` untuk memakai `providerStatus.amount` dan `providerStatus.currency` dari provider, menangani `isUnknownStatus`, dan merekonsiliasi pembatalan remote tertunda (`Remote cancellation failed`).
7. **`backend/src/orders/orders.service.ts`:**
   - Menambahkan pengecekan idempotent `InventoryMovement` pada `cancelOrder`.
   - Menyimpan `requiresReconciliation = true` dan `reconciliationReason` pada `Payment` apabila `adapter.cancelSession` gagal/timeout atau apabila remote mengembalikan status `PAID` sebelum pembatalan selesai (`markCancellationReconciliation`).

---

## 6. Payment State Transition Matrix

| State Awal (`Order` / `Payment`) | Kejadian / Kondisi | State Akhir (`Order` / `Payment`) | Inventory / Reconciliation |
| --- | --- | --- | --- |
| `PENDING_PAYMENT` / `PENDING` (intent) | `createSession` sukses | `PENDING_PAYMENT` / `PENDING` | `providerSessionId` tersimpan |
| `PENDING_PAYMENT` / `PENDING` (`sessionId=null`) | Retry / Timeout recovery (`findSessionByReference` ketemu) | `PENDING_PAYMENT` / `PENDING` (atau sync `PAID`) | Tidak membuat session duplikat |
| `PENDING_PAYMENT` / `PENDING` | `PAID` valid (`amount == totalAmount`, `currency` cocok) | `PAID` / `PAID` | `FULFILLMENT` 1x; `reservedQuantity` & `inventoryQuantity` berkurang |
| `PENDING_PAYMENT` / `PENDING` | `PAID` mismatch (`underpayment`/`overpayment`/`currency`/missing) | `PENDING_PAYMENT` / `PENDING` | `requiresReconciliation = true`, `RECONCILIATION_REQUIRED` |
| `PENDING_PAYMENT` / `PENDING` | `cancelOrder` + remote cancel sukses | `CANCELLED` / `CANCELLED` | `RELEASE` 1x; `requiresReconciliation = false` |
| `PENDING_PAYMENT` / `PENDING` | `cancelOrder` + remote cancel gagal/timeout | `CANCELLED` / `CANCELLED` | `RELEASE` 1x; `requiresReconciliation = true` (dipulihkan saat sync) |
| `CANCELLED` / `CANCELLED` | Late `PAID` capture dari webhook/sync | `CANCELLED` / `CANCELLED` | Stok tetap utuh; `requiresReconciliation = true` |
| `PENDING_PAYMENT` / `PENDING` | Remote status tidak dikenal (`isUnknownStatus`) | `PENDING_PAYMENT` / `PENDING` | Tidak mengubah state lokal |

---

## 7. Session Recovery Mechanism

1. Sebelum memanggil `adapter.createSession`, `PaymentsService` menyimpan *intent* `Payment` (`status: PENDING`, `providerSessionId: null`, `referenceId`, `attemptNumber`, `idempotencyKey`) di PostgreSQL.
2. Panggilan HTTP ke Xendit dijalankan **di luar** transaksi DB.
3. Jika `createSession` gagal/timeout atau terdapat *orphaned intent* (`providerSessionId == null`) pada request ulang, `completeSessionCreationWithRecovery` memanggil `adapter.findSessionByReference(referenceId)` (`GET /sessions?reference_id=...`).
4. Jika session ditemukan di gateway, session tersebut langsung diikat ke baris `Payment` yang sama tanpa membuat attempt baru. Jika tidak ditemukan, baris ditandai `FAILED` agar aman untuk retry eksplisit.

---

## 8. Durable Cancellation Mechanism

- Saat `OrdersService.cancelOrder` membatalkan order `PENDING_PAYMENT`, transaksi lokal mengunci baris order, memvalidasi status, menandai order & payment `CANCELLED`, dan melepas stok secara idempotent.
- Setelah commit, pemanggilan `adapter.cancelSession` dilakukan:
  - Jika gagal/timeout → `markCancellationReconciliation` menyimpan `requiresReconciliation = true` + `reconciliationReason: 'Remote cancellation failed: ...'` ke PostgreSQL.
  - Jika gateway justru mengembalikan `PAID` → disimpan `requiresReconciliation = true` + `'Remote payment succeeded before cancellation completed'`.
- Apabila backend sempat restart, `PaymentsService.syncPaymentStatus` tetap dapat membaca flag tersebut, mengecek status remote, mengulang `cancelSession` jika masih `ACTIVE`, lalu membersihkan `requiresReconciliation = false` setelah terkonfirmasi `CANCELLED`.

---

## 9. Idempotency & Concurrency Protection

- **Database Constraints:** `Payment.referenceId` (`@unique`), `Payment.providerSessionId` (`@unique`), `Payment(orderId, attemptNumber)` (`@@unique`), `Payment(orderId, idempotencyKey)` (`@@unique`), dan `PaymentWebhookEvent.idempotencyKey` (`@unique`, dengan penanganan `P2002`).
- **Locking:** Redis advisory lock (`lock:payment:order:{orderId}`) + PostgreSQL `SELECT ... FOR UPDATE` pada `Order` di dalam setiap mutasi state.
- **No Held Locks Across HTTP:** Seluruh panggilan HTTP ke Xendit dilakukan di luar `$transaction`.

---

## 10. Payment Amount Validation

Pada `PaymentLifecycleService.applyNormalizedEvent` (dan dipasok data aktual oleh `PaymentsService.syncPaymentStatus` serta `XenditWebhookMapper`):
- Menolak `PAID` jika `event.amount == null`, `<= 0`, atau `event.currency` kosong (`Missing captured amount or currency from provider on PAID event`).
- Memvalidasi kesamaan mata uang terhadap `payment.currency` dan `order.currency`.
- Memvalidasi selisih nominal `<= 0.01` terhadap `payment.amount` dan `order.totalAmount` (*underpayment* maupun *overpayment* ditolak dan ditandai `RECONCILIATION_REQUIRED`).

---

## 11. Reconciliation Mechanism

- **Local `PENDING`, Remote `PAID`:** Diterapkan melalui `applyNormalizedEvent` menjadi `PAID` + `FULFILLMENT` atomik; pemanggilan berulang bersifat idempotent.
- **Local `PENDING`, Remote `EXPIRED`:** Menandai payment `EXPIRED`; jika melewati `paymentExpiresAt` order, menandai order `CANCELLED` dan melepas stok atomik.
- **Local `CANCELLED`, Remote `PAID` (Late Capture):** Tetap mempertahankan `CANCELLED`, tidak menyentuh stok, menandai `requiresReconciliation = true`.
- **Orphaned Local Intent (`providerSessionId == null`), Remote Exists:** Dipulihkan melalui `findSessionByReference`.
- **Unknown Remote Status:** Ditangani via `isUnknownStatus: true` tanpa menganggapnya sebagai `FAILED` atau `PAID`.

---

## 12. Order, Payment & Inventory Consistency

- `PaymentRepository.consumeReservedStockAtomic` memeriksa `InventoryMovement` agar tidak terjadi `FULFILLMENT` ganda dan menolak `FULFILLMENT` jika stok sudah pernah di-`RELEASE`.
- `PaymentRepository.releaseReservedStockAtomic` dan `OrdersService.cancelOrder` memeriksa `InventoryMovement` (`RELEASE` / `FULFILLMENT`) sehingga pembatalan/ekspirasi berulang tidak pernah mengurangi `reservedQuantity` lebih dari sekali.

---

## 13. Modified and Created Files

| File | Status | Ringkasan Perubahan |
| --- | --- | --- |
| `backend/src/payments/providers/payment-provider.interface.ts` | Modified | Tambah `amount`, `currency`, `isUnknownStatus`, dan `findSessionByReference` |
| `backend/src/payments/providers/xendit-payment-provider.service.ts` | Modified | Populate `amount`/`currency`, safe unknown status, dan `findSessionByReference` |
| `backend/src/payments/providers/mock-payment-provider.service.ts` | Modified | Populate `amount`/`currency` dan `findSessionByReference` |
| `backend/src/payments/payment.repository.ts` | Modified | Guard idempoten `InventoryMovement` pada `consumeReservedStockAtomic` & `releaseReservedStockAtomic` |
| `backend/src/payments/payment-lifecycle.service.ts` | Modified | Validasi ketat `amount`, `currency`, missing amount/currency, dan `order.totalAmount` |
| `backend/src/payments/payments.service.ts` | Modified | Pemisahan intent/HTTP/finalize tx, session recovery, sync pakai amount provider, cancel reconciliation |
| `backend/src/orders/orders.service.ts` | Modified | Idempotent inventory release & persistent `requiresReconciliation` saat remote cancel gagal/`PAID` |
| `backend/src/payments/payment-hardening-e2.spec.ts` | Created | 16 automated test cases (`E2-TC01` s.d. `E2-TC16`) |
| `docs/PHASE_E2_PAYMENT_HARDENING_REPORT.md` | Created | Laporan dokumentasi Phase E2 |

*(Tidak ada perubahan pada Flutter source code, UI/UX, Prisma schema/migrations, `.env`, Xendit/Gemini credentials, maupun repository Git.)*

---

## 14. Automated Test Scenarios (`E2-TC01`–`E2-TC16`)

*Catatan Transparansi: Seluruh 16 skenario di `backend/src/payments/payment-hardening-e2.spec.ts` dieksekusi menggunakan **Mocked Provider (`MockPaymentProviderService` + `XenditPaymentProviderService` dengan `setFetchImpl` mock) dan stateful in-memory Prisma mock**, bukan terhadap live Xendit API maupun live PostgreSQL.*

| ID | Skenario | Status |
| --- | --- | :---: |
| `E2-TC01` | Normal payment session creation (tanpa menahan DB tx selama HTTP) | **PASS** |
| `E2-TC02` | Duplicate payment creation request (idempotencyKey & active session) | **PASS** |
| `E2-TC03` | Remote session created but response timeout → recovery via `findSessionByReference` | **PASS** |
| `E2-TC04` | Payment session recovery dari orphaned `PENDING` intent (`providerSessionId=null`) | **PASS** |
| `E2-TC05` | Successful remote cancellation & stock release | **PASS** |
| `E2-TC06` | Remote cancellation failure → persist `requiresReconciliation` & pulih saat sync | **PASS** |
| `E2-TC07` | Repeated cancellation request ditolak tanpa duplicate release | **PASS** |
| `E2-TC08` | Late payment capture pada order `CANCELLED` | **PASS** |
| `E2-TC09` | Duplicate webhook ter-deduplikasi via `idempotencyKey` | **PASS** |
| `E2-TC10` | Payment amount mismatch (underpayment & missing amount) | **PASS** |
| `E2-TC11` | Currency mismatch (`USD` vs `IDR`) | **PASS** |
| `E2-TC12` | Reconciliation of successful payment (idempotent repeated sync) | **PASS** |
| `E2-TC13` | Reconciliation of expired payment & release stok overdue | **PASS** |
| `E2-TC14` | Duplicate inventory restoration prevention (`RELEASE` idempotent) | **PASS** |
| `E2-TC15` | Concurrent payment Redis lock contention & remote `PAID` saat cancellation | **PASS** |
| `E2-TC16` | Unknown remote payment status mempertahankan local `PENDING` | **PASS** |

---

## 15. Test Execution Results

| Pemeriksaan | Perintah | Hasil Aktual |
| --- | --- | --- |
| Prisma Schema Validation | `npx prisma validate` | **PASS** (`schema.prisma is valid`) |
| Prisma Migration Status | `npx prisma migrate status` | **PASS** (`Database schema is up to date!`, 6 migrations) |
| TypeScript Build Check | `npx tsc -p tsconfig.build.json --noEmit` | **PASS** (`0` errors) |
| Backend Linter | `npm run lint` (`oxlint --type-aware src/ test/`) | **PASS** (`0` errors; 12 warning `unbound-method` pre-existing di spec lama) |
| Backend Build | `npm run build` | **PASS** (`0` errors) |
| Targeted Phase E2 Suite | `npm test -- src/payments/payment-hardening-e2.spec.ts` | **PASS** (**1/1 suite, 16/16 tests passed**) |
| Full Backend Test Suite | `npm test` | **PASS** (**38/38 suites, 177/177 tests passed**) |
| Flutter Static Analysis | `flutter analyze --no-pub` | **PASS** (`No issues found!`) |
| Full Flutter Regression Suite | `flutter test --no-pub` (`NO_PROXY=127.0.0.1,localhost`) | **PASS** (**158/158 tests passed**) |

---

## 16. Database Migration Impact

**Tidak ada perubahan skema Prisma maupun migrasi baru.** Seluruh mekanisme *session recovery* (`providerSessionId` nullable, `referenceId`, `idempotencyKey`) dan *durable cancellation reconciliation* (`requiresReconciliation`, `reconciliationReason`, `PaymentWebhookEvent`) memanfaatkan kolom dan constraint yang sudah tersedia pada `schema.prisma` (`6 migrations` tetap up to date tanpa perubahan destruktif).

---

## 17. Remaining Risks

1. **Pengujian PostgreSQL Nyata & Xendit Live Webhook Belum Dijalankan:** Perilaku concurrency/locking pada `payment-hardening-e2.spec.ts` terverifikasi dengan *in-memory stateful Prisma mock*, sedangkan pengiriman webhook live dari Xendit (`ngrok`/domain TLS) masih tertunda ke Phase E3.
2. **Android Payment Flow & Deep Link:** Belum ada `<intent-filter>` deep link di `AndroidManifest.xml` dan belum diuji di Android Emulator/device fisik.
3. **Refund Execution & Logistics:** Eksekusi refund Xendit dan API kurir nyata masih berada di luar cakupan Phase E2.

---

## 18. Updated Phase 8 Progress

Menggunakan metode checklist yang sama dengan `docs/FULL_PROJECT_PROGRESS_AUDIT.md` (8 deliverables utama Phase 8 — Payments & Logistics):
- Deliverables `VERIFIED` (termasuk hardening unit/mock Phase E2): Provider Abstraction (`VERIFIED`), MOCK Provider (`VERIFIED`), Xendit Sandbox Web + Session Recovery (`VERIFIED`), Idempotency + Amount Validation + Durable Cancel Reconciliation (`VERIFIED`).
- Deliverables `PARTIAL` / `MOCK ONLY` / `NOT IMPLEMENTED`: Live External Webhook Delivery (`PARTIAL` — unit verified, live unverified), Refund Execution (`NOT IMPLEMENTED`), Android Payment UAT (`PARTIAL`), Logistics / Courier API & Shipment Tracking (`MOCK ONLY` / `NOT IMPLEMENTED`).
- **Progress Phase 8:** Naik dari **`55%`** menjadi **`72%` `[PARTIAL]`**.

---

## 19. Updated Roadmap Phase 0–14

```text
PHASE 0  — Architecture & Tech Stack      [100%] [VERIFIED]
PHASE 1  — Foundation & Infrastructure    [100%] [VERIFIED]
PHASE 2  — Auth, Profile & Onboarding     [ 68%] [PARTIAL]
PHASE 3  — Digital Wardrobe               [ 90%] [PARTIAL]
PHASE 4  — Recommendation Engine          [ 90%] [VERIFIED]
PHASE 5  — AI Stylist & Vision Analysis   [ 75%] [IMPLEMENTED]
PHASE 6  — Fashion Commerce Catalog       [ 95%] [VERIFIED]
PHASE 7  — Cart & Checkout                [ 80%] [PARTIAL]
PHASE 8  — Payments (Xendit) & Logistics  [ 72%] [PARTIAL]
PHASE 9  — Orders & Personalization       [ 45%] [PARTIAL]
PHASE 10 — Wardrobe Analytics             [ 30%] [PARTIAL]
PHASE 11 — Testing & Verification         [ 85%] [PARTIAL]
PHASE 12 — Production Polish              [ 62%] [PARTIAL]
PHASE 13 — Admin Web Dashboard            DEFERRED
PHASE 14 — Future Extensions              DEFERRED
```

- **Overall Project Progress (Phase 0–12):** $\frac{992}{13} \approx \mathbf{76.3\%}$ (**~76%**).

---

## 20. Phase E2 Definition of Done Checklist

| Kriteria | Status | Bukti |
| --- | :---: | --- |
| Payment session recovery tersedia dan teruji | **VERIFIED (Mock)** | `PaymentsService.completeSessionCreationWithRecovery`, `E2-TC03`, `E2-TC04` |
| Remote cancellation failure dapat dilacak dan dipulihkan | **VERIFIED (Mock)** | `OrdersService.markCancellationReconciliation`, `PaymentsService.syncPaymentStatus`, `E2-TC06` |
| Late payment capture ditangani secara aman | **VERIFIED (Mock)** | `PaymentLifecycleService.applyNormalizedEvent`, `E2-TC08` |
| Duplicate payment processing dapat dicegah | **VERIFIED (Mock)** | `E2-TC02`, `E2-TC09`, `E2-TC14`, `E2-TC15` |
| Payment amount dan currency tervalidasi | **VERIFIED (Mock)** | `PaymentLifecycleService` + `PaymentsService.applySyncEvent`, `E2-TC10`, `E2-TC11` |
| Reconciliation bersifat idempotent | **VERIFIED (Mock)** | `E2-TC12`, `E2-TC13`, `E2-TC16` |
| Order, Payment, dan Inventory tetap konsisten | **VERIFIED (Mock)** | `PaymentRepository` + `OrdersService`, `E2-TC05`..`E2-TC15` |
| Seluruh existing automated tests & test baru lulus | **VERIFIED** | Backend `177/177`, Flutter `158/158` (**335/335**) |
| Type checking, linting, dan build berhasil | **VERIFIED** | `tsc --noEmit` `0` err, `oxlint` `0` err, `nest build` OK, `flutter analyze` `0` issues |

---

## 21. Recommendations for Phase E3

1. **Live External Webhook Verification:** Aktifkan tunnel TLS sementara (`ngrok`) dengan persetujuan user untuk menguji `POST /api/v1/payments/webhooks/xendit` langsung dari Xendit Test Mode Dashboard.
2. **Android Payment Flow & Deep Link UAT:** Tambahkan `<intent-filter>` return URL di `AndroidManifest.xml` dan handler di `app_router.dart`, lalu uji hosted checkout di Android Emulator.
3. **Database Integration Test Nyata:** Tambahkan test integrasi terhadap database test PostgreSQL terpisah untuk menguji `FOR UPDATE` row locking nyata pada transaksi paralel.
4. **Onboarding Style Preferences & Live Gemini Verification (Phase 2 & 5):** Sambungkan persistensi `UserStylePreference` di `OnboardingScreen` dan verifikasi runtime Gemini API aktual.
