# PHASE 7 — CART & CHECKOUT COMPLETION: TECHNICAL AUDIT REPORT (STAGE 7.1)

**Tanggal:** 14 Desember 2026  
**Proyek:** Wardrobe Sense (`Chrizzy-Slatt/wardrobe_sense`, branch `feature/wardrobe-redesign`)  
**Git Checkpoint:** `90ba067a` (Phase 6 pushed)  
**Stage:** **7.1 — Read-Only Technical Audit** (belum ada modifikasi source code, database, atau konfigurasi)  
**Baseline Terakhir:** Backend `45/45` suites (`243/243` tests), Flutter `184/184` tests (`0` analyzer issues, Web build PASS), Isolated PostgreSQL QA `PHASE6_REAL_DB_QA_PASSED`, Prisma `7/7` migrations.

---

## 1. Executive Summary

Audit teknis *read-only* terhadap modul **Cart**, **Checkout**, **Shipping Address**, dan **Shipping Quote** pada backend NestJS dan aplikasi Flutter mengonfirmasi bahwa fondasi *server-authoritative pricing*, *inventory reservation* (`SELECT ... FOR UPDATE`), *shipping quote TTL + cartHash*, serta *order snapshot* sudah tersedia dan berjalan baik pada *happy path*. Namun, audit mengidentifikasi **2 defect wajib P0/P1** dari temuan Phase 6.10 serta sejumlah gap validasi, *state lifecycle*, dan UX/aksesibilitas yang harus diselesaikan pada Stage 7.2–7.9:

1. **`D7-01` (P0 — Flutter Account Isolation):** `CartNotifier`, `cartItemCountProvider`, `addressesProvider`, `selectedAddressIdProvider`, `shippingOptionsProvider`, `selectedShippingOptionProvider`, `checkoutQuoteProvider`, dan `selectedPaymentChannelProvider` tidak terikat pada `authControllerProvider` dan tidak di-invalidate saat logout, token expired (`401`), atau perpindahan Account A → B. Akibatnya, item keranjang dan draft checkout akun A tetap tampil di sesi akun B hingga browser di-reload, serta belum ada guard `requestUserId` terhadap *stale async response*.
2. **`D7-02` (P0 — Backend Unpublished Product Checkout):** `CheckoutService.createOrder()` hanya mengunci `ProductVariant` (`SELECT ... FOR UPDATE`) dan memeriksa `variant.isAvailable` serta `availableStock`, tetapi **tidak** memeriksa `product.status === 'PUBLISHED'` dan tidak me-refresh/mengunci status `Product`. Produk `DRAFT` atau `ARCHIVED` yang sudah terlanjur ada di keranjang masih dapat di-checkout dan mereservasi stok.
3. **Temuan Tambahan P1–P3:** `idempotencyKey` belum ada dan `quoteId` masih `@IsOptional()` di `CreateOrderDto` (`AUD-01`); `getCheckoutQuote`/`getShippingOptions` mengabaikan `product.status` & stok (`AUD-02`); `CartScreen` menimpa seluruh layar dengan spinner/error tanpa rollback saat `+`/`-`/delete gagal (`CART-01`) dan tidak mendisable `+` saat mencapai `availableStock` (`CART-02`); `checkoutQuoteProvider`/`shippingOptionsProvider` tidak memantau perubahan `cartNotifierProvider` (`CHK-01`) dan pergantian alamat tidak mereset `selectedShippingOptionProvider` (`CHK-02`); serta beberapa path param backend tanpa `ParseUUIDPipe` (`AUD-03`), deadlock risk pada urutan lock `ProductVariant` (`AUD-04`), dan layout overflow/touch target kecil (`UI-01`, `A11Y-01`).

---

## 2. Current Git Checkpoint

- **Latest Pushed Commit:** `90ba067a` (`Complete Phase 6 fashion commerce catalog, wishlist isolation, inventory validation, search filters, pagination, and regression testing`)
- **Branch Aktif:** `feature/wardrobe-redesign` (remote `origin`)
- **Prisma Schema & Migrations:** `7/7` migrations up to date (`20260928084519_identity_foundation` s.d. `20261212043000_phase_e6_shipping_logistics`). Tidak ada migration ke-8.

---

## 3. Existing Cart & Checkout Architecture

- **Backend (`backend/src/`):**
  - `cart/`: `CartController`, `CartService`, `AddCartItemDto`, `UpdateCartItemDto`. Menyimpan `Cart` & `CartItem` di PostgreSQL per `userId`, menghitung harga otoritatif (`variant.priceOverride ?? product.price`), dan menyediakan `POST /cart/validate`.
  - `addresses/`: `AddressesController`, `AddressesService`, `CreateAddressDto`, `UpdateAddressDto`. Mengelola `UserAddress` per `userId` dengan *single default address* transaksional.
  - `checkout/`: `CheckoutController`, `CheckoutService`, `ShippingQuoteService`, `ShippingQuoteDto`, `CreateOrderDto`. Menghitung berat paket (`variant.weightGrams ?? product.weightGrams ?? 450`), membuat `ShippingQuote` ber-TTL (`cartHash`, `expiresAt`, `consumedAt`), dan menjalankan `createOrder()` di dalam `prisma.$transaction`.
- **Flutter (`mobile/lib/features/`):**
  - `cart/`: `DioCartRemoteDataSource`, `DefaultCartRepository`, `CartModel`, `CartItemModel`, `CartNotifier` (`cartNotifierProvider`), `cartItemCountProvider`, `CartScreen`.
  - `checkout/`: `CheckoutRemoteDataSource`, `CheckoutRepository`, `UserAddressModel`, `ShippingOptionModel`, `CheckoutQuoteModel`, `AddressListNotifier`, `SelectedAddressIdNotifier`, `SelectedShippingOptionNotifier`, `checkoutQuoteProvider`, `shippingOptionsProvider`, `CheckoutScreen`, `AddAddressSheet`.
  - `payments/`: `selectedPaymentChannelProvider` pada `payment_providers.dart`.

---

## 4. Feature Completion Matrix

