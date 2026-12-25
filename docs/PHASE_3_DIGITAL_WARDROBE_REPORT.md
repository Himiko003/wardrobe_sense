# PHASE 3 — LAPORAN AUDIT TEKNIS & RENCANA PENYELESAIAN DIGITAL WARDROBE

**Tanggal:** 12 Desember 2026  
**Proyek:** Wardrobe Sense (`Chrizzy-Slatt/wardrobe_sense`, branch `feature/wardrobe-redesign`, commit `c0da0dc6`)  
**Status Tahap:** Stage 3.1 — Technical Audit & Minimal Fix Proposal (Read-Only, Menunggu Persetujuan Pengguna)  
**Baseline:** Backend `41/41 suites (212/212 tests)`, Flutter `166/166 tests`, Flutter analyze `0 issues`, Prisma `7/7 migrations`

---

## 1. Executive Summary

Audit menyeluruh terhadap modul **Digital Wardrobe** pada backend NestJS (`backend/src/wardrobe/`), skema Prisma (`backend/prisma/schema.prisma`), serta aplikasi Flutter (`mobile/lib/features/wardrobe/`, `mobile/lib/core/storage/`, dan `mobile/lib/features/home/presentation/widgets/home_wardrobe_summary.dart`) menunjukkan bahwa arsitektur inti Digital Wardrobe sudah sangat matang (**~90% selesai**): CRUD pakaian, soft-delete/restore, pelacakan pemakaian (`recordWear`), perhitungan **Cost Per Wear (CPW)**, search/filter/sorting/pagination server-side, serta tabel cache lokal Drift sudah tersedia dan teruji.

Namun audit kode aktual menemukan **2 temuan keamanan penting** dan **6 defect fungsional/kompatibilitas** yang perlu diperbaiki secara minimal sebelum targeted UAT Phase 3:
1. **[P0 Security — IDOR]:** `StylistChatService.critiqueOutfit` (`backend/src/ai/stylist-chat.service.ts:175-188`) memiliki query fallback `where: { id: { in: itemIds } }` **tanpa filter `userId`** ketika item milik user kosong, sehingga berisiko mengakses item wardrobe user lain.
2. **[P0 Security — File Upload]:** `WardrobeService.uploadImage` (`backend/src/wardrobe/wardrobe.service.ts:441-467`) tidak melakukan validasi *magic bytes* isi file dan menggunakan fallback ekstensi nama file ke `image/jpeg`.
3. **[P1 Web Compatibility]:** `DioRemoteWardrobeDataSource.uploadImage` (`remote_wardrobe_data_source.dart:256`) dan `DioAiRemoteDataSource.analyzeClothing` (`ai_remote_data_source.dart:42`) masih memakai `MultipartFile.fromFile(...)` yang gagal pada **Flutter Web** (`XFile.path` berupa `blob:` URL).
4. **[P1 Cache Isolation]:** `DriftLocalWardrobeDataSource.clearUser(userId)` sudah ada dan teruji, tetapi **tidak pernah dipanggil** saat `logout()` atau `onSessionExpired()`, serta `WardrobeRepository.createItem` tidak membungkus `_local.upsertItemMetadata` dalam `try/catch`.
5. **[P1 Validation & Correctness]:** `WardrobeQueryDto.isFavorite` belum memiliki `@IsBoolean()`; `WardrobeService.recordWear` menimpa `lastWornAt` tanpa membandingkan tanggal lebih baru; `WardrobeAddItemScreen` memiliki switch `Mark as Favorite` (`_isFavorite`) yang belum dikirim saat `createItem`; dan `wardrobe.service.spec.ts:44` memanggil `new WardrobeService(prisma)` tanpa argumen kedua `storageService`.

**Keputusan Skema:** Seluruh model dan enum yang dibutuhkan sudah tersedia di `schema.prisma`. **Tidak diperlukan migration ke-8.**

---

## 2. Existing Digital Wardrobe Architecture

- **Backend (`backend/src/wardrobe/`):**
  - `WardrobeModule` mengimpor `AuthModule` dan menggunakan `StorageModule` (`@Global()`).
  - `WardrobeController` (`@Controller('wardrobe')`, `@UseGuards(AccessTokenGuard)`): menyediakan 10 endpoint REST di bawah prefix `/api/v1/wardrobe` dengan `ParseUUIDPipe` pada parameter `:id` dan `:imageId`.
  - `WardrobeService`: mengelola CRUD (`create`, `findMany`, `findOne`, `update`, `archive`, `restore`), pelacakan pemakaian (`recordWear`, `getWearHistory`), serta manajemen gambar (`uploadImage`, `deleteImage`).
  - `StorageService` (`backend/src/storage/storage.service.ts`): menyimpan file gambar ke direktori lokal `uploads/wardrobe/<userId>/<itemId>/<uuid>.<ext>` dan disajikan melalui `@fastify/static` di `/uploads/`.
