# LAPORAN PRAKTIKUM PEMROGRAMAN MOBILE
## Unit Testing & Widget Testing pada Aplikasi Wardrobe Sense

**Mata Kuliah:** Pemrograman Mobile  
**Proyek:** Wardrobe Sense (Flutter Mobile & Web)  
**Tanggal Pengujian:** 7 Desember 2026  

---

## Ringkasan Eksekutif

Pengujian otomatis (*automated testing*) pada aplikasi **Wardrobe Sense** dilakukan untuk memvalidasi kebenaran logika perhitungan internal serta keandalan elemen dan interaksi antarmuka pengguna (*User Interface*). Pengujian mencakup tiga unit test fungsi perhitungan *Cost Per Wear* (CPW) menggunakan pola **Arrange–Act–Assert (AAA)**, widget test untuk memverifikasi elemen dan interaksi halaman katalog (`ShopHomeScreen`), pemanfaatan `ValueKey` sebagai pengenal deterministik widget dalam pengujian, serta verifikasi penuh menggunakan `flutter analyze --no-pub` dan `flutter test --no-pub`. Seluruh **158 pengujian lulus (158/158 PASS)** tanpa *warning* maupun *error* analisis statis (`0 issues`).

---

## Soal 1 — Tiga Unit Test Fungsi Perhitungan Menggunakan Pola Arrange, Act, Assert

### 1.1 Penjelasan Implementasi
Aplikasi Wardrobe Sense memiliki fungsi perhitungan aktual `HomeWardrobeSummary.computeAverageCpw(List<WardrobeItemModel> items)` yang bertugas menghitung rata-rata *Cost Per Wear* (CPW) dari koleksi pakaian pengguna. Fungsi ini menyaring item yang memiliki harga beli (`purchasePrice`) valid dan jumlah pemakaian (`wearCount > 0`), menghitung CPW per item (`numeric / item.wearCount`), menghitung rata-rata aritmetika dari item yang valid (`totalCpw / counted`), lalu memformat hasil ke dalam tipe `CpwResult` (`Rp ...k` untuk ribuan, `Rp ...M` untuk jutaan, atau `'—'` apabila tidak ada data valid).

Agar dapat diuji secara langsung melalui unit test tanpa mengubah rumus, algoritma, maupun tampilan UI, visibilitas `_computeAverageCpw` dan `_CpwResult` diubah menjadi `computeAverageCpw` (metode statis pada `HomeWardrobeSummary`) dan `CpwResult`.

### 1.2 Lokasi File
- **Fungsi yang Diuji:** `mobile/lib/features/home/presentation/widgets/home_wardrobe_summary.dart`
- **File Unit Test:** `mobile/test/features/wardrobe/wardrobe_cpw_calculation_test.dart`

### 1.3 Potongan Source Code Aktual

**Fungsi Perhitungan Aktual (`home_wardrobe_summary.dart`):**
```dart
  /// Computes the average Cost Per Wear across wardrobe items with valid price and wear count.
  static CpwResult computeAverageCpw(List<WardrobeItemModel> items) {
    double totalCpw = 0;
    int counted = 0;

    for (final item in items) {
      if (item.purchasePrice != null && item.wearCount > 0) {
        final numeric = double.tryParse(
          item.purchasePrice!.replaceAll(RegExp(r'[^0-9.]'), ''),
        );
        if (numeric != null && numeric > 0) {
          totalCpw += numeric / item.wearCount;
          counted++;
        }
      }
    }

    if (counted == 0) {
      return const CpwResult(value: '—', hint: 'Add price & wears');
    }

    final avg = (totalCpw / counted).round();
    final formatted = avg >= 1000000
        ? 'Rp ${(avg / 1000000).toStringAsFixed(1)}M'
        : avg >= 1000
            ? 'Rp ${(avg / 1000).round()}k'
            : 'Rp $avg';

    return CpwResult(
      value: formatted,
      hint: '$counted ${counted == 1 ? 'item' : 'items'} tracked',
    );
  }
```