| Fitur / Kapabilitas | Status | Bukti & Catatan |
|---|---|---|
| Cart CRUD (`GET`, `POST /items`, `PATCH /items/:id`, `DELETE /items/:id`, `DELETE /cart`) | **IMPLEMENTED BUT NOT VERIFIED** (parsial) | Backend unit tests ada, namun kurang `ParseUUIDPipe`, `getCart` `isAvailable` & `updateItem` belum cek `product.status === 'PUBLISHED'`. |
| Cart Account Isolation (Backend DB) | **IMPLEMENTED & VERIFIED** | Query selalu terikat `userId`; terbukti pada UAT E setelah reload. |
| Cart & Checkout Account Isolation (Flutter Client State) | **PARTIAL / DEFECT (`D7-01`)** | `CartNotifier` dan provider checkout tidak terikat `authControllerProvider`; bocor saat switch akun tanpa reload. |
| Unpublished Product Rejection (`CartService.addItem` & `validateCart`) | **IMPLEMENTED & VERIFIED** | Sudah diuji pada Phase 6 (`P6-TC05`, `PHASE6_REAL_DB_QA_PASSED`). |
| Unpublished Product Rejection (`CheckoutService.createOrder`) | **NOT IMPLEMENTED (`D7-02`)** | `createOrder()` hanya cek `variant.isAvailable`, belum cek `product.status === 'PUBLISHED'`. |
| Server-Authoritative Pricing & `priceOverride` | **IMPLEMENTED & VERIFIED** | `ValidationPipe` (`whitelist`, `forbidNonWhitelisted`) + kalkulasi server di `CartService` & `CheckoutService`. |
| Shipping Address CRUD & Snapshot | **PARTIAL** | Backend CRUD lengkap; Flutter UI baru mendukung tambah & pilih alamat (belum ada edit/delete/set-default UI). |
| Weight-Based Shipping Quote (`MOCK`) & TTL + `cartHash` | **IMPLEMENTED & VERIFIED** | Diuji pada Phase E6/E7 (`shipping-e6.spec.ts`, PostgreSQL Shipping QA `3/3`). |
| Flutter Quote Auto-Refresh (Cart/Address Change) | **PARTIAL (`CHK-01`, `CHK-02`)** | `checkoutQuoteProvider` tidak memantau `cartNotifierProvider`; ubah alamat tidak mereset `selectedShippingOptionProvider`. |
| Transactional Order Creation & Stock Reservation | **IMPLEMENTED & VERIFIED** | `SELECT ... FOR UPDATE` pada `ProductVariant`, `InventoryMovement`, dan `cartItem.deleteMany` dalam `$transaction`. |
| Duplicate Order Idempotency Key | **PARTIAL (`AUD-01`)** | Mengandalkan konsumsi `quoteId` tunggal, namun `quoteId` opsional dan belum ada `idempotencyKey`. |

---

## 5. Mandatory Defect D7-01 Assessment (Cart & Checkout Account Isolation)

- **Lokasi Utama:** `mobile/lib/features/cart/presentation/providers/cart_providers.dart` (`CartNotifier`, `cartItemCountProvider`), `mobile/lib/features/checkout/presentation/providers/checkout_providers.dart` (`addressesProvider`, `selectedAddressIdProvider`, `shippingOptionsProvider`, `selectedShippingOptionProvider`, `checkoutQuoteProvider`), `mobile/lib/features/payments/presentation/providers/payment_providers.dart` (`selectedPaymentChannelProvider`), dan `mobile/lib/features/auth/presentation/providers/auth_controller.dart`.
- **Root Cause:**
  1. Seluruh provider di atas bukan `autoDispose` dan **tidak** melakukan `ref.watch(authControllerProvider)`.
  2. `AuthController` (`logout`, `onSessionExpired`, `login`, `register`) hanya memanggil `_clearWardrobeCacheSafely(previousUserId)` dan tidak membersihkan/meng-invalidate state cart maupun checkout.
  3. Seluruh method asinkron `CartNotifier` (`refreshCart`, `addItem`, `updateQuantity`, `removeItem`, `clearCart`) tidak menangkap `requestUserId` sebelum `await` dan tidak memverifikasi `ref.read(authControllerProvider).userId == requestUserId` sebelum menulis `state`.
- **Local Persistence Check:** `AppDatabase` (Drift) dan `LocalStorage` hanya menyimpan data wardrobe; tidak ada kebocoran cart/checkout dari penyimpanan lokal.
- **Dampak:** Saat Account A logout atau terkena `401` session expiration lalu Account B login tanpa reload, Account B melihat badge `Shopping Bag`, isi cart, alamat terpilih, opsi pengiriman, dan quote milik Account A.

---

## 6. Mandatory Defect D7-02 Assessment (Unpublished Product Checkout)

- **Lokasi Utama:** `backend/src/checkout/checkout.service.ts` (`createOrder` baris 209–467, `getShippingOptions` baris 20–66, `getCheckoutQuote` baris 68–207).
- **Root Cause:**
  1. Di dalam `this.prisma.$transaction` pada `createOrder()`, `cart` diambil dengan `items.include: { product, variant }`, lalu loop item hanya mengunci baris `"ProductVariant"` (`SELECT id FROM "ProductVariant" WHERE id = ${item.variantId}::uuid FOR UPDATE`), me-refresh `tx.productVariant.findUnique` tanpa `include: { product: true }`, dan hanya memeriksa `if (!variant || !variant.isAvailable)`.
  2. `item.product.status === 'PUBLISHED'` tidak pernah diverifikasi di dalam transaksi sebelum reservasi stok dan pembuatan order.
  3. `getShippingOptions()` dan `getCheckoutQuote()` juga menghitung berat dan membuat `ShippingQuote` tanpa memeriksa `product.status === 'PUBLISHED'`.
- **Strategi Locking yang Kompatibel (Phase 7 & Admin CMS Phase 13):**
  - Di dalam `$transaction` pada `createOrder()`, urutkan `cart.items` secara deterministik (`variantId` asc) sebelum locking untuk mencegah deadlock.
  - Pertahankan `SELECT id FROM "ProductVariant" WHERE id = ... FOR UPDATE`, lalu baca ulang `variant` beserta `product: { select: { id: true, name: true, status: true, price: true, weightGrams: true } }` (atau `SELECT status FROM "Product" WHERE id = ... FOR UPDATE` / `FOR SHARE` sebelum `productVariant` update) di dalam transaksi yang sama. Jika `!variant || !variant.isAvailable || variant.product.status !== 'PUBLISHED'`, lempar `BadRequestException` sehingga seluruh transaksi di-rollback (0 order, 0 reservasi, 0 payment session, snapshot order historis tetap utuh).

---

## 7. Cart Management Assessment

- `CartService.addItem()` memverifikasi kepemilikan varian-produk (`where: { id: dto.variantId, productId: dto.productId }`), status `PUBLISHED`, `variant.isAvailable`, dan merging item duplikat (`existingQty + dto.quantity <= availableStock`).
- `CartService.updateItem()` mengikat query pada `cart: { userId }`, menghapus item bila `quantity <= 0`, dan mengecek `availableStock`, tetapi **belum** mengecek `variant.isAvailable` atau `product.status === 'PUBLISHED'` (`AUD-05`).
- `CartService.getCart()` mengecek `isAvailable: item.variant.isAvailable && availableStock > 0`, tetapi **belum** memasukkan `item.product.status === 'PUBLISHED'` (`AUD-05`).
- Pada Flutter (`CartNotifier` & `CartScreen`): `updateQuantity`, `removeItem`, dan `clearCart` memicu `AsyncValue.loading()` dan `AsyncValue.guard(...)` sehingga menghilangkan daftar item dan menampilkan error screen apabila API gagal, alih-alih mempertahankan state valid sebelumnya + menampilkan `SnackBar` seperti pola `addItem` (`CART-01`). Selain itu tombol `+` tidak dinonaktifkan saat `item.quantity >= item.availableStock` atau `!item.isAvailable` (`CART-02`).

---

## 8. Inventory & Variant Consistency

