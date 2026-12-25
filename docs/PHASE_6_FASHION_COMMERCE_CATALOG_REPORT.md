# PHASE 6 — LAPORAN AUDIT TEKNIS FASHION COMMERCE CATALOG

**Tanggal:** 14 Desember 2026  
**Proyek:** Wardrobe Sense (`Chrizzy-Slatt/wardrobe_sense`, branch `feature/wardrobe-redesign`, commit `cf255870`)  
**Status Tahap:** **Stage 6.1 — Read-Only Technical Audit & Minimal Fix Proposal** (Menunggu Persetujuan Stage 6.2–6.9)  
**Baseline:** Backend `44/44 suites (239/239 tests)`, Flutter `180/180 tests`, Flutter analyze `0 issues`, Flutter Web build `PASS`, Prisma `7/7 migrations`

---

## 1. Executive Summary

Audit *read-only* terhadap modul **Catalog** (`backend/src/catalog/`), **Wishlist** (`backend/src/wishlist/`), kontrak **Cart** (`backend/src/cart/`), serta integrasi Flutter **Shop** (`mobile/lib/features/shop/`) menunjukkan bahwa arsitektur commerce Wardrobe Sense sudah terhubung penuh ke PostgreSQL/Prisma tanpa memakai dummy/mock catalog di `ShopHomeScreen`.

Namun audit menemukan beberapa **defect fungsional, validasi input, dan isolasi state (`P1`–`P2`)** yang perlu diselesaikan sebelum Phase 6 ditutup (sehingga **bukan** *verification-only completion*):
1. **Runtime HTTP 500 pada Query & Parameter Invalid (`P1`):** `CatalogService.getProducts` melempar `wardrobeCategory: category.toUpperCase() as any` ke Prisma tanpa mengecek enum `WardrobeCategory` (non-enum seperti `?category=shoes` memicu error 500); selain itu `:id` / `:productId` pada `CatalogController` & `WishlistController` belum memakai `ParseUUIDPipe` (non-UUID memicu Prisma `P2023` 500).
2. **Kebocoran Produk Non-Published (`P1`):** `getProductByIdOrSlug`, `getProductCompatibility`, `WishlistService.addToWishlist`/`getUserWishlist`, dan `CartService.addItem` belum memfilter `status === 'PUBLISHED'`, sehingga produk `DRAFT`/`ARCHIVED` masih dapat diakses atau ditambahkan ke wishlist/cart.
3. **Integrasi Flutter Variant, Stock & Add-to-Bag Error (`P1`):** `ProductDetailScreen` mengabaikan `selectedVariant?.priceOverride` dan `reservedQuantity`, tombol Add to Bag tetap aktif jika `variants.isEmpty`, dan `_handleAddToBag` selalu menampilkan SnackBar sukses meskipun `CartNotifier.addItem` gagal (karena `AsyncValue.guard` tidak me-rethrow error).
4. **Isolasi Akun & State Refresh (`P1`):** `wishlistNotifierProvider`, `recommendedProductsProvider`, `catalogProductsProvider`, dan `productCompatibilityProvider` belum terikat ke `authControllerProvider` (kebocoran cache antar-akun saat logout/ganti akun) serta belum ter-invalidate saat mutasi wardrobe.
5. **Filter, Pagination & Wishlist Rollback (`P2`):** `CatalogFilterSheet` baru menampilkan `Sort By` (belum ada brand & price range meski `brandsProvider` dan `setPriceRange` tersedia), pagination `ShopHomeScreen` masih terkunci di `page: 1`, pencarian belum punya debounce, dan `WishlistNotifier` belum rollback ke `AsyncData` sebelumnya saat gagal.

**Keputusan Skema:** Tidak diperlukan migration ke-8.

---

## 2. Current Git Checkpoint

- **Branch:** `feature/wardrobe-redesign`
- **Latest Commit:** `cf255870` (*Complete Phase 5 AI stylist and vision analysis, Gemini live integration, security fixes, and regression testing*)
- **Previous Commits:** `8132c7d1` (Phase 4), `cb7c0c0a` (Phase 3)

---

## 3. Existing Commerce Architecture

- **Backend (`backend/src/catalog/`, `backend/src/wishlist/`):**
  - `CatalogController`: `GET /api/v1/catalog/products`, `GET /categories`, `GET /brands`, `GET /recommended`, `GET /products/:idOrSlug`, `GET /products/:id/compatibility`.
  - `CatalogService` + `ProductCompatibilityEngine`: query Prisma dengan batched wishlist check & rule-based scoring (`color`, `style`, `occasion`, `gap`, `duplicatePenalty`).
  - `WishlistController` / `WishlistService`: `GET/POST/DELETE /api/v1/wishlist`.
- **Flutter (`mobile/lib/features/shop/`):**
  - `DioCatalogRemoteDataSource` -> `DefaultCatalogRepository` -> `shop_providers.dart`.
  - `ShopHomeScreen`, `ProductDetailScreen`, `WishlistScreen`, `CatalogFilterSheet`, `CategoryChipBar`, `ProductCard`, `ProductCompatibilitySection`, `ProductVariantSelector`, dan `JsonCatalogScreen` (`/shop/json-catalog` terpisah).

---

## 4. Feature Completion Matrix

| Fitur | Implementasi Aktual | Status Klasifikasi |
|---|---|---|
| Public Product Listing & Categories/Brands | Terhubung ke PostgreSQL (`status: 'PUBLISHED'`), bug enum `category` | **PARTIAL** |
| Product Detail (`:idOrSlug`) | Berjalan, tetapi belum memfilter `status: 'PUBLISHED'` | **PARTIAL** |
| Search, Filter & Sorting | Backend mendukung `category/brand/style/minPrice/maxPrice/search/sort`; UI baru `category/search/sort` & `page=1` | **PARTIAL** |
| Variant Selection, Price & Stock | UI pilih color/size berjalan; `priceOverride`, `reservedQuantity`, & `variants.isEmpty` belum ditangani | **PARTIAL** |
| Wishlist CRUD & Sync | Upsert DB unik & sync UI berjalan; kurang `status: 'PUBLISHED'`, rollback langsung, & auth isolation | **PARTIAL** |
| Product Compatibility (`ProductCompatibilityEngine`) | Rule-based deterministik dari backend (`ACTIVE` wardrobe), unit test 5 PASS; belum auth/wardrobe invalidation | **IMPLEMENTED & VERIFIED** *(Backend)* / **PARTIAL** *(Flutter)* |
| Add-to-Cart Contract (`CartService.addItem`) | Cek `variantId` milik `productId`, `isAvailable`, & `inventoryQuantity - reservedQuantity`; kurang cek `product.status === 'PUBLISHED'` & error SnackBar Flutter | **PARTIAL** |

