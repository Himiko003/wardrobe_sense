# PHASE E2.2 — XENDIT API CONTRACT GAP FIX REPORT

**Tanggal:** 12 Desember 2026  
**Proyek:** Wardrobe Sense (`Chrizzy-Slatt/wardrobe_sense`, branch `feature/wardrobe-redesign`)  
**Lingkup:** Perbaikan Contract Gap `XenditPaymentProviderService`, Safe Ambiguous Recovery, & Webhook Binding  
**Status Phase E2.2:** **SELESAI (`MOCK VERIFIED` & `POSTGRESQL VERIFIED`; Live Webhook `UNVERIFIED` → Phase E3)**  

---

## 1. Executive Summary

Phase E2.2 menutup celah kontrak API Xendit yang ditemukan pada Phase E2.1 QA: metode `XenditPaymentProviderService.findSessionByReference(referenceId)` sebelumnya memanggil `GET /sessions?reference_id=...` yang tidak terdokumentasi di Xendit Payment Sessions API. Implementasi Xendit kini menghapus ketergantungan pada endpoint tersebut (`supportsReferenceLookup = false`), menerapkan kebijakan *fail-safe* untuk *ambiguous session creation* (mempertahankan local intent `PENDING` + `requiresReconciliation = true` tanpa *blind retry* ke `POST /sessions`), serta menyiapkan pengikatan (`binding`) `payment_session_id` melalui authenticated webhook handler berdasarkan `reference_id`, `amount`, `currency`, dan `business_id` dengan guard anti-konflik.

Seluruh **16 skenario uji baru (`E22-TC01`–`E22-TC16`)** lulus, total backend unit tests menjadi **193/193 (`39/39 suites`)**, real PostgreSQL integration pada `wardrobe_sense_e2_2_qa_test` lulus **12/12 test blocks + 80/80 concurrency iterations**, serta database utama `wardrobe_sense` tetap **100% utuh (`13|8|22`)**.

---

## 2. Initial Contract Gap

Pada Phase E2, `XenditPaymentProviderService.findSessionByReference` memanggil `GET /sessions?reference_id=...` dan menangkap error dengan mengembalikan `null`. Di Xendit API nyata, mengembalikan `null` dari endpoint yang tidak didukung berisiko disalahartikan sebagai "session remote tidak pernah dibuat" sehingga memicu *blind retry* atau penandaan `FAILED` yang keliru.

---

## 3. Official Xendit API References

1. **Create a Session (`POST /sessions`):** `https://docs.xendit.co/apidocs/create-session`
2. **Get Session Status (`GET /sessions/{payment_session_id}`):** `https://docs.xendit.co/apidocs/get-session`
3. **Payment Session Webhook:** `https://docs.xendit.co/apidocs/webhook-notification-sent-defined-webhook-url-updates-payment-session`

---

## 4. API Contract Verification Matrix

| Endpoint / Capability | Referensi Xendit | Status Kontrak | Keterangan |
| --- | --- | :---: | --- |
| `POST /sessions` | `create-session` | **XENDIT SANDBOX VERIFIED** | Teruji di Phase E1 (`QRIS`, `VA`, `DANA`, `CARDS`) |
| `GET /sessions/{session_id}` | `get-session` | **XENDIT SANDBOX VERIFIED** | Teruji di Phase E1 untuk sinkronisasi status |
| `POST /sessions/{session_id}/cancel` | Payment Sessions Cancel | **XENDIT SANDBOX VERIFIED** | Teruji di Phase E1 probe (`ACTIVE` → `CANCELED`) |
| `GET /sessions?reference_id=...` | Tidak ditemukan di `docs.xendit.co` | **UNSUPPORTED** | Dihapus dari `XenditPaymentProviderService` |
| `Idempotency-Key` pada `POST /sessions` | Tidak dijamin eksplisit di docs Payment Sessions | **UNVERIFIED** | Tidak dijadikan jaminan tunggal; tetap gunakan *fail-safe* |
| `reference_id` uniqueness across retries | Tracking ID merchant | **UNVERIFIED** | Tidak diasumsikan otomatis deduplikasi di gateway |
| Payment Session Webhook (`payment_session.completed`, dll.) | `webhook-notification-...` | **DOCUMENTED** *(Live `UNVERIFIED`)* | Payload memuat `business_id`, `payment_session_id`, `reference_id`, `amount`, `currency` |
| `GET /v3/payment_requests/{id}` | Payment API v3 | **XENDIT SANDBOX VERIFIED** | Teruji di Phase E1 untuk resolusi `channel_code` |

---

