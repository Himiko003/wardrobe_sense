# PROJECT HANDOVER — WARDROBE SENSE

**Tanggal Checkpoint:** 2026-12-07  
**Status:** Stabil (Pasca Phase A–E1, Anti-Slop R1–R3, dan Technical Stabilization R4)  
**Target Mode Pembayaran Saat Ini:** `PAYMENT_PROVIDER=MOCK` (Aman untuk pengembangan lokal tanpa tunnel publik)  

---

## 1. Gambaran Umum Wardrobe Sense

**Wardrobe Sense** adalah aplikasi mobile dan web berbasis kecerdasan buatan yang membantu pengguna mendigitalisasi isi lemari pakaian (*digital wardrobe*), memperoleh rekomendasi padu-padan harian (*AI Personal Stylist*) yang disesuaikan dengan cuaca serta konteks acara, menganalisis celah lemari (*wardrobe gaps*), dan berbelanja katalog produk yang paling serasi dengan pakaian yang sudah dimiliki melalui alur e-commerce terintegrasi.

---

## 2. Arsitektur Aplikasi

```text
+-----------------------------------+       REST JSON (/api/v1/*)       +-----------------------------------+
|      Flutter Client (Mobile/Web)  | <-------------------------------> |    NestJS 11 + Fastify Backend    |
|  - Riverpod + GoRouter            |   JWT Bearer + Refresh Rotation   |  - Auth, Wardrobe, Stylist, Shop  |
|  - Light Sage Design System       |                                   |  - Cart, Checkout, Orders         |
|  - Drift SQLite (Native + WASM)   |                                   |  - Payments (MOCK / XENDIT)       |
+-----------------------------------+                                   +-----------------+-----------------+
                                                                                          |
                                                          +-------------------------------+-------------------------------+
                                                          |                               |                               |
                                                          v                               v                               v
                                            +---------------------------+   +---------------------------+   +---------------------------+
                                            |   PostgreSQL 18 (Prisma)  |   |     Redis 8 (Cache/Queue) |   | Eksternal (Opt/Env):      |
                                            |   Port 127.0.0.1:5433     |   |     Port 127.0.0.1:6379   |   | - Xendit Test Mode API    |
                                            +---------------------------+   +---------------------------+   | - Google Gemini API       |
                                                                                                            +---------------------------+
```

- **Backend (`backend/`):** Menggunakan NestJS dengan `FastifyAdapter` (`src/main.ts`), global prefix `/api/v1`, Prisma ORM ke PostgreSQL, serta Redis untuk caching/session support.
- **Frontend (`mobile/`):** Menggunakan Flutter (mendukung Web & Android), Riverpod (`flutter_riverpod`), `go_router` dengan adaptive shell (NavigationRail di desktop `>= 900px` dan grounded `FloatingNavBar` di mobile `< 900px`), `Dio` client (`ApiClient`), dan `Drift` (`AppDatabase`) dengan asset web resmi (`drift_worker.js` + `sqlite3.wasm`).

---

## 3. Technology Stack

- **Backend:** Node.js, TypeScript, NestJS, Fastify, Prisma ORM, PostgreSQL 18.6 (`postgres:18.6-alpine`), Redis 8.10.2 (`redis:8.10.2-alpine`), Argon2 password hashing, JWT (`AccessToken` + refresh rotation), Jest (`ts-jest`), `oxlint`.
- **Frontend:** Flutter SDK, Dart, Riverpod, GoRouter, Dio `5.11.1`, Drift `2.35.0` + `drift_flutter 0.3.1` + `sqlite3 3.6.0`, Freezed / JsonSerializable, Google Fonts (`Cormorant Garamond`, `Plus Jakarta Sans`, `DM Mono`), `flutter_secure_storage`, `cached_network_image`, `url_launcher`.
- **Integrasi Eksternal:** Xendit Payment Sessions API (`/sessions`, Test Mode `xnd_development_*`), Google Gemini API (`GEMINI_API_KEY` + heuristic fallback bila key tidak aktif).

---

## 4. Struktur Folder Utama

