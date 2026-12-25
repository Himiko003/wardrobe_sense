import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/shop/data/datasources/local_catalog_loader.dart';
import 'package:wardrobe_sense/features/shop/data/models/local_catalog_item.dart';

class _FakeAssetBundle extends CachingAssetBundle {
  _FakeAssetBundle(this.responses);

  final Map<String, String> responses;

  @override
  Future<ByteData> load(String key) async {
    final value = responses[key];
    if (value == null) {
      throw Exception('Unable to load asset: "$key".');
    }
    final bytes = Uint8List.fromList(utf8.encode(value));
    return ByteData.sublistView(bytes);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalCatalogLoader & LocalCatalogItem Tests', () {
    test('loads bundled assets/data/catalog.json with at least 8 items',
        () async {
      const loader = LocalCatalogLoader();
      final items = await loader.loadCatalog();

      expect(items.length, greaterThanOrEqualTo(8));
      expect(items.first.id, 'cat-001');
      expect(items.first.name, 'Cream Heavyweight Overshirt');
      expect(items.first.brand, 'STUDIO MINIMAL');
      expect(items.first.price, 499000);
      expect(items.first.formattedPrice, 'Rp 499.000');
      expect(items.first.sizes, isNotEmpty);
    });

    test('fromJson and toJson preserve catalog item structure', () {
      const item = LocalCatalogItem(
        id: 'cat-test',
        name: 'Test Linen Shirt',
        slug: 'test-linen-shirt',
        brand: 'ATELIER',
        category: 'Tops',
        price: 350000,
        compareAtPrice: 450000,
        primaryColor: 'Ivory',
        material: '100% Linen',
        style: 'CASUAL',
        compatibilityScore: 92,
        imageUrl: 'https://example.com/shirt.jpg',
        description: 'Lightweight summer shirt',
        sizes: ['S', 'M', 'L'],
        inStock: true,
      );

      final roundtrip = LocalCatalogItem.fromJson(item.toJson());
      expect(roundtrip.id, item.id);
      expect(roundtrip.name, item.name);
      expect(roundtrip.price, 350000);
      expect(roundtrip.formattedCompareAtPrice, 'Rp 450.000');
      expect(roundtrip.sizes, ['S', 'M', 'L']);
    });

    test('returns empty list when JSON array is empty or blank', () async {
      final emptyArrayLoader = LocalCatalogLoader(
        bundle: _FakeAssetBundle({LocalCatalogLoader.defaultAssetPath: '[]'}),
      );
      expect(await emptyArrayLoader.loadCatalog(), isEmpty);

      final blankLoader = LocalCatalogLoader(
        bundle: _FakeAssetBundle({LocalCatalogLoader.defaultAssetPath: '   '}),
      );
      expect(await blankLoader.loadCatalog(), isEmpty);
    });

    test('throws FormatException when JSON is invalid or not an array',
        () async {
      final malformedLoader = LocalCatalogLoader(
        bundle: _FakeAssetBundle(
          {LocalCatalogLoader.defaultAssetPath: '{invalid-json'},
        ),
      );
      expect(
        () => malformedLoader.loadCatalog(),
        throwsA(isA<FormatException>()),
      );

      final nonArrayLoader = LocalCatalogLoader(
        bundle: _FakeAssetBundle(
          {LocalCatalogLoader.defaultAssetPath: '{"items": []}'},
        ),
      );
      expect(
        () => nonArrayLoader.loadCatalog(),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