- **Flutter (`mobile/lib/features/wardrobe/`):**
  - **Models (Freezed):** `WardrobeItemModel`, `WardrobeImageModel`, `WearHistoryModel`, `WardrobePageModel`, `CreateWardrobeItemRequest`, dan `wardrobe_enums.dart`.
  - **Data Sources & Repository:** `DioRemoteWardrobeDataSource`, `DriftLocalWardrobeDataSource` (SQLite/Web WASM via `AppDatabase`), dan `DefaultWardrobeRepository` (*remote-first* dengan *offline read fallback* untuk daftar default tanpa filter).
  - **State Management:** `WardrobeListController` (`AsyncNotifierProvider.autoDispose.family`) dan `wardrobeItemDetailProvider`.
  - **Screens:** `WardrobeScreen`, `WardrobeItemDetailScreen`, `WardrobeAddItemScreen`, `WardrobeItemEditScreen`, serta ringkasan CPW pada `HomeWardrobeSummary`.

---

## 3. Feature Completion Matrix

| Fitur | Implementasi Aktual | Status |
|---|---|---|
| List, Pagination, Search, Category Filter & Sort | `GET /wardrobe` + `WardrobeScreen` + `WardrobeListController` | **IMPLEMENTED & VERIFIED** |
| Create, Read Detail, Update, Archive & Restore Item | `POST/GET/PATCH/DELETE /wardrobe`, `POST /wardrobe/:id/restore`, Add/Detail/Edit screens | **IMPLEMENTED & VERIFIED** |
| Record Wear & Cost Per Wear (`computeAverageCpw`) | `POST /wardrobe/:id/wear` + `HomeWardrobeSummary.computeAverageCpw` (3 unit test) | **IMPLEMENTED & VERIFIED** |
| Favorite FilterChip & Archived Browser UI | Didukung backend & `WardrobeListController`, belum ada chip UI di `WardrobeScreen` | **PARTIAL** |
| Favorite Toggle saat Create Item (`WardrobeAddItemScreen`) | Switch `_isFavorite` ada di UI, belum dikirim ke backend | **UI ONLY** |
| Image Upload (`POST /wardrobe/:id/images`) | Berjalan di native, gagal di Flutter Web (`fromFile`), tanpa validasi *magic bytes* | **PARTIAL** |
| Image Replacement & Deletion in Edit UI | Backend punya `DELETE /images/:imageId`; `WardrobeItemEditScreen` belum punya UI gambar | **PARTIAL** |
| Wear History List View (`GET /wardrobe/:id/wear-history`) | Endpoint & `RemoteDataSource` ada, belum ditampilkan di `WardrobeItemDetailScreen` | **IMPLEMENTED BUT NOT VERIFIED (UI)** |
| Local Cache (`Drift` `clearUser` on Logout) | Tabel & query per-`userId` ada, `clearUser` belum dipanggil saat logout | **PARTIAL** |
| Offline Write Mutation Queue | Belum ada antrean mutasi offline (create/edit/wear saat offline) | **NOT IMPLEMENTED** |

---

## 4. Clothing CRUD Assessment

- **Create (`POST /wardrobe` + `WardrobeAddItemScreen`):** Menyimpan item baru milik `request.auth.userId` dengan status awal `ACTIVE`. Defect: switch `Mark as Favorite` pada `WardrobeAddItemScreen` belum tersimpan karena `CreateWardrobeItemRequest` dan `CreateWardrobeItemDto` belum menyertakan `isFavorite`.
- **Read (`GET /wardrobe`, `GET /wardrobe/:id`):** Mengembalikan item milik user beserta `images` dan (pada detail) `wearHistory` terurut terbaru.
- **Update (`PATCH /wardrobe/:id` + `WardrobeItemEditScreen`):** Memvalidasi ownership, mendukung pembaruan metadata parsial dan `isFavorite`.
- **Archive & Restore (`DELETE /wardrobe/:id`, `POST /wardrobe/:id/restore`):** Soft-delete mengubah `status` ke `ARCHIVED` + mengisi `archivedAt`; `restore` mengembalikan ke `ACTIVE` dengan `updateMany` ter-scope `userId`.

---

## 5. Metadata Assessment

Skema `WardrobeItem` dan DTO backend mendukung: `name`, `category`, `subcategory`, `primaryColor`, `secondaryColor`, `pattern`, `material`, `style`, `formality` (1–5), `seasons[]`, `occasions[]`, `size`, `brand`, `purchasePrice` (`Decimal(12,2)`), `currency` (`Char(3)`), `purchaseDate`, `isFavorite`, `status`, dan `notes`.
- **Temuan Validasi:** Pada `UpdateWardrobeItemDto`, `currency` dengan 3 spasi (`"   "`) lolos `@Length(3, 3)` dan menjadi string kosong `""` setelah `.trim().toUpperCase()`. Selain itu `WardrobeQueryDto` belum memiliki validasi `@IsBoolean()` setelah `@Transform` pada `isFavorite`.