- `ProductVariant` menggunakan `inventoryQuantity`, `reservedQuantity`, `isAvailable`, dan `priceOverride`.
- Formula `available = inventoryQuantity - reservedQuantity` konsisten di `CatalogService`, `CartService`, dan `CheckoutService` (tidak menghitung reservasi dua kali).
- `CheckoutService.createOrder()` melakukan `SELECT ... FOR UPDATE` per `ProductVariant`, mengecek `available < item.quantity`, lalu menaikkan `reservedQuantity` dan mencatat `InventoryMovement` (`RESERVATION`) di transaksi yang sama.
- **Catatan Concurrency (`AUD-04`):** `cart.items` belum diurutkan (`orderBy: { variantId: 'asc' }`) sebelum `FOR UPDATE`, berisiko *lock-order deadlock* jika dua checkout bersamaan memproses varian yang sama dalam urutan berlawanan.

---

## 9. Pricing & Checkout Calculation

- Backend adalah *single source of truth*: `unitPrice = Number(variant.priceOverride ?? product.price)`.
- `subtotal`, `shippingFee` (dari `ShippingQuoteService`), `discountAmount = 0`, dan `totalAmount = subtotal + shippingFee - discountAmount` dihitung sepenuhnya di server (`IDR`).
- `ValidationPipe` global (`whitelist: true`, `forbidNonWhitelisted: true`) menolak field harga/ongkir kiriman client pada `ShippingQuoteDto` dan `CreateOrderDto`.
- Order snapshot (`OrderItem.unitPrice`, `OrderItem.lineTotal`, `Order.subtotal`, `Order.shippingFee`, `Order.totalAmount`) disimpan permanen pada pembuatan order sehingga perubahan harga produk di masa depan tidak mengubah order historis.

---

## 10. Shipping Address Assessment

- Backend `AddressesService` mengelola CRUD lengkap per `userId`, menjaga `isDefault` secara transaksional, dan mempromosikan alamat terbaru saat alamat default dihapus.
- `CheckoutService` selalu memfilter `where: { id: addressId, userId }` dan menyimpan `shippingAddressSnapshot` di `Order`.
- Pada Flutter: `addressesAsync` yang error disembunyikan di balik `_buildAddAddressPrompt()` (`CHK-04`), dan UI baru menyediakan pilih & tambah alamat (belum ada UI edit/delete/set-default meski method `AddressListNotifier` tersedia). `AddressesController` juga belum memasang `ParseUUIDPipe` pada `:id` (`AUD-03`).

---

## 11. Shipping Quote Assessment

- `ShippingQuoteService` menghitung `billableWeightKg = Math.max(1, Math.ceil(totalWeightGrams / 1000))`, `cartHash` (SHA-256 varian, qty, unitPrice, weight), dan TTL `15` menit.
- Dalam `createOrder()`, jika `quoteId` diberikan, quote dikunci dengan `FOR UPDATE`, divalidasi kepemilikan (`userId`), `consumedAt === null`, `expiresAt > now`, kecocokan `addressId`, `cartHash`, `courierCode`/`serviceCode`, serta `shippingFee`, lalu dikonsumsi secara atomik (`updateMany` + `consumedAt`).
- **Gap:** Pada backend, `quoteId` masih opsional (`AUD-01`) dan `getCheckoutQuote()` tidak mengecek `product.status === 'PUBLISHED'` atau stok (`AUD-02`). Pada Flutter, `checkoutQuoteProvider` / `shippingOptionsProvider` tidak memantau `cartNotifierProvider` (`CHK-01`) dan ganti alamat tidak mengosongkan `selectedShippingOptionProvider` (`CHK-02`).

---

## 12. Order Creation & Transaction Assessment

- Seluruh langkah `createOrder()` (validasi alamat, lock varian, reservasi stok, validasi & konsumsi quote, pembuatan `Order` + `OrderItem` + `InventoryMovement`, dan `cartItem.deleteMany`) berada dalam satu `prisma.$transaction`.
- Jika salah satu langkah gagal (misal stok kurang atau produk tidak valid), seluruh transaksi rollback: stok tidak ter-reserve dan keranjang tetap utuh.
- **Risiko minor (`AUD-06`):** `orderNumber` acak 4 karakter alfanumerik belum memiliki mekanisme retry jika terjadi tabrakan `@unique`.

---

## 13. Idempotency & Duplicate Prevention

- **Backend (`AUD-01`):** `CreateOrderDto` dan tabel `Order` belum memiliki `idempotencyKey`. Proteksi duplikasi saat ini bergantung pada konsumsi satu kali `ShippingQuote.consumedAt`, namun karena `quoteId` bersifat `@IsOptional()` di `CreateOrderDto`, request tanpa `quoteId` (atau dengan quote baru) dapat membuat order ganda saat double-click atau network retry.
- **Flutter:** `CheckoutScreen` menonaktifkan tombol `PLACE ORDER` melalui `_isSubmitting`, namun `_placeOrder()` belum memiliki guard `if (_isSubmitting) return;` di baris awal dan `EditorialBackButton` tetap aktif selama proses submit.

---

## 14. Flutter Integration Assessment

- **Ditemukan:** `CartScreen` & `CheckoutScreen` mengikuti Light Sage Luxury Editorial dengan breakpoint desktop (`>=900px` / `>=960px`, `maxWidth: 1120`) yang rapi.
- **Gap Fungsional & Lifecycle:** `D7-01A/B` (isolation), `CART-01` (mutation error wipes cart), `CART-02` (max stock / unavailable item guard), `CHK-01` (quote stale on cart edit), `CHK-02` (shipping option stale on address switch), `CHK-03` (`context.pop()` tanpa `canPop()` + empty cart guard pada `/checkout`), `CHK-04` (error state alamat), `CHK-05` (`addPostFrameCallback` tanpa `mounted` check).
- **Responsive & Accessibility:** `_showAddressSelectionModal` tidak scrollable (berisiko overflow pada tinggi `640px`), row discount pada `_buildSummaryCard` tanpa `Expanded`/`Flexible` (`320px`), dan tombol stepper/hapus cart (`36x36`) serta link `CHANGE` alamat `< 48x48dp` (`UI-01`, `A11Y-01`).

---

## 15. Backend API Contract Matrix

Semua endpoint di bawah prefix `/api/v1` menggunakan `@UseGuards(AccessTokenGuard)` (validasi JWT, sesi aktif `revokedAt === null`, `user.status === 'ACTIVE'`, `role`, `passwordChangedAt`) dan global `ValidationPipe({ whitelist: true, forbidNonWhitelisted: true, transform: true })`:

