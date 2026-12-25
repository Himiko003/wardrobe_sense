import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/shop/data/datasources/local_catalog_loader.dart';
import 'package:wardrobe_sense/features/shop/data/models/local_catalog_item.dart';
import 'package:wardrobe_sense/features/shop/presentation/screens/json_catalog_screen.dart';

class _StubCatalogLoader extends LocalCatalogLoader {
  _StubCatalogLoader(this.handler);

  final Future<List<LocalCatalogItem>> Function() handler;

  @override
  Future<List<LocalCatalogItem>> loadCatalog() => handler();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('JsonCatalogScreen Widget Tests', () {
    testWidgets('shows loading indicator while FutureBuilder is waiting',
        (tester) async {
      final completer = Completer<List<LocalCatalogItem>>();
      final loader = _StubCatalogLoader(() => completer.future);

      await tester.pumpWidget(
        MaterialApp(home: JsonCatalogScreen(loader: loader)),
      );

      expect(find.text('LOADING CATALOG.JSON...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets(
        'loads bundled catalog.json asynchronously and filters by category',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const MaterialApp(home: JsonCatalogScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('10 PIECES LOADED'), findsOneWidget);
      expect(find.text('Cream Heavyweight Overshirt'), findsOneWidget);
      expect(find.text('Rp 499.000'), findsOneWidget);

      // Filter by Footwear (scroll chip into view first on narrow screen)
      await tester.ensureVisible(find.text('FOOTWEAR'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('FOOTWEAR'));
      await tester.pumpAndSettle();

      expect(find.text('Minimal White Leather Court Sneakers'), findsOneWidget);
      expect(find.text('Cream Heavyweight Overshirt'), findsNothing);
    });

    testWidgets('handles empty catalog data gracefully', (tester) async {
      final loader = _StubCatalogLoader(() async => const []);

      await tester.pumpWidget(
        MaterialApp(home: JsonCatalogScreen(loader: loader)),
      );
      await tester.pumpAndSettle();

      expect(find.text('No Catalog Items Found'), findsOneWidget);
      expect(find.text('RELOAD ARCHIVE'), findsOneWidget);
    });

    testWidgets('handles loading error and allows retry', (tester) async {
      var shouldFail = true;
      final loader = _StubCatalogLoader(() async {
        if (shouldFail) {
          throw const FormatException('Corrupted catalog.json');
        }
        return const [
          LocalCatalogItem(
            id: 'cat-1',
            name: 'Recovered Item',
            slug: 'recovered-item',
            brand: 'STUDIO',
            category: 'Tops',
            price: 300000,
            primaryColor: 'Cream',
            material: 'Cotton',
            style: 'CASUAL',
            compatibilityScore: 90,
            imageUrl: '',
            description: 'Recovered after retry',
          ),
        ];
      });

      await tester.pumpWidget(
        MaterialApp(home: JsonCatalogScreen(loader: loader)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Failed to Load Catalog'), findsOneWidget);
      expect(find.textContaining('Corrupted catalog.json'), findsOneWidget);
      expect(find.text('RETRY'), findsOneWidget);

      shouldFail = false;
      await tester.tap(find.text('RETRY'));
      await tester.pumpAndSettle();

      expect(find.text('1 PIECES LOADED'), findsOneWidget);
      expect(find.text('Recovered Item'), findsOneWidget);
    });
  });
}
