# PHASE E2.1 QA — REAL DATABASE & CONCURRENCY VERIFICATION REPORT

**Tanggal:** 12 Desember 2026  
**Proyek:** Wardrobe Sense (`Chrizzy-Slatt/wardrobe_sense`, branch `feature/wardrobe-redesign`)  
**Target Pengujian:** PostgreSQL Nyata Terisolasi (`wardrobe_sense_e2_qa_test`) + Kontrak API Xendit  
**Status QA:** **VERIFIED (PostgreSQL & Concurrency PASS; 1 Temuan Kontrak `findSessionByReference` Dicatat)**  

---

## 1. Executive Summary

Verifikasi **Phase E2.1 QA** telah dijalankan terhadap instance **PostgreSQL 18.6 nyata** menggunakan database terisolasi `wardrobe_sense_e2_qa_test` (dengan 6 migrasi Prisma resmi) serta *fault-injectable provider adapter* untuk menguji konkurensi, atomisitas transaksi, *idempotency*, pemulihan setelah restart, dan konsistensi inventaris tanpa menyentuh database utama `wardrobe_sense` maupun membuat transaksi Xendit aktual.

Seluruh **11 blok integration test (`QA-TC01` s.d. `QA-TC12`)** beserta **80 iterasi stress test konkurensi (`4 x 20 iterasi`)** **LULUS 100%** dengan `0` deadlock, `0` duplicate `FULFILLMENT`/`RELEASE`, dan persamaan stok yang tepat. Pada tinjauan kontrak resmi API Xendit (`docs.xendit.co`), ditemukan bahwa **`GET /sessions?reference_id=...` pada `findSessionByReference` tidak terdokumentasi sebagai endpoint list pada Xendit Payment Sessions API** (tercatat sebagai temuan non-crash untuk ditangani pada tahap perbaikan setelah persetujuan user).

---

## 2. Initial Code Review

Pemeriksaan kode aktual pada `PaymentsService`, `PaymentRepository`, `PaymentLifecycleService`, `OrdersService`, `XenditPaymentProviderService`, dan `schema.prisma` mengonfirmasi:
- **Locking & Idempotency Nyata:** Setiap mutasi state menggunakan PostgreSQL `SELECT id FROM "Order" ... FOR UPDATE` (`lockOrderForUpdate`), didukung constraint unik database (`Payment.referenceId`, `Payment.providerSessionId`, `Payment(orderId, attemptNumber)`, `Payment(orderId, idempotencyKey)`, `PaymentWebhookEvent.idempotencyKey`).
- **Transaction Boundary:** `completeSessionCreationWithRecovery` memisahkan `Tx 1 (Intent)` → `Remote HTTP` → `Tx 2 (Finalize)` sehingga tidak ada transaksi PostgreSQL yang ditahan saat menunggu HTTP gateway.
- **Catatan Penting `InventoryMovement`:** Pemeriksaan `findMany` pada `InventoryMovement` di `consumeReservedStockAtomic`, `releaseReservedStockAtomic`, dan `OrdersService.cancelOrder` berjalan di dalam transaksi yang telah mengunci baris `Order` (`FOR UPDATE`), sehingga aman terhadap konkurensi selama seluruh mutasi order melalui lock `Order` yang sama.
- **Keterbatasan Recovery Otomatis:** Pemulihan remote cancellation (`Remote cancellation failed`) bersifat **on-demand** melalui pemanggilan `PaymentsService.syncPaymentStatus` (atau endpoint `POST /payments/:paymentId/sync`), **bukan** melalui background worker/cron otomatis.

---

## 3. Isolated Database Configuration

- **Engine:** PostgreSQL `18.6-alpine` (`wardrobe-sense-postgres` pada `127.0.0.1:5433`).
- **Database Test:** `wardrobe_sense_e2_qa_test` (dibuat terpisah dan di-drop bersih setelah QA selesai).
- **Migrasi:** `npx prisma migrate deploy` dijalankan khusus ke `wardrobe_sense_e2_qa_test` (6 migrasi: `identity_foundation` s.d. `payment_foundation`, menghasilkan 28 tabel).
- **Kredensial & `.env`:** `backend/.env` tidak diubah; password tidak dicetak dalam laporan maupun log.

---

## 4. Test Database Safety Verification

- Suite `backend/test/e2-real-db-qa.integration.ts` melakukan guard eksplisit pada `beforeAll`:
  1. Memastikan `process.env.DATABASE_URL` mengandung `wardrobe_sense_e2_qa_test`.
  2. Mengeksekusi `SELECT current_database()` pada PostgreSQL aktif dan membatalkan test jika bukan `wardrobe_sense_e2_qa_test`.
