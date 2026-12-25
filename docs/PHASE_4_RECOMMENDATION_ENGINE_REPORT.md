# PHASE 4 — LAPORAN FINAL UAT & CLOSURE RECOMMENDATION ENGINE

**Tanggal:** 13 Desember 2026  
**Proyek:** Wardrobe Sense (`Chrizzy-Slatt/wardrobe_sense`, branch `feature/wardrobe-redesign`, commit dasar `cb7c0c0a`, belum di-commit/push)  
**Status Tahap:** **GO** — Phase 4.9 Pre-Handover Checkpoint Selesai (Siap Commit & Push untuk Handover)  
**Baseline Terbaru:** Backend `43/43 suites (228/228 tests)`, Flutter `176/176 tests`, Flutter analyze `0 issues`, Flutter Web build `PASS`, Isolated PostgreSQL Phase 4 QA `PASS`, Targeted Web UAT & Phase 4.9 Browser Verification `PASS`, Prisma `7/7 migrations`

---

## 1. Executive Summary

Audit kode aktual terhadap modul **Recommendation Engine** (`backend/src/recommendations/`), **Saved Outfits** (`backend/src/outfits/`), serta integrasi Flutter (`mobile/lib/features/stylist/` dan `mobile/lib/features/home/`) mengonfirmasi bahwa Wardrobe Sense memiliki **100% deterministic rule-based engine** yang terstruktur baik (`color-engine.ts`, `outfit-scorer.ts`, `outfit-generator.ts`, `wardrobe-gap-analyzer.ts`) tanpa ketergantungan ML/LLM.

Namun audit menemukan **6 celah utama** yang perlu diselesaikan melalui perbaikan minimal sebelum targeted UAT Phase 4:
1. **[P0/P1 — Personalisasi]:** `RecommendationsService.generateOutfits` (`backend/src/recommendations/recommendations.service.ts:126-129`) **tidak membaca `UserStylePreference` dari PostgreSQL** — hanya membaca `input.preferredStyles` dan `input.preferredColors` dari request body (yang tidak dikirim oleh Flutter), serta belum memanfaatkan `UserStylePreference.occasions`.
2. **[P1 — Stale `WARDROBE NOTE` (Temuan Phase 3)]:** `wardrobeGapsProvider` pada `stylist_providers.dart:22-26` tidak terikat pada `userId` maupun `wardrobeListControllerProvider`, dan `HomeScreen` tetap *mounted* di dalam `StatefulShellRoute.indexedStack`, sehingga ringkasan `"Your wardrobe is empty..."` tetap stale setelah user menambah/memakai/mengarsipkan pakaian sampai relogin atau pull-to-refresh.
3. **[P1 — Isolasi Akun & State]:** `savedOutfitsProvider` dan `outfitGeneratorProvider` bukan `autoDispose` dan **tidak pernah di-invalidate** saat `AuthController` melakukan `logout()`, `onSessionExpired()`, atau pergantian akun; `OnboardingScreen` juga belum meng-invalidate provider rekomendasi saat `UserStylePreference` diubah.
4. **[P1 — Bug Filter Chip `StylistScreen`]:** `OutfitGeneratorState.copyWith` tidak memiliki flag `clearOccasion` dan `clearStyle`, sehingga menekan ulang chip yang aktif, `'All Styles'`, atau `'Reset Filters'` **tidak dapat** mengembalikan filter ke `null`.
5. **[P1 — Saved Outfit Integrity (`OutfitsService`)]:** `OutfitsService.save` mengizinkan duplikasi outfit dengan `(userId, signature)` yang sama, mempercayai `signature` dari klien tanpa menghitung ulang dari `items`, tidak memvalidasi `slot === dbItem.category`; sementara `OutfitsService.recordWear` masih mencatat pemakaian untuk item `ARCHIVED` dan `formatOutfit` tidak menyertakan `status` item.
6. **[P2 — Kategori Inti Generator]:** `outfit-generator.ts:171` hanya memeriksa `if (plans.length < 2) return [];`, sehingga wardrobe terbatas yang hanya memiliki `TOPS` + `ACCESSORIES` masih dapat menghasilkan outfit 2-piece tanpa `BOTTOMS`/`FOOTWEAR`.

**Keputusan Skema:** Seluruh model (`WardrobeItem`, `UserStylePreference`, `Outfit`, `OutfitItem`, `OutfitWearHistory`) sudah tersedia pada `schema.prisma`. **Tidak diperlukan migration ke-8.**

---

## 2. Existing Recommendation Architecture

- **Backend Recommendations (`backend/src/recommendations/`):**
  - `RecommendationsController` (`@UseGuards(AccessTokenGuard)`): `POST /api/v1/recommendations/outfits` dan `GET /api/v1/recommendations/wardrobe-gaps`.
  - `RecommendationsService`: memuat `WardrobeItem` aktif user (`status: 'ACTIVE'`) beserta gambar primer, menjalankan `generateOutfits` dan `analyzeWardrobe`.
  - `engine/`: `color-engine.ts`, `attributes.ts`, `scoring-weights.ts`, `outfit-scorer.ts`, `outfit-generator.ts`, `wardrobe-gap-analyzer.ts`, `types.ts`.
- **Backend Saved Outfits (`backend/src/outfits/`):**
  - `OutfitsController` (`@UseGuards(AccessTokenGuard)`): `POST/GET/PATCH/DELETE /api/v1/outfits`, `POST /api/v1/outfits/:id/wear`.
  - `OutfitsService`: menyimpan outfit beserta relasi `OutfitItem` dan mencatat `OutfitWearHistory` + `WearHistory` item.
- **Flutter (`mobile/lib/features/stylist/` & `mobile/lib/features/home/`):**
  - `StylistRemoteDataSource` / `DefaultStylistRepository`.
  - `wardrobeGapsProvider`, `savedOutfitsProvider` (`SavedOutfitsNotifier`), `outfitGeneratorProvider` (`OutfitGeneratorNotifier`).
  - `StylistScreen`, `SavedOutfitsScreen`, `HomeScreen` (`_EditorsNoteSection`), `HomeOutfitFeature`, `HomeWardrobeSummary`.

---

## 3. Feature Completion Matrix