---

## 6. Image Upload & Storage Assessment

- **Storage Architecture:** Penyimpanan file lokal (`uploads/wardrobe/<userId>/<itemId>/<uuid>.<ext>`) melalui `StorageService`, dilayani via `@fastify/static` pada `/uploads/`. Arsitektur ini sudah cukup untuk scope demonstrasi tanpa perlu layanan cloud storage berbayar.
- **Compatibility dengan AI Phase 5:** `ClothingAnalyzerService` menganalisis buffer/base64 gambar yang diunggah langsung dari `WardrobeAddItemScreen`. Namun baik `DioRemoteWardrobeDataSource.uploadImage` maupun `DioAiRemoteDataSource.analyzeClothing` masih memakai `MultipartFile.fromFile(...)` sehingga **bermasalah di Flutter Web**.
- **Temuan Keamanan & Konsistensi Upload:**
  1. Tidak ada pengecekan *magic bytes* pada `WardrobeService.uploadImage` (`file.mimetype` dapat dipalsukan atau jatuh ke fallback ekstensi `.jpg` -> `image/jpeg`).
  2. Batas ukuran file `10 MB` diatur global di `@fastify/multipart` (`main.ts`), tanpa pembatasan khusus jumlah file per request.
  3. `width: 1080, height: 1080` di-hardcode di `WardrobeService.uploadImage`.
  4. Penulisan file ke disk dilakukan sebelum `prisma.wardrobeItemImage.create`, dan penghitungan `existingImagesCount` di luar transaksi berisiko menimbulkan duplikasi `isPrimary` saat upload paralel.
  5. `/uploads/` bersifat publik tanpa guard; untuk scope demo lokal hal ini dapat diterima sebagai trade-off `@fastify/static` karena UUID acak, namun tetap dicatat sebagai risiko akses langsung URL.
  6. `WardrobeItemEditScreen` belum menyediakan fitur ganti atau hapus gambar meskipun endpoint backend sudah siap.

---

## 7. Search, Filter & Sorting Assessment

- **Server-side Filtering (`GET /wardrobe`):** Query `q` mencari case-insensitive across `name`, `subcategory`, `brand`, `primaryColor`, dan `secondaryColor` terhadap **seluruh dataset user di PostgreSQL** (bukan hanya item yang sudah dimuat di klien).
- **Sorting & Pagination:** Mendukung `sortBy` (`createdAt`, `updatedAt`, `name`, `lastWornAt`, `wearCount`), `sortOrder` (`asc`/`desc`), serta pagination `page`/`limit` (maks 50) dengan auto-load saat scroll dan tombol `Load more`.
- **Celah UI:**
  - `WardrobeScreen` belum menampilkan chip filter `Favorites` dan tab/filter `Archived` meskipun `WardrobeListController` sudah mendukungnya.
  - Tombol clear (`X`) pada kolom pencarian `WardrobeScreen` tidak langsung muncul saat mengetik karena `onChanged` tidak memicu rebuild sebelum debounce 350ms selesai.
  - `_OperationError` dirender di bagian paling bawah `CustomScrollView`, sehingga tidak terlihat bila daftar item panjang.

---

## 8. Wear History & Cost Per Wear Assessment

- **Wear Tracking (`POST /wardrobe/:id/wear`):** Memeriksa status `ACTIVE`, menolak tanggal masa depan (`wornAt > now`), membuat record `WearHistory`, dan menaikkan `wearCount` secara atomik dalam `prisma.$transaction`.
  - **Defect:** `lastWornAt` selalu ditimpa ke `wornAt` meskipun user mencatat pemakaian mundur (*backdated*) yang lebih lama dari `lastWornAt` saat ini.
- **Cost Per Wear (`HomeWardrobeSummary.computeAverageCpw`):**
  - Menghitung rata-rata aritmetika `(purchasePrice / wearCount)` hanya untuk item dengan `purchasePrice != null` dan `wearCount > 0`.
  - Edge case belum dipakai (`wearCount == 0`), tanpa harga (`purchasePrice == null`), dan harga nol (`0`) sudah ditangani jujur dengan placeholder atau nilai nol tanpa pembagian dengan nol.
  - Keterbatasan saat ini: format tampilan masih mengasumsikan `Rp` dan `HomeScreen` menghitung ringkasan dari item yang termuat di `wardrobeListControllerProvider` (halaman 1, maksimal 20 item).
- **UI Wear History:** `WardrobeItemDetailScreen` menampilkan `wearCount` dan `lastWornAt`, tetapi belum menampilkan riwayat daftar `WearHistory`.

