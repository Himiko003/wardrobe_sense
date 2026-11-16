import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/shop/presentation/providers/shop_providers.dart';
import 'package:wardrobe_sense/features/shop/presentation/screens/shop_home_screen.dart';

import '../shop_test_fixtures.dart';

void main() {
  group('ShopHomeScreen Widget Tests', () {
    late FakeCatalogRepository fakeRepository;

    setUp(() {
      fakeRepository = FakeCatalogRepository();
    });

    Widget createTestWidget() {
      return ProviderScope(
        overrides: [
          catalogRepositoryProvider.overrideWithValue(fakeRepository),
        ],
        child: const MaterialApp(
          home: ShopHomeScreen(),
        ),
      );
    }

    testWidgets('renders editorial header and search bar',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('WARDROBE SENSE'), findsOneWidget);
      expect(find.text('Curated Commerce'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Search pieces, brands, styles...'), findsOneWidget);
    });

    testWidgets('renders curated wardrobe rail and collection grid',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('CURATED FOR YOUR WARDROBE'), findsOneWidget);
      expect(find.text('COLLECTION'), findsOneWidget);

      // Verify product names are rendered in the catalog
      expect(find.text('Cream Linen Overshirt'), findsWidgets);
      expect(find.text('Minimal White Leather Sneakers'), findsWidgets);
    });

    testWidgets('entering search query updates filter state',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final searchField = find.byType(TextField);
      await tester.enterText(searchField, 'linen');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(find.text('linen'), findsOneWidget);
    });

    testWidgets('tapping filter button opens catalog filter sheet',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final filterButton = find.byIcon(Icons.tune_outlined);
      expect(filterButton, findsOneWidget);
      await tester.tap(filterButton);
      await tester.pumpAndSettle();

      expect(find.text('FILTER & SORT'), findsOneWidget);
      expect(find.text('Sort By'), findsOneWidget);
      expect(find.text('Apply Filters'), findsOneWidget);
    });

    testWidgets(
        'tapping category chip then tapping All chip clears category filter',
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

      // Find category chip and tap it
      final topsChip = find.text('Tops');
      expect(topsChip, findsOneWidget);
      await tester.tap(topsChip);
      await tester.pumpAndSettle();

      expect(container.read(productFilterProvider).category, 'tops');

      // Tap 'All' chip
      final allChip = find.text('All');
      expect(allChip, findsOneWidget);
      await tester.tap(allChip);
      await tester.pumpAndSettle();

      expect(container.read(productFilterProvider).category, isNull);
    });
  });
}