| Fitur | Implementasi Aktual | Status |
|---|---|---|
| Deterministic Outfit Generation (`POST /recommendations/outfits`) | Generator + scorer berjalan untuk item aktif milik user | **IMPLEMENTED & VERIFIED** |
| Color Harmony & Scoring Breakdown (`color-engine.ts`) | 11 unit test + 3 scorer test lulus | **IMPLEMENTED & VERIFIED** |
| `UserStylePreference` DB Integration di Recommendation Engine | Disimpan di Phase 2, **belum dibaca** oleh `RecommendationsService` | **PARTIAL** |
| Occasion & Style Filter Clear di `StylistScreen` | `copyWith` tidak bisa mengosongkan `selectedOccasion`/`selectedStyle` | **PARTIAL (Bug)** |
| Wardrobe Gap Analysis (`GET /recommendations/wardrobe-gaps`) | Berfungsi & diuji, tetapi belum memakai preferensi user | **IMPLEMENTED & VERIFIED** |
| Saved Outfit CRUD & Wear Tracking (`OutfitsController`) | Berjalan; kurang proteksi duplikat, cek `slot`, & filter `ARCHIVED` di `recordWear` | **PARTIAL** |
| Home `WARDROBE NOTE` & Cache Invalidation | Menampilkan summary, tetap stale setelah mutasi wardrobe | **PARTIAL (Bug)** |
| Account-Switch Isolation pada `savedOutfitsProvider` & `outfitGeneratorProvider` | Tidak di-invalidate saat logout / ganti akun | **PARTIAL (Bug)** |

---

## 4. Recommendation Algorithm Assessment

- **Kategori & Slot (`planSlots`):** Slot inti adalah `TOPS`, `BOTTOMS`, dan `FOOTWEAR`. `OUTERWEAR` ditambahkan jika `temperatureC <= 22` (wajib bila `<= 18` atau menjadi `anchorItem`) dan `ACCESSORIES` opsional (maks 3 kandidat).
- **Beam Pruning (`rankSlot`):** Memilih top `6` kandidat per slot secara independen sebelum kombinasi kartesian, sehingga kombinasi warna antar-slot untuk kandidat peringkat #7 ke bawah tidak dievaluasi.
- **Wardrobe Terbatas & Kosong:** Jika item `ACTIVE` kosong, mengembalikan array rekomendasi kosong tanpa error. Namun kondisi `if (plans.length < 2) return [];` masih mengizinkan kombinasi 2-slot yang tidak wajar (mis. hanya `TOPS` + `ACCESSORIES` tanpa `BOTTOMS` maupun `FOOTWEAR`).
- **Catatan Kejujuran:** Skor rekomendasi (`0..100`) adalah skor heuristik deterministik berbasis aturan warna, style, occasion, cuaca, preferensi, dan rotasi pemakaian — **bukan** prediksi atau akurasi machine learning.

---

## 5. Scoring & Ranking Rules

Bobot pada `DEFAULT_SCORING_WEIGHTS` (`scoring-weights.ts:19-27`):
- `style`: `0.20`, `color`: `0.22`, `occasion`: `0.22`, `weather`: `0.14`, `preference`: `0.10`, `diversity`: `0.07` (total bobot positif `0.95`), dikurangi `recentWearPenalty`: `0.12` (penalti linear 7 hari terakhir kecuali `anchorItemId`).
- `overallScore = clamp01(raw / 0.95) * 100` (dibulatkan 1 desimal).
- Ranking bersifat deterministik: urut `score` menurun, lalu *tie-breaker* `a.signature.localeCompare(b.signature)`.
- Pencegahan duplikat: `outfitSignature` (sorted `item.id` digabung `|`), `excludeSignatures`, dan filter *near-duplicate* bila overlap item `> floor(length / 2)`.

---

## 6. Fashion Preference Integration

- `RecommendationsService.generateOutfits` saat ini **tidak** memanggil `this.prisma.userStylePreference.findUnique({ where: { userId } })`. Akibatnya, `preferredStyles` dan `preferredColors` yang sudah disimpan pengguna melalui Onboarding / Profile pada Phase 2 tidak memengaruhi skor rekomendasi kecuali dikirim eksplisit di DTO.
- `UserStylePreference.occasions` juga belum dimasukkan ke `UserStylePreferences` maupun `preferenceScore` di `outfit-scorer.ts`.
- **Rancangan Perbaikan Minimal:** Muat `userStylePreference` milik `userId` dari PostgreSQL pada `RecommendationsService.generateOutfits` (dan gunakan `input.preferredStyles` / `input.preferredColors` sebagai override opsional jika dikirim), serta tambahkan dukungan `preferredOccasions` (`occasions`) pada `preferenceScore` agar preferensi yang tersimpan langsung memengaruhi ranking tanpa memaksa user tanpa preferensi gagal mendapat rekomendasi.

---

## 7. Outfit Compatibility Assessment

- **Color (`color-engine.ts`):** Mendukung hex, modifier (`light`, `dark`, `pastel`, dll.), dan hubungan `NEUTRAL_PAIR` (`0.9`), `MONOCHROME` (`0.88`), `NEUTRAL_WITH_COLOR` (`0.85`), `ANALOGOUS` (`0.82`), `COMPLEMENTARY` (`0.72`), `TRIADIC` (`0.55`), `CLASH` (`0.3`), ditambah penalti pola (`0.8` untuk 2 item bermotif, `0.65` untuk >= 3).
- **Occasion & Style:** `StylistScreen` menyediakan `CASUAL`, `WORK`, `DINNER`, `CAMPUS`, `PARTY`, `FORMAL_EVENT`, `OUTDOOR`, `SPORT`, `TRAVEL` dan style `MINIMAL`, `CASUAL`, `SMART_CASUAL`, `STREETWEAR`, `FORMAL`, `WORKWEAR`, `VINTAGE`, `SPORTY`, `PREPPY` — selaras dengan enum `WardrobeOccasion` dan `WardrobeStyle` di Prisma.

---

## 8. Wardrobe Gap Analysis

- `analyzeWardrobe` (`wardrobe-gap-analyzer.ts`) membaca seluruh item `ACTIVE` user langsung dari PostgreSQL (tidak terpengaruh pagination frontend), mengevaluasi cakupan kategori (`TOPS`, `BOTTOMS`, `FOOTWEAR`, `OUTERWEAR`, `ACCESSORIES`), cakupan formalitas & occasion (`WORK`, `DINNER`, `CAMPUS`), proporsi warna netral (`< 30%` atau `> 90%`), serta saturasi item serupa (`>= 3`).
- Pada wardrobe kosong (`totalItems === 0`), mengembalikan ringkasan jujur dan daftar gap/strengths kosong.
- **Celah:** Belum mempertimbangkan `UserStylePreference` (mis. `occasions` atau `preferredStyles` pilihan user) dan belum ada endpoint/fitur purchase-aware catalog pairing (tetap ditunda sesuai scope Phase 9).

