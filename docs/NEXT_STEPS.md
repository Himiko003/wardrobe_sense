# NEXT STEPS — CHECKPOINT PENGEMBANGAN DI LAPTOP

Dokumen ini mencatat seluruh pekerjaan lanjutan yang **sengaja ditunda** pada checkpoint Phase R4 agar dapat dilanjutkan secara terstruktur setelah berpindah ke laptop.

---

## Daftar Pekerjaan Tertunda (Diurutkan Berdasarkan Prioritas)

### Prioritas Tinggi (Phase E2 — Payment Hardening & Webhook Integration)

1. **External Xendit Webhook Menggunakan `ngrok` (Setelah Persetujuan User)**
   - **Deskripsi:** Mengaktifkan reverse proxy / tunnel HTTPS sementara (seperti `ngrok`) untuk mengarahkan webhook Xendit ke endpoint `POST /api/v1/payments/webhooks/xendit`, serta memverifikasi validasi `x-callback-token`.
   - **Dependensi:** Backend + Xendit Test Mode credentials di laptop.
   - **Kondisi Terakhir:** Belum dijalankan. Selama E1–R4, sinkronisasi pembayaran menggunakan polling & manual sync (`POST /api/v1/payments/:id/sync`).

2. **Durable Remote Payment Session Cancellation**
   - **Deskripsi:** Ketika user membatalkan order `PENDING_PAYMENT`, pastikan pembatalan session di sisi Xendit ditangani secara tahan-gagal (*idempotent retry / outbox / audit warning*) apabila request remote ke Xendit timeout atau gagal sementara.
   - **Dependensi:** `OrdersService.cancelOrder` & `XenditPaymentProviderService`.
   - **Kondisi Terakhir:** Saat ini cancel order sudah berjalan dengan best-effort remote cancellation (terlihat pada unit test log `OrdersService`).

3. **Penanganan Remote Session yang Gagal Disimpan ke Database**
   - **Deskripsi:** Menangani skenario *ambiguous remote creation* di mana session berhasil dibuat di Xendit tetapi penyimpanan record `Payment` di PostgreSQL gagal (misalnya dengan idempotency key / reconciliation lookup sebelum membuat session baru).
   - **Dependensi:** `PaymentsService` + `XenditPaymentProviderService`.
   - **Kondisi Terakhir:** Baru dianalisis pada laporan E1, belum diimplementasikan penuh.

4. **Payment Expiration & Reconciliation Workflow**
   - **Deskripsi:** Menambahkan job/sweep berkala atau fallback sinkronisasi otomatis untuk order yang melewati batas `paymentExpiresAt`, serta menyelesaikan alur operasional untuk pembayaran berstatus `requiresReconciliation = true` (contoh kasus UAT `WS-20261206-INAL`: pembayaran masuk setelah order dibatalkan).
   - **Dependensi:** PostgreSQL, Redis/scheduler, `PaymentLifecycleService`.
   - **Kondisi Terakhir:** Flag `requiresReconciliation` dan UI warning badge sudah berfungsi dan teruji; workflow penyelesaian/refund admin belum dibangun.

5. **Verifikasi Captured Amount**
   - **Deskripsi:** Memperketat verifikasi bahwa `capturedAmount` / nominal yang dibayar di gateway Xendit selalu sama persis dengan `Order.totalAmount` sebelum status diubah menjadi `PAID` dan inventory di-fulfill.
   - **Dependensi:** `XenditWebhookMapper` & `PaymentLifecycleService`.
   - **Kondisi Terakhir:** Sudah tercatat untuk diperketat pada Phase E2.

6. **Penyelesaian Reconciliation dan Refund Workflow**
   - **Deskripsi:** Menyediakan alur/endpoint penyelesaian reconciliation dan refund (baik manual maupun terintegrasi ke Xendit refund API Test Mode) untuk order yang mengalami late payment setelah pembatalan/kedaluwarsa.
   - **Dependensi:** Item #4 & #5 di atas.
   - **Kondisi Terakhir:** Belum dimulai.

7. **Android Payment Integration Testing**
   - **Deskripsi:** Menguji seluruh alur checkout dan Xendit hosted checkout di Android Emulator / perangkat fisik (Chrome Custom Tabs / external browser return / app lifecycle resume sync).
   - **Dependensi:** Android Studio / Emulator + `PAYMENT_PROVIDER=XENDIT` + `ngrok` (bila menguji webhook).
   - **Kondisi Terakhir:** Belum dilakukan di perangkat Android fisik/emulator (pengujian E1 baru selesai di Flutter Web).

---

### Prioritas Menengah (Verifikasi Teknis & Kebersihan Data)

8. **Verifikasi IndexedDB Secara Langsung pada Browser**
   - **Deskripsi:** Menjalankan pemeriksaan browser non-sandbox (DevTools Application -> IndexedDB atau Playwright `page.evaluate(() => indexedDB.databases())`) untuk mengonfirmasi secara langsung nama database lokal Drift Web yang terbentuk serta operasi baca/tulis cache lokal.
   - **Dependensi:** Flutter Web `:54321` + `drift_worker.js` + `sqlite3.wasm` (sudah terpasang di Phase R4).
   - **Kondisi Terakhir:** `drift_worker.js` dan `sqlite3.wasm` sudah menyajikan HTTP 200 dengan 0 console error; inspeksi DOM/IndexedDB langsung tertunda karena batasan worker sandbox pada tool browser QA.

9. **Pembersihan Test Data Secara Aman**
   - **Deskripsi:** Mengarsipkan atau membersihkan data uji disposable (seperti user `smoke.r4.20261207.0309@wardrobesense.com` dan order cancel uji coba) tanpa menyentuh akun/data utama maupun histori UAT jika ingin memulai dataset bersih sebelum demo akhir.
   - **Dependensi:** Database backup sudah tersimpan aman.
   - **Kondisi Terakhir:** Order smoke test `WS-20261206-JCFS` sudah berstatus `CANCELLED` dengan stok dilepas sepenuhnya.

10. **Full-Repository TypeScript Typecheck & Cleanup Lint Warnings**
    - **Deskripsi:** Memeriksa `tsconfig.json` penuh (termasuk `test/` dan `scripts/`) serta membersihkan 12 warning `typescript(unbound-method)` pada file `*.spec.ts` di backend.
    - **Dependensi:** `backend/`.
    - **Kondisi Terakhir:** `npx tsc -p tsconfig.build.json --noEmit` lulus dengan 0 error; `npm run lint` 0 error (12 warning spec).

---

### Prioritas Akhir (Finalisasi Kelompok)

11. **Final Security Review**
    - **Deskripsi:** Audit akhir seluruh endpoint otorisasi, rate limiting, secret handling, CORS, dan webhook verification sebelum demo/deployment.
    - **Dependensi:** Semua implementasi Phase E2 selesai.
    - **Kondisi Terakhir:** Audit pra-push R4 untuk secrets & `.gitignore` sudah bersih.

12. **Handover kepada Anggota Kelompok**
    - **Deskripsi:** Sinkronisasi final branch `feature/wardrobe-redesign` / PR ke `master` di `Chrizzy-Slatt/wardrobe_sense` beserta walkthrough dokumen `PROJECT_HANDOVER.md` dan `LAPTOP_SETUP_GUIDE.md`.
    - **Dependensi:** Seluruh item di atas selesai diverifikasi.
    - **Kondisi Terakhir:** Menunggu penyelesaian di laptop.
