# PHASE E4 — LAPORAN PENGUJIAN PEMBAYARAN ANDROID (XENDIT SANDBOX)

**Tanggal:** 12 Desember 2026  
**Proyek:** Wardrobe Sense (`Chrizzy-Slatt/wardrobe_sense`, branch `feature/wardrobe-redesign`)  
**Perangkat Uji:** Android Emulator `Pixel_7` (`emulator-5554`, `1080x2400`, `x86_64`)  
**Mode Payment Gateway:** Xendit Sandbox / Test Mode (`PAYMENT_PROVIDER=XENDIT`, `XENDIT_MODE=test` via override proses sementara)  
**Konfigurasi Akhir:** Dikembalikan ke `PAYMENT_PROVIDER=MOCK` (`backend/.env` tetap tidak diubah)

---

## 1. Ringkasan Eksekutif

Phase E4 — Android Payment Testing telah diselesaikan pada Android Emulator `Pixel_7` yang terhubung ke backend NestJS lokal (`http://10.0.2.2:3000/api/v1`) dengan `PAYMENT_PROVIDER=XENDIT` dan `XENDIT_MODE=test`. Seluruh **16 skenario UAT (`E4-TC01` sampai `E4-TC16`) berstatus PASS** tanpa *crash*, *blank screen*, *render overflow*, maupun duplikasi sesi/pergerakan inventori.

Perbaikan teknis yang diterapkan pada fase ini:
1. **E4.1 — Penanganan `HTTP 409 Conflict` pada `isDefinitiveCreateRejection` (`backend/src/payments/payments.service.ts`):** `status === 409` tidak lagi diperlakukan sebagai definitive rejection sehingga pembayaran tetap berstatus `PENDING` dengan `requiresReconciliation = true` dan memblokir *blind retry*. Ditambahkan unit test regresi `E4-PRE-409` pada `backend/src/payments/payment-xendit-contract-e22.spec.ts`.
2. **E4.2 — Isolasi Keamanan Jaringan Android (`AndroidManifest.xml`):** Atribut `android:usesCleartextTraffic="true"` dipindahkan dari `mobile/android/app/src/main/AndroidManifest.xml` ke `mobile/android/app/src/debug/AndroidManifest.xml`, sehingga lalu lintas HTTP cleartext (`http://10.0.2.2:3000/api/v1`) hanya diizinkan pada *debug build* dan konfigurasi keamanan *release build* tetap terlindungi.

---

## 2. Persiapan Environment & Catatan Build Android

- **Android Emulator:** `Pixel_7` (`emulator-5554`, `1080x2400`, `x86_64`, `BOOT_COMPLETED=1`).
- **Backend & Database:** NestJS pada `127.0.0.1:3000`, PostgreSQL pada `127.0.0.1:5433`, Redis pada `127.0.0.1:6379`. Endpoint `/api/v1/health/ready` terverifikasi `ok` (`postgresql: up`, `redis: ready`).
- **Build Debug APK:** Dibangun menggunakan perintah:
  ```powershell
  $env:GRADLE_OPTS = "-Xmx2048m -XX:MaxMetaspaceSize=1024m"
  flutter build apk --debug --target-platform android-x64 --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1
  ```
- **Catatan Lingkungan Build:**
  - `mobile/android/gradle.properties` memiliki default `-Xmx8G`, yang menyebabkan Gradle daemon kehabisan memori saat emulator dan Docker berjalan bersamaan; pembatasan `GRADLE_OPTS` ke `-Xmx2048m` menyelesaikan kendala tersebut.
  - Native asset hook `sqlite3` pada build awal gagal melakukan TLS handshake langsung di balik `HTTPS_PROXY` lokal; native library `libsqlite3.arm.android.so` dan `libsqlite3.x64.android.so` di-cache terlebih dahulu ke `.dart_tool/hooks_runner/shared/sqlite3/build/` sehingga build `--target-platform android-x64` berhasil.