```text
wardrobe_sense/
├── backend/
│   ├── prisma/                  # schema.prisma, 6 migrations, seed.ts, seed-catalog.ts
│   ├── scripts/                 # Skrip utilitas lokal & verifikasi
│   ├── src/
│   │   ├── addresses/           # Manajemen alamat pengiriman user
│   │   ├── ai/                  # Clothing analyzer & stylist chat (Gemini)
│   │   ├── auth/                # Register, login, refresh, profile, guards
│   │   ├── cart/                # Keranjang belanja server-authoritative
│   │   ├── catalog/             # Katalog produk, varian & wardrobe compatibility
│   │   ├── checkout/            # Quote perhitungan ongkir & subtotal
│   │   ├── config/              # Validasi env & konfigurasi Xendit/Gemini
│   │   ├── database/            # PrismaService & seeding
│   │   ├── orders/              # Order lifecycle, reservasi & cancel
│   │   ├── outfits/             # Saved outfits & wear logs
│   │   ├── payments/            # Payment orchestrator, MOCK & XENDIT providers, sync
│   │   ├── recommendations/     # Engine rekomendasi outfit & gap analysis
│   │   ├── storage/             # Upload file lokal (backend/uploads/)
│   │   └── wardrobe/            # CRUD wardrobe items & wear history
│   └── test/                    # Unit & live integration tests
├── mobile/
│   ├── assets/                  # Fonts (Inter, Cormorant Garamond, etc.) & data/catalog.json
│   ├── lib/
│   │   ├── app/                 # router (app_router.dart, app_shell.dart) & theme
│   │   ├── core/                # config, localization (EN/ID), network (ApiClient), storage (Drift)
│   │   ├── design/              # Light Sage tokens (app_colors, app_motion, app_typography) & primitives
│   │   ├── features/            # auth, onboarding, home, wardrobe, shop, cart, checkout, payments, stylist, profile
│   │   ├── l10n/                # AppLocalizations EN & ID
│   │   └── shared/              # ProductCard, WardrobeItemCard, AppTextField, Feedback states
│   ├── test/                    # 155 automated unit & widget tests
│   └── web/                     # index.html, manifest.json, drift_worker.js, sqlite3.wasm
├── infrastructure/
│   └── docker/compose.yaml      # PostgreSQL 18.6 (port 5433) & Redis 8.10.2 (port 6379)
└── docs/                        # Audit, laporan Phase A–E1, R1–R4 & handover docs
```

---

## 5. Fitur yang Sudah Selesai

1. **Autentikasi, Onboarding & Profil:** Register, Login, Refresh Token otomatis, Forgot Password UI, Onboarding 5 langkah, Edit Profile, Selector Bahasa (EN/ID), dan pemisahan panel Developer (`API Base URL` & `JSON Catalog Archive`).
2. **Digital Wardrobe & Wear Tracking:** Tambah/edit/arsipkan/pulihkan pakaian, filter kategori, pencarian, `Mark as Worn`, serta analisis gambar pakaian via AI.
3. **AI Personal Stylist:** Rekomendasi outfit berbasis cuaca/kesempatan/gaya (`All Styles` maupun target spesifik), breakdown kecocokan, `Fit Critique`, `Styling Consultation` chat berbasis Gemini, dan `Saved Looks`.
4. **Shop, Wishlist & Compatibility Engine:** Katalog produk responsif (2/3/4 kolom), varian ukuran terurut alami, skor kecocokan terhadap lemari pengguna, dan Wishlist.
5. **Shopping Bag, Checkout & Order Management:** Tambah/ubah qty/hapus/Clear Bag (`DELETE /api/v1/cart` HTTP 200), pemilihan alamat & kurir pengiriman (`JNE`, `SICEPAT`, `GOSEND`), pembuatan order dengan reservasi stok atomik, riwayat order (`/orders`), detail order (`/orders/:id`), dan pembatalan order dengan pelepasan stok.
6. **Sistem Pembayaran (`MOCK` & `XENDIT` Test Mode):** Mendukung pemilihan channel (`All Payment Methods`, `QRIS`, `Virtual Account`, `E-Wallet`, `Credit / Debit Card`), peluncuran hosted checkout Xendit, sinkronisasi status payment ke backend (polling + lifecycle resume + tombol manual `Check Payment Status`), idempotency exactly-once inventory fulfillment, dan deteksi `Reconciliation Required`.