---

## 9. Saved Outfit Management

- `OutfitsService` mendukung `save`, `findMany`, `findOne`, `update`, `delete`, dan `recordWear` dengan `AccessTokenGuard` + `ParseUUIDPipe` + validasi `userId`.
- **Celah yang ditemukan:**
  1. Duplikasi outfit dengan `(userId, signature)` yang sama tidak dicegah; `signature` dari klien tidak dihitung ulang dari `itemIds`.
  2. `slot` pada `OutfitItemSlotDto` tidak diverifikasi terhadap `WardrobeItem.category` di database.
  3. `OutfitsService.recordWear` menaikkan `wearCount` dan membuat `WearHistory` pada item `ARCHIVED` jika item diarsipkan setelah outfit disimpan.
  4. `formatOutfit` tidak menyertakan `status` item (`ACTIVE`/`ARCHIVED`) ke respons API.
  5. `OutfitsService.update` mengizinkan `name: ""` (seharusnya `null`).

---

## 10. Flutter Integration Assessment

- `StylistScreen`: memiliki `LoadingState`, `ErrorState` + retry, `EmptyState`, chip `OCCASION` & `STYLE TARGET`, tombol `Save This Look`, `Regenerate`, dan `Fit Critique`. Defect utama: `OutfitGeneratorState.copyWith` tidak dapat mengosongkan `selectedOccasion` / `selectedStyle` kembali ke `null`.
- `SavedOutfitsScreen`: mendukung list, toggle favorite, delete dengan `ConfirmDialog`, dan `Wear Today`. Defect: mutasi belum menampilkan error feedback jika gagal, dan `recordWear` tidak meng-invalidate `wardrobeListControllerProvider` / `wardrobeGapsProvider`.
- `HomeScreen`: `HomeOutfitFeature` memprioritaskan `SAVED OUTFIT` -> `WARDROBE SELECTION` -> `_EmptyArchiveHero`, sedangkan `HomeWardrobeSummary` menghitung `WORN RATE` & `AVG COST / WEAR`.

---

## 11. Stale `WARDROBE NOTE` Root Cause

1. `HomeScreen` (`home_screen.dart:76, 151`) membaca `wardrobeGapsProvider` dan `_EditorsNoteSection` menampilkan `gapsAsync.asData?.value.summary`.
2. `wardrobeGapsProvider` (`stylist_providers.dart:22-26`) hanya me-watch `stylistRepositoryProvider`, bukan `authControllerProvider` maupun `wardrobeListControllerProvider(userId)`.
3. Karena `HomeScreen` berada di dalam `StatefulShellRoute.indexedStack` (`app_router.dart:174-186`), widget `HomeScreen` tetap *mounted* ketika user berpindah ke `/wardrobe`, `/wardrobe/add`, atau `/wardrobe/:id`, sehingga `autoDispose` tidak pernah membuang cache `wardrobeGapsProvider`.
4. Operasi mutasi wardrobe (`WardrobeAddItemScreen`, `WardrobeItemDetailScreen`, `WardrobeItemEditScreen`), `SavedOutfitsNotifier.recordWear`, dan `OnboardingScreen` belum meng-invalidate `wardrobeGapsProvider` (dan `outfitGeneratorProvider` / `savedOutfitsProvider`), sehingga teks `"Your wardrobe is empty..."` tetap tampil meskipun `totalItems` di `WARDROBE NOTE` sudah berubah menjadi `1 PIECES`.

---

## 12. Security & Data Ownership Assessment

- **Backend:** `RecommendationsController` dan `OutfitsController` dilindungi `AccessTokenGuard`; seluruh query `wardrobeItem` dan `outfit` memfilter `userId` dan `status: 'ACTIVE'` (tanpa fallback query lintas-user). `OutfitsController` menggunakan `ParseUUIDPipe`.
- **Flutter Cache Isolation Gap:** `savedOutfitsProvider` dan `outfitGeneratorProvider` belum di-invalidate pada `AuthController.logout()`, `onSessionExpired()`, dan pergantian akun, sehingga data rekomendasi/saved outfits di memori berisiko terbawa ke akun berikutnya dalam sesi app yang sama.

---

## 13. Database Schema Assessment

Model `WardrobeItem`, `UserStylePreference`, `Outfit`, `OutfitItem`, dan `OutfitWearHistory` pada `backend/prisma/schema.prisma` sudah lengkap. **Tidak diperlukan perubahan skema maupun migration ke-8.**

---

## 14. Proposed Minimal Fixes (Menunggu Persetujuan)

1. **[P1 — Personalisasi] Integrasi `UserStylePreference` di `RecommendationsService`:**
   - Muat `prisma.userStylePreference.findUnique({ where: { userId } })` di `RecommendationsService.generateOutfits` (serta `occasions` ke `UserStylePreferences` + `preferenceScore` di `outfit-scorer.ts`), dengan `input.preferredStyles`/`preferredColors` sebagai override opsional.
   - Integrasikan `userStylePreference` secara ringan di `getWardrobeGaps` (mis. menyesuaikan catatan gap berdasarkan `occasions` preferensi user tanpa mengubah struktur report).
2. **[P1 — Generator] Validasi Kategori Inti (`outfit-generator.ts`):**
   - Pastikan kombinasi outfit memiliki minimal `TOPS` + `BOTTOMS` (atau bila hanya 2 slot, bukan kombinasi non-garment seperti `TOPS` + `ACCESSORIES` tanpa bawahan/sepatu).
3. **[P1 — Saved Outfits Integrity (`OutfitsService`)]:**
   - Hitung `signature` kanonik di server dari sorted `itemIds`, cegah duplikasi `(userId, signature)` (kembalikan outfit existing atau `ConflictException` / idempotent return yang konsisten — disarankan menolak duplikat dengan `ConflictException` atau mengembalikan record existing agar aman terhadap double-submit), validasi `slot === dbItem.category`, normalisasi `name` pada `update` (`|| null`), sertakan `status` item di `formatOutfit`, dan pada `recordWear` hanya catat wear untuk item yang masih `ACTIVE` (tolak jika seluruh item `ARCHIVED`).