- **Browser Pembayaran Android:** `HostedCheckoutLauncher` menggunakan `LaunchMode.inAppBrowserView` (Chrome Custom Tabs) pada Android. Pengembalian ke aplikasi dilakukan melalui tombol **`X`** pada Chrome Custom Tabs sesuai batasan Phase E4 (tanpa implementasi custom deep link).

---

## 3. Hasil Android Sandbox UAT (`E4-TC01` – `E4-TC16`)

Akun sintetis UAT: `android.uat.e4@wardrobesense.com`

| ID | Skenario | Status | Bukti & Observasi Aktual |
|---|---|---|---|
| **E4-TC01** | Login dan membuka katalog produk | **PASS** | Login berhasil, onboarding dilewati (`Skip` → `INITIALIZE WARDROBE`), katalog Shop menampilkan `12 PIECES` + `8 pieces` kurasi, gambar produk termuat dari `http://10.0.2.2:3000/uploads/...` tanpa overflow. |
| **E4-TC02** | Menambahkan produk ke shopping bag | **PASS** | Membuka *Olive Multi-Pocket Utility Jacket* (`Rp 749.000`, Size `S`, `30 available`), mengetuk `Add to Bag` → Shopping Bag menampilkan item (`Rp 749.000`) dan tombol `PROCEED TO CHECKOUT`. |
| **E4-TC03** | Checkout dan membuat order | **PASS** | Alamat sintetis (`AndroidUAT`, `081234567890`, `Jl. Sudirman No. 10, Jakarta Selatan, DKI Jakarta 12190`) disimpan, kurir `JNE - Reguler Service` (`Rp 12.000`) dipilih, `PLACE ORDER` membuat order `WS-20261212-QCE5` (`READY FOR PAYMENT`). |
| **E4-TC04** | Menampilkan pilihan metode pembayaran | **PASS** | Pada Checkout dan `PAYMENT & CONFIRMATION`, seluruh pilihan channel `ALL PAYMENT METHODS`, `VIRTUAL ACCOUNT`, `QRIS`, `E-WALLET`, dan `CREDIT / DEBIT CARD` tampil rapi tanpa overflow. |
| **E4-TC05** | Simulasi pembayaran QRIS | **PASS** | Order `WS-20261212-QCE5` (`Rp 761.000`) membuka `checkout-staging.xendit.co` di Chrome Custom Tabs → pilih `QRIS` → `Simulate success.` → redirect `example.com` → sync backend menghasilkan `PAYMENT CONFIRMED` / `PAID` (`WS-PAY-20261212-288F1B53`, metode `QRIS`). |
| **E4-TC06** | Simulasi pembayaran Virtual Account | **PASS** | Order `WS-20261212-NF0F` (`2` item, `Rp 1.510.000`) → Chrome Custom Tabs → `Virtual Account` → `BCA Virtual Account` → `Simulate success.` → kembali via `X` → otomatis sync menjadi `PAID` (`WS-PAY-20261212-D000CCC4`, metode `BCA_VIRTUAL_ACCOUNT`). |
| **E4-TC07** | Simulasi pembayaran E-Wallet | **PASS** | Order `WS-20261212-W3WL` (`Rp 761.000`) → Chrome Custom Tabs → `E-Wallet` → `DANA` → `Open App` → `Proceed to Pay` → kembali via `X` → otomatis sync menjadi `PAID` (`WS-PAY-20261212-D1FF46D1`, metode `DANA`). |
| **E4-TC08** | Simulasi pembayaran kartu | **PASS** | Order `WS-20261212-FJYT` (`Rp 761.000`) → Chrome Custom Tabs → `Cards` → `Simulate scenario` (`VISA 3DS Frictionless, success`) + isi detail pemegang kartu → `Pay with Cards` → redirect `example.com` → sync menghasilkan `PAID` (`WS-PAY-20261212-4C3A9B5D`, metode `CARDS`). |
| **E4-TC09** | Kembali ke aplikasi setelah pembayaran | **PASS** | Mengetuk tombol **`X`** pada Chrome Custom Tabs mengembalikan pengguna ke layar `PAYMENT & CONFIRMATION` di aplikasi Wardrobe Sense tanpa crash atau navigasi ganda. |
| **E4-TC10** | Payment status synchronization | **PASS** | `AppLifecycleState.resumed` memicu sinkronisasi otomatis saat kembali dari Chrome Custom Tabs (terverifikasi langsung pada VA & E-Wallet), serta tombol manual `CHECK PAYMENT STATUS` juga berhasil melakukan sinkronisasi pada QRIS & Cards. |
| **E4-TC11** | Membatalkan pembayaran pending | **PASS** | Order `WS-20261212-MMNX` (`PENDING PAYMENT`) dibatalkan via `CANCEL UNPAID ORDER` → konfirmasi dialog `Cancel Order` → status berubah menjadi `CANCELLED` (`PLACED → CLOSED`) dengan snackbar `Order cancelled and stock released.`. |
| **E4-TC12** | Menutup dan membuka kembali aplikasi saat payment pending | **PASS** | Aplikasi dihentikan paksa (`am force-stop`) saat `WS-20261212-MMNX` berstatus `PENDING PAYMENT`, lalu dibuka kembali; sesi login tetap bertahan dan `Profile → My Orders & Payments` menampilkan `WS-20261212-MMNX` berstatus `PENDING PAYMENT` dengan tombol `PAY NOW`. |
| **E4-TC13** | Penanganan gangguan koneksi internet | **PASS** | Wi-Fi & data emulator dimatikan (`svc wifi disable; svc data disable`) lalu sync dijalankan; UI menampilkan pesan error `Status synchronization issue` + tombol `RETRY` tanpa crash/blank screen. Setelah koneksi dipulihkan, `RETRY` berhasil memulihkan sinkronisasi. |
| **E4-TC14** | Pencegahan duplicate payment request | **PASS** | Mengetuk `PAY NOW` dua kali berturut-turut pada `WS-20261212-MMNX` tetap hanya menghasilkan 1 sesi & 1 payment attempt (`XENDIT • #1`, `WS-PAY-20261212-CEFEBDDF`); `CONTINUE PAYMENT` pada `WS-20261212-FJYT` juga menggunakan ulang sesi yang sama (`11:34 AM`). |
| **E4-TC15** | Verifikasi Order History dan Order Detail | **PASS** | Halaman `MY ORDERS` menampilkan kelima order beserta status & nominal yang akurat; Order Detail menampilkan lifecycle stepper, referensi order/pembayaran, metode, alamat pengiriman, ringkasan biaya, dan daftar item. |
| **E4-TC16** | Verifikasi konsistensi Order, Payment, dan Inventory | **PASS** | Verifikasi langsung ke PostgreSQL memastikan 4 order `PAID` memiliki tepat 1 `Payment` (`PAID`) dan pergerakan `RESERVATION` + `FULFILLMENT`; 1 order `CANCELLED` memiliki `Payment` (`CANCELLED`) dan `RESERVATION` + `RELEASE`; stok `OLIVE-MU-OLI-S` berkurang tepat `5` (`30 → 25`) dengan `reservedQuantity: 0`. |