- **Audit Database Utama (`wardrobe_sense`) Sebelum & Sesudah QA:**
  - Sebelum QA: `Order = 13`, `Payment = 8`, `InventoryMovement = 22`.
  - Sesudah QA: `Order = 13`, `Payment = 8`, `InventoryMovement = 22` (**0 perubahan**).

---

## 5. Real PostgreSQL Integration Test Matrix (`QA-TC01`–`QA-TC12`)

| ID | Skenario Pengujian | Hasil | Catatan Verifikasi DB Nyata |
| --- | --- | :---: | --- |
| `QA-TC01` | Concurrent Payment Session Creation (`20 iterasi`) | **PASS** | Hanya 1 row `Payment` & 1 session per order; `0` duplikasi |
| `QA-TC02` | Ambiguous Payment Session Recovery (timeout pasca create) | **PASS** | Intent tersimpan; retry memulihkan `qa_sess_*` tanpa duplikat |
| `QA-TC03` | Concurrent Order Cancellation (`20 iterasi`) | **PASS** | 1 sukses `CANCELLED`, 1 ditolak `BadRequestException`; tepat 1 `RELEASE` |
| `QA-TC04` | Concurrent Payment Capture (`20 iterasi`) | **PASS** | 1 `processed=true`, 1 `deduplicated=true`; tepat 1 `FULFILLMENT` |
| `QA-TC05` | Payment Capture vs Order Cancellation (`20 iterasi`) | **PASS** | Final state selalu legal (`PAID` atau `CANCELLED`); tepat 1 movement |
| `QA-TC06` | Durable Remote Cancellation Failure | **PASS** | `requiresReconciliation=true` & `reconciliationReason` tersimpan di PostgreSQL |
| `QA-TC07` | Recovery After Backend Restart (`freshPrisma` instance) | **PASS** | Instance baru dengan pool koneksi baru memulihkan via `syncPaymentStatus` |
| `QA-TC08` | Transaction Atomicity & Rollback | **PASS** | Gagal stok me-rollback `PaymentWebhookEvent`, `Order`, dan `Payment` |
| `QA-TC09` | Concurrent Reconciliation (`3` parallel `syncPaymentStatus`) | **PASS** | Idempotent; hanya 1 `FULFILLMENT` |
| `QA-TC10` | Invalid Amount & Currency (5 sub-kasus) | **PASS** | Underpayment, overpayment, currency mismatch, missing amount/currency → `RECONCILIATION_REQUIRED` |
| `QA-TC11` | Unknown Remote Status | **PASS** | Tetap `PENDING`, tidak melepaskan stok, lalu sukses `PAID` saat status pulih |
| `QA-TC12` | Independent PostgreSQL Inventory Consistency Audit | **PASS** | `0` stok negatif, `0` duplikat `RELEASE`/`FULFILLMENT`, rumus stok tepat |

---

## 6. Concurrency Testing Methodology

- **Koneksi Independen:** `PrismaService` menggunakan `@prisma/adapter-pg` (`pg.Pool`) sehingga operasi paralel (`Promise.all` / `Promise.allSettled`) berjalan pada koneksi PostgreSQL terpisah dan benar-benar bersaing memperebutkan row lock `SELECT ... FROM "Order" ... FOR UPDATE`.
- **Penonaktifan Redis Advisory Lock pada Test:** `noRedis` (`status: 'wait'`) digunakan sengaja agar proteksi **PostgreSQL row-level locking dan unique constraints** teruji langsung tanpa bergantung pada Redis.
- **Isolasi Iterasi:** Setiap iterasi membuat `orderId` dan `orderNumber` baru yang unik.

---

## 7. Concurrency Iteration Results

| Skenario Konkurensi | Jumlah Iterasi | Deadlock / Timeout | Anomali State / Duplikasi | Status |
| --- | :---: | :---: | :---: | :---: |
| `QA-TC01` Concurrent Session Creation | 20 | 0 | 0 | **PASS** |
| `QA-TC03` Concurrent Order Cancellation | 20 | 0 | 0 | **PASS** |
| `QA-TC04` Concurrent Payment Capture | 20 | 0 | 0 | **PASS** |
| `QA-TC05` Capture vs Cancellation Race | 20 | 0 | 0 | **PASS** |
| **Total Iterasi Konkurensi** | **80** | **0** | **0** | **100% PASS** |

---

## 8. Transaction Atomicity Verification

Pada `QA-TC08`, `reservedQuantity` dipaksa menjadi `0` sebelum `applyNormalizedEvent(PAID)` dijalankan. `consumeReservedStockAtomic` melempar `ConflictException`, memicu rollback penuh transaksi PostgreSQL: `PaymentWebhookEvent` (`QA:ROLLBACK:1`) tidak tersimpan (`null`), `Order` tetap `PENDING_PAYMENT`, dan `Payment` tetap `PENDING`.