| Method & Route | Handler | Request DTO / Params | Validasi & Gap |
|---|---|---|---|
| `GET /cart` | `CartController.getCart` | — | Scoped `userId`; `isAvailable` belum cek `product.status` |
| `POST /cart/items` | `CartController.addItem` | `AddCartItemDto` (`productId`, `variantId` UUID, `quantity` Int >= 1) | Cek `PUBLISHED`, `isAvailable`, `availableStock`, varian-produk match |
| `PATCH /cart/items/:id` | `CartController.updateItem` | `:id` (**tanpa `ParseUUIDPipe`**), `UpdateCartItemDto` (`quantity` >= 0) | Invalid UUID -> `500`; belum cek `PUBLISHED`/`isAvailable` |
| `DELETE /cart/items/:id` | `CartController.removeItem` | `:id` (**tanpa `ParseUUIDPipe`**) | Invalid UUID -> `500` |
| `DELETE /cart` | `CartController.clearCart` | — | Scoped `userId` |
| `POST /cart/validate` | `CartController.validateCart` | — | Cek `PUBLISHED`, `isAvailable`, `availableStock` |
| `GET /checkout/shipping-options/:addressId` | `CheckoutController.getShippingOptions` | `:addressId` (**tanpa `ParseUUIDPipe`**) | Invalid UUID -> `500`; belum cek `product.status` |
| `POST /checkout/quote` | `CheckoutController.getQuote` | `ShippingQuoteDto` (`addressId` UUID, `courierCode`, `serviceCode`) | Belum cek `product.status` & `availableStock` |
| `POST /checkout/orders` | `CheckoutController.createOrder` | `CreateOrderDto` (`addressId`, `courierCode`, `serviceCode`, optional `quoteId`, `notes`) | **Gap `D7-02`** (`product.status`), optional `quoteId`, tanpa `idempotencyKey` |
| `GET /addresses` | `AddressesController.getAddresses` | — | Scoped `userId` |
| `GET /addresses/:id` | `AddressesController.getAddressById` | `:id` (**tanpa `ParseUUIDPipe`**) | Invalid UUID -> `500` |
| `POST /addresses` | `AddressesController.createAddress` | `CreateAddressDto` | Scoped `userId` |
| `PATCH /addresses/:id` | `AddressesController.updateAddress` | `:id` (**tanpa `ParseUUIDPipe`**), `UpdateAddressDto` | Invalid UUID -> `500`; truthy check di `updateAddress` |
| `POST /addresses/:id/default` | `AddressesController.setDefault` | `:id` (**tanpa `ParseUUIDPipe`**) | Invalid UUID -> `500` |
| `DELETE /addresses/:id` | `AddressesController.deleteAddress` | `:id` (**tanpa `ParseUUIDPipe`**) | Invalid UUID -> `500` |

---

## 16. Security & Ownership Assessment

- Kepemilikan resource di database (`Cart`, `CartItem`, `UserAddress`, `ShippingQuote`, `Order`) seluruhnya terikat `userId` dari JWT `AccessTokenGuard`.
- Manipulasi harga & ongkos kirim dari client tertolak oleh `ValidationPipe` (`forbidNonWhitelisted`) dan kalkulasi ulang penuh di server.
- Kelemahan keamanan utama saat ini adalah **client-side account state leak (`D7-01`)**, **unpublished product checkout bypass (`D7-02`)**, dan **HTTP 500 dari malformed UUID (`AUD-03`)**.

---

## 17. Database Schema Assessment

- Model `Cart`, `CartItem`, `Product`, `ProductVariant`, `Order`, `OrderItem`, `UserAddress`, `ShippingQuote`, `Shipment`, dan `InventoryMovement` pada `prisma/schema.prisma` sudah memiliki relasi, foreign key, dan unique constraint (`CartItem(cartId, variantId)`, `Order.orderNumber`) yang memadai untuk Phase 7.
- **Keputusan Schema:** **Tidak diperlukan migration ke-8.** Seluruh perbaikan `D7-01`, `D7-02`, dan bug P1–P2 dapat diselesaikan menggunakan `7` migrations yang ada (untuk idempotency tanpa migration baru, `quoteId` dapat diwajibkan atau menggunakan mekanisme quote/client-token non-destruktif; jika `Order.idempotencyKey` dirasa wajib di masa depan, akan diajukan secara terpisah).

---

## 18. Existing Phase 8 Regression Evidence

Berdasarkan `docs/PHASE_E7_FINAL_PAYMENT_LOGISTICS_REGRESSION_REPORT.md` (commit `6201d71e`, diverifikasi ulang pada baseline Phase 6 commit `90ba067a`):
- **Backend Jest:** `40/40` suites (`200/200` tests) pada E7; meningkat menjadi `45/45` suites (`243/243` tests) pada Phase 6.
- **Isolated PostgreSQL QA:** Payment & Concurrency QA `12/12` (`80/80` concurrency iterations) dan Shipping QA `3/3` PASS.
- **Shipping & Android UAT:** Shipping test matrix E6 `20/20` PASS; Android `Pixel_7` Xendit Sandbox UAT E4 `16/16` PASS (bukti historis).
- Seluruh arsitektur payment lifecycle dan shipping lifecycle Phase 8 tetap dipertahankan utuh pada Phase 7.

---

## 19. Defect Matrix P0–P3

| ID | Priority | Scope | Deskripsi Singkat |
|---|---|---|---|
| **D7-01A** | **P0** | Flutter | `CartNotifier`, `cartItemCountProvider`, `addressesProvider`, `selectedAddressIdProvider`, `shippingOptionsProvider`, `selectedShippingOptionProvider`, `checkoutQuoteProvider`, `selectedPaymentChannelProvider` tidak terikat `authControllerProvider` / tidak dibersihkan saat logout, 401, atau switch akun. |
| **D7-02** | **P0** | Backend | `CheckoutService.createOrder()` tidak memeriksa `product.status === 'PUBLISHED'` dan tidak me-refresh/mengunci `Product` dalam transaksi sebelum reservasi stok. |
| **D7-01B** | **P1** | Flutter | `CartNotifier` tidak memiliki `requestUserId` guard terhadap *stale async responses*. |
| **AUD-01** | **P1** | Backend | `CreateOrderDto.quoteId` masih `@IsOptional()` & belum ada proteksi idempotency order tanpa quote. |
| **AUD-02** | **P1** | Backend | `getCheckoutQuote()` & `getShippingOptions()` tidak memvalidasi `product.status === 'PUBLISHED'`, `variant.isAvailable`, & stok. |
| **CART-01** | **P1** | Flutter | `updateQuantity`/`removeItem`/`clearCart` memakai `AsyncValue.loading()` + `AsyncValue.guard`, menghilangkan cart saat error API. |
| **CART-02** | **P1** | Flutter | `CartScreen` tidak mendisable `+` pada `availableStock` dan tidak memblokir item `!isAvailable`. |
| **CHK-01** | **P1** | Flutter | `checkoutQuoteProvider` & `shippingOptionsProvider` tidak memantau perubahan `cartNotifierProvider`. |
| **CHK-02** | **P1** | Flutter | Perubahan `selectedAddressIdProvider` tidak mereset `selectedShippingOptionProvider`. |
| **AUD-03** | **P2** | Backend | Path param `:id` & `:addressId` pada `CartController`, `CheckoutController`, `AddressesController` tanpa `ParseUUIDPipe` (HTTP 500 pada UUID invalid). |
| **AUD-04** | **P2** | Backend | Lock `ProductVariant FOR UPDATE` di `createOrder()` belum diurutkan deterministik (`variantId` asc). |
| **AUD-05** | **P2** | Backend | `CartService.getCart()` (`isAvailable`) & `updateItem()` belum memeriksa `product.status === 'PUBLISHED'`. |
| **CHK-03** | **P2** | Flutter | `CheckoutScreen` `context.pop()` tanpa `canPop()` dan `/checkout` tetap aktif saat cart kosong. |
| **CHK-04** | **P2** | Flutter | Error load alamat tersembunyi di balik prompt tambah alamat; tidak ada UI retry. |
| **CHK-05** | **P2** | Flutter | `addPostFrameCallback` di `CheckoutScreen` tanpa `mounted` check. |
| **UI-01** | **P2** | Flutter | `_showAddressSelectionModal` tidak scrollable (`640px` overflow) & discount row tanpa `Expanded`/`Flexible` (`320px`). |
| **A11Y-01** | **P2** | Flutter | Stepper/delete cart (`36x36`) & `CHANGE` address `< 48x48dp`. |
| **AUD-06** | **P3** | Backend | `orderNumber` 4-char random tanpa collision retry. |
| **AUD-07** | **P3** | Backend | `CartService.addItem` read-then-write non-transaksional & `AddressesService.updateAddress` truthy checks. |
| **TST-01** | **P3** | Flutter | Test Cart/Checkout baru 3 unit test dasar. |