---

## 9. Authentication & Ownership Assessment

- Seluruh endpoint `/api/v1/wardrobe*` dilindungi `AccessTokenGuard` (termasuk validasi `passwordChangedAt` dan sinkronisasi `role` dari Phase 2).
- `WardrobeService` mengisolasi seluruh operasi CRUD, gambar, dan wear history dengan `userId` dan `ParseUUIDPipe`.
- **CRITICAL SECURITY DEFECT DI LUAR MODUL WARDROBE (`StylistChatService.critiqueOutfit`):**
  - Pada `backend/src/ai/stylist-chat.service.ts:175-188`, jika query `where: { userId, id: { in: itemIds } }` menghasilkan array kosong, terdapat query fallback `prisma.wardrobeItem.findMany({ where: { id: { in: itemIds } } })` **tanpa `userId`**. Ini memungkinkan akses lintas-user (*IDOR*) terhadap detail `WardrobeItem` melalui endpoint AI critique.

---

## 10. Local Cache Assessment

- `AppDatabase` (Drift) menyimpan `WardrobeItems`, `WardrobeItemImages`, dan `WearHistories` dengan `PRAGMA foreign_keys = ON`.
- Semua query baca/tulis pada `DriftLocalWardrobeDataSource` memfilter berdasarkan `userId`, sehingga akun lain tidak akan membaca baris cache milik akun sebelumnya.
- **Defect Isolasi Cache:** `DefaultWardrobeRepository.clearCache({ userId })` dan `DriftLocalWardrobeDataSource.clearUser(userId)` adalah *dead code* yang belum dipanggil saat `AuthController.logout()` atau `onSessionExpired()`, sehingga data cache user sebelumnya tetap tersimpan di SQLite lokal setelah logout. Selain itu, `WardrobeRepository.createItem` belum membungkus `_local.upsertItemMetadata` dalam `try/catch`.

---

## 11. Recommendation & AI Integration Readiness

- **Phase 4 (`RecommendationsService`):** Membaca `WardrobeItem` (`status: 'ACTIVE'`), `wearCount`, `lastWornAt`, serta primary `WardrobeItemImage` untuk menghasilkan rekomendasi outfit deterministik.
- **Phase 5 (`StylistChatService`, `ClothingAnalyzerService`):** `StylistChatService` membaca `WardrobeItem` aktif user, sedangkan `ClothingAnalyzerService` menganalisis gambar yang diunggah dari `WardrobeAddItemScreen`.
- **Phase 6 (`CatalogService`):** Membaca `WardrobeItem` aktif user untuk menghitung skor kompatibilitas produk.
- **Phase 9 (`OrdersModule`):** Belum memiliki integrasi langsung dengan `WardrobeItem`.

---

## 12. Database Schema Assessment

Model `WardrobeItem`, `WardrobeItemImage`, `WearHistory`, serta 6 enum (`WardrobeCategory`, `WardrobeItemStatus`, `WardrobePattern`, `WardrobeStyle`, `WardrobeSeason`, `WardrobeOccasion`) pada `backend/prisma/schema.prisma` sudah lengkap dan terindeks dengan baik. **Tidak diperlukan perubahan skema maupun migration ke-8.**

---

## 13. Proposed Minimal Fixes (Menunggu Persetujuan)

1. **[P0 — Security] Hilangkan IDOR Fallback di `StylistChatService.critiqueOutfit`:** Hapus fallback query tanpa `userId` pada `backend/src/ai/stylist-chat.service.ts:182-188` dan kembalikan error validasi/not-found jika item bukan milik `userId`.
2. **[P0 — Security] Validasi Magic Bytes Upload Gambar:** Pada `WardrobeService.uploadImage`, validasi *magic bytes* buffer aktual untuk JPEG (`FF D8 FF`), PNG (`89 50 4E 47`), dan WEBP (`RIFF....WEBP`), serta hapus fallback berbahaya yang memaksa ekstensi/file sembarang menjadi `image/jpeg`.
3. **[P1 — Web Compatibility] Perbaiki Multipart Upload di Flutter:** Ganti `MultipartFile.fromFile` dengan `MultipartFile.fromBytes(await file.readAsBytes(), ...)` di `DioRemoteWardrobeDataSource.uploadImage` (dan `DioAiRemoteDataSource.analyzeClothing`) agar upload gambar dan AI scan berjalan di **Flutter Web** maupun **Android**.
4. **[P1 — Cache & Lifecycle] Bersihkan Cache Wardrobe saat Logout & Tangani Error Cache Web:** Panggil pembersihan cache wardrobe user saat `AuthController.logout()` / `onSessionExpired()`, dan bungkus `_local.upsertItemMetadata(item)` pada `DefaultWardrobeRepository.createItem` dengan `try/catch`.
5. **[P1 — Validation & Logic] Perbaikan Konsistensi DTO & Wear/Favorite:**
   - Tambahkan `@IsBoolean()` pada `WardrobeQueryDto.isFavorite`.
   - Pada `WardrobeService.recordWear`, perbarui `lastWornAt` hanya jika `wornAt` lebih baru dari `existing.lastWornAt` (`existing.lastWornAt == null || wornAt > existing.lastWornAt`).
   - Pastikan `isFavorite` pada `WardrobeAddItemScreen` tersimpan (via `CreateWardrobeItemDto` + `CreateWardrobeItemRequest` atau update langsung setelah item terbuat).
   - Validasi `currency` tidak boleh hanya spasi pada `UpdateWardrobeItemDto`.