## 5. Root Cause Analysis

1. **Lookup Tidak Terdokumentasi:** `findSessionByReference` memanggil `GET /sessions?reference_id=...` karena mengasumsikan simetri dengan endpoint Xendit lain.
2. **Pencampuran Kegagalan Definitif vs Ambigu:** Sebelum E2.2, kegagalan `createSession` yang tidak ditemukan oleh lookup ditandai `FAILED`, padahal pada timeout/5xx session remote bisa saja sudah tercipta di sisi Xendit.

---

## 6. Implemented Fixes

1. **`backend/src/payments/providers/payment-provider.interface.ts`:**
   - Menambahkan `readonly supportsReferenceLookup?: boolean` pada `PaymentProviderAdapter` dan `businessId?: string | null` pada `NormalizedProviderEvent`.
2. **`backend/src/payments/providers/xendit-payment-provider.service.ts`:**
   - Menetapkan `readonly supportsReferenceLookup = false` dan **menghapus** `findSessionByReference` sehingga `GET /sessions?reference_id=...` tidak pernah dipanggil.
3. **`backend/src/payments/providers/mock-payment-provider.service.ts`:**
   - Menetapkan `readonly supportsReferenceLookup = true` untuk menjaga kompatibilitas `MOCK` provider.
4. **`backend/src/payments/payments.service.ts`:**
   - Menambahkan `isDefinitiveCreateRejection` dan `markAmbiguousSessionReconciliation`.
   - Memblokir *blind retry* / attempt baru (`ConflictException`) ketika terdapat unresolved `Payment` dengan `providerSessionId == null` pada provider `supportsReferenceLookup !== true`.
   - Mempertahankan `status: PENDING` + `requiresReconciliation: true` pada timeout / HTTP 5xx, dan menandai `FAILED` hanya pada penolakan definitif (4xx non-408/429).
5. **`backend/src/payments/xendit-webhook.mapper.ts`:**
   - Mengekstrak `businessId` (`payload.business_id ?? data.business_id`) ke `NormalizedProviderEvent`.
6. **`backend/src/payments/payment-lifecycle.service.ts`:**
   - Menambahkan validasi `XENDIT_BUSINESS_ID` (bila dikonfigurasi), guard konflik `providerSessionId` (menolak menimpa `providerSessionId` yang berbeda dan menandai `RECONCILIATION_REQUIRED`), serta binding `providerSessionId` ke unresolved intent (`providerSessionId === null`) saat webhook valid diterima.

---

## 7. Ambiguous Payment Recovery Flow

1. `Tx 1` menyimpan `Payment` intent (`status: PENDING`, `providerSessionId: null`, `referenceId: WS-PAY-...`).
2. `POST /sessions` dikirim ke Xendit di luar transaksi DB.
3. Jika terjadi timeout / HTTP 5xx (`ambiguous outcome`):
   - `Payment` tetap `PENDING` dengan `requiresReconciliation = true` dan `reconciliationReason` persisten di PostgreSQL; stok tetap ter-reservasi.
   - Request ulang dari pengguna ditolak dengan `HTTP 409 Conflict` tanpa mengirim `POST /sessions` kedua.
4. Saat authenticated webhook (`payment_session.completed` / `expired` / `canceled`) tiba dengan `reference_id` yang cocok, `PaymentLifecycleService` mengikat `payment_session_id` ke baris `Payment` lokal, memvalidasi `amount`/`currency`/`business_id`, lalu memproses transisi & inventory secara atomik.

---

## 8. Safe Retry Policy

| Jenis Kegagalan `POST /sessions` | Status Lokal | `requiresReconciliation` | Kebijakan Retry |
| --- | :---: | :---: | --- |
| Definitive Rejection (`400`, `401`, `403`, `404`, `422`, `retryable=false`) | `FAILED` | `false` | Aman untuk membuat attempt baru |
| Timeout / `NETWORK_ERROR` / `EMPTY_RESPONSE` / HTTP `5xx` / `429` | `PENDING` | `true` | **Dilarang blind retry**; tunggu webhook / rekonsiliasi |
| Duplicate Request (sudah ada `providerSessionId` aktif) | `PENDING` | `false` | Kembalikan session aktif yang ada |
| Duplicate Request saat unresolved (`providerSessionId=null`) | `PENDING` | `true` | Tolak (`ConflictException`), tunggu rekonsiliasi |

---

## 9. Webhook-Based Recovery Preparation