---

## 20. Proposed Minimal Fixes (Untuk Persetujuan Stage 7.2–7.9)

1. **Perbaikan `D7-01A/B` (Account Isolation Flutter):**
   - Ikat `CartNotifier.build()`, `addressesProvider`, `shippingOptionsProvider`, dan `checkoutQuoteProvider` ke `authControllerProvider` (`userId`), serta tambahkan `requestUserId` guard pada semua mutasi/refresh `CartNotifier`.
   - Tambahkan invalidasi/reset `cartNotifierProvider`, `addressesProvider`, `selectedAddressIdProvider`, `selectedShippingOptionProvider`, dan `selectedPaymentChannelProvider` pada `AuthController` (`logout`, `onSessionExpired`, pergantian user di `login`/`register`).
2. **Perbaikan `D7-02` & `AUD-01`–`AUD-05` (Backend Hardening):**
   - Di `CheckoutService.createOrder()`, urutkan `cart.items` berdasarkan `variantId`, kunci `ProductVariant FOR UPDATE`, re-read `variant` beserta `product` (`status`, `price`, `weightGrams`), dan tolak dengan `BadRequestException` bila `variant.product.status !== 'PUBLISHED'`.
   - Validasi `product.status === 'PUBLISHED'`, `variant.isAvailable`, dan `availableStock` pada `getShippingOptions()`, `getCheckoutQuote()`, `CartService.getCart()` (`isAvailable`), serta `CartService.updateItem()`.
   - Tambahkan `new ParseUUIDPipe()` pada `:id` / `:addressId` di `CartController`, `CheckoutController`, dan `AddressesController`.
   - Wajibkan `quoteId` atau cegah duplicate submission tanpa quote pada `CreateOrderDto` / `createOrder()` (tanpa migration baru, pertahankan kompatibilitas test existing dengan `quoteId` atau TTL lock).
3. **Perbaikan `CART-01`, `CART-02`, `CHK-01`–`CHK-05`, `UI-01`, `A11Y-01` (Flutter Cart & Checkout):**
   - Ubah `updateQuantity`, `removeItem`, `clearCart` pada `CartNotifier` agar mempertahankan `previous` `CartModel` saat gagal dan melakukan `rethrow` ke `CartScreen` untuk menampilkan `SnackBar`.
   - Nonaktifkan tombol `+` bila `quantity >= availableStock` atau `!isAvailable`, serta nonaktifkan `PROCEED TO CHECKOUT` bila ada item tidak tersedia.
   - Tambahkan `ref.watch(cartNotifierProvider)` pada `checkoutQuoteProvider` / `shippingOptionsProvider` (keyed by cart signature/weight) dan reset `selectedShippingOptionProvider` saat `selectedAddressIdProvider` berubah.
   - Tambahkan `mounted` check di `addPostFrameCallback`, `canPop()` fallback + empty cart guard di `CheckoutScreen`, error+retry state pada `addressesAsync`, `SingleChildScrollView` pada modal alamat, `Expanded`/`Flexible` pada discount row, dan perbesar touch target minimal `44–48dp`.

---

## 21. Test Matrix (`P7-TC01`–`P7-TC44`)

- **Cart Core & Isolation (`P7-TC01`–`P7-TC13`):** Add valid variant, duplicate merge, update qty, invalid qty (`0`/negatif/non-int), exceed stock, remove item, empty cart, backend persistence, cross-user rejection, logout clears client cart, Account A→B switch tanpa reload, stale async `requestUserId` guard, session expiration `401` clears cart.
- **Pricing & Product Status (`P7-TC14`–`P7-TC20`):** Variant `priceOverride`, client price manipulation rejection (`400`), price change reflected on checkout, unpublished (`DRAFT`/`ARCHIVED`) checkout rejection (`D7-02`), invalid variant (`404`), out-of-stock checkout (`400`), concurrent inventory reservation (`FOR UPDATE`).
- **Address & Shipping Quote (`P7-TC21`–`P7-TC30`):** Valid address, cross-user address (`404`), deleted/invalid address, valid quote, expired quote, cross-user quote (`403`), cart change invalidates quote, address change invalidates quote, quote reuse rejection, shipping cost manipulation rejection.
- **Order Creation, Flutter UX & Regression (`P7-TC31`–`P7-TC44`):** Grand total accuracy, order creation, empty checkout rejection, duplicate submission prevention, concurrent order creation, transaction rollback on failure, failed checkout preserves cart, successful checkout cart cleanup, checkout account isolation, Flutter loading/error states, responsive `320x640`/`390x844`/`1280x800`, Phase 8 payment & shipping regression, historical order snapshot integrity.

---

## 22. Isolated PostgreSQL QA Plan

- **Target Database:** `wardrobe_sense_phase7_qa_test` (menggunakan `7` migrations existing, tanpa menyentuh `wardrobe_sense`).
- **Synthetic Fixtures:** 2 akun customer (A & B), produk `PUBLISHED`, `DRAFT`, dan `ARCHIVED`, varian dengan `priceOverride`, in-stock, out-of-stock, partially reserved, alamat akun A & B, serta `ShippingQuote` valid & expired.
- **Verifikasi:** Isolasi kepemilikan cart/alamat/quote, penolakan checkout `DRAFT`/`ARCHIVED` (`D7-02`), akurasi harga & stok, konsumsi `ShippingQuote` tunggal, rollback transaksi saat error, serta *concurrent checkout* pada varian yang sama tanpa overselling/deadlock.

---

## 23. Targeted Browser UAT Plan

- **UAT A — Cart Management:** Add, update qty, remove, verifikasi subtotal, refresh browser.
- **UAT B — Mandatory Cart Isolation:** Login Account A (bag berisi item) → logout → login Account B tanpa reload → pastikan bag & badge B kosong/terisolasi → login kembali Account A → pastikan persistence.
- **UAT C — Shipping Address & Quote:** Pilih alamat, ambil quote, ubah qty, ubah alamat, verifikasi quote refresh otomatis.
- **UAT D — Checkout (`MOCK`):** Order summary, grand total, cegah double submit, buat synthetic order.
- **UAT E — Invalid Checkout:** Unpublished product, out-of-stock, expired quote, invalid qty, recovery saat gagal.
- **UAT F — Responsive Layout:** `320x640`, `390x844`, `1280x800`, loading/empty/error states.