---

## 9. Recovery After Restart Verification

Pada `QA-TC06` + `QA-TC07`, setelah `cancelOrder` mengalami kegagalan remote cancellation, instance `PrismaService` dan `PaymentsService` lama dilepas, lalu instance **baru** (`freshPrisma` + `createServiceStack`) dihubungkan kembali ke PostgreSQL. `syncPaymentStatus` berhasil membaca `requiresReconciliation=true` dari PostgreSQL, mengulang `cancelSession`, dan membersihkan flag setelah remote mengonfirmasi `CANCELLED`. *(Catatan: pemulihan terjadi saat `syncPaymentStatus` dipanggil, belum ada background scheduler otomatis).*

---

## 10. Inventory Consistency Audit

Query SQL independen pada `QA-TC12` memverifikasi pada `wardrobe_sense_e2_qa_test`:
- `inventoryQuantity >= 0` dan `reservedQuantity >= 0`.
- `GROUP BY "orderId", "variantId" HAVING COUNT(*) > 1` untuk `RELEASE` = **0 baris** dan `FULFILLMENT` = **0 baris**.
- Persamaan stok terpenuhi tepat: `initialInventoryQty - SUM(FULFILLMENT) == variant.inventoryQuantity` dan `SUM(RESERVATION) - SUM(FULFILLMENT) - SUM(RELEASE) == variant.reservedQuantity`.
- Seluruh order `PAID` memiliki `FULFILLMENT`, dan 0 order `CANCELLED` memiliki `FULFILLMENT`.

---

## 11. Xendit API Contract Verification

Verifikasi berdasarkan dokumentasi resmi Xendit Payment Sessions API (`https://docs.xendit.co`):

| Aspek Kontrak | Implementasi Proyek | Kesesuaian Dokumentasi Resmi Xendit | Status |
| --- | --- | --- | :---: |
| Create Session | `POST /sessions` (`session_type: 'PAY'`, `mode: 'PAYMENT_LINK'`, `reference_id`) | Sesuai (`POST /sessions`) | **VERIFIED** |
| Idempotency Header | `Idempotency-Key` pada `POST /sessions` & `POST /sessions/{id}/cancel` | Didukung untuk mutasi API Xendit | **VERIFIED** |
| Get Session Status | `GET /sessions/{payment_session_id}` | Sesuai (`GET /sessions/{payment_session_id}`) | **VERIFIED** |
| Cancel Session | `POST /sessions/{payment_session_id}/cancel` | Sesuai (`CANCELED`) | **VERIFIED** |
| Amount, Currency & Status Mapping | `amount`, `currency`, `ACTIVE/COMPLETED/SUCCEEDED/EXPIRED/CANCELED` | Sesuai struktur respons `GET /sessions/{id}` | **VERIFIED** |
| Payment Request Enrichment | `GET /v3/payment_requests/{id}` (`api-version: 2024-11-11`) | Sesuai Payment API v3 (teruji E1) | **VERIFIED** |
| **Session Lookup by Reference (`findSessionByReference`)** | `GET /sessions?reference_id=...` | **Tidak terdokumentasi di Xendit Payment Sessions API** (Xendit hanya mendokumentasikan `GET /sessions/{payment_session_id}`) | **UNVERIFIED / CONTRACT GAP** |

---

## 12. Regression Test Results

| Pemeriksaan | Hasil Aktual |
| --- | --- |
| `npx prisma validate` | **PASS** (`schema.prisma is valid`) |
| `npx tsc -p tsconfig.build.json --noEmit` | **PASS** (`0` errors) |
| `npm run lint` (`oxlint --type-aware src/ test/`) | **PASS** (`0` errors; 12 pre-existing warnings di spec lama) |
| `npm run build` | **PASS** (`0` errors) |
| Backend Unit Tests (`npm test`) | **PASS** (**38/38 suites, 177/177 tests**) |
| Real PostgreSQL Integration (`e2-real-db-qa.integration.ts`) | **PASS** (**1/1 suite, 11/11 test blocks, 80 concurrency iterations**) |
| Flutter Static Analysis (`flutter analyze --no-pub`) | **PASS** (`No issues found!`) |
| Flutter Full Regression (`flutter test --no-pub`) | **PASS** (**158/158 tests passed**) |

---

## 13. Identified Bugs and Remaining Risks