---

## 5. Product Catalog Assessment

- `ShopHomeScreen` mengambil data aktual dari backend (`recommendedProductsProvider` & `catalogProductsProvider`); tidak memakai fallback dummy `LocalCatalogLoader` (`LocalCatalogLoader` hanya dipakai oleh route terpisah `/shop/json-catalog`).
- **Visibilitas `PUBLISHED`:** `getProducts` dan `getRecommendedProducts` memfilter `status: 'PUBLISHED'`, tetapi `getProductByIdOrSlug` (`catalog.service.ts:145-157`) **tidak** memfilter `status: 'PUBLISHED'` sehingga produk `DRAFT`/`ARCHIVED` masih bisa dibuka via ID/slug.
- **Featured & Recommended:** `sort=featured` mengurutkan `isFeatured desc, publishedAt desc`; `GET /catalog/recommended` (`take: 30` tanpa `orderBy`) menskor hingga 30 produk aktif terhadap wardrobe user.

---

## 6. Product Detail Assessment

- Menampilkan galeri gambar (`ProductImage`), deskripsi, brand, kategori, varian size/color, status stok (`_StockStatusLine`), `ProductCompatibilitySection`, dan tombol `Add to Bag` / wishlist.
- **Celah:** `ProductDetailScreen` (`lines 287, 477`) selalu menampilkan `product.formattedPrice` dan mengabaikan `selectedVariant?.priceOverride`. Tombol `Add to Bag` tetap aktif bila `product.variants.isEmpty`.

---

## 7. Search, Filter & Sorting Assessment

- **Backend (`GetProductsQueryDto`):** Mendukung `category`, `brand`, `style`, `minPrice`, `maxPrice`, `search` (case-insensitive di `name` & `description`), `sort` (`featured | newest | price_asc | price_desc | rating`), `page`, `limit`.
  - **Celah Backend:** `category` non-enum `WardrobeCategory` memicu error Prisma 500; `limit` tanpa `@Max(50)` & `@IsInt()`; `page` tanpa `@IsInt()`; `search`/`category`/`brand` tanpa `@MaxLength`; `minPrice > maxPrice` tidak ditolak `400`; `GET /recommended?limit=` tanpa DTO/pipe (`limit=abc` menghasilkan `[]`).
- **Flutter (`ShopHomeScreen` & `CatalogFilterSheet`):**
  - `CatalogFilterSheet` hanya merender `Sort By` (tidak merender filter `brand` padahal `brandsProvider` tersedia, dan tidak merender `minPrice`/`maxPrice` padahal `setPriceRange` tersedia).
  - Pencarian hanya memicu saat `onSubmitted` (belum ada debounce `onChanged`); tap chip `All` ikut menghapus query pencarian (`setSearch('')`); pagination terkunci di `page: 1` (`limit: 20`).
  - `size`, `color`, dan `availability` belum ada di DTO backend maupun `ProductFilterState` (dijadwalkan bila disetujui atau dicatat sebagai *out of current API contract*).

---

## 8. Product Variant & Inventory Assessment

- `ProductVariant` (`schema.prisma:457-479`) menyimpan `sku` (`@unique`), `size`, `color`, `priceOverride`, `inventoryQuantity`, `reservedQuantity`, dan `isAvailable`. `ProductImage` hanya berelasi ke `Product` (tidak ada variant-specific images pada skema).
- **Celah:**
  - `CatalogService` mengembalikan `inventoryQuantity` dan `reservedQuantity` mentah tanpa `availableStock`; Flutter hanya mengecek `inventoryQuantity > 0` tanpa mengurangi `reservedQuantity`.
  - `CartService.addItem` sudah memvalidasi `variant.productId === dto.productId`, `variant.isAvailable`, dan `availableStock = inventoryQuantity - reservedQuantity`, namun belum memvalidasi `variant.product.status === 'PUBLISHED'`.
  - Di Flutter, `CartNotifier.addItem` memakai `AsyncValue.guard(...)` (menelan error ke state) sehingga `ProductDetailScreen._handleAddToBag` menampilkan `'Added ... to bag.'` bahkan ketika backend menolak (mis. stok habis).

---

## 9. Wishlist Assessment

- **Backend:** `WishlistController` memakai `@UseGuards(AccessTokenGuard)` (`userId` dari JWT). Duplikasi dicegah oleh `@@unique([userId, productId])` dan `upsert`.
  - **Celah:** Tidak ada `ParseUUIDPipe` pada `:productId` (non-UUID -> 500 `P2023`), `addToWishlist` tidak mengecek `product.status === 'PUBLISHED'`, dan `getUserWishlist` tidak memfilter `product: { status: 'PUBLISHED' }`.
- **Flutter:** `WishlistNotifier.toggleWishlist` melakukan optimistic update dan sinkron antar `ShopHomeScreen`, `ProductCard`, `ProductDetailScreen`, dan `WishlistScreen`.
  - **Celah:** Saat gagal, state diset ke `AsyncError` lalu invalidate (bukan langsung rollback `AsyncData(currentList)` + error feedback); belum watch `authControllerProvider` sehingga cache wishlist bertahan lintas logout/ganti akun; tidak ada guard race untuk tap cepat beruntun.

---

## 10. Digital Wardrobe Product Compatibility