---

## 24. Definition of Done (Phase 7)

1. Seluruh perbaikan `D7-01`, `D7-02`, serta defect P1–P2 yang disetujui diimplementasikan tanpa migration ke-8.
2. Seluruh test matrix `P7-TC01`–`P7-TC44` lulus melalui backend Jest + HTTP tests, Flutter tests, Isolated PostgreSQL QA (`wardrobe_sense_phase7_qa_test`), dan Targeted Browser UAT A–F.
3. Tidak ada regresi pada Phase 2–6 maupun payment/shipping Phase 8 (`tsc`, `lint`, `build`, `flutter analyze`, `flutter build web` PASS).

---

## 25. Remaining Risks

- Selama `Order.idempotencyKey` belum ditambahkan lewat migration di masa depan, proteksi double-submit backend mengandalkan validasi & konsumsi satu kali `ShippingQuote` (memerlukan `quoteId` wajib pada `CreateOrderDto` atau validasi eksplisit).
- Fitur lanjutan seperti promo/voucher engine, edit alamat lengkap di mobile, real courier API, dan Admin CMS tetap berada di luar scope Phase 7.

---

## 26. Updated Phase 0–14 Roadmap

| Phase | Nama Phase | Progress Saat Ini | Status |
|---|---|---|---|
| 0–1 | Architecture & Foundation | 95% | Verified |
| 2–5 | Auth, Wardrobe, Recommendations, AI Stylist & Vision | 95–100% | Closed / GO for Demo Scope |
| 6 | Fashion Commerce Catalog | 100% | Closed for Demo Scope (`90ba067a`) |
| 7 | Cart & Checkout | **100%** | **CLOSED / GO for Demo Scope (Stage 7.2–7.9 Selesai)** |
| 8 | Payments & Logistics | 90% | Closed for Demo Scope |
| 11 | Testing & Verification | 98% | Active |
| 13–14 | Admin Web & Future Extensions | Deferred | Deferred |

---

## 27. Ringkasan Implementasi & Defect Resolution Matrix P0–P3 (Stage 7.2–7.9)

| ID | Priority | Status | Ringkasan Perbaikan |
|---|---|---|---|
| **D7-01A** | **P0** | **RESOLVED** | `CartNotifier`, `AddressListNotifier`, `shippingOptionsProvider`, `SelectedShippingOptionNotifier`, `checkoutQuoteProvider`, dan `SelectedPaymentChannelNotifier` kini memantau `authControllerProvider.select((s) => s.userId)`, dan `AuthController` meng-invalidate seluruhnya pada `logout()`, `onSessionExpired()`, serta pergantian user. |
| **D7-01B** | **P1** | **RESOLVED** | `CartNotifier` (`build`, `refreshCart`, `addItem`, `updateQuantity`, `removeItem`, `clearCart`), `AddressListNotifier`, `shippingOptionsProvider`, dan `checkoutQuoteProvider` menggunakan `requestUserId` guard untuk membuang *stale async response*. |
| **D7-02** | **P0** | **RESOLVED** | `CheckoutService.createOrder()` kini me-refresh `ProductVariant` beserta `Product` di dalam `$transaction` setelah `FOR SHARE` (`Product`) & `FOR UPDATE` (`ProductVariant`), dan memvalidasi `productStatus === 'PUBLISHED'` melalui `assertCheckoutItemPurchasable()`. |
| **AUD-01** | **P1** | **RESOLVED (Duplicate Prevention)** | `CreateOrderDto.quoteId` wajib (`@IsUUID()`, `@IsNotEmpty()`), dan `createOrder()` menolak request tanpa `quoteId` untuk mencegah bypass proteksi sekali-pakai `ShippingQuote`. |
| **AUD-02** | **P1** | **RESOLVED** | `getShippingOptions()` dan `getCheckoutQuote()` memvalidasi `PUBLISHED`, `variant.isAvailable`, kepemilikan varian, dan `availableStock` sebelum membuat `ShippingQuote`. |
| **CART-01** | **P1** | **RESOLVED** | `updateQuantity()`, `removeItem()`, dan `clearCart()` mempertahankan `previous` `CartModel` saat gagal dan melakukan `rethrow` ke `CartScreen` (`_pendingItemIds`/`_isClearing` + `SnackBar`). |
| **CART-02** | **P1** | **RESOLVED** | `CartScreen` menonaktifkan `+` saat `quantity >= availableStock` atau `!isAvailable`, menandai item unavailable, tetap mengizinkan hapus item, dan menonaktifkan `PROCEED TO CHECKOUT` bila ada item tidak tersedia. |
| **CHK-01 / CHK-02** | **P1** | **RESOLVED** | `shippingOptionsProvider` & `checkoutQuoteProvider` memantau signature cart (`variantId:quantity`), dan `SelectedShippingOptionNotifier` mereset pilihan kurir saat `selectedAddressIdProvider` atau `userId` berubah. |
| **AUD-03** | **P2** | **RESOLVED** | `ParseUUIDPipe` ditambahkan pada `:id` & `:addressId` di `CartController`, `CheckoutController`, dan `AddressesController` (HTTP `400`, 0 Prisma `P2023`). |
| **AUD-04** | **P2** | **RESOLVED** | `createOrder()` mengurutkan `productId` dan `variantId` secara ascending sebelum `FOR SHARE` / `FOR UPDATE`. |
| **AUD-05** | **P2** | **RESOLVED** | `CartService.getCart()` (`isAvailable`) dan `updateItem()` (`quantity > 0`) memvalidasi `product.status === 'PUBLISHED'` dan `variant.isAvailable` (penghapusan `quantity <= 0` tetap diizinkan). |
| **CHK-03 / CHK-04 / CHK-05** | **P2** | **RESOLVED** | `CheckoutScreen` menambahkan `canPop()` fallback, empty-bag guard, error+`Retry` untuk alamat, `mounted` check di `addPostFrameCallback`, dan guard `_isSubmitting` + `quoteId` pada `PLACE ORDER`. |
| **UI-01 / A11Y-01** | **P2** | **RESOLVED** | `_showAddressSelectionModal` scrollable (`SafeArea` + `SingleChildScrollView`), discount row fleksibel (`Expanded`/`Flexible`), serta stepper/hapus cart & `CHANGE` alamat memenuhi touch target `48x48dp`. |
| **AUD-06 / AUD-07** | **P3** | **RESOLVED** | `orderNumber` 6-char hex (`randomBytes(3)`) dengan bounded check `3x`; `CartService.addItem()` berjalan dalam `$transaction` + `FOR UPDATE` pada `Cart`; `AddressesService.updateAddress()` memakai `!== undefined`. |

---

## 28. Locking Strategy & Duplicate Prevention vs Full Idempotency