**Tiga Unit Test Pola AAA (`wardrobe_cpw_calculation_test.dart`):**
```dart
  group('HomeWardrobeSummary.computeAverageCpw Unit Tests (AAA)', () {
    test(
        'returns placeholder when list is empty or items lack valid price and wear count',
        () {
      // Arrange
      final items = <WardrobeItemModel>[
        _buildWardrobeItem(id: 'no-price', purchasePrice: null, wearCount: 4),
        _buildWardrobeItem(id: 'zero-wear', purchasePrice: '450000', wearCount: 0),
      ];

      // Act
      final result = HomeWardrobeSummary.computeAverageCpw(items);

      // Assert
      expect(result.value, '—');
      expect(result.hint, 'Add price & wears');
    });

    test(
        'calculates accurate arithmetic average Cost Per Wear across multiple items in thousands',
        () {
      // Arrange
      final items = <WardrobeItemModel>[
        _buildWardrobeItem(id: 'overshirt', purchasePrice: '300000', wearCount: 3),
        _buildWardrobeItem(id: 'trousers', purchasePrice: '500000', wearCount: 2),
        _buildWardrobeItem(id: 'untracked', purchasePrice: null, wearCount: 5),
      ];

      // Act
      final result = HomeWardrobeSummary.computeAverageCpw(items);

      // Assert
      expect(result.value, 'Rp 175k');
      expect(result.hint, '2 items tracked');
    });

    test('formats Cost Per Wear in millions for high-value single-wear item',
        () {
      // Arrange
      final items = <WardrobeItemModel>[
        _buildWardrobeItem(
          id: 'tailored-coat',
          purchasePrice: '3000000',
          wearCount: 2,
        ),
      ];

      // Act
      final result = HomeWardrobeSummary.computeAverageCpw(items);

      // Assert
      expect(result.value, 'Rp 1.5M');
      expect(result.hint, '1 item tracked');
    });
  });
```

### 1.4 Penjelasan Source Code
1. **Arrange:** Menyiapkan daftar objek `WardrobeItemModel` menggunakan helper fixture `_buildWardrobeItem` dengan variasi `purchasePrice` dan `wearCount`.
2. **Act:** Memanggil fungsi target `HomeWardrobeSummary.computeAverageCpw(items)` secara langsung tanpa menulis ulang rumus perhitungan di dalam berkas test.
3. **Assert:** Memverifikasi `result.value` dan `result.hint`. Pada skenario kedua, item pertama memiliki CPW `300.000 / 3 = 100.000`, item kedua `500.000 / 2 = 250.000`, dan item ketiga (`purchasePrice: null`) diabaikan. Rata-rata aritmetika aktual adalah `(100.000 + 250.000) / 2 = 175.000` (`Rp 175k`) dengan `2 items tracked`.

### 1.5 Tabel Skenario & Hasil Pengujian Unit Test

| No | Skenario Pengujian | Expected Result | Actual Result | Status |
| --- | --- | --- | --- | --- |
| 1 | Item tanpa harga (`null`) dan item dengan `wearCount == 0` | `value == '—'`, `hint == 'Add price & wears'` | `value == '—'`, `hint == 'Add price & wears'` | **PASS** |
| 2 | Rata-rata CPW beberapa item valid skala ribuan + 1 item invalid diabaikan | `value == 'Rp 175k'`, `hint == '2 items tracked'` | `value == 'Rp 175k'`, `hint == '2 items tracked'` | **PASS** |
| 3 | Perhitungan CPW item bernilai tinggi skala jutaan (`3000000 / 2`) | `value == 'Rp 1.5M'`, `hint == '1 item tracked'` | `value == 'Rp 1.5M'`, `hint == '1 item tracked'` | **PASS** |

---

## Soal 2 — Dua Widget Test untuk Memverifikasi Elemen dan Interaksi Halaman Katalog

### 2.1 Penjelasan Implementasi
Pengujian antarmuka halaman katalog dilakukan pada `ShopHomeScreen` menggunakan `flutter_test` dan `ProviderScope` / `UncontrolledProviderScope` dengan `FakeCatalogRepository` sebagai *mock repository*. Dari lima skenario *widget test* yang tersedia, dua skenario utama dipilih untuk merepresentasikan verifikasi elemen halaman katalog dan verifikasi interaksi pengguna beserta perubahan state-nya.

### 2.2 Lokasi File
- **Halaman Katalog:** `mobile/lib/features/shop/presentation/screens/shop_home_screen.dart`
- **File Widget Test:** `mobile/test/features/shop/presentation/shop_home_screen_test.dart`