- `CatalogService.getProductCompatibility` & `ProductCompatibilityEngine` menggunakan `WardrobeItem` milik `userId` dengan `status: 'ACTIVE'` (item `ARCHIVED`/`UNAVAILABLE` dikecualikan) dan `UserStylePreference`.
- Empty wardrobe mengembalikan baseline deterministik jujur (`overallScore: 75, pairedItemIds: [], explanation: 'Great versatile piece to start building your wardrobe capsule.'`). Tidak ada persentase hardcoded di `ProductCompatibilitySection` (skor bukan klaim akurasi ML).
- **Celah:** `getProductCompatibility` belum memfilter `product.status === 'PUBLISHED'`; di Flutter, `productCompatibilityProvider` tidak me-watch `authControllerProvider` dan tidak di-invalidate saat mutasi wardrobe.

---

## 11. Backend API Contract Matrix

| Method & Route | Auth | Request / Validation | Response | Celah |
|---|---|---|---|---|
| `GET /api/v1/catalog/products` | Public (+ optional JWT) | `GetProductsQueryDto` | `{ items, pagination }` | `category` non-enum 500; kurang `@Max(50)`, `@IsInt()`, `@MaxLength`, `minPrice<=maxPrice` |
| `GET /api/v1/catalog/categories` | Public | - | `Category[]` | Aman |
| `GET /api/v1/catalog/brands` | Public | - | `Brand[]` | Aman |
| `GET /api/v1/catalog/recommended` | `AccessTokenGuard` | `@Query('limit')` | Scored products `[]` | Tidak ada validasi `limit` (`NaN` -> `[]`) |
| `GET /api/v1/catalog/products/:idOrSlug` | Public (+ optional JWT) | `:idOrSlug` | Product + variants + images | Tidak memfilter `status: 'PUBLISHED'` |
| `GET /api/v1/catalog/products/:id/compatibility` | `AccessTokenGuard` | `:id` | Compatibility breakdown + pairedItems | Kurang `ParseUUIDPipe` (`500` non-UUID) & filter `PUBLISHED` |
| `GET /api/v1/wishlist` | `AccessTokenGuard` | - | `WishlistItem[]` | Tidak memfilter `product.status: 'PUBLISHED'` |
| `POST /api/v1/wishlist/:productId` | `AccessTokenGuard` | `:productId` | `{ success, wishlistItemId, productId }` | Kurang `ParseUUIDPipe` & cek `PUBLISHED` |
| `DELETE /api/v1/wishlist/:productId` | `AccessTokenGuard` | `:productId` | `{ success, productId }` | Kurang `ParseUUIDPipe` |

---

## 12. Security & Ownership Assessment

- Tidak ada endpoint customer untuk mengubah harga, stok, SKU, status produk, brand, atau gambar produk (aman, scope Admin CMS Phase 13).
- Tidak ada raw SQL (`$queryRaw` / `$executeRaw`) pada modul Catalog maupun Wishlist.
- Seluruh endpoint wishlist dan compatibility terikat ke `request.auth.userId` dari `AccessTokenGuard`.
- Celah keamanan input utama hanya berupa ketiadaan `ParseUUIDPipe` (error `500` Prisma `P2023` pada invalid UUID), `category` non-enum (`500`), ketiadaan batas `@Max(50)` pada `limit` pagination, serta akses detail/wishlist/cart ke produk non-`PUBLISHED`.

---

## 13. Flutter Integration & UI Assessment

- Layout responsif (`ShopHomeScreen`, `WishlistScreen`, `ProductDetailScreen`, `CatalogFilterSheet`) mempertahankan desain *Light Sage Luxury Editorial* dengan breakpoint `560px` / `900px`, `maxWidth: 1120`, dan `textScalerOf` clamp `1.0..1.45`.
- `CatalogFilterSheet` telah dibuka di root navigator (perbaikan Phase R1).
- Perlu uji regresi widget/browser di viewport `320x640`, `390x844`, desktop, serta text scaling `1.25x` setelah perbaikan state/filter.

---

## 14. Database Schema & Query Assessment

- `prisma/schema.prisma` (`7/7 migrations`) sudah memiliki relasi, index (`[status, publishedAt]`, `[categoryId]`, `[brandId]`, `[price]`, `[slug]`, `[userId, createdAt]`), unique constraint (`@@unique([userId, productId])` pada `WishlistItem`, `sku`, `slug`), dan tipe `Decimal(12, 2)` untuk harga.
- Tidak ditemukan N+1 query pada `CatalogService` maupun `WishlistService` (wishlist check di-batch via `findMany`). Tidak perlu migration ke-8.

---

## 15. Hardcoded, Mock, dan Placeholder Data Findings

- `prisma/seed.ts` & `prisma/seed-catalog.ts`: Seed data demo yang sah untuk inisialisasi database (`IDR`, 5 brand, 5 kategori, `PUBLISHED`).
- `mobile/assets/data/catalog.json` & `LocalCatalogLoader`: Hanya dipakai oleh route terpisah `/shop/json-catalog` (`JsonCatalogScreen`), bukan `ShopHomeScreen`.
- `ProductModel.primaryImageUrl` (`product_model.dart:84-91`): Memiliki fallback hardcoded ke `'/uploads/seed/product-065f44cd-70ff-4ffb-a06f-9ac857bc50b8.jpg'` bila `images` kosong (sebaiknya dikembalikan `''` agar `AppNetworkImage` merender placeholder icon secara jujur).

---

## 16. Existing Automated Test Evidence

- **Backend (`npm test -- --maxWorkers=4 src/catalog src/wishlist`):** **3/3 suites, 11/11 tests passed** (`catalog.service.spec.ts`, `wishlist.service.spec.ts`, `product-compatibility.engine.spec.ts`), seluruhnya memakai mocked `PrismaService`. Belum ada HTTP-level controller/validation test.
- **Flutter (`test/features/shop/`):** Terdapat 7 file test (termasuk `shop_home_screen_test.dart`, `product_detail_screen_test.dart`, `product_filter_notifier_test.dart`, `wishlist_screen_test.dart`), lulus pada baseline `180/180` (`flutter test --no-pub`). Belum ada test untuk `DioCatalogRemoteDataSource`, `WishlistNotifier` isolation/rollback, atau `priceOverride`/`reservedQuantity`.

---

## 17. Defect Matrix (`P0`–`P3`)