---

## 6. Riwayat Pengerjaan (Phase A–E1 & R1–R4)

- **Phase A (Commerce Foundation):** Schema Prisma untuk Product, Variant, Cart, Address, Order, InventoryMovement, serta API Cart/Checkout/Order.
- **Phase B (Payment Foundation):** Schema `Payment` & `PaymentWebhookEvent`, state machine pembayaran, dan `MockPaymentProvider`.
- **Phase C (Xendit Integration):** Integrasi Xendit Payment Sessions (`/sessions`) Test Mode, proteksi anti-live key (`xnd_production_*` diblokir), dan sinkronisasi status authoritative.
- **Phase D (Flutter Payment UI):** Layar `CheckoutScreen`, `PaymentStatusScreen`, `OrdersScreen`, `OrderDetailScreen`, channel selector, polling & resume sync.
- **Phase E1 (Xendit Sandbox UAT):** Pengujian transaksi nyata Xendit Test Mode yang berhasil untuk QRIS (`WS-20261206-KGFE`), Virtual Account BCA (`WS-20261206-BHIU`), E-Wallet DANA (`WS-20261206-RD74`), Credit/Debit Card (`WS-20261206-AX94`), serta verifikasi safe handling late-payment reconciliation (`WS-20261206-INAL`).
- **Phase R1–R3 (Anti-Slop UI/UX Redesign):** Perbaikan kontras WCAG AA, adaptive shell desktop/mobile, pengurangan dekorasi generik/AI-slop (marquee, sparkle icon, badge berulang, shadow berlebih, globe emoji), perapihan seluruh layar inti & sekunder di 7 viewport (`320px`–`1920px`).
- **Phase R4 (Technical Stabilization):** Perbaikan bug `DELETE /api/v1/cart` HTTP 400 di `ApiClient` (`_RequestContentTypeInterceptor`), penyediaan asset resmi `drift_worker.js` (`2.35.0`) + `sqlite3.wasm` (`3.6.0`), serta smoke test end-to-end terisolasi (`WS-20261206-JCFS`).

---

## 7. Integrasi Xendit & Gemini

- **Xendit (`backend/src/payments/`):**
  - Mode dikontrol lewat `PAYMENT_PROVIDER` (`MOCK` atau `XENDIT`) dan `XENDIT_MODE=test`.
  - `ConfigModule` dan `XenditPaymentProviderService` secara ketat memblokir key `xnd_production_*` dan mewajibkan prefix `xnd_development_*`.
  - Channel mapping Flutter -> Xendit: `ALL`, `QRIS`, `VIRTUAL_ACCOUNT` (BCA, BNI, BRI, MANDIRI, PERMATA), `EWALLET` (OVO, DANA, LINKAJA, SHOPEEPAY, ASTRAPAY), `CARDS`.
  - **Webhook eksternal (`ngrok`)** belum diaktifkan (masuk backlog Phase E2); sinkronisasi status selama E1 & R4 berjalan via endpoint backend `POST /api/v1/payments/:id/sync`.
- **Gemini (`backend/src/ai/`):**
  - Menggunakan `GEMINI_API_KEY` dan `GEMINI_MODEL` dari `backend/.env`. Bila key tidak tersedia/error, service memiliki heuristic fallback agar unit test & dev lokal tetap stabil.

---

## 8. Design System: Light Sage Luxury Editorial & Anti-Slop Skills

- **Palet Inti (`mobile/lib/design/tokens/app_colors.dart`):**
  - `primaryCanvas`: `#FBF9F5` (Warm Ivory)
  - `secondarySurface`: `#F2EFE9` (Warm Linen)
  - `sageSurfaceTint`: `#E6ECE8` (Soft Mist Sage)
  - `primaryBrandAccent`: `#8FA395` (Light Sage — untuk fill/rule, teks gelap di atasnya)
  - `deepLuxuryAccent`: `#233329` (Deep Olive Ink)
  - `sageInk`: `#3B5546` (Teks/ikon aksen di atas canvas terang)
  - `secondaryMutedText`: `#545B53` (Lolos kontras AA `>= 5.85:1` pada seluruh permukaan)
  - `controlBorder`: `#838B81`