1. **[BUG/LIMITATION — Medium] `XenditPaymentProviderService.findSessionByReference` memakai endpoint tidak terdokumentasi (`GET /sessions?reference_id=...`):**
   - **Root Cause:** Dokumentasi Xendit Payment Sessions API hanya menyediakan `GET /sessions/{payment_session_id}` dan menyarankan penyimpanan mapping `reference_id -> payment_session_id` di sisi merchant atau memakai `Idempotency-Key` pada `POST /sessions`.
   - **Dampak:** Karena `findSessionByReference` menangkap error dan mengembalikan `null`, tidak terjadi crash; namun recovery pada `XENDIT` saat timeout pasca-`createSession` belum dapat menemukan `payment_session_id` lewat `GET /sessions?reference_id=...` dan harus mengandalkan re-submit `POST /sessions` dengan `Idempotency-Key` yang sama.
   - **Rekomendasi Perbaikan (Menunggu Persetujuan):** Pada retry untuk `orphanedIntent` / ambiguous timeout di `XenditPaymentProviderService`, gunakan `POST /sessions` dengan `Idempotency-Key` yang identik (atau hapus query `GET /sessions?reference_id=...` yang tidak didukung).
2. **Remaining Risks:** Live external Xendit webhook (`ngrok`/TLS) dan Android payment deep-link belum diuji (cakupan Phase E3).

---

## 14. Modified and Created Files

| File | Aksi | Keterangan |
| --- | --- | --- |
| `backend/test/e2-real-db-qa.integration.ts` | Created | Real PostgreSQL integration & 80-iteration concurrency QA suite (`QA-TC01`–`QA-TC12`) |
| `docs/PHASE_E2_1_REAL_DATABASE_QA_REPORT.md` | Created | Laporan verifikasi Phase E2.1 QA |

*(Zero production source files, zero schema/migration files, zero `.env` files modified.)*

---

## 15. Database Main Environment Impact

**Tidak ada dampak sama sekali.** Database utama `wardrobe_sense` tetap utuh (`Order = 13`, `Payment = 8`, `InventoryMovement = 22`) sebelum dan sesudah pengujian. Database test `wardrobe_sense_e2_qa_test` telah dihapus kembali dengan bersih (`DROP DATABASE`).

---

## 16. Definition of Done Checklist

| Kriteria | Status | Bukti |
| --- | :---: | --- |
| Real PostgreSQL integration tests berhasil | **VERIFIED** | `11/11` test blocks lulus di `wardrobe_sense_e2_qa_test` |
| Concurrent payment creation tidak duplikasi | **VERIFIED** | `QA-TC01` (`20/20` iterasi) |
| Concurrent cancellation tidak duplicate release | **VERIFIED** | `QA-TC03` (`20/20` iterasi) |
| Concurrent capture tidak duplicate fulfillment | **VERIFIED** | `QA-TC04` (`20/20` iterasi) |
| Transaction atomicity & rollback terverifikasi | **VERIFIED** | `QA-TC08` |
| Recovery state tetap tersedia pasca restart | **VERIFIED** | `QA-TC06` + `QA-TC07` |
| Inventory consistency audit lulus | **VERIFIED** | `QA-TC12` |
| Xendit API contract diperiksa | **PARTIAL** | `POST/GET/cancel` cocok; `GET /sessions?reference_id=...` tidak terdokumentasi |
| Seluruh existing regression tests tetap lulus | **VERIFIED** | Backend `177/177`, Flutter `158/158` |
| Database utama tidak berubah | **VERIFIED** | `13|8|22` sebelum & sesudah |

---

## 17. Updated Phase 8 Progress

Sesuai aturan penilaian audit, karena external live webhook, Android payment flow, refund, logistics, serta penyesuaian `findSessionByReference` masih belum selesai, **progress Phase 8 dipertahankan pada `72%` `[PARTIAL]`**.

---

## 18. Updated Overall Roadmap Progress

**Overall Project Progress (Phase 0–12) dipertahankan pada baseline `76,1%` (`~76%`)** sesuai aturan penilaian.

---

## 19. GO / NO-GO Recommendation for Phase E3

**Keputusan: `GO` (Conditional GO) untuk melanjutkan ke Phase E3 — External Xendit Webhook.**

- **Alasan `GO`:** Integritas database PostgreSQL nyata, *row-level locking*, *atomicity/rollback*, pencegahan duplikasi *inventory movement*, *durable cancellation*, dan validasi nominal/mata uang telah **terbukti 100% lulus** pada 80 iterasi konkurensi tanpa anomali.
- **Syarat / Catatan untuk Awal E3:** Sebelum atau bersamaan dengan uji Xendit live pada E3, disarankan untuk meminta persetujuan perbaikan `findSessionByReference` agar tidak mengandalkan `GET /sessions?reference_id=...` yang tidak terdokumentasi di Xendit API.