### 2.3 Potongan Source Code Aktual

**Widget Test 1 — Verifikasi Elemen Halaman Katalog (`shop_home_screen_test.dart`):**
```dart
    testWidgets('renders editorial header and search bar',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('WARDROBE SENSE'), findsOneWidget);
      expect(find.text('Curated Commerce'), findsOneWidget);
      expect(find.byKey(const ValueKey('shop_search_field')), findsOneWidget);
      expect(find.byKey(const ValueKey('shop_filter_button')), findsOneWidget);
      expect(find.text('Search pieces, brands, styles...'), findsOneWidget);
    });
```

**Widget Test 2 — Verifikasi Interaksi Pencarian & Reset pada Halaman Katalog (`shop_home_screen_test.dart`):**
```dart
    testWidgets('entering search query updates filter state',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          catalogRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ShopHomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final searchField = find.byKey(const ValueKey('shop_search_field'));
      expect(searchField, findsOneWidget);
      await tester.enterText(searchField, 'linen');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(container.read(productFilterProvider).search, 'linen');

      final clearButton = find.byKey(const ValueKey('clear'));
      expect(clearButton, findsOneWidget);
      await tester.tap(clearButton);
      await tester.pumpAndSettle();

      expect(container.read(productFilterProvider).search, isNull);
    });
```

### 2.4 Penjelasan Source Code
- **Widget Test 1** merender `ShopHomeScreen` pada ukuran layar mobile (`430x932`), menunggu animasi/future selesai melalui `pumpAndSettle()`, lalu memverifikasi elemen penting: judul `WARDROBE SENSE`, subjudul `Curated Commerce`, kolom pencarian (`ValueKey('shop_search_field')`), tombol filter (`ValueKey('shop_filter_button')`), serta teks *hint* pencarian.
- **Widget Test 2** menggunakan `UncontrolledProviderScope` dengan `ProviderContainer` agar test dapat membaca state Riverpod `productFilterProvider`. Pengujian memasukkan kata kunci `'linen'` ke kolom pencarian, memicu aksi *submit* keyboard (`TextInputAction.search`), memverifikasi state `productFilterProvider.search` berubah menjadi `'linen'`, kemudian mengetuk tombol hapus (`ValueKey('clear')`) dan memastikan state `search` kembali menjadi `null`.

### 2.5 Tabel Skenario & Hasil Pengujian Widget Test

| No | Skenario Pengujian | Expected Result | Actual Result | Status |
| --- | --- | --- | --- | --- |
| 1 | Verifikasi elemen header, kolom pencarian, dan tombol filter pada `ShopHomeScreen` | Seluruh elemen (`WARDROBE SENSE`, `Curated Commerce`, `shop_search_field`, `shop_filter_button`, hint text) ditemukan tepat 1 kali | Semua elemen terender dan ditemukan sesuai ekspektasi | **PASS** |
| 2 | Interaksi input pencarian `'linen'`, submit search, lalu tap tombol clear | `productFilterProvider.search` berubah menjadi `'linen'`, kemudian kembali menjadi `null` setelah tombol `clear` ditekan | State filter berubah menjadi `'linen'` lalu ter-reset menjadi `null` | **PASS** |

*(Catatan: tiga widget test katalog lainnya pada `shop_home_screen_test.dart` — render grid koleksi, membuka `CatalogFilterSheet` via `shop_filter_button`, dan toggle chip kategori `Tops`/`All` — juga tetap dipertahankan dan seluruhnya PASS.)*

---

## Soal 3 — Implementasi `ValueKey` pada Elemen Antarmuka yang Diuji

### 3.1 Penjelasan Implementasi
`ValueKey` ditambahkan secara minimal pada elemen interaktif utama halaman katalog `ShopHomeScreen` tanpa mengubah tampilan visual, layout, warna, tipografi, maupun perilaku pengguna:
1. `ValueKey('shop_search_field')` pada `TextField` kolom pencarian.
2. `ValueKey('shop_filter_button')` pada tombol filter `_CommerceIconButton` (beserta parameter `super.key` pada konstruktor `_CommerceIconButton`).
3. `ValueKey('clear')` yang sudah tersedia pada `IconButton` penghapus teks pencarian di `ShopHomeScreen` dimanfaatkan langsung dalam pengujian interaksi.