| ID | Severity | Area | Deskripsi Defect |
|---|---|---|---|
| **D6-01** | **P1** | Backend Catalog | `getProducts` mengirim `wardrobeCategory: category.toUpperCase() as any` tanpa cek enum -> HTTP 500 pada kategori non-enum. |
| **D6-02** | **P1** | Backend Catalog/Wishlist/Cart | Produk `DRAFT`/`ARCHIVED` tidak difilter di `getProductByIdOrSlug`, `getProductCompatibility`, `WishlistService`, dan `CartService.addItem`. |
| **D6-03** | **P1** | Backend Validation | Tidak ada `ParseUUIDPipe` pada `:id` / `:productId` (HTTP 500 Prisma `P2023`), tidak ada `@Max(50)` / `@IsInt()` / `@MaxLength` / `minPrice <= maxPrice` / validasi `recommended?limit=`. |
| **D6-04** | **P1** | Flutter State Isolation | `shop_providers.dart` (`wishlist`, `catalog`, `recommended`, `compatibility`) tidak me-watch `authControllerProvider` dan tidak refresh saat mutasi wardrobe. |
| **D6-05** | **P1** | Flutter Product Detail & Cart | Mengabaikan `priceOverride` & `reservedQuantity`, `variants.isEmpty` tombol aktif, dan `_handleAddToBag` selalu tampil sukses saat `CartNotifier.addItem` gagal. |
| **D6-06** | **P2** | Flutter Filter, Search & Pagination | `CatalogFilterSheet` belum menampilkan filter `brand` & `priceRange`, search belum ada debounce, chip `All` menghapus search, dan pagination terkunci di `page=1`. |
| **D6-07** | **P2** | Flutter Wishlist & Image Fallback | `WishlistNotifier` tidak rollback ke `AsyncData` saat gagal & belum ada pesan error; `ProductModel.primaryImageUrl` fallback ke path seed hardcoded. |

---

## 18. Proposed Minimal Fixes

1. **Backend (`P1`):**
   - `CatalogService.getProducts`: cek `Object.values(WardrobeCategory).includes(upper)` sebelum memasukkan `wardrobeCategory` ke `OR`.
   - Filter `status: 'PUBLISHED'` pada `getProductByIdOrSlug`, `getProductCompatibility`, `WishlistService.addToWishlist`/`getUserWishlist`, dan `CartService.addItem`.
   - Tambahkan `ParseUUIDPipe` pada `:id` (`compatibility`) & `:productId` (`wishlist`), lengkapi `GetProductsQueryDto` (`@IsInt()`, `@Max(50)`, `@MaxLength(100)`, `minPrice <= maxPrice`), dan validasi `limit` pada `GET /catalog/recommended` (`1..50`).
   - Tambahkan computed `availableStock = Math.max(0, inventoryQuantity - reservedQuantity)` (opsional additive tanpa breaking field lama).
2. **Flutter (`P1`–`P2`):**
   - `shop_providers.dart`: watch `authControllerProvider` pada `wishlistNotifierProvider`, `recommendedProductsProvider`, `catalogProductsProvider`, `productCompatibilityProvider` (dengan in-flight `userId` guard), serta invalidate `productCompatibilityProvider` & `recommendedProductsProvider` pada mutasi wardrobe.
   - `ProductDetailScreen` & `ProductVariantSelector`: gunakan `selectedVariant?.priceOverride ?? product.price`, hitung `availableStock = (v.inventoryQuantity - v.reservedQuantity).clamp(0, v.inventoryQuantity)`, nonaktifkan `Add to Bag` jika `variants.isEmpty`, dan periksa `ref.read(cartNotifierProvider).hasError` di `_handleAddToBag` untuk menampilkan error SnackBar jujur.
   - `WishlistNotifier.toggleWishlist`: rollback ke `AsyncData(currentList)` saat gagal dan teruskan error/tampilkan SnackBar.
   - `CatalogFilterSheet` & `ShopHomeScreen`: aktifkan filter `brand` (dari `brandsProvider`) dan `priceRange` (`setPriceRange`), tambah search debounce (`350ms`), jangan hapus search saat tap `All` jika tidak diinginkan, tambah pagination `Load More` (bila `pagination.page < totalPages`), dan ganti fallback hardcoded `primaryImageUrl` menjadi `''`.

---

## 19. Test Matrix (`P6-TC01`–`P6-TC38`)