6. **[P2 — Test & UI Polish Minimal]:** Perbaiki pemanggilan konstruktor `new WardrobeService(prisma, storageService)` di `wardrobe.service.spec.ts:44` dan tambahkan test untuk `uploadImage`, `deleteImage`, `getWearHistory`, IDOR `critiqueOutfit`, `MultipartFile.fromBytes`, serta pembersihan cache saat logout.

---

## 14. Implementation Summary & P0–P2 Defect Resolution Matrix (Stage 3.2–3.7)

Seluruh perbaikan minimal P0–P2 telah diterapkan tanpa mengubah skema database (tetap 7 migrations), tanpa mengubah `.env` aktual, tanpa menyentuh database utama, dan tanpa melakukan redesign UI.

| Prioritas | Komponen | Defect / Gap | Resolusi yang Diimplementasikan | Status |
|---|---|---|---|---|
| **P0** | `StylistChatService.critiqueOutfit` | Fallback query tanpa `userId` (IDOR) | Menghapus fallback lintas-user, deduplikasi `itemIds`, wajib `ACTIVE` & milik `userId`, menolak dengan `BadRequestException` / `NotFoundException` tanpa membocorkan data atau memanggil Gemini. | **RESOLVED & VERIFIED (Unit)** |
| **P0** | `WardrobeService.uploadImage` | Tidak ada validasi *magic bytes* & fallback `image/jpeg` | Menambahkan `inspectImageBuffer` (PNG + IHDR `width`/`height`, WEBP `RIFF....WEBP`, JPEG `FF D8 FF` >= 32 bytes), menolak file kosong / >10 MB / MIME mismatch, transaksi DB + cleanup file bila gagal. | **RESOLVED & VERIFIED (Unit)** |
| **P1** | `DioRemoteWardrobeDataSource` & `DioAiRemoteDataSource` | `MultipartFile.fromFile` gagal di Flutter Web | Mengubah upload multipart ke `MultipartFile.fromBytes(await _readBytes(filePath), ...)` berbasis `XFile.readAsBytes()`. | **RESOLVED & VERIFIED (Unit + Web Build)** |
| **P1** | `AuthController` & `DefaultWardrobeRepository` | Cache SQLite tidak dibersihkan saat logout/expired & `createItem` tidak catch cache error | Memanggil `clearCache(userId)` + `ref.invalidate(wardrobeListControllerProvider(userId))` pada `logout()`, `onSessionExpired()`, serta pergantian akun; membungkus `upsertItemMetadata` di `createItem` dengan `try/catch`. | **RESOLVED & VERIFIED (Unit)** |
| **P1** | `WardrobeService.recordWear` | `lastWornAt` tertimpa tanggal backdated | Membandingkan `current.lastWornAt` dalam `$transaction` sehingga `lastWornAt` selalu menyimpan tanggal pemakaian terbaru. | **RESOLVED & VERIFIED (Unit)** |
| **P1** | `CreateWardrobeItemDto` & `WardrobeAddItemScreen` | Switch `Mark as Favorite` tidak tersimpan | Menambahkan `isFavorite` opsional pada `CreateWardrobeItemDto` & `WardrobeService.create`, serta meneruskan `_isFavorite` via `updateItem` pada `WardrobeAddItemScreen`. | **RESOLVED & VERIFIED (Unit)** |
| **P2** | `WardrobeQueryDto` & `UpdateWardrobeItemDto` | `isFavorite` tanpa `@IsBoolean()` & `currency` menerima 3 spasi | Menambahkan `@IsBoolean()` setelah `@Transform` pada `isFavorite` dan `@Matches(/^[A-Z]{3}$/)` pada `currency`. | **RESOLVED & VERIFIED (Unit)** |
| **P2** | `wardrobe.service.spec.ts` | Konstruktor `WardrobeService` kurang argumen `storageService` | Menambahkan mock `StorageService` dan melengkapi mock `tx.wardrobeItem.findUnique`. | **RESOLVED & VERIFIED (Unit)** |

---

