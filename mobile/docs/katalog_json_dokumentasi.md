# Dokumentasi Tugas: Aplikasi Katalog Berbasis Data JSON

Dokumentasi ini menjelaskan implementasi katalog produk berbasis file JSON lokal pada aplikasi **Wardrobe Sense** (`wardrobe_sense/mobile`).

---

## 1. Sumber Data JSON (`assets/data/catalog.json`)

File JSON ditempatkan pada `assets/data/catalog.json` dan berisi **10 item produk fashion** (melebihi syarat minimal 8 item). File telah didaftarkan pada `pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/data/catalog.json
```

### Struktur Setiap Objek JSON

| Field | Tipe | Keterangan |
| :--- | :--- | :--- |
| `id` | `String` | ID unik produk (contoh: `"cat-001"`) |
| `name` | `String` | Nama produk |
| `slug` | `String` | Slug URL-friendly produk |
| `brand` | `String` | Nama brand |
| `category` | `String` | Kategori (`Tops`, `Bottoms`, `Outerwear`, `Footwear`, `Accessories`) |
| `price` | `number` | Harga dalam IDR |
| `compareAtPrice` | `number \| null` | Harga coret sebelum diskon (opsional) |
| `currency` | `String` | Mata uang (`"IDR"`) |
| `primaryColor` | `String` | Warna dominan |
| `material` | `String` | Bahan pakaian/produk |
| `style` | `String` | Gaya busana (`SMART_CASUAL`, `MINIMALIST`, dll.) |
| `compatibilityScore` | `int` | Skor kecocokan AI dengan wardrobe (0–100) |
| `imageUrl` | `String` | URL gambar produk |
| `description` | `String` | Deskripsi detail produk |
| `sizes` | `List<String>` | Daftar ukuran yang tersedia |
| `inStock` | `bool` | Status ketersediaan stok |

---

## 2. Model Data Dart (`LocalCatalogItem`)

File: `lib/features/shop/data/models/local_catalog_item.dart`

* `LocalCatalogItem.fromJson(Map<String, dynamic> json)` memetakan setiap objek JSON menjadi instance Dart bertipe aman (termasuk nilai default jika ada field opsional yang kosong).
* `LocalCatalogItem.listFromJsonString(String rawJson)` mendekode string JSON array dan melempar `FormatException` apabila format JSON tidak valid atau bukan array.
* Helper `formattedPrice` dan `formattedCompareAtPrice` memformat angka ke format Rupiah (`Rp 499.000`).

---

## 3. Pemuatan Asinkron & `FutureBuilder`

* **Loader**: `LocalCatalogLoader` (`lib/features/shop/data/datasources/local_catalog_loader.dart`) memuat `assets/data/catalog.json` secara asinkron menggunakan `AssetBundle.loadString()`.
* **UI Screen**: `JsonCatalogScreen` (`lib/features/shop/presentation/screens/json_catalog_screen.dart`), diakses melalui route `/shop/json-catalog` atau tombol ikon arsip JSON pada masthead halaman Shop.
* **Penanganan State pada `FutureBuilder`**:
  1. `ConnectionState.waiting` → menampilkan indikator loading (`LOADING CATALOG.JSON...`).
  2. `snapshot.hasError` → menampilkan pesan error dan tombol `RETRY` untuk memuat ulang `Future`.
  3. `snapshot.data == null || snapshot.data!.isEmpty` → menampilkan empty state (`No Catalog Items Found`) dan tombol `RELOAD ARCHIVE`.
  4. Data tersedia → menampilkan grid 2 kolom produk, filter kategori (`All`, `Tops`, `Bottoms`, `Outerwear`, `Footwear`, `Accessories`), serta detail sheet saat produk ditekan.

---

## 4. Hasil Pengujian

Pengujian otomatis ditulis pada:
- `test/features/shop/data/local_catalog_loader_test.dart` (4 unit test)
- `test/features/shop/presentation/json_catalog_screen_test.dart` (4 widget test)

### Tabel Skenario & Hasil Uji

| No | Skenario Pengujian | Jenis Test | Hasil |
| :--- | :--- | :--- | :--- |
| 1 | Memuat `assets/data/catalog.json` asli & verifikasi jumlah item >= 8 (10 item) | Unit Test | **Lulus (Passed)** |
| 2 | Roundtrip `fromJson` / `toJson` & format harga Rupiah (`Rp 499.000`) | Unit Test | **Lulus (Passed)** |
| 3 | Penanganan JSON kosong (`[]` atau whitespace) mengembalikan list kosong | Unit Test | **Lulus (Passed)** |
| 4 | Penanganan JSON rusak / bukan array melempar `FormatException` | Unit Test | **Lulus (Passed)** |
| 5 | `FutureBuilder` menampilkan indikator loading saat `ConnectionState.waiting` | Widget Test | **Lulus (Passed)** |
| 6 | `FutureBuilder` menampilkan 10 item dari `catalog.json` & filter kategori | Widget Test | **Lulus (Passed)** |
| 7 | `FutureBuilder` menampilkan empty state (`No Catalog Items Found`) saat data kosong | Widget Test | **Lulus (Passed)** |
| 8 | `FutureBuilder` menampilkan error state + tombol `RETRY` memulihkan data | Widget Test | **Lulus (Passed)** |

### Ringkasan Eksekusi Terminal

* `flutter analyze lib/features/shop/ lib/app/router/app_router.dart test/features/shop/` → **No issues found** (0 error, 0 warning).
* `flutter test test/features/shop/` → **23/23 tests passed** (8 test baru katalog JSON + 15 test modul shop yang sudah ada).