| ID | Scenario | Target / Status Audit |
|---|---|---|
| P6-TC01 | Product catalog listing | `catalog.service.spec.ts`, `shop_home_screen_test.dart` (Perlu HTTP integration test) |
| P6-TC02 | Product pagination | Backend mendukung; Flutter terkunci di `page=1` (**GAP -> Fix D6-06**) |
| P6-TC03 | Product detail | `catalog.service.spec.ts`, `product_detail_screen_test.dart` |
| P6-TC04 | Invalid product ID | Non-UUID memicu 500 `P2023` di compatibility (**GAP -> Fix D6-03**) |
| P6-TC05 | Inactive product exclusion | Hanya di listing; detail/compatibility/wishlist/cart bocor (**GAP -> Fix D6-02**) |
| P6-TC06 | Product image handling | `ProductImage` + fallback hardcoded di `ProductModel` (**Fix D6-07**) |
| P6-TC07 | Category filtering | Bug enum `category.toUpperCase()` (**GAP -> Fix D6-01**) |
| P6-TC08 | Brand filtering | Backend siap; `brandsProvider` belum dipasang di `CatalogFilterSheet` (**Fix D6-06**) |
| P6-TC09 | Product search | Berjalan di `onSubmitted`; perlu debounce (**Fix D6-06**) |
| P6-TC10 | Empty search results | `EmptyState` di `ShopHomeScreen` |
| P6-TC11 | Price range filtering | Backend `minPrice/maxPrice` siap (kurang `min<=max`); belum ada UI (**Fix D6-03/D6-06**) |
| P6-TC12 | Size dan color filtering | **NOT APPLICABLE** pada contract DTO saat ini *(variant size/color dipilih di Product Detail)* |
| P6-TC13 | Product sorting | 5 opsi `ProductSortOption` berjalan |
| P6-TC14 | Combined filters | Perlu HTTP + UI test setelah fix `brand`/`priceRange` |
| P6-TC15 | Invalid query parameters | Kurang `@IsInt`, `@MaxLength`, `minPrice <= maxPrice`, `recommended?limit=` (**Fix D6-03**) |
| P6-TC16 | Excessive page size | Tidak ada `@Max(50)` di `GetProductsQueryDto` (**Fix D6-03**) |
| P6-TC17 | Product variant selection | `ProductVariantSelector` (`size` & `color`) |
| P6-TC18 | Variant price consistency | `priceOverride` diabaikan UI (**GAP -> Fix D6-05**) |
| P6-TC19 | Stock consistency | `reservedQuantity` tidak dikurangi di Flutter (**GAP -> Fix D6-05**) |
| P6-TC20 | Out-of-stock variant | Disabled chip; `variants.isEmpty` perlu fix (**Fix D6-05**) |
| P6-TC21 | Cross-product variant rejection | Terjaga di `CartService.addItem` |
| P6-TC22 | Add to wishlist | `wishlist.service.spec.ts` |
| P6-TC23 | Remove from wishlist | `wishlist.service.spec.ts` |
| P6-TC24 | Duplicate wishlist prevention | `@@unique([userId, productId])` + `upsert` |
| P6-TC25 | Wishlist persistence | Perlu Real DB QA + Web UAT |
| P6-TC26 | Wishlist synchronization | Sync across Catalog/Detail/Wishlist; rollback error perlu fix (**Fix D6-07**) |
| P6-TC27 | Cross-user wishlist rejection | Terjaga oleh `request.auth.userId` |
| P6-TC28 | Account switching isolation | Belum watch `authControllerProvider` (**GAP -> Fix D6-04**) |
| P6-TC29 | Product compatibility calculation | `product-compatibility.engine.spec.ts` (5 PASS) |
| P6-TC30 | Active wardrobe context | Query `status: 'ACTIVE'` |
| P6-TC31 | Archived wardrobe exclusion | Query `status: 'ACTIVE'` (Perlu Real DB QA) |
| P6-TC32 | Empty wardrobe compatibility | Baseline `overallScore: 75` |
| P6-TC33 | Compatibility state refresh | Belum invalidate saat mutasi wardrobe (**GAP -> Fix D6-04**) |
| P6-TC34 | Flutter loading, empty, dan error states | `ShopHomeScreen`, `WishlistScreen`, `ProductDetailScreen` |
| P6-TC35 | Stale search response handling | Ditangani Riverpod `FutureProvider` evaluation |
| P6-TC36 | Responsive catalog dan detail | Grid `2/3/4` kolom & desktop 2-kolom (`320x640`, `390x844`, desktop) |
| P6-TC37 | Existing add-to-cart contract regression | `CartNotifier` error swallowing di UI (**Fix D6-05**) |
| P6-TC38 | Existing payment dan inventory regression | `239/239` Backend + `180/180` Flutter |

---

## 20. Isolated PostgreSQL QA Plan (`wardrobe_sense_phase6_qa_test`)

- Gunakan `wardrobe_sense_phase6_qa_test` dengan 7 migrations existing.
- Seed sintetis: 2 user (`Alice` & `Bob`), 2+ kategori, 2+ brand, produk `PUBLISHED` vs `DRAFT` vs `ARCHIVED`, varian dengan `priceOverride` dan `inventoryQuantity - reservedQuantity = 0` (stok habis karena reservasi), `WishlistItem`, dan `WardrobeItem` `ACTIVE` vs `ARCHIVED`.
- Verifikasi: eksklusi produk non-`PUBLISHED` di detail/wishlist/compatibility/cart, akurasi `availableStock`, pencegahan duplikasi wishlist & isolasi lintas user, serta eksklusi wardrobe `ARCHIVED` pada `getProductCompatibility`.

---

## 21. Targeted Browser UAT Plan (Chrome `http://127.0.0.1:54321`)

Menjalankan 15 langkah UAT menggunakan 2 akun sintetis (`Shop Catalog` -> kategori -> search -> filter brand/price/sort -> pagination -> `ProductDetail` ganti size/color/priceOverride/stock -> wishlist add/remove/refresh -> compatibility -> logout/login akun kedua -> responsive `320x640`, `390x844`, desktop).

---

## 22. Definition of Done (Phase 6)

1. Seluruh minimal fix `D6-01`–`D6-07` diterapkan tanpa migration ke-8 (`7/7 migrations`).
2. `P6-TC01`–`P6-TC38` (selain `P6-TC12` yang *not applicable*) lulus melalui backend Jest + HTTP integration + Isolated PostgreSQL QA + Flutter tests + Targeted Browser UAT.
3. Backend (`tsc`, `lint`, `build`, `npm test`) dan Flutter (`analyze`, `test`, `build web`) lulus tanpa regresi Phase 2–5 atau Phase 8.

---

## 23. Remaining Risks

- `ProductVariant` tidak memiliki kolom `imageUrl` tersendiri pada `schema.prisma`, sehingga pergantian warna pada `ProductDetailScreen` tetap menampilkan galeri gambar produk utama.
- Native Android UAT tetap dijadwalkan pada Phase 11.

---

## 24. Updated Phase 0–14 Roadmap

| Phase | Nama Phase | Progress Saat Ini | Status |
|---|---|---|---|
| 0–1 | Architecture & Foundation | 95% | Verified |
| 2–5 | Auth, Wardrobe, Recommendations, AI Stylist & Vision | 95–100% | Closed / GO for Demo Scope |
| 6 | Fashion Commerce Catalog | **100%** | **CLOSED / GO for Demo Scope (Stage 6.2–6.9 Selesai)** |
| 7–8 | Cart, Checkout, Payments & Logistics | 90% | Closed for Demo Scope |
| 11 | Testing & Verification | 98% | Active |
| 13–14 | Admin Web & Future Extensions | Deferred | Deferred |

---

## 25. Ringkasan Implementasi Minimal Fixes (`D6-01`–`D6-07`) — Stage 6.2–6.5