## 15. Backend, Flutter & Real PostgreSQL QA Results

### A. Backend Verification
- `npx prisma validate`: **Valid** (`7 migrations`).
- `npx tsc -p tsconfig.build.json --noEmit`: **0 errors**.
- `npm run lint` (`oxlint --type-aware src/ test/`): **0 errors** (14 warnings `unbound-method` pada file `*.spec.ts`, tidak ada error).
- `npm run build` (`nest build`): **PASS**.
- `npm test`: **42/42 suites passed, 221/221 tests passed** (termasuk suite baru `src/wardrobe/phase3-wardrobe.spec.ts`).

### B. Flutter Verification (Sequential)
- `flutter analyze --no-pub`: **0 issues**.
- `flutter test --no-pub`: **170/170 tests passed** (termasuk `test/features/wardrobe/phase3_wardrobe_fixes_test.dart`: `P3-WEB-01`, `P3-WEB-02`, `P3-CACHE-01`, `P3-CACHE-02`).
- `flutter build web --no-pub --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1`: **PASS (`build/web`, 64.3s)**.

### C. Isolated PostgreSQL QA (`wardrobe_sense_phase3_qa_test`)
- Script integrasi [phase3-wardrobe-qa.integration.ts](file:///c:/Tugas/Semester%207/Pemograman%20Mobile/praktikum/new_ui_projek_akhir/wardrobe_sense/backend/test/phase3-wardrobe-qa.integration.ts) telah dijalankan terhadap database terisolasi `wardrobe_sense_phase3_qa_test` (7/7 migrations diterapkan; database utama `wardrobe_sense` tetap 7/7 migrations dan tidak dimodifikasi oleh QA script).
- **Hasil Eksekusi:** **`PHASE3_REAL_DB_QA_PASSED`**
  - Pembuatan item favorit + query `isFavorite: true` berhasil.
  - Akses lintas-user (`findOne`, `recordWear`) ditolak.
  - `StylistChatService.critiqueOutfit` lintas-user ditolak (`NotFoundException`), sedangkan milik sendiri berhasil.
  - **Concurrent `recordWear` (5 panggilan paralel):** `wearCount === 5` tanpa *lost update*; pemakaian *backdated* (`2025-01-01`) menaikkan `wearCount` ke `6` sambil mempertahankan `lastWornAt` yang lebih baru.

---

## 16. Test Evidence Matrix (`P3-TC01`–`P3-TC23`)

| ID | Scenario | Jenis Verifikasi | Aktual & Bukti | Status |
|---|---|---|---|---|
| P3-TC01 | Retrieve wardrobe items | Automated Unit & Widget | `wardrobe.service.spec.ts`, `wardrobe_screen_test.dart` | **PASS (Automated)** |
| P3-TC02 | Add clothing item | Automated Unit & Widget | `wardrobe.service.spec.ts`, `wardrobe_add_item_screen_test.dart` | **PASS (Automated)** |
| P3-TC03 | Edit clothing item | Automated Unit & Widget | `wardrobe.service.spec.ts`, `wardrobe_item_edit_screen_test.dart` | **PASS (Automated)** |
| P3-TC04 | Delete / archive & restore clothing item | Automated Unit & Widget | `wardrobe.service.spec.ts`, `wardrobe_item_detail_actions_test.dart` | **PASS (Automated)** |
| P3-TC05 | Required metadata & DTO validation | Automated Unit | `phase3-wardrobe.spec.ts` (`P3-DTO-01`: `isFavorite`, `currency`), widget tests | **PASS (Automated)** |
| P3-TC06 | Image upload (PNG, JPEG, WEBP) | Automated Unit + Web UAT | `phase3-wardrobe.spec.ts` (`P3-IMG-01`) + `POST /wardrobe/:id/images` HTTP `201` di Chrome (`uat_shirt.png`) | **PASS** |
| P3-TC07 | Invalid image signature, MIME mismatch, empty & >10MB rejection | Automated Unit + Live API | `phase3-wardrobe.spec.ts` (`P3-IMG-02`) + HTML `.jpg` ditolak HTTP `400` | **PASS** |
| P3-TC08 | Image orphan cleanup on DB failure | Automated Unit | `phase3-wardrobe.spec.ts` (`P3-IMG-03`) | **PASS (Automated)** |
| P3-TC09 | Search | Automated + Web UAT | `wardrobe_list_controller_test.dart` + Search `"Sage Linen"` di Chrome | **PASS** |
| P3-TC10 | Category & filter | Automated + Web UAT | Category `Tops` (0) vs `Outerwear` (1) di Chrome + `isFavorite=true` HTTP `200`, `isFavorite=invalid` HTTP `400` | **PASS** |
| P3-TC11 | Combined filters & sorting | Automated + Web UAT | `wardrobe_list_controller_test.dart` + Search + Category di Chrome | **PASS** |
| P3-TC12 | Pagination consistency | Automated Unit | `wardrobe_list_controller_test.dart` (`loadMore`) | **PASS (Automated)** |
| P3-TC13 | Favorite management & persistence | Automated + PostgreSQL QA + Web UAT | `PATCH /wardrobe/:id` (`isFavorite: true`) HTTP `200`, badge favorit & filter persisten | **PASS** |
| P3-TC14 | Wear history & backdated `lastWornAt` | Automated + PostgreSQL QA + Web UAT | Concurrent 5x `recordWear` + backdate di `wardrobe_sense_phase3_qa_test`, + `POST /wear` HTTP `201` di Chrome | **PASS** |
| P3-TC15 | Cost Per Wear calculation | Automated + Web UAT | `wardrobe_cpw_calculation_test.dart` (3 PASS) + Home `AVG COST / WEAR Rp 300k` (`600k / 2 wears`) | **PASS** |
| P3-TC16 | CPW edge cases (empty/null/0) | Automated Unit | `wardrobe_cpw_calculation_test.dart` | **PASS (Automated)** |
| P3-TC17 | Cross-user wardrobe & `critiqueOutfit` IDOR rejection | Automated + PostgreSQL QA + Live API | `phase3-wardrobe-qa.integration.ts` + `POST /ai/stylist/critique` lintas-user HTTP `404` | **PASS** |
| P3-TC18 | Cross-user image upload rejection | Automated Unit | `phase3-wardrobe.spec.ts` (`P3-IMG-03`) | **PASS (Automated)** |
| P3-TC19 | Cache isolation on logout/expired & account switch | Automated + Web UAT | `phase3_wardrobe_fixes_test.dart` + Account A -> Logout -> Account B (`total: 0`, empty) -> Account A | **PASS** |
| P3-TC20 | Recommendation & AI data compatibility | Automated + Web UAT | `recommendations.service.spec.ts`, `stylist-chat.service.spec.ts` (`P3-WEB-02` mocked transport PASS; live endpoint `/ai/analyze-clothing` HTTP `400` tercatat sebagai defect Phase 5) | **PARTIAL (Web AI 400)** |
| P3-TC21 | Flutter Web multipart upload & Web build | Automated + Web UAT | `phase3_wardrobe_fixes_test.dart` + `flutter build web` PASS + upload PNG `201` di Chrome | **PASS** |
| P3-TC22 | Existing authentication regression | Automated + Web UAT | 221/221 Backend + 170/170 Flutter + Login/Logout 2 akun di Chrome | **PASS** |
| P3-TC23 | Existing commerce regression | Automated Suite | Backend `cart`/`checkout`/`orders`/`payments` specs dalam 42/42 Jest suites PASS | **PASS (Automated)** |

*Catatan: Verifikasi kamera/galeri native Android belum dijalankan pada tahap ini (`NOT VERIFIED` di perangkat fisik/emulator Android).*

---

## 17. Modified & Created Files

- **Backend Baru:**
  - `backend/src/wardrobe/phase3-wardrobe.spec.ts`
  - `backend/test/phase3-wardrobe-qa.integration.ts`
- **Backend Dimodifikasi:**
  - `backend/src/ai/stylist-chat.service.ts`
  - `backend/src/wardrobe/wardrobe.service.ts`
  - `backend/src/wardrobe/dto/create-wardrobe-item.dto.ts`
  - `backend/src/wardrobe/dto/update-wardrobe-item.dto.ts`
  - `backend/src/wardrobe/dto/wardrobe-query.dto.ts`
  - `backend/src/wardrobe/wardrobe.service.spec.ts`
- **Flutter Baru:**
  - `mobile/test/features/wardrobe/phase3_wardrobe_fixes_test.dart`
- **Flutter Dimodifikasi:**
  - `mobile/lib/features/wardrobe/data/datasources/remote_wardrobe_data_source.dart`
  - `mobile/lib/features/ai/data/datasources/ai_remote_data_source.dart`
  - `mobile/lib/features/wardrobe/data/repositories/wardrobe_repository.dart`
  - `mobile/lib/features/wardrobe/presentation/screens/wardrobe_add_item_screen.dart`
  - `mobile/lib/features/auth/presentation/providers/auth_controller.dart`
- **Dokumentasi:**
  - `docs/PHASE_3_DIGITAL_WARDROBE_REPORT.md`

---

## 18. Targeted Flutter Web UAT Evidence

Pengujian dilakukan pada `http://127.0.0.1:54321` (Chrome, `1280x800`) dan `http://127.0.0.1:3000/api/v1` (`PAYMENT_PROVIDER=MOCK`, `SHIPPING_PROVIDER=MOCK`, `EMAIL_PROVIDER=MOCK`) menggunakan dua akun sintetis baru (`uat.p3.a@wardrobesense.test` dan `uat.p3.b@wardrobesense.test`; seluruh password/token disamarkan, bukti screenshot: `final_step_138.png`).

- **Akun A (`uat.p3.a@wardrobesense.test`):** Login -> buka Wardrobe -> unggah `uat_shirt.png` -> isi metadata (`Sage Linen Overshirt`, `OUTERWEAR`, `Sage`, `Atelier UAT`, `600000`, `Mark as Favorite=ON`) -> `POST /wardrobe` (`201`), `PATCH /wardrobe/:id` (`200`), `POST /wardrobe/:id/images` (`201`), fetch PNG (`200`).
- **Detail, Edit, Search & Filter:** Edit nama menjadi `Sage Linen Overshirt Edited` (`PATCH` `200`), Search `"Sage Linen"` + Filter `Tops` (0) vs `Outerwear` (1).
- **Wear & CPW & Reload:** `POST /wardrobe/:id/wear` (`201`), Home menampilkan `GARMENTS 1`, `WORN RATE 100%`, `AVG COST / WEAR Rp 300k` (setelah 2x wear); `page.reload()` mempertahankan sesi, gambar, dan data.
- **Isolasi Lintas Akun & Cleanup:** Logout Akun A -> Login Akun B (`total: 0`, `"Your wardrobe is empty"`) -> Logout Akun B -> Login kembali Akun A (`Sage Linen Overshirt Edited` tetap ada) -> Archive (`DELETE /wardrobe/:id` `204`).
- **Temuan Defect Selama UAT (Dilaporkan Sebelum Diubah):**
  1. **[Medium — Phase 5 AI Analysis]:** `POST /api/v1/ai/analyze-clothing` mengembalikan HTTP `400 Bad Request` saat menerima `multipart/form-data` (global `ValidationPipe` terhadap `@Body() body?: AnalyzeClothingBase64Dto`), namun UI tetap menampilkan badge `AI VISION VERIFIED` dengan nilai fallback (`Black T-Shirt`, `Tops`, `Black`, `Cotton`). *Proposed fix (Phase 5):* sesuaikan DTO/route handler `AiController.analyzeClothing` untuk multipart tanpa ditolak `forbidNonWhitelisted` dan tampilkan indikator fallback bila analisis gagal.
  2. **[Low — UI]:** `lastWornAt` sudah terbarui di DB/response API, namun belum ditampilkan pada kartu Specifications detail; kontras chip `Seasons`/`Occasions` terpilih di Edit Screen rendah; `WARDROBE NOTE` di Home sempat menampilkan teks stale sebelum relogin.

---

## 19. Remaining Risks, Definition of Done & Decision

- **Remaining Risks:**
  - *Magic bytes* validation mendeteksi signature PNG/JPEG/WEBP & header IHDR PNG, tetapi **bukan jaminan mutlak** terhadap seluruh file *polyglot* atau gambar *malformed* kompleks tanpa re-encoding server-side (mis. `sharp`).
  - `@fastify/static` tetap menyajikan `/uploads/` tanpa signed URL (trade-off demo lokal).
  - Pengujian kamera/galeri native Android belum dijalankan (`NOT VERIFIED`).
  - Defect `POST /api/v1/ai/analyze-clothing` HTTP `400` (scope Phase 5) belum diubah karena pembatasan scope Phase 3.
- **Keputusan Penutupan Phase 3:** **CONDITIONAL GO** — seluruh fitur inti Digital Wardrobe, isolasi cache, IDOR `critiqueOutfit`, validasi upload *magic bytes*, Flutter Web upload `fromBytes`, isolated PostgreSQL QA (`PHASE3_REAL_DB_QA_PASSED`), dan Targeted Web UAT **LULUS** untuk scope demonstrasi proyek akhir; catatan native Android (`NOT VERIFIED`) dan defect `analyze-clothing` masuk ke Phase 5.

| Phase | Nama Phase | Progress | Status |
|---|---|---|---|
| 0–1 | Architecture & Foundation | 95% | Verified |
| 2 | Auth, Profile & Onboarding | 95% | Closed for Demo Scope |
| 3 | Digital Wardrobe | **95%** | **CONDITIONAL GO — QA & Web UAT Lulus, Siap Commit/Push** |
| 4 | Recommendation Engine | 90% | Verified |
| 5 | AI Stylist & Vision Analysis | 78% | Hardened (IDOR & Web multipart fixed; endpoint `analyze-clothing` 400 dijadwalkan di Phase 5) |
| 6–8 | Commerce, Cart, Checkout, Payments & Logistics | 90–95% | Closed for Demo Scope |
| 11 | Testing & Verification | 95% | Active |
| 13–14 | Admin Web & Future Extensions | Deferred | Deferred |