---

## 4. Audit Konsistensi PostgreSQL (`E4-TC16`)

Hasil query langsung terhadap tabel `Order`, `Payment`, `InventoryMovement`, dan `ProductVariant` (`OLIVE-MU-OLI-S`):

| Order Number | Order Status | Payment Reference | Payment Status | Amount (IDR) | Inventory Movements |
|---|---|---|---|---:|---|
| `WS-20261212-QCE5` | `PAID` | `WS-PAY-20261212-288F1B53` | `PAID` (`#1`) | `761000` | `RESERVATION (1)`, `FULFILLMENT (1)` |
| `WS-20261212-NF0F` | `PAID` | `WS-PAY-20261212-D000CCC4` | `PAID` (`#1`) | `1510000` | `RESERVATION (2)`, `FULFILLMENT (2)` |
| `WS-20261212-W3WL` | `PAID` | `WS-PAY-20261212-D1FF46D1` | `PAID` (`#1`) | `761000` | `RESERVATION (1)`, `FULFILLMENT (1)` |
| `WS-20261212-FJYT` | `PAID` | `WS-PAY-20261212-4C3A9B5D` | `PAID` (`#1`) | `761000` | `RESERVATION (1)`, `FULFILLMENT (1)` |
| `WS-20261212-MMNX` | `CANCELLED` | `WS-PAY-20261212-CEFEBDDF` | `CANCELLED` (`#1`) | `761000` | `RESERVATION (1)`, `RELEASE (1)` |