Seluruh minimal fix diselesaikan tanpa migration baru (`7/7 migrations`), tanpa perubahan `.env`, dan tanpa mengganti arsitektur yang ada:

- **`D6-01` (Category Validation & DTO Hardening):**
  - `backend/src/catalog/dto/get-products.dto.ts`: menambahkan `@MaxLength(100)` pada `category`/`brand`/`search`, `@IsNumber({ allowNaN: false, allowInfinity: false })` + `@Min(0)` pada `minPrice`/`maxPrice`, `@IsInt()` pada `page`/`limit`, `@Max(50)` pada `limit`, serta `GetRecommendedQueryDto`.
  - `backend/src/catalog/catalog.controller.ts`: menambahkan `GetRecommendedQueryDto` pada `GET /catalog/recommended` dan `new ParseUUIDPipe()` pada `GET /catalog/products/:id/compatibility`.
  - `backend/src/catalog/catalog.service.ts`: menghapus `wardrobeCategory: category.toUpperCase() as any`, menambahkan `CATEGORY_ALIAS_MAP` (termasuk `shoes -> FOOTWEAR`), lookup UUID/slug kategori, serta `BadRequestException` untuk kategori tidak valid dan `minPrice > maxPrice`; menambahkan tie-breaker deterministik `{ id: 'asc' }`.
- **`D6-02` (`PUBLISHED` Product Visibility):**
  - `backend/src/catalog/catalog.service.ts`: `getProductByIdOrSlug` dan `getProductCompatibility` mewajibkan `status: 'PUBLISHED'`.
  - `backend/src/wishlist/wishlist.service.ts`: `addToWishlist` dan `getUserWishlist` memfilter `status: 'PUBLISHED'` (penghapusan `removeFromWishlist` tetap diizinkan untuk item milik user).
  - `backend/src/cart/cart.service.ts`: `addItem` menolak produk non-`PUBLISHED` dengan `NotFoundException`; `validateCart` menandai item non-`PUBLISHED` sebagai tidak tersedia.
- **`D6-03` (Wishlist UUID Validation):**
  - `backend/src/wishlist/wishlist.controller.ts`: menambahkan `new ParseUUIDPipe()` pada `:productId` di `POST` dan `DELETE`.
- **`D6-04` (Variant Stock, `priceOverride`, & Safe Add-to-Bag Error):**
  - `mobile/lib/features/shop/data/models/product_variant_model.dart`: menambahkan `ProductVariantModelX` (`availableStock`, `isPurchasable`, `parsedPriceOverride`).
  - `mobile/lib/features/cart/presentation/providers/cart_providers.dart`: `CartNotifier.addItem` mempertahankan state cart sebelumnya saat gagal dan melakukan `rethrow` agar UI tidak menampilkan false-positive confirmation.
  - `mobile/lib/features/shop/presentation/widgets/product_variant_selector.dart` & `product_detail_screen.dart`: menggunakan `isPurchasable`, `availableStock`, dan `parsedPriceOverride`.
- **`D6-05` (Auth-Bound Providers, Wardrobe Invalidation, & Wishlist Rollback):**
  - `mobile/lib/features/shop/presentation/providers/shop_providers.dart`: mengikat `recommendedProductsProvider`, `productCompatibilityProvider`, `wishlistNotifierProvider`, `catalogProductsProvider`, dan `productDetailProvider` ke `authControllerProvider`; menambahkan per-product `_inFlightProductIds` lock serta rollback pada `WishlistNotifier.toggleWishlist`.
  - `mobile/lib/features/wardrobe/presentation/screens/wardrobe_add_item_screen.dart`, `wardrobe_item_detail_screen.dart`, `wardrobe_item_edit_screen.dart`, `onboarding_screen.dart`, dan `stylist_providers.dart`: menambahkan invalidasi `productCompatibilityProvider` & `recommendedProductsProvider`.
- **`D6-06` (`ProductModel` Cleanup):**
  - `mobile/lib/features/shop/data/models/product_model.dart`: menambahkan `formatPrice(double amount)` dan mengganti fallback `/uploads/seed/...` pada `primaryImageUrl` menjadi `''`.
- **`D6-07` (Search Debounce, Search Preservation, Brand/Price Filter, & Pagination Retry):**
  - `mobile/lib/features/shop/presentation/widgets/category_chip_bar.dart`: menghapus `setSearch('')` saat tap `All` agar teks pencarian tetap terjaga.
  - `mobile/lib/features/shop/presentation/widgets/catalog_filter_sheet.dart`: menambahkan pemilihan `Brand` (`brandsProvider`) serta input `Min Price` / `Max Price` dengan validasi `min <= max` dan non-negatif.
  - `mobile/lib/features/shop/presentation/screens/shop_home_screen.dart`: menambahkan search debounce `350ms` serta pagination `Load More` + `Retry` yang mempertahankan halaman sebelumnya.

---

## 26. Hasil Automated Verification (Stage 6.6)

- **Prisma (`backend`):** `npx prisma validate` PASS; `npx prisma migrate status` menunjukkan `7 migrations found`, `Database schema is up to date`.
- **TypeScript (`backend`):** `npx tsc -p tsconfig.build.json --noEmit` PASS (`0` errors).
- **Lint (`backend`):** `npm run lint` (`oxlint --type-aware`) PASS (`0` errors, hanya pre-existing warnings).
- **Build (`backend`):** `npm run build` PASS.
- **Jest (`backend`):** `npm test -- --maxWorkers=4` PASS — **45/45 suites, 243/243 tests passed** (termasuk `src/catalog/phase6-catalog-wishlist.spec.ts` dan penyesuaian mock `status: 'PUBLISHED'` pada `cart.service.spec.ts` serta `wishlist.service.spec.ts`).
- **Flutter Analyze (`mobile`):** `flutter analyze --no-pub` PASS — **0 issues**.
- **Flutter Test (`mobile`):** `flutter test --no-pub` PASS — **184/184 tests passed** (termasuk `test/features/shop/phase6_shop_test.dart` `P6-FL-01`–`P6-FL-04` dan penyesuaian auth stub pada 3 test widget shop yang sudah ada).
- **Flutter Web Build (`mobile`):** `flutter build web --no-pub --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1` PASS (`Built build\web`, exit code `0`).