4. **[P1 — Flutter State, Stale `WARDROBE NOTE` & Cache Isolation]:**
   - Ubah `wardrobeGapsProvider` agar me-watch `authControllerProvider` (hanya fetch saat `AuthStateAuthenticated`, plus watch/listen atau invalidate dari mutasi wardrobe/outfit/preferences).
   - Tambahkan invalidasi `wardrobeGapsProvider` dan `outfitGeneratorProvider` pada mutasi wardrobe (`WardrobeAddItemScreen`, `WardrobeItemDetailScreen`, `WardrobeItemEditScreen`), `SavedOutfitsNotifier.recordWear` (juga invalidate `wardrobeListControllerProvider(userId)`), dan `OnboardingScreen` (saat simpan preferences).
   - Invalidate `wardrobeGapsProvider`, `savedOutfitsProvider`, dan `outfitGeneratorProvider` pada `AuthController.logout()`, `onSessionExpired()`, dan pergantian akun.
   - Tambahkan `clearOccasion` dan `clearStyle` pada `OutfitGeneratorState.copyWith` agar chip filter di `StylistScreen` bisa di-deselect / di-reset ke `null`.
5. **[P2 — Regression Tests]:**
   - Tambahkan unit/integration test untuk `UserStylePreference` di `RecommendationsService`, `OutfitsService` (ownership, duplicate signature, archived items di `recordWear`, `slot` validation), serta Flutter tests untuk invalidasi `wardrobeGapsProvider`, `OutfitGeneratorState.copyWith` clear filter, dan cache isolation pada `AuthController`.

---

## 15. Ringkasan Implementasi Phase 4 (Stage 4.2–4.6)

Seluruh minimal fix **P1–P2** dari Stage 4.1 telah diimplementasikan tanpa menambah migration database ke-8, tanpa mengubah skema PostgreSQL utama, tanpa menyentuh `.env`, dan tanpa panggilan Gemini langsung:

| Area | Implementasi Aktual | Status |
|---|---|---|
| **P1 — Fashion Preference Integration** | `RecommendationsService.generateOutfits` memuat `prisma.userStylePreference.findUnique({ where: { userId } })`. `UserStylePreferences` pada `types.ts` ditambah `preferredOccasions?: WardrobeOccasion[]`, dan `outfit-scorer.ts` (`preferenceScore`) menilai `preferredOccasions` saat tersedia tanpa mengubah bobot bawaan saat tidak diisi. | **IMPLEMENTED & VERIFIED** |
| **P1/P2 — Core Slot Validation** | `outfit-generator.ts` menambahkan `hasValidCoreSlots(items)` sehingga kombinasi wajib memenuhi `(hasTop && hasBottom) || hasDress`. Kombinasi `TOPS + ACCESSORIES` atau `ACCESSORIES` saja ditolak. | **IMPLEMENTED & VERIFIED** |
| **P1 — Saved Outfit Integrity & Concurrency** | `OutfitsService.save` menolak `itemIds` duplikat, memvalidasi `slot === dbItem.category`, menghitung `signature` kanonik (`[...uniqueItemIds].sort().join('\|')`) di server, menggunakan `pg_advisory_xact_lock(hashtext('outfit_save:' + userId + ':' + canonicalSignature))` dalam `$transaction`, dan menolak duplikasi `(userId, signature)` dengan `ConflictException`. `OutfitsService.update` menormalkan `name` kosong menjadi `null`. | **IMPLEMENTED & VERIFIED** |
| **P1 — Archived Item & Wear Tracking** | `OutfitsService.formatOutfit` menyertakan `status` dan `archivedAt` per item. `OutfitsService.recordWear` menolak tanggal masa depan (`BadRequestException`), menolak jika ada item berstatus non-`ACTIVE`, dan menjaga `lastWornAt` terbaru terhadap entri backdated. Di Flutter, `SavedOutfitItemModel` menambah `@Default('ACTIVE') String status` dan `SavedOutfitsScreen` menampilkan peringatan `'Contains archived item'` serta menonaktifkan `'Wear Today'` (`'Archived Item'`). | **IMPLEMENTED & VERIFIED** |
| **P1 — Flutter State, `WARDROBE NOTE` & Account Isolation** | `wardrobeGapsProvider`, `SavedOutfitsNotifier`, dan `OutfitGeneratorNotifier` kini me-`watch(authControllerProvider)` sehingga state otomatis bersih saat logout, session error, atau ganti akun. `OutfitGeneratorNotifier.generate()` juga menjaga respons *in-flight* agar diabaikan bila `userId` berubah di tengah request. | **IMPLEMENTED & VERIFIED** |
| **P1 — Cache Invalidation & Filter Clear** | Mutasi pada `WardrobeAddItemScreen`, `WardrobeItemDetailScreen`, `WardrobeItemEditScreen`, `OnboardingScreen`, dan `SavedOutfitsNotifier.recordWear` meng-invalidate `wardrobeGapsProvider` & `outfitGeneratorProvider` (serta `wardrobeListControllerProvider` dan `savedOutfitsProvider` sesuai konteks). `OutfitGeneratorState.copyWith` ditambah flag `clearOccasion` dan `clearStyle`. | **IMPLEMENTED & VERIFIED** |

---

## 16. Matriks Penyelesaian Defect (Audit -> Implementasi)