### 3.2 Lokasi File
- `mobile/lib/features/shop/presentation/screens/shop_home_screen.dart`
- `mobile/test/features/shop/presentation/shop_home_screen_test.dart`

### 3.3 Potongan Source Code Aktual (`shop_home_screen.dart`)

```dart
// Tombol filter pada masthead katalog
_CommerceIconButton(
  key: const ValueKey('shop_filter_button'),
  icon: Icons.tune_outlined,
  tooltip: context.l10n.filterAndSortTooltip,
  onPressed: onFilter,
),
```

```dart
// Kolom pencarian dan tombol hapus pencarian pada katalog
child: TextField(
  key: const ValueKey('shop_search_field'),
  controller: searchController,
  onSubmitted: onSearchSubmitted,
  ...
  decoration: InputDecoration(
    ...
    suffixIcon: hasSearchText
        ? IconButton(
            key: const ValueKey('clear'),
            tooltip: context.l10n.clearSearch,
            onPressed: onClearSearch,
            ...
          )
        : null,
  ),
),
```

### 3.4 Penjelasan Source Code
Penggunaan `const ValueKey(...)` memberikan identitas unik yang stabil bagi `WidgetTester` untuk menemukan widget target menggunakan `find.byKey(...)`. Pendekatan ini lebih tangguh terhadap perubahan teks lokalisasi (*i18n*) atau ikon dibandingkan pencarian berbasis teks semata.

### 3.5 Tabel Verifikasi `ValueKey`

| Elemen Antarmuka | `ValueKey` yang Digunakan | Pengujian yang Menggunakan `find.byKey` | Expected Result | Actual Result | Status |
| --- | --- | --- | --- | --- | --- |
| Kolom pencarian katalog | `ValueKey('shop_search_field')` | `renders editorial header and search bar` & `entering search query updates filter state` | Widget ditemukan & menerima input `'linen'` | Ditemukan (`findsOneWidget`) & input berhasil | **PASS** |
| Tombol hapus pencarian | `ValueKey('clear')` | `entering search query updates filter state` | Muncul saat ada teks & me-reset filter saat diketuk | Ditemukan (`findsOneWidget`) & state kembali `null` | **PASS** |
| Tombol filter katalog | `ValueKey('shop_filter_button')` | `renders editorial header and search bar` & `tapping filter button opens catalog filter sheet` | Widget ditemukan & membuka `FILTER & SORT` saat diketuk | Ditemukan (`findsOneWidget`) & modal terbuka | **PASS** |

---

## Soal 4 — Eksekusi `flutter test` dan Laporan Hasil Pengujian

### 4.1 Penjelasan Implementasi
Verifikasi dilakukan dalam tiga tahap:
1. Menjalankan pengujian terarah pada file unit test CPW dan widget test `ShopHomeScreen`.
2. Menjalankan analisis statis `flutter analyze --no-pub` untuk memastikan tidak ada error atau warning lint.
3. Menjalankan seluruh rangkaian pengujian (`flutter test --no-pub`) untuk memastikan 155 pengujian lama + 3 pengujian baru = **158 pengujian** lulus seluruhnya tanpa regresi.

### 4.2 Lokasi Bukti Output Terminal
- `docs/praktikum_testing/targeted_test_output.txt`
- `docs/praktikum_testing/flutter_analyze_output.txt`
- `docs/praktikum_testing/flutter_test_full_output.txt`

### 4.3 Bukti Output Terminal Aktual