---

## 27. Hasil Isolated PostgreSQL QA (Stage 6.7)

- **Target Database:** `wardrobe_sense_phase6_qa_test` (terpisah dari `wardrobe_sense`).
- **Migrations:** `npx prisma migrate deploy` menerapkan seluruh `7` migrations dengan sukses.
- **Eksekusi:** `npx tsx test/phase6-catalog-qa.integration.ts` PASS dengan output **`PHASE6_REAL_DB_QA_PASSED`**, memverifikasi kategori alias (`shoes -> FOOTWEAR`), validasi kategori invalid (`HTTP 400`), visibilitas `PUBLISHED` vs `DRAFT`/`ARCHIVED` pada catalog/wishlist/cart, isolasi kepemilikan wishlist & compatibility antar dua user, serta `availableStock` (`inventoryQuantity - reservedQuantity`).

---

## 28. Hasil Targeted Browser UAT & Responsive Verification (Stage 6.8)

Pengujian dijalankan pada Chrome (`http://127.0.0.1:54321`, backend `http://127.0.0.1:3000/api/v1`, `PAYMENT_PROVIDER=MOCK`, `SHIPPING_PROVIDER=MOCK`, `EMAIL_PROVIDER=MOCK`) menggunakan akun sintetis baru `p6_uat_1214@example.com` tanpa mengubah data lama:

- **A. Shop Home & Discovery:** **PASS** — `CURATED FOR YOUR WARDROBE` (8 produk, `75% MATCH`) dan `COLLECTION` (12 produk) termuat lengkap; filter kategori (`Tops & Shirts`, `Footwear`, `All`) `HTTP 200`; search `Jacket` tetap terjaga saat pindah kategori; `Filter & Sort` memvalidasi `Min > Max` (`'Minimum price cannot exceed maximum price.'`) dan memfilter Brand `Studio Minimal` + Price `200000–450000` + Sort `Price: Low to High` (`Rp 289.000`, `Rp 449.000`); `Top Rated` sort `HTTP 200` (12 produk dengan `limit=20` sehingga `Load More` tidak tampil karena `totalPages = 1`).
  - *Catatan UX minor:* pada dialog `Filter & Sort` desktop, pesan error validasi harga berada di bagian bawah scroll dialog ketika keyboard/form terisi penuh.
- **B. Product Detail & Compatibility:** **PASS** — Detail produk (`Minimal White Leather Court Sneakers`), harga, deskripsi, `WARDROBE COMPATIBILITY` (`75% MATCH`), pergantian ukuran (`41` -> `42`, `In stock (30 available)`), serta `Add to Bag` (`POST /api/v1/cart/items` `201`) dan penghapusan kembali item dari bag berjalan normal.
- **C. Wishlist Flow:** **PASS** — Toggle heart (`POST /api/v1/wishlist` `201`), badge `Wishlist (1)`, halaman `Wishlist` (`1 PIECE SAVED`), persistensi setelah reload browser, serta remove (`DELETE /api/v1/wishlist` `200`) menuju empty state berjalan normal.
- **D. Responsive & Console/Network Health:** **PASS** — `320x640`, `390x844`, dan `1280x800` pada Shop Home dan Product Detail tampil tanpa horizontal overflow atau clipping; `0` HTTP 500 dan `0` runtime console errors.

---

## 29. Targeted Browser UAT E — Account Isolation (Phase 6.10)

Pengujian dijalankan pada Chrome (`http://127.0.0.1:54321`, backend `http://127.0.0.1:3000/api/v1`) tanpa checkout/payment/Gemini API menggunakan dua akun sintetis:
- **Account A:** `p6_uat_1214@example.com` (`0` wardrobe items).
- **Account B:** `p6_uat_b_1214@example.com` (registrasi baru + onboarding dengan preferensi Formal & palet Noir/Charcoal/Midnight Navy, `0` wardrobe items).

| Aspek UAT E | Account A (`p6_uat_1214`) | Account B (`p6_uat_b_1214`, tanpa reload) | Account B (setelah reload) | Account A (re-login) | Status |
|---|---|---|---|---|---|
| **Wishlist** | `1` (`Minimal White Leather Court Sneakers`) | `0` (`GET /api/v1/wishlist -> []`, empty state) | `0` | `1` (persisten; dibersihkan ke `0`) | **PASS** |
| **Personalized Compatibility & Recommendations** | `8 pieces`, `75% MATCH` (`pairedItemCount: 0`) | `8 pieces`, `75% MATCH` (`pairedItemCount: 0`, tidak memakai wardrobe A) | `8 pieces`, `75% MATCH` | `8 pieces`, `75% MATCH` | **PASS** |
| **Shopping Bag (Cart) Client State** | `1` (`Size 40`, `Rp 899.000`) | **1 (bocor di client state dari A; 0 `GET /api/v1/cart` dipanggil)** | `0` (backend DB terisolasi) | `0` sebelum reload -> `1` setelah reload (dibersihkan ke `0`) | **FAIL (Temuan Wajib Phase 7)** |

- **Stale Async Response Isolation:** Terverifikasi melalui automated unit test `P6-FL-03` pada `mobile/test/features/shop/phase6_shop_test.dart` (per-product `_inFlightProductIds` lock, rollback saat mutasi gagal, serta reset `wishlistNotifierProvider` saat `authControllerProvider` berganti user).
- **Status Final Account Isolation:**
  - **Catalog, Wishlist, Compatibility, Recommendations (Scope Phase 6):** **PASS** (terisolasi penuh pada backend dan Flutter Web).
  - **Shopping Bag / Cart (`CartNotifier`):** **FAIL pada in-session account switch tanpa browser reload** karena `CartNotifier.build()` pada `mobile/lib/features/cart/presentation/providers/cart_providers.dart` belum memantau (`ref.watch`) `authControllerProvider`.

---

## 30. Checkout Boundary Review (Read-Only)