| Defect ID | Akar Masalah (Stage 4.1) | Perbaikan yang Diterapkan | Verifikasi |
|---|---|---|---|
| **D4-01** | `RecommendationsService` mengabaikan `UserStylePreference` di PostgreSQL | Memuat `userStylePreference` berdasarkan `userId`; explicit DTO `preferredStyles`/`preferredColors` meng-override DB, sedangkan DB `occasions` mengisi `preferredOccasions` | `phase4-recommendations.spec.ts` (`P4-PREF-01`, `P4-PREF-02`) + Real DB QA |
| **D4-02** | `WARDROBE NOTE` stale setelah mutasi wardrobe / ganti akun | `wardrobeGapsProvider` me-watch `authControllerProvider`; mutasi wardrobe, wear, dan onboarding meng-invalidate `wardrobeGapsProvider` | `phase4_recommendations_test.dart` (`P4-FL-02`, `P4-FL-03`) |
| **D4-03** | `savedOutfitsProvider` & `outfitGeneratorProvider` tidak terisolasi antar akun | Kedua notifier me-watch `authControllerProvider` (reset state saat logout/ganti akun) + in-flight `userId` guard di `generate()` | `phase4_recommendations_test.dart` (`P4-FL-03`, `P4-FL-04`) |
| **D4-04** | Chip filter `StylistScreen` tidak bisa di-reset ke `null` | Penambahan `clearOccasion` dan `clearStyle` pada `OutfitGeneratorState.copyWith` | `phase4_recommendations_test.dart` (`P4-FL-01`) |
| **D4-05** | `OutfitsService.save` mempercayai `signature` klien, mengizinkan duplikat `(userId, signature)`, tidak cek `slot`, & `recordWear` menerima item `ARCHIVED` | Validasi `slot === dbItem.category`, `signature` kanonik server-side, `pg_advisory_xact_lock`, penolakan `ARCHIVED` di `recordWear`, serta UI disable `'Wear Today'` | `phase4-recommendations.spec.ts` (`P4-OUTFIT-01..03`) + Real DB QA |
| **D4-06** | `outfit-generator.ts` masih meloloskan `TOPS + ACCESSORIES` tanpa `BOTTOMS`/`DRESS` | Penambahan `hasValidCoreSlots(items)` (`(hasTop && hasBottom) || hasDress`) | `phase4-recommendations.spec.ts` (`P4-GEN-01`, `P4-GEN-02`) |

---

## 17. Aturan Precedence Preferensi, Bobot Skor & Validasi Slot

1. **Precedence `UserStylePreference` (`RecommendationsService.generateOutfits`):**
   - Jika request DTO mengirimkan `preferredStyles` (non-empty), nilai DTO dipakai; jika tidak, dipakai `userStylePreference.preferredStyles` dari PostgreSQL.
   - Jika request DTO mengirimkan `preferredColors` (non-empty), nilai DTO dipakai; jika tidak, dipakai `userStylePreference.preferredColors` dari PostgreSQL.
   - `userStylePreference.occasions` dari PostgreSQL dipetakan ke `UserStylePreferences.preferredOccasions` (tetap terpisah dari filter keras `input.occasion`).
   - Jika `userStylePreference` belum ada (`null`), engine berjalan dengan perilaku default tanpa gagal.
2. **Bobot `preferenceScore` (`outfit-scorer.ts`):**
   - Tanpa `preferredOccasions`: `0.45 * styleMatch + 0.40 * colorMatch + 0.15 * favoriteBonus` (kompatibel penuh dengan baseline).
   - Dengan `preferredOccasions`: `0.38 * styleMatch + 0.35 * colorMatch + 0.12 * occasionMatch + 0.15 * favoriteBonus`.
   - Nilai compatibility score bersifat **rule-based deterministik**, bukan probabilitas atau akurasi machine learning.
3. **Validasi Slot Inti (`outfit-generator.ts`):**
   - `hasValidCoreSlots(items)` mewajibkan `hasDress || (hasTop && hasBottom)`. Wardrobe yang hanya memiliki `TOPS + ACCESSORIES` atau `ACCESSORIES` saja menghasilkan `[]` secara jujur.

---

## 18. Hasil Verifikasi Otomatis & Isolated PostgreSQL QA

Seluruh pengujian di bawah ini dijalankan **setelah edit kode terakhir**:

| Pemeriksaan | Perintah / Target | Hasil Aktual |
|---|---|---|
| **Backend TypeScript Check** | `npx tsc -p tsconfig.build.json --noEmit` | **PASS** (0 errors) |
| **Backend ESLint / Oxlint** | `npm run lint` | **PASS** (0 errors, 19 pre-existing `unbound-method` warnings pada file `.spec.ts`) |
| **Backend Build** | `npm run build` | **PASS** |
| **Backend Jest Suite** | `npm test -- --maxWorkers=4` | **PASS** (`43/43 suites, 228/228 tests passed`) |
| **Prisma Validation & Status** | `npx prisma validate` & `npx prisma migrate status` (DB `wardrobe_sense`) | **PASS** (7 migrations, schema up to date) |
| **Isolated PostgreSQL Phase 4 QA** | `wardrobe_sense_phase4_qa_test` (`backend/test/phase4-recommendations-qa.integration.ts`) | **PASS** (`PHASE4_REAL_DB_QA_PASSED`) |
| **Flutter Static Analysis** | `flutter analyze --no-pub` | **PASS** (0 issues) |
| **Flutter Test Suite** | `flutter test --no-pub` | **PASS** (`174/174 tests passed`, termasuk `P4-FL-01..04`) |
| **Flutter Web Build** | `flutter build web --no-pub --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1` | **PASS** (`√ Built build\web`) |

### Ringkasan Skenario Isolated PostgreSQL QA (`wardrobe_sense_phase4_qa_test`):
1. Preferensi user (`MINIMALIST` + `Navy/White` vs perubahan ke `STREETWEAR` + `Black`) mengubah skor/ranking rekomendasi secara nyata.
2. Akun kedua (Bob) dengan wardrobe kosong mendapatkan `[]` rekomendasi (isolasi lintas akun terverifikasi).
3. `POST /outfits` konkuren dengan item yang sama: tepat **1 request berhasil** (`pg_advisory_xact_lock`) dan **1 request ditolak** dengan `ConflictException`, dengan `signature` kanonik yang dihitung server.
4. Akses outfit milik akun lain (`findOne`, `update`, `delete`, `recordWear`) ditolak.
5. `recordWear` berhasil saat seluruh item `ACTIVE` (menambah `wearCount`, mengisi `lastWornAt`, serta menjaga `lastWornAt` terbaru terhadap entri backdated).
6. Setelah salah satu item diarsipkan (`status = 'ARCHIVED'`), `findAll` menampilkan `status: 'ARCHIVED'` dan `recordWear` ditolak dengan `BadRequestException`.

---

## 19. Matriks Bukti Test Case (`P4-TC01`–`P4-TC25`)