- **Product & Variant Locking Contract (Admin CMS Phase 13 Compatible):**
  - Di dalam `CheckoutService.createOrder()` `$transaction`, `uniqueProductIds` (terurut ascending) dikunci dengan `SELECT id FROM "Product" WHERE id = $id::uuid FOR SHARE`, lalu `sortedCartItems` (terurut `variantId` ascending) dikunci dengan `SELECT id FROM "ProductVariant" WHERE id = $id::uuid FOR UPDATE`.
  - Admin CMS Phase 13 yang mengubah `Product.status` atau `ProductVariant` wajib menghormati lock row PostgreSQL dalam transaksi singkat agar tidak menabrak urutan lock checkout.
- **Duplicate Order Prevention vs Full Idempotent Replay:**
  - Dengan mewajibkan `quoteId` pada `CreateOrderDto` dan mengonsumsi `ShippingQuote.consumedAt` secara atomik (`updateMany` + `FOR UPDATE`), sistem menjamin **duplicate order prevention** (permintaan duplikat/konkuren ditolak dengan HTTP `400`, tanpa double order atau double reservation).
  - **Full idempotent replay** (mengembalikan response order sebelumnya untuk request retry jaringan identik) belum didukung tanpa migration baru (`Order.idempotencyKey` `@unique`) dan tetap tercatat sebagai *remaining limitation*.

---

## 29. Automated Verification Results (Stage 7.7)

- **Backend (`wardrobe_sense/backend`):**
  - `npx prisma validate` & `npx prisma migrate status`: PASS (`7/7` migrations up to date, tanpa migration ke-8).
  - `npx tsc -p tsconfig.build.json --noEmit`: PASS (`0` errors).
  - `npm run lint` (`oxlint --type-aware`): PASS (`0` errors, hanya 20 pre-existing warnings).
  - `npm run build`: PASS.
  - `npm test -- --maxWorkers=4`: **46/46 suites, 249/249 tests passed** (termasuk `src/checkout/phase7-cart-checkout.spec.ts`).
- **Flutter (`wardrobe_sense/mobile`):**
  - `flutter analyze --no-pub`: **0 issues**.
  - `flutter test --no-pub`: **189/189 tests passed** (termasuk `test/features/checkout/phase7_cart_checkout_test.dart` `P7-FL-01`–`P7-FL-05`).
  - `flutter build web --no-pub --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1`: **PASS** (`Built build\web`).

---

## 30. Isolated PostgreSQL QA Evidence (Stage 7.8)

- **Target Database:** `wardrobe_sense_phase7_qa_test` (`7/7` migrations via `prisma migrate deploy`).
- **Script:** `backend/test/phase7-cart-checkout-qa.integration.ts` -> **`PHASE7_REAL_DB_QA_PASSED`**.
- **12/12 Mandatory Assertions Verified:** cross-user address & cart rejection (`404`), `PUBLISHED -> DRAFT` checkout rejection (`400`) dengan `0` order / `0` payment / `0` reservation & cart tetap utuh, `priceOverride` subtotal (`900.000`), concurrent duplicate `quoteId` (`1` fulfilled, `1` rejected, `consumedAt` terisi), concurrent race User A vs User B untuk stok terakhir (`1` fulfilled, `1` rejected, `available >= 0`), `OrdersService.cancelOrder` melepaskan `reservedQuantity`, serta immutability snapshot `OrderItem.unitPrice` & `Order.shippingAddressSnapshot`.

---

## 31. Targeted Browser UAT A–F Evidence (Stage 7.9)

Dijalankan pada Chrome (`http://127.0.0.1:54321`, backend `http://127.0.0.1:3000/api/v1` terhubung ke database terisolasi `wardrobe_sense_phase7_qa_test` dengan `PAYMENT_PROVIDER=MOCK`, `SHIPPING_PROVIDER=MOCK`, `EMAIL_PROVIDER=MOCK`; setelah selesai backend dikembalikan ke `wardrobe_sense` lokal):

- **UAT A — Cart Management:** **PASS** — `UAT Linen Overshirt` (`priceOverride` `Rp 450.000`), increment `1 -> 2 -> 3` (`Rp 1.350.000`), `+` disabled pada stok maks (`3`), persistence setelah `page.reload()`, decrement kembali ke `1` (`Rp 450.000`).
- **UAT B — Mandatory Account Isolation (No Reload):** **PASS** — Logout Account A (`p7_uat_a@example.com`), daftar/login Account B (`p7_uat_b@example.com`) tanpa reload: Shopping Bag badge `0`, `'Your Bag is Empty'`, tanpa alamat/quote/payment A. Login kembali Account A tanpa reload: badge `1` dan bag `Rp 450.000` langsung pulih. *(Perlindungan stale async response diverifikasi oleh `P7-FL-02` menggunakan `Completer`.)*
- **UAT C & D — Shipping Address, Quote Refresh & Checkout (`MOCK`):** **PASS** — Tambah Address 1 (Jakarta Selatan), qty `1 -> 2` merefresh quote (`1000g`, `Rp 900.000` + `Rp 12.000` = `Rp 912.000`), switch ke Address 2 (Bandung `40111`) mereset & memuat ulang kurir Bandung (`Rp 22.000`), `PLACE ORDER` membuat tepat 1 order `WS-20261214-18C8A7` (`PENDING_PAYMENT`, `totalAmount: 922000`), lanjut ke `PAYMENT & CONFIRMATION`, dan Shopping Bag bersih (`0` item).
- **UAT E — Invalid Checkout (`ARCHIVED`):** **PASS** — `UAT Archive Blazer` diubah ke `ARCHIVED` di `wardrobe_sense_phase7_qa_test` saat berada di Checkout; `PLACE ORDER` ditolak dengan **HTTP `400`** (`"Product UAT Archive Blazer is no longer available for purchase."`), `My Orders` tetap hanya memiliki `1` order, dan setelah `GET /api/v1/cart` refresh item tampil `'Currently unavailable — remove to checkout'` dengan `PROCEED TO CHECKOUT` disabled lalu berhasil dihapus (`DELETE -> 200`).
  - *Temuan UX minor:* Saat `createOrder` gagal HTTP 400 di `CheckoutScreen`, klik `Back` ke `CartScreen` belum memicu `refreshCart()` otomatis sampai halaman di-refresh.
- **UAT F — Responsive & Network Health:** **PASS** — `1280x800`, `390x844`, dan `320x640` pada Shopping Bag & Checkout tampil dengan `0` horizontal overflow, `0` clipped text, `0` console errors, dan `0` HTTP `500`.

---

## 32. P7-TC01–P7-TC44 Final Evidence Matrix