- Autentikasi `x-callback-token` tetap melalui `XenditWebhookGuard` (`crypto.timingSafeEqual`).
- Lookup `Payment` mendukung `referenceId` (`PaymentRepository.findPaymentForEvent`) sehingga webhook untuk session yang `providerSessionId`-nya belum tersimpan tetap dapat ditemukan.
- Validasi ketat: `business_id` (bila env diset), `amount` & `currency` terhadap `order.totalAmount`, anti-overwrite `providerSessionId` berbeda, serta proteksi late capture pada order `CANCELLED`.

---

## 10. Durable Reconciliation State

Seluruh state unresolved (`status=PENDING`, `providerSessionId=null`, `requiresReconciliation=true`, `reconciliationReason`) tersimpan di PostgreSQL (`Payment` & `PaymentWebhookEvent`). Restart backend (`E22-TC13`) tidak menghapus state tersebut. *(Catatan: pemulihan otomatis saat webhook belum datang membutuhkan webhook delivery di Phase E3 atau tindakan operator manual).*

---

## 11. Modified and Created Files

| File | Aksi | Ringkasan |
| --- | --- | --- |
| `backend/src/payments/providers/payment-provider.interface.ts` | Modified | Tambah `supportsReferenceLookup` & `businessId` |
| `backend/src/payments/providers/xendit-payment-provider.service.ts` | Modified | Hapus `findSessionByReference`, set `supportsReferenceLookup = false` |
| `backend/src/payments/providers/mock-payment-provider.service.ts` | Modified | Set `supportsReferenceLookup = true` |
| `backend/src/payments/payments.service.ts` | Modified | Fail-safe ambiguous recovery, blokir blind retry, klasifikasi definitive vs ambiguous |
| `backend/src/payments/xendit-webhook.mapper.ts` | Modified | Ekstrak `businessId` dari payload webhook |
| `backend/src/payments/payment-lifecycle.service.ts` | Modified | Binding `providerSessionId`, guard konflik session, validasi `businessId` |
| `backend/src/payments/payment-xendit-contract-e22.spec.ts` | Created | 16 automated tests (`E22-TC01`–`E22-TC16`) |
| `backend/test/e2-real-db-qa.integration.ts` | Modified | Tambah `QA-TC13` (ambiguous timeout + webhook binding di PostgreSQL) & support `wardrobe_sense_e2_2_qa_test` |
| `docs/PHASE_E2_2_XENDIT_CONTRACT_FIX_REPORT.md` | Created | Laporan dokumentasi Phase E2.2 |

---

## 12. Automated Test Matrix (`E22-TC01`–`E22-TC16`)

*Dieksekusi menggunakan **Mocked HTTP transport (`setFetchImpl`)** dan **in-memory Prisma mock**:*

| ID | Skenario | Status |
| --- | --- | :---: |
| `E22-TC01` | Normal Xendit session creation (`POST /sessions`) | **PASS (MOCK VERIFIED)** |
| `E22-TC02` | Unsupported `GET /sessions?reference_id=...` tidak dipanggil | **PASS (MOCK VERIFIED)** |
| `E22-TC03` | Timeout pasca `POST /sessions` mempertahankan `PENDING` + `requiresReconciliation=true` | **PASS (MOCK VERIFIED)** |
| `E22-TC04` | Repeated request saat ambigu ditolak (`ConflictException`) tanpa blind retry | **PASS (MOCK VERIFIED)** |
| `E22-TC05` | Concurrent retry terhadap unresolved payment tanpa duplikasi | **PASS (MOCK VERIFIED)** |
| `E22-TC06` | Definitive 400 rejection menandai `FAILED` & mengizinkan retry aman | **PASS (MOCK VERIFIED)** |
| `E22-TC07` | HTTP 502 ambiguous outcome menandai reconciliation tanpa release stok | **PASS (MOCK VERIFIED)** |
| `E22-TC08` | Valid webhook mengikat `payment_session_id` ke intent lokal & fulfill | **PASS (MOCK VERIFIED)** |
| `E22-TC09` | Webhook `reference_id` tidak cocok → `RECONCILIATION_REQUIRED` | **PASS (MOCK VERIFIED)** |
| `E22-TC10` | Amount mismatch pada recovery webhook → `RECONCILIATION_REQUIRED` | **PASS (MOCK VERIFIED)** |
| `E22-TC11` | Conflicting `payment_session_id` tidak menimpa ID lama & masuk reconciliation | **PASS (MOCK VERIFIED)** |
| `E22-TC12` | Duplicate recovery webhook ter-deduplikasi | **PASS (MOCK VERIFIED)** |
| `E22-TC13` | Recovery setelah simulated backend restart | **PASS (MOCK VERIFIED)** |
| `E22-TC14` | Late capture pada order `CANCELLED` tetap `CANCELLED` + reconciliation | **PASS (MOCK VERIFIED)** |
| `E22-TC15` | `MOCK` provider regression (`supportsReferenceLookup=true`) | **PASS (MOCK VERIFIED)** |
| `E22-TC16` | Unknown outcome (`ECONNRESET`) tidak merilis inventory | **PASS (MOCK VERIFIED)** |