| ID | Scenario | Jenis Bukti Aktual | Status |
|---|---|---|---|
| P4-TC01 | Recommendation generation | `outfit-generator.spec.ts`, `recommendations.service.spec.ts`, Real DB QA | **PASS (Automated + DB QA)** |
| P4-TC02 | Empty wardrobe handling | `wardrobe-gap-analyzer.spec.ts`, `recommendations.service.spec.ts`, Real DB QA | **PASS (Automated + DB QA)** |
| P4-TC03 | Limited wardrobe (`TOPS + ACCESSORIES`) | `phase4-recommendations.spec.ts` (`P4-GEN-01`, `P4-GEN-02`) | **PASS (Automated)** |
| P4-TC04 | Clothing category compatibility (`DRESS` & `TOPS+BOTTOMS`) | `outfit-generator.spec.ts`, `phase4-recommendations.spec.ts` | **PASS (Automated)** |
| P4-TC05 | Color compatibility | `color-engine.spec.ts` (11 tests) | **PASS (Automated)** |
| P4-TC06 | Style compatibility | `outfit-scorer.spec.ts`, `phase4-recommendations.spec.ts` | **PASS (Automated)** |
| P4-TC07 | Occasion compatibility | `outfit-scorer.spec.ts`, `phase4-recommendations.spec.ts` | **PASS (Automated)** |
| P4-TC08 | Fashion preference integration (DB) | `phase4-recommendations.spec.ts` (`P4-PREF-01`, `P4-PREF-02`), Real DB QA | **PASS (Automated + DB QA)** |
| P4-TC09 | Recommendation after preference update | Real DB QA (`wardrobe_sense_phase4_qa_test`) | **PASS (DB QA)** |
| P4-TC10 | Recommendation without preferences (`null`) | `recommendations.service.spec.ts` | **PASS (Automated)** |
| P4-TC11 | Recommendation ranking consistency | `outfit-generator.spec.ts` (determinism) | **PASS (Automated)** |
| P4-TC12 | Duplicate outfit prevention | `phase4-recommendations.spec.ts` (`P4-OUTFIT-02`), Real DB QA (concurrent) | **PASS (Automated + DB QA)** |
| P4-TC13 | Archived item exclusion & `recordWear` guard | `phase4-recommendations.spec.ts` (`P4-OUTFIT-03`), Real DB QA, `saved_outfits_screen.dart` | **PASS (Automated + DB QA)** |
| P4-TC14 | Cross-user wardrobe exclusion | Real DB QA (`wardrobe_sense_phase4_qa_test`) | **PASS (DB QA)** |
| P4-TC15 | Wardrobe Gap Analysis | `wardrobe-gap-analyzer.spec.ts` | **PASS (Automated)** |
| P4-TC16 | Wardrobe gap refresh on auth/wardrobe mutation | `phase4_recommendations_test.dart` (`P4-FL-02`, `P4-FL-03`) | **PASS (Automated)** |
| P4-TC17 | Save recommended outfit (`slot` & server `signature`) | `phase4-recommendations.spec.ts` (`P4-OUTFIT-01`, `P4-OUTFIT-02`), Real DB QA, Web UAT | **PASS** |
| P4-TC18 | Saved outfit persistence | Real DB QA (`wardrobe_sense_phase4_qa_test`), Web UAT (`page.reload()`) | **PASS** |
| P4-TC19 | Delete saved outfit | `outfits.service.spec.ts`, Real DB QA | **PASS** |
| P4-TC20 | Saved outfit ownership | Real DB QA, API cross-user `GET /outfits/:id` (404), Web UAT Account B | **PASS** |
| P4-TC21 | Recommendation refresh after wardrobe changes | `phase4_recommendations_test.dart` (`P4-FL-02`), Web UAT | **PASS** |
| P4-TC22 | Stale `WARDROBE NOTE` handling | `phase4_recommendations_test.dart` (`P4-FL-02`, `P4-FL-03`), Web UAT | **PASS** |
| P4-TC23 | Account switching & cache isolation | `phase4_recommendations_test.dart` (`P4-FL-03`, `P4-FL-04`), Web UAT | **PASS** |
| P4-TC24 | Flutter recommendation UI & chip filter reset | `stylist_screen_test.dart`, `phase_r3_secondary_commerce_test.dart`, `phase4_recommendations_test.dart` (`P4-FL-01`), Web UAT | **PASS** |
| P4-TC25 | Existing auth, wardrobe & commerce regression | `228/228` Backend + `174/174` Flutter | **PASS** |
| **UAT-WEB** | **Targeted Manual Web UAT (Chrome + Backend lokal)** | **2 akun sintetis (`p4_uat_alice_1212@example.com`, `p4_uat_bob_1212@example.com`), Skenario A–F** | **PASS (2 temuan UX minor)** |

---

## 20. Hasil Targeted Manual Web UAT (Skenario A–F)

Pengujian dijalankan pada `http://127.0.0.1:54321` (Flutter Web build Phase 4 terbaru) dan `http://127.0.0.1:3000/api/v1` (Backend Phase 4 terbaru dengan `PAYMENT_PROVIDER=MOCK`, `SHIPPING_PROVIDER=MOCK`, `EMAIL_PROVIDER=MOCK`) menggunakan dua akun sintetis baru:
- **Akun A:** `p4_uat_alice_1212@example.com` (`UAT Alice`)
- **Akun B:** `p4_uat_bob_1212@example.com` (`UAT Bob`)

### A. Recommendation Generation — **PASS**
- **Empty Wardrobe:** Sebelum pakaian ditambahkan, `HomeScreen` menampilkan `0 IN ROTATION` dan `WARDROBE NOTE`: `"0 PIECES - Your wardrobe is empty. Add a few items and Wardrobe Sense will start analyzing it."` (`step_26.png`).
- **Active Items & Core Slots:** Setelah menambahkan 4 pakaian sintetis (`Ivory Minimalist Shirt` TOPS/White/MINIMAL/WORK, `Crimson Street Hoodie` TOPS/Red/STREETWEAR/CASUAL, `Navy Tailored Trousers` BOTTOMS/Navy/MINIMAL/WORK, `Black Leather Loafers` FOOTWEAR/Black/MINIMAL/WORK), `Stylist` menghasilkan 2 rekomendasi (`82%` / `81.8` dan `78%` / `78.3`), masing-masing berisi slot inti lengkap (`TOPS` + `BOTTOMS` + `FOOTWEAR`) lengkap dengan breakdown skor dan alasan rekomendasi (`step_88.png`).
- **Limited Wardrobe (`TOPS + ACCESSORIES`):** Terverifikasi pada `phase4-recommendations.spec.ts` (`P4-GEN-01`, `P4-GEN-02`) bahwa kombinasi tanpa kategori inti ditolak oleh `hasValidCoreSlots`.