| Range | Skenario | Bukti Terverifikasi |
|---|---|---|
| `P7-TC01`–`P7-TC09` | Cart CRUD, stock limit, invalid UUID/qty, cross-user isolation | `cart.service.spec.ts`, `phase7-cart-checkout.spec.ts`, `phase7-cart-checkout-qa.integration.ts`, UAT A |
| `P7-TC10`–`P7-TC13` | Logout, A→B switch, stale async guard, 401 session expiry | `phase7_cart_checkout_test.dart` (`P7-FL-01`, `P7-FL-02`), UAT B |
| `P7-TC14`–`P7-TC20` | `priceOverride`, price manipulation, `DRAFT`/`ARCHIVED` rejection, concurrent reservation | `phase7-cart-checkout.spec.ts`, `phase7-cart-checkout-qa.integration.ts`, UAT E |
| `P7-TC21`–`P7-TC30` | Address ownership, quote TTL/consumption, cart/address invalidation, cost manipulation | `shipping-e6.spec.ts`, `phase7-cart-checkout.spec.ts`, `phase7_cart_checkout_test.dart` (`P7-FL-04`), UAT C |
| `P7-TC31`–`P7-TC44` | Authoritative total, single order, rollback, cart cleanup, Flutter UX/responsive, Phase 8 regression, snapshots | `checkout.service.spec.ts`, `shipping-e6.spec.ts`, `phase7-cart-checkout-qa.integration.ts`, `phase7_cart_checkout_test.dart`, UAT D & F |

---

## 33. Phase 6 Conditional GO Closure Assessment & Final Decision

- **Penutupan 2 Mandatory Phase 7 Findings dari Phase 6.10:**
  1. `CartNotifier` auth-binding (`D7-01A/B`) -> **CLOSED & VERIFIED** (`P7-FL-01`, `P7-FL-02`, UAT B).
  2. `CheckoutService.createOrder` `PUBLISHED` validation (`D7-02`) -> **CLOSED & VERIFIED** (`phase7-cart-checkout.spec.ts`, `PHASE7_REAL_DB_QA_PASSED`, UAT E).
- **Keputusan Akhir Phase 7:** **GO — Phase 7 (Cart & Checkout Completion) Ditutup untuk Scope Demo (100%).**

---

## 34. Exact Recommended Git Staging List (`23` File Fungsional; 0 `.env`/Secret)

*(Total `git status --short`: `19` modified fungsional + `4` untracked fungsional = **`23` file fungsional**, terpisah dari **`44` file `.freezed.dart`/`.g.dart` CRLF-only noise** yang **tidak** boleh di-stage.)*

1. `backend/src/addresses/addresses.controller.ts`
2. `backend/src/addresses/addresses.service.ts`
3. `backend/src/cart/cart.controller.ts`
4. `backend/src/cart/cart.service.ts`
5. `backend/src/checkout/checkout.controller.ts`
6. `backend/src/checkout/checkout.service.spec.ts`
7. `backend/src/checkout/checkout.service.ts`
8. `backend/src/checkout/dto/create-order.dto.ts`
9. `backend/src/checkout/phase7-cart-checkout.spec.ts`
10. `backend/src/checkout/shipping-e6.spec.ts`
11. `backend/test/phase7-cart-checkout-qa.integration.ts`
12. `docs/PHASE_7_CART_CHECKOUT_REPORT.md`
13. `mobile/lib/features/auth/presentation/providers/auth_controller.dart`
14. `mobile/lib/features/cart/presentation/providers/cart_providers.dart`
15. `mobile/lib/features/cart/presentation/screens/cart_screen.dart`
16. `mobile/lib/features/checkout/presentation/providers/checkout_providers.dart`
17. `mobile/lib/features/checkout/presentation/screens/checkout_screen.dart`
18. `mobile/lib/features/payments/presentation/providers/payment_providers.dart`
19. `mobile/test/design/phase_r3_secondary_commerce_test.dart`
20. `mobile/test/features/cart/presentation/cart_screen_test.dart`
21. `mobile/test/features/checkout/phase7_cart_checkout_test.dart`
22. `mobile/test/features/checkout/presentation/checkout_screen_test.dart`
23. `mobile/test/features/payments/presentation/screens/payment_visual_qa_test.dart`

---

## 35. Phase 7.10 — Final Cart Refresh & Checkout Closure

- **Perbaikan Stale Cart Refresh (`CheckoutScreen._placeOrder` & `CartNotifier`):**
  - `CheckoutScreen._placeOrder()` (`mobile/lib/features/checkout/presentation/screens/checkout_screen.dart`) menangkap `requestUserId` sebelum `createOrder()`, memeriksa `mounted && userId == requestUserId`, menampilkan error checkout asli terlebih dahulu (`Failed to place order: $e`), lalu meng-invalidate `checkoutQuoteProvider` / `shippingOptionsProvider(addressId)` dan memanggil `cartNotifierProvider.notifier.refreshCart(rethrowOnError: true)` bila error terkait product/variant/stock/cart/quote/400. Jika `refreshCart` gagal, `previous` cart tetap dipertahankan dan SnackBar `'Unable to refresh bag: ...'` ditampilkan tanpa menutupi error checkout asli.
  - `CartNotifier` (`mobile/lib/features/cart/presentation/providers/cart_providers.dart`) menambahkan monotonic `_authGeneration` di `build()` sehingga bahkan *logout + re-login ke akun yang sama* (`user-a -> null -> user-a`) tetap menolak *stale async response* dari sesi sebelumnya.
- **Status Final `AUD-06` & `AUD-07`:**
  - `AUD-06`: `CheckoutService.createOrder()` memakai `randomBytes(3)` (6 hex chars) dengan bounded check `3x` sebelum `tx.order.create` (tanpa me-retry transaksi penuh).
  - `AUD-07`: `CartService.addItem()` berjalan di dalam `$transaction` + `FOR UPDATE` pada `Cart`; `AddressesService.updateAddress()` memakai explicit field presence `!== undefined`.
- **Hasil Verifikasi Flutter Terkini (Sequential):**
  - `flutter analyze --no-pub`: **0 issues**.
  - `flutter test --no-pub`: **191/191 tests passed** (termasuk `P7-FL-06` dan `P7-FL-07` pada `phase7_cart_checkout_test.dart`).
  - `flutter build web --no-pub --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1`: **PASS** (`Built build\web`).
- **Targeted Browser UAT Retest (Tanpa Reload, `wardrobe_sense_phase7_qa_test`):**
  - Login `p7_uat_a@example.com` -> tambah `UAT Archive Blazer` (`PUBLISHED`) -> buka Checkout (`quoteId: 0adc8fad-a3c1-4693-9dc5-f7de95cc4cb3`, `totalAmount: 772000`) -> ubah status di DB terisolasi menjadi `ARCHIVED` -> tap `PLACE ORDER` -> **HTTP `400`** (`"Product UAT Archive Blazer is no longer available for purchase."`), SnackBar tampil, `GET /api/v1/cart` (`200 OK`) terpanggil otomatis -> klik `Back` ke Shopping Bag **tanpa reload**: tampil `'Currently unavailable — remove to checkout'`, `PROCEED TO CHECKOUT` disabled -> hapus item (`DELETE -> 200 OK`) -> `'Your Bag is Empty'`, dan `My Orders` tetap hanya memiliki `1` order (`WS-20261214-18C8A7`).
  - Backend dikembalikan ke database lokal normal `wardrobe_sense` (`PAYMENT_PROVIDER=MOCK`, `SHIPPING_PROVIDER=MOCK`, `EMAIL_PROVIDER=MOCK`).
- **Keputusan Akhir Phase 7.10:** **GO** (23 file fungsional siap untuk commit/push oleh pengguna).