Pemeriksaan read-only pada `backend/src/checkout/checkout.service.ts` (`createOrder`, baris 209–285):
- `createOrder` mengambil `cart` beserta `items.product` dan `items.variant`, mengunci `ProductVariant` (`SELECT ... FOR UPDATE`), lalu memeriksa `if (!variant || !variant.isAvailable)` dan `available < item.quantity` sebelum melakukan `reservedQuantity` increment.
- **Temuan Celah Boundary:** `CheckoutService.createOrder` **tidak memanggil `CartService.validateCart()`** dan **tidak memeriksa `item.product.status !== 'PUBLISHED'`**. Apabila item sudah berada di `Cart` sebelum produk diubah menjadi `DRAFT` atau `ARCHIVED` (dengan `variant.isAvailable == true`), checkout masih dapat membuat order dan mereservasi stok untuk produk non-`PUBLISHED`.

---

## 31. Mandatory Phase 7 Findings

1. **[P1 — Cart Client Isolation] `CartNotifier` belum terikat ke `authControllerProvider`:**
   - Pada `mobile/lib/features/cart/presentation/providers/cart_providers.dart`, `CartNotifier.build()` belum memantau `authControllerProvider` (`userId`), sehingga state cart dari akun sebelumnya tetap tertahan di memori saat logout/login ulang tanpa reload penuh.
   - *Rekomendasi Phase 7:* Watch `authControllerProvider` pada `CartNotifier.build()`, kembalikan `CartModel` kosong saat `userId == null`, dan refetch `repo.getCart()` saat `userId` berubah (serta reset snackbar global saat logout bila diperlukan).
2. **[P1 — Checkout Boundary] `CheckoutService.createOrder` belum memvalidasi `product.status === 'PUBLISHED'`:**
   - Pada `backend/src/checkout/checkout.service.ts`, validasi `PUBLISHED` dari `D6-02` baru diterapkan di `CartService.addItem` dan `CartService.validateCart`, belum di dalam transaksi `createOrder` sebelum inventory reservation.
   - *Rekomendasi Phase 7:* Tolak checkout dengan error terkontrol apabila ada item keranjang yang memiliki `item.product.status !== 'PUBLISHED'` di dalam transaksi `createOrder`.

---

## 32. Remaining Risks (Diperbarui)

- `ProductVariant` belum memiliki kolom `imageUrl` tersendiri pada `schema.prisma`, sehingga pergantian warna pada `ProductDetailScreen` tetap menampilkan galeri produk utama.
- Dialog `Filter & Sort` pada desktop menempatkan pesan error validasi harga di bagian bawah konten scroll dialog.
- Native Android UAT tetap dijadwalkan pada Phase 11.

---

## 33. Keputusan Akhir & Staging List Terkoreksi

- **Keputusan Akhir:** **CONDITIONAL GO** — Seluruh scope **Phase 6 (Fashion Commerce Catalog & Wishlist)** lulus verifikasi (`45/45` backend suites / `243/243` tests, `184/184` Flutter tests, `0` analyzer issues, Flutter Web build PASS, `PHASE6_REAL_DB_QA_PASSED`, UAT A–D PASS, dan UAT E Catalog/Wishlist/Compatibility PASS), dengan **2 Mandatory Phase 7 Findings** pada modul Cart & Checkout yang tidak menghalangi penutupan Phase 6.
- **Ringkasan `git status --short` aktual:** `74` entri total (`26` modified fungsional + `4` untracked fungsional = **`30` file fungsional**, ditambah **`44` file `.freezed.dart` / `.g.dart` CRLF-only noise**). Tidak ada `.env` atau secret di dalam daftar staging.
- **Exact Recommended Staging List (30 file fungsional):**
  1. `backend/src/cart/cart.service.spec.ts`
  2. `backend/src/cart/cart.service.ts`
  3. `backend/src/catalog/catalog.controller.ts`
  4. `backend/src/catalog/catalog.service.ts`
  5. `backend/src/catalog/dto/get-products.dto.ts`
  6. `backend/src/catalog/phase6-catalog-wishlist.spec.ts`
  7. `backend/src/wishlist/wishlist.controller.ts`
  8. `backend/src/wishlist/wishlist.service.spec.ts`
  9. `backend/src/wishlist/wishlist.service.ts`
  10. `backend/test/phase6-catalog-qa.integration.ts`
  11. `mobile/lib/features/cart/presentation/providers/cart_providers.dart`
  12. `mobile/lib/features/onboarding/presentation/screens/onboarding_screen.dart`
  13. `mobile/lib/features/shop/data/models/product_model.dart`
  14. `mobile/lib/features/shop/data/models/product_variant_model.dart`
  15. `mobile/lib/features/shop/presentation/providers/shop_providers.dart`
  16. `mobile/lib/features/shop/presentation/screens/product_detail_screen.dart`
  17. `mobile/lib/features/shop/presentation/screens/shop_home_screen.dart`
  18. `mobile/lib/features/shop/presentation/widgets/catalog_filter_sheet.dart`
  19. `mobile/lib/features/shop/presentation/widgets/category_chip_bar.dart`
  20. `mobile/lib/features/shop/presentation/widgets/product_card.dart`
  21. `mobile/lib/features/shop/presentation/widgets/product_variant_selector.dart`
  22. `mobile/lib/features/stylist/presentation/providers/stylist_providers.dart`
  23. `mobile/lib/features/wardrobe/presentation/screens/wardrobe_add_item_screen.dart`
  24. `mobile/lib/features/wardrobe/presentation/screens/wardrobe_item_detail_screen.dart`
  25. `mobile/lib/features/wardrobe/presentation/screens/wardrobe_item_edit_screen.dart`
  26. `mobile/test/features/shop/phase6_shop_test.dart`
  27. `mobile/test/features/shop/presentation/product_detail_screen_test.dart`
  28. `mobile/test/features/shop/presentation/shop_home_screen_test.dart`
  29. `mobile/test/features/shop/presentation/wishlist_screen_test.dart`
  30. `docs/PHASE_6_FASHION_COMMERCE_CATALOG_REPORT.md`
- **Jangan di-stage:** `44` file `.freezed.dart` / `.g.dart` yang hanya mengalami perubahan line-ending CRLF (`git status --short`).