### B. Fashion Preference Integration — **PASS**
- **Profile Style Preferences Update:** Preferensi Akun A diubah melalui `Profile -> Style Preferences` (`PUT /api/v1/users/me/preferences` 200) menjadi `Streetwear`, `Merlot Wine`, `Weekend Casual` (`step_115.png`).
- **Pengaruh Scoring/Ranking:** Saat kembali ke `Stylist` dengan filter `null`, skor `Ivory Minimalist Shirt` turun dari `86` menjadi `83` (`personalPreference` turun dari `77` menjadi `49`), sedangkan kombinasi `Crimson Street Hoodie` memperoleh `personalPreference` `59` (`step_123.png`).
- **Explicit Filter & Reset ke `null`:** Memilih `Casual` + `Streetwear` memfilter hasil ke outfit `Crimson Street Hoodie` (`78%`). Menekan `All Styles` dan menekan ulang chip `Casual` mengembalikan `selectedStyle` dan `selectedOccasion` ke `null` (`step_90.png`, `step_96.png`).

### C. Saved Outfit Management & Integrity — **PASS (1 Temuan UX Minor)**
- **Save & Persistensi:** Look 2 (`Casual Look`, ID `17e0f57e-2575-4aae-b56d-72d60ce963a8`) disimpan (`POST /api/v1/outfits` 201), tetap muncul setelah `page.reload()` (`step_141.png`).
- **Duplicate Save Prevention:** Percobaan menyimpan ulang outfit yang sama ditolak backend dengan `409 Conflict` (`"This outfit combination has already been saved."`), dan tidak ada duplikat di `Saved Looks`. *(Temuan UX minor #1: snackbar Flutter menampilkan teks mentah `DioException [bad response]: ... 409 ...` alih-alih mengekstrak pesan error ramah pengguna).*
- **Wear Today:** Mengklik `Wear Today` memicu `POST /api/v1/outfits/:id/wear` (201), memperbarui tampilan menjadi `Worn 1 time`, serta memperbarui `Home` menjadi `75% WORN RATE` (`3 of 4 worn`) (`step_152.png`, `step_158.png`).
- **Catatan Batasan Duplikasi DB:** Pencegahan duplikasi `(userId, signature)` saat ini menggunakan `pg_advisory_xact_lock` + pemeriksaan query dalam `$transaction` pada level aplikasi (`OutfitsService.save`), **bukan** database-level `UNIQUE` constraint pada tabel `outfits`.

### D. Archived Item Handling — **PASS (1 Temuan UX Minor)**
- Setelah `Navy Tailored Trousers` diarsipkan (`204`), `Saved Looks` setelah `Refresh saved looks` menampilkan `"Worn 1 time • Contains archived item"` dan tombol `"Archived Item"` dalam kondisi disabled (`step_195.png`). *(Temuan UX minor #2: sebelum klik `Refresh saved looks`, cache `savedOutfitsProvider` belum otomatis ter-invalidate saat archive di `WardrobeItemDetailScreen`).*
- Verifikasi langsung ke backend `POST /api/v1/outfits/17e0f57e-2575-4aae-b56d-72d60ce963a8/wear` mengembalikan HTTP `400 Bad Request` tanpa partial writes.
- `Stylist` (`POST /api/v1/recommendations/outfits`) mengembalikan `{"recommendations":[]}` sehingga item yang diarsipkan tidak lagi digunakan (`step_197.png`).

### E. Wardrobe Gap & `WARDROBE NOTE` Refresh — **PASS**
Melalui navigasi normal `StatefulShellRoute.indexedStack` (tanpa reload halaman):
- **Add 4 Garments:** `WARDROBE NOTE` langsung berubah dari `"0 PIECES - Your wardrobe is empty..."` ke `"4 PIECES - You have no outerwear yet."` (`step_86.png`).
- **Record Wear:** `WARDROBE SUMMARY` langsung berubah menjadi `75% WORN RATE` (`3 of 4 worn`) (`step_158.png`).
- **Edit Garment (`Ivory Minimalist Oxford Shirt`):** Nama item langsung terbarui di `Home` (`step_174.png`).
- **Update Style Preferences:** Navigasi kembali ke `Home` berjalan bersih tanpa request loop (`step_127.png`).
- **Archive Garment:** `WARDROBE NOTE` langsung berubah menjadi `"3 PIECES - You have no bottoms yet."` (`67% WORN RATE`, `2 of 3 worn`) (`step_189.png`).

### F. Account Switching & Ownership — **PASS**
- Logout Akun A -> Register/Login Akun B (`UAT Bob`, empty wardrobe): `Home` menampilkan `0 IN ROTATION` & empty `WARDROBE NOTE`, `Stylist` menampilkan `No Matching Outfits`, `Saved Looks` menampilkan `No Saved Looks Yet` (`step_211.png`, `step_213.png`, `step_215.png`).
- Verifikasi API lintas akun (`UAT Bob` mengakses `GET /api/v1/outfits/17e0f57e-2575-4aae-b56d-72d60ce963a8` milik `UAT Alice`): ditolak backend dengan HTTP `404`.
- Logout Akun B -> Login kembali Akun A: seluruh data wardrobe (`3 IN ROTATION`, `Ivory Minimalist Oxford Shirt`) dan `Saved Looks` (`Casual Look` dengan badge archived) tetap utuh (`step_219.png`, `step_221.png`).

---

## 21. Klasifikasi Generated Files & Rekomendasi Git Staging

Pemeriksaan `git diff -w --name-only` terhadap working tree menunjukkan bahwa dari seluruh file `.freezed.dart` dan `.g.dart` yang terdeteksi oleh `git status --short`:
- **Perubahan Fungsional Phase 4 (WAJIB DI-STAGE):**
  - `mobile/lib/features/stylist/data/models/saved_outfit_model.freezed.dart` (`+23/-20` non-whitespace, menambahkan field `status`)
  - `mobile/lib/features/stylist/data/models/saved_outfit_model.g.dart` (`+2` non-whitespace, serialisasi `status`)
- **CRLF-Only Whitespace Noise (46 file lainnya):**
  - `mobile/lib/core/storage/app_database.g.dart` serta 45 file `.freezed.dart`/`.g.dart` di `ai/`, `auth/`, `cart/`, `shop/`, `stylist/`, dan `wardrobe/` memiliki **0 perbedaan** pada `git diff -w --stat` (hanya noise line-ending LF/CRLF dari `build_runner`). File-file ini tidak diubah atau di-restore secara otomatis, dan disarankan **tidak** ikut di-stage pada commit Phase 4.

### Recommended Git Staging List (Phase 4)
**Backend:**
- `backend/src/recommendations/engine/types.ts`
- `backend/src/recommendations/engine/outfit-scorer.ts`
- `backend/src/recommendations/engine/outfit-generator.ts`
- `backend/src/recommendations/recommendations.service.ts`
- `backend/src/outfits/outfits.service.ts`
- `backend/src/outfits/outfits.service.spec.ts`
- `backend/src/recommendations/phase4-recommendations.spec.ts`
- `backend/test/phase4-recommendations-qa.integration.ts`

**Mobile (Flutter):**
- `mobile/lib/features/stylist/data/models/saved_outfit_model.dart`
- `mobile/lib/features/stylist/data/models/saved_outfit_model.freezed.dart`
- `mobile/lib/features/stylist/data/models/saved_outfit_model.g.dart`
- `mobile/lib/features/stylist/presentation/providers/stylist_providers.dart`
- `mobile/lib/features/stylist/presentation/screens/saved_outfits_screen.dart`
- `mobile/lib/features/stylist/presentation/screens/stylist_screen.dart`
- `mobile/lib/features/wardrobe/presentation/screens/wardrobe_add_item_screen.dart`
- `mobile/lib/features/wardrobe/presentation/screens/wardrobe_item_detail_screen.dart`
- `mobile/lib/features/wardrobe/presentation/screens/wardrobe_item_edit_screen.dart`
- `mobile/lib/features/onboarding/presentation/screens/onboarding_screen.dart`
- `mobile/lib/features/auth/presentation/providers/auth_controller.dart`
- `mobile/test/features/stylist/phase4_recommendations_test.dart`

**Dokumentasi:**
- `docs/PHASE_4_RECOMMENDATION_ENGINE_REPORT.md`

---

## 22. Phase 4.9 Pre-Handover Fixes, Limitations & Deferred Scope

### Perbaikan UX Minor yang Diselesaikan pada Phase 4.9
1. **[RESOLVED — UX Duplicate Save HTTP 409]:** `StylistScreen` (`stylist_screen.dart`) kini memanggil helper `formatSaveOutfitError(e)` yang mem-parsing `ApiException.fromResponseData` dari `DioException` sehingga HTTP `409 Conflict` menampilkan `"This outfit combination has already been saved."` (tanpa teks `DioException` mentah).
   - *Verifikasi:* Unit test `P4-FL-05` (`phase4_recommendations_test.dart`) **PASS**, serta verifikasi browser Chrome pada `http://127.0.0.1:54321` (`step_71_shot_1_duplicate_outfit_409.png`) **PASS**.
2. **[RESOLVED — UX Cache `savedOutfitsProvider` saat Archive/Restore]:** `WardrobeItemDetailScreen` (`wardrobe_item_detail_screen.dart`) kini memanggil `ref.invalidate(savedOutfitsProvider)` setelah `archiveItem` maupun `restoreItem` berhasil.
   - *Verifikasi:* Unit test `P4-FL-06` (`phase4_recommendations_test.dart`) **PASS**, serta verifikasi browser Chrome (`step_63_shot_1_saved_looks_after_restore.png` & `step_81_shot_1_saved_looks_after_archive.png`) yang menunjukkan `Saved Looks` langsung terbarui otomatis tanpa klik `Refresh saved looks` maupun reload halaman (**PASS**).
   - *Regresi Sequential Pasca-Perbaikan:* `flutter analyze --no-pub` (**0 issues**), `flutter test --no-pub` (**176/176 tests passed**), dan `flutter build web --no-pub --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1` (**PASS**).

### Batasan Teknis & Deferred Scope
- Pencegahan duplicate `(userId, signature)` di `OutfitsService.save` bergantung pada `pg_advisory_xact_lock` + validasi transaksional (belum ada database `UNIQUE` constraint `(userId, signature)` pada `schema.prisma`).
- Beam pruning per slot (`DEFAULT_BEAM = 6`) tetap mengevaluasi kandidat per slot sebelum kombinasi kartesian.
- **Deferred (Di Luar Scope Phase 4):** Live Gemini API, `POST /ai/analyze-clothing` HTTP 400 (dijadwalkan untuk **Phase 5**), label `AI VISION VERIFIED`, Refund, Actual Shipping Provider, External Webhook, External Email Delivery, Admin CMS, Wardrobe Analytics Dashboard, dan Praktikum H.

---

## 23. Definition of Done & Final Decision (**GO**)

1. Seluruh minimal fix P1–P2 dan perbaikan UX Phase 4.9 diterapkan tanpa migration ke-8 (`7/7 migrations`). — **TERPENUHI**
2. Backend (`43/43 suites, 228/228 tests`), Flutter (`176/176 tests`, `0` analyzer issues, Web build PASS), Isolated PostgreSQL Phase 4 QA (`PASS`), Targeted Manual Web UAT (`PASS`), dan Phase 4.9 Browser Verification (`PASS`) seluruhnya lulus. — **TERPENUHI**
3. **Keputusan Akhir:** **GO** — Seluruh acceptance criteria Phase 4 terpenuhi dan siap di-`commit` & di-`push` untuk handover ke anggota kelompok lain (dengan tetap mengabaikan 46 file `.freezed.dart`/`.g.dart` CRLF-only whitespace noise saat staging).

---

## 24. Updated Phase 0–14 Roadmap

| Phase | Nama Phase | Progress Saat Ini | Status |
|---|---|---|---|
| 0–1 | Architecture & Foundation | 95% | Verified |
| 2 | Auth, Profile & Onboarding | 95% | Closed for Demo Scope |
| 3 | Digital Wardrobe | 95% | Conditional Go (Pushed) |
| 4 | Recommendation Engine | **100% (Demo Scope)** | **GO — Siap Commit, Push & Handover** |
| 5 | AI Stylist & Vision Analysis | 78% | Next (`analyze-clothing` 400 & AI Vision — diserahkan ke anggota berikutnya) |
| 6–8 | Commerce, Cart, Checkout, Payments & Logistics | 90–95% | Closed for Demo Scope |
| 11 | Testing & Verification | 97% | Active |
| 13–14 | Admin Web & Future Extensions | Deferred | Deferred |