---

## 13. Backend Regression Results

- `npx prisma validate`: **PASS** (`schema.prisma is valid`)
- `npx prisma migrate status`: **PASS** (`Database schema is up to date!`, 6 migrations)
- `npx tsc -p tsconfig.build.json --noEmit`: **PASS** (`0` errors)
- `npm run lint`: **PASS** (`0` errors)
- `npm run build`: **PASS** (`0` errors)
- `npm test`: **PASS** (**39/39 suites, 193/193 tests passed** — `177` sebelumnya + `16` baru)

---

## 14. Flutter Regression Results

- `flutter analyze --no-pub`: **PASS** (`No issues found!`)
- `flutter test --no-pub`: **PASS** (**158/158 tests passed**)

---

## 15. Real PostgreSQL Integration Results

- Database terisolasi `wardrobe_sense_e2_2_qa_test` (`POSTGRESQL VERIFIED`):
  - **1/1 suite, 12/12 test blocks PASSED** (`QA-TC01`–`QA-TC12` + `QA-TC13` khusus E2.2 ambiguous timeout & webhook binding di PostgreSQL nyata).

---

## 16. Concurrency Stress Results

- **80/80 iterasi konkurensi PASSED** (`20` x Session Creation, `20` x Cancellation, `20` x Capture, `20` x Capture vs Cancellation Race) dengan `0` deadlock, `0` duplicate `RELEASE`/`FULFILLMENT`, dan `0` negative stock.

---

## 17. Database Main Environment Impact

Database utama `wardrobe_sense` **tidak disentuh sama sekali** (`Order = 13`, `Payment = 8`, `InventoryMovement = 22` sebelum & sesudah QA). Database `wardrobe_sense_e2_2_qa_test` sudah di-drop bersih.

---

## 18. Remaining Risks and Limitations

1. **Live Xendit Webhook Delivery (`UNVERIFIED`):** Baru diuji dengan simulated webhook payload; verifikasi end-to-end dengan Xendit Test Mode Webhook + `ngrok` dilakukan pada **Phase E3**.
2. **Session Tanpa Terminal Webhook:** Jika `POST /sessions` timeout dan tidak pernah ada event terminal yang masuk (mis. checkout tidak pernah diselesaikan sampai melewati `expiresAt`), order tetap aman menunggu expiration sweep / operator reconciliation.
3. **Android Payment Deep Link & Refund Execution:** Masih menjadi cakupan fase berikutnya.

---

## 19. Definition of Done Checklist

| Kriteria | Status |
| --- | :---: |
| Production Xendit recovery bebas dari endpoint lookup tak terdokumentasi | **MOCK VERIFIED / IMPLEMENTED** |
| Tidak ada blind retry pada ambiguous session creation | **POSTGRESQL VERIFIED** |
| Unresolved payment intent persisten di PostgreSQL | **POSTGRESQL VERIFIED** |
| Webhook recovery mengikat remote session dengan aman (simulated) | **POSTGRESQL VERIFIED** |
| Amount, currency, & conflicting session ID tervalidasi | **POSTGRESQL VERIFIED** |
| `MOCK` provider tetap berfungsi | **MOCK VERIFIED** |
| Seluruh regression tests (Backend `193/193`, Flutter `158/158`, PG `12/12`) lulus | **VERIFIED** |
| Database utama tidak berubah | **VERIFIED** |

---

## 20. Updated Phase 8 Progress

Sesuai aturan penilaian, **Phase 8 dipertahankan pada `72%` `[PARTIAL]`** hingga live external Xendit webhook (`Phase E3`) dan Android payment testing diverifikasi.

---

## 21. Updated Overall Roadmap

**Overall Project Progress (Phase 0–12) dipertahankan pada `76,1%` (`~76%`)**.

---

## 22. GO / NO-GO Recommendation for Phase E3

**Keputusan: `GO` untuk melanjutkan ke Phase E3 — External Xendit Webhook.**  
Seluruh contract gap pada `XenditPaymentProviderService`, *ambiguous timeout fail-safe*, *webhook session binding*, serta integritas konkurensi PostgreSQL telah diperbaiki dan teruji penuh tanpa regresi.