**1. Output Pengujian Terarah (`targeted_test_output.txt`):**
```text
00:00 +0: loading C:/Tugas/Semester 7/Pemograman Mobile/praktikum/new_ui_projek_akhir/wardrobe_sense/mobile/test/features/wardrobe/wardrobe_cpw_calculation_test.dart
00:00 +0: C:/Tugas/Semester 7/Pemograman Mobile/praktikum/new_ui_projek_akhir/wardrobe_sense/mobile/test/features/wardrobe/wardrobe_cpw_calculation_test.dart: HomeWardrobeSummary.computeAverageCpw Unit Tests (AAA) returns placeholder when list is empty or items lack valid price and wear count
00:00 +1: C:/Tugas/Semester 7/Pemograman Mobile/praktikum/new_ui_projek_akhir/wardrobe_sense/mobile/test/features/wardrobe/wardrobe_cpw_calculation_test.dart: HomeWardrobeSummary.computeAverageCpw Unit Tests (AAA) calculates accurate arithmetic average Cost Per Wear across multiple items in thousands
00:00 +2: C:/Tugas/Semester 7/Pemograman Mobile/praktikum/new_ui_projek_akhir/wardrobe_sense/mobile/test/features/wardrobe/wardrobe_cpw_calculation_test.dart: HomeWardrobeSummary.computeAverageCpw Unit Tests (AAA) formats Cost Per Wear in millions for high-value single-wear item
00:01 +3: C:/Tugas/Semester 7/Pemograman Mobile/praktikum/new_ui_projek_akhir/wardrobe_sense/mobile/test/features/shop/presentation/shop_home_screen_test.dart: ShopHomeScreen Widget Tests renders editorial header and search bar
00:02 +4: C:/Tugas/Semester 7/Pemograman Mobile/praktikum/new_ui_projek_akhir/wardrobe_sense/mobile/test/features/shop/presentation/shop_home_screen_test.dart: ShopHomeScreen Widget Tests renders curated wardrobe rail and collection grid
00:02 +5: C:/Tugas/Semester 7/Pemograman Mobile/praktikum/new_ui_projek_akhir/wardrobe_sense/mobile/test/features/shop/presentation/shop_home_screen_test.dart: ShopHomeScreen Widget Tests entering search query updates filter state
00:02 +6: C:/Tugas/Semester 7/Pemograman Mobile/praktikum/new_ui_projek_akhir/wardrobe_sense/mobile/test/features/shop/presentation/shop_home_screen_test.dart: ShopHomeScreen Widget Tests tapping filter button opens catalog filter sheet
00:02 +7: C:/Tugas/Semester 7/Pemograman Mobile/praktikum/new_ui_projek_akhir/wardrobe_sense/mobile/test/features/shop/presentation/shop_home_screen_test.dart: ShopHomeScreen Widget Tests tapping category chip then tapping All chip clears category filter
00:02 +8: All tests passed!
```

**2. Output Analisis Statis (`flutter_analyze_output.txt`):**
```text
Analyzing mobile...                                             
No issues found! (ran in 43.3s)
```

**3. Ringkasan Output Full Test Suite (`flutter_test_full_output.txt`):**
```text
00:26 +153: .../wardrobe_cpw_calculation_test.dart: HomeWardrobeSummary.computeAverageCpw Unit Tests (AAA) returns placeholder when list is empty or items lack valid price and wear count
00:26 +154: .../wardrobe_cpw_calculation_test.dart: HomeWardrobeSummary.computeAverageCpw Unit Tests (AAA) calculates accurate arithmetic average Cost Per Wear across multiple items in thousands
00:26 +155: .../wardrobe_cpw_calculation_test.dart: HomeWardrobeSummary.computeAverageCpw Unit Tests (AAA) formats Cost Per Wear in millions for high-value single-wear item
00:27 +156: .../widget_test.dart: Wardrobe Sense application boots to login when unauthenticated
00:28 +157: .../widget_test.dart: Wardrobe Sense application boots to main shell when authenticated and onboarded
00:28 +158: All tests passed!
```

### 4.4 Ringkasan Hasil Pengujian Akhir

| Pemeriksaan | Expected Result | Actual Result | Status |
| --- | --- | --- | --- |
| `flutter analyze --no-pub` | `0 issues` | `No issues found! (ran in 43.3s)` | **PASS** |
| Pengujian Terarah (`CPW` + `ShopHomeScreen`) | `8/8 passed` | `00:02 +8: All tests passed!` | **PASS** |
| Full Suite `flutter test --no-pub` | `158/158 passed` (`155` existing + `3` baru) | `00:28 +158: All tests passed!` | **PASS** |

---

## Kesimpulan

Seluruh kebutuhan praktikum (3 unit test fungsi perhitungan pola Arrange–Act–Assert pada `HomeWardrobeSummary.computeAverageCpw`, 2 widget test elemen & interaksi halaman katalog `ShopHomeScreen`, implementasi serta verifikasi `ValueKey`, dan eksekusi penuh `flutter test`) telah terpenuhi dengan hasil **158/158 tests passed** dan **0 issues** pada `flutter analyze --no-pub`.