- Seluruh payment memiliki `requiresReconciliation: false`.
- `ProductVariant` (`id: 5d1ac6d2-3666-4b67-bc49-4baf6ebbb94b`, `sku: OLIVE-MU-OLI-S`): `inventoryQuantity = 25`, `reservedQuantity = 0` (awal sebelum UAT: `30`, terpakai `5`, dirilis `1`).

---

## 5. Keterbatasan yang Dikonfirmasi (Sesuai Batasan Phase E4)

- **Android Custom Deep Link (UNVERIFIED / Belum Diimplementasikan):** Return URL Xendit masih menggunakan `example.com`; pengguna kembali dari Chrome Custom Tabs ke aplikasi secara manual melalui tombol **`X`** dan mengandalkan `AppLifecycleState.resumed` / `CHECK PAYMENT STATUS`.
- **External Xendit Webhook (UNVERIFIED / Ditunda ke Phase E3/Deployment):** Tidak ada public tunnel/ngrok yang dibuka; pembaruan status pada Phase E4 diverifikasi melalui API sinkronisasi Xendit backend (`GET /sessions/{id}`).
- **Platform Target APK:** Pengujian berjalan penuh pada debug APK `android-x64` di emulator `Pixel_7` (`x86_64`); build universal ARM/ARM64 penuh pada mesin ber-proxy TLS memerlukan cache native hook `sqlite3` untuk ABI target terkait.

---

## 6. Hasil Regresi Akhir (Setelah Seluruh Perubahan & UAT)

| Pemeriksaan | Hasil | Keterangan |
|---|---|---|
| `npx prisma validate` | **PASS** | Schema valid |
| `npx prisma migrate status` | **PASS** | 6 migrations found, database schema up to date |
| `npx tsc -p tsconfig.build.json --noEmit` | **PASS** | 0 errors |
| `npm run lint` (`oxlint`) | **PASS** | 0 errors, 12 pre-existing warnings (`unbound-method` pada file spec lama) |
| `npm run build` (`nest build`) | **PASS** | Build sukses |
| `npm test` (Backend Jest) | **PASS** | **39/39 suites, 194/194 tests passed** (termasuk `E4-PRE-409`) |
| `flutter analyze --no-pub` | **PASS** | **0 issues** |
| `flutter test --no-pub` (dengan `NO_PROXY=127.0.0.1,localhost`) | **PASS** | **158/158 tests passed** |
| `flutter build apk --debug --target-platform android-x64` | **PASS** | `app-debug.apk` terbangun dan diuji pada `emulator-5554` |

---

## 7. Daftar File yang Diubah / Ditambahkan pada Phase E4

- `backend/src/payments/payments.service.ts` — mengecualikan HTTP `409 Conflict` dari `isDefinitiveCreateRejection`.
- `backend/src/payments/payment-xendit-contract-e22.spec.ts` — menambahkan regression test `E4-PRE-409`.
- `mobile/android/app/src/main/AndroidManifest.xml` — menghapus `android:usesCleartextTraffic="true"` dari konfigurasi utama/release.
- `mobile/android/app/src/debug/AndroidManifest.xml` — memindahkan `android:usesCleartextTraffic="true"` khusus untuk debug build.
- `docs/PHASE_E4_ANDROID_PAYMENT_TESTING_REPORT.md` — laporan ini.