- **Skill Anti-Slop yang Diterapkan:** `antislop`, `antislop-ui`, `antislop-human`, `antislop-layoutmobile`, `antislop-copywriting`, dan `frontend-ui-engineering`.

---

## 9. Hasil Automated Testing Terbaru (Checkpoint Phase R4)

- **Flutter (`mobile/`):**
  - `flutter analyze --no-pub`: **0 issues found**
  - `flutter test --no-pub`: **155/155 passed** (0 failures, 0 skipped)
  - `flutter build web --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1`: **Berhasil**
- **Backend (`backend/`):**
  - `npm run lint`: **0 errors** (12 warning pre-existing di file `*.spec.ts`)
  - `npx tsc -p tsconfig.build.json --noEmit`: **0 errors**
  - `npm run build`: **Berhasil**
  - `npm test`: **37/37 suites, 161/161 passed**
- **Total Automated Tests:** **316/316 passed**.

---

## 10. Known Issues & Technical Backlog

1. **Direct Web `indexedDB.databases()` Inspection:** Asset `drift_worker.js` (HTTP 200) dan `sqlite3.wasm` (HTTP 200, `application/wasm`) sudah terpasang dengan 0 error console worker, namun inspeksi nama database IndexedDB langsung di browser belum dijalankan karena batasan worker sandbox.
2. **Backend Spec Lint Warnings:** 12 warning `typescript(unbound-method)` pada file test `*.spec.ts` (tidak memengaruhi runtime/build).
3. **Phase E2 Payment Hardening & Webhook:** Diuraikan lengkap di `docs/NEXT_STEPS.md`.

---

## 11. Daftar Laporan Teknis

Seluruh laporan dan bukti screenshot tersimpan di folder `docs/`:
- [WARDROBE_SENSE_UI_AUDIT.md](./WARDROBE_SENSE_UI_AUDIT.md)
- [PHASE_A_COMMERCE_FOUNDATION_REPORT.md](./PHASE_A_COMMERCE_FOUNDATION_REPORT.md)
- [PHASE_B_PAYMENT_FOUNDATION_REPORT.md](./PHASE_B_PAYMENT_FOUNDATION_REPORT.md)
- [PHASE_C_XENDIT_INTEGRATION_REPORT.md](./PHASE_C_XENDIT_INTEGRATION_REPORT.md)
- [PHASE_D_FLUTTER_PAYMENT_UI_REPORT.md](./PHASE_D_FLUTTER_PAYMENT_UI_REPORT.md)
- [PHASE_E1_XENDIT_SANDBOX_UAT_REPORT.md](./PHASE_E1_XENDIT_SANDBOX_UAT_REPORT.md)
- [PHASE_R1_ANTI_SLOP_FOUNDATION_REPORT.md](./PHASE_R1_ANTI_SLOP_FOUNDATION_REPORT.md)
- [PHASE_R2_ANTI_SLOP_CORE_SCREENS_REPORT.md](./PHASE_R2_ANTI_SLOP_CORE_SCREENS_REPORT.md)
- [PHASE_R3_ANTI_SLOP_SECONDARY_SCREENS_REPORT.md](./PHASE_R3_ANTI_SLOP_SECONDARY_SCREENS_REPORT.md)
- [PHASE_R4_TECHNICAL_STABILIZATION_REPORT.md](./PHASE_R4_TECHNICAL_STABILIZATION_REPORT.md)
- [LAPTOP_SETUP_GUIDE.md](./LAPTOP_SETUP_GUIDE.md)
- [NEXT_STEPS.md](./NEXT_STEPS.md)
- [PC_TO_LAPTOP_HANDOVER_REPORT.md](./PC_TO_LAPTOP_HANDOVER_REPORT.md)
