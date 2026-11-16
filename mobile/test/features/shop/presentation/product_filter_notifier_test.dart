import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/shop/presentation/providers/shop_providers.dart';

void main() {
  group('ProductFilterNotifier', () {
    test('initial state has no category or search filter', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(productFilterProvider);
      expect(state.category, isNull);
      expect(state.search, isNull);
      expect(state.page, 1);
    });

    test('setCategory sets the category and resets page', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(productFilterProvider.notifier).setCategory('outerwear');
      expect(container.read(productFilterProvider).category, 'outerwear');
      expect(container.read(productFilterProvider).page, 1);
    });

    test('setCategory(null) clears active category when All is chosen', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(productFilterProvider.notifier);
      notifier.setCategory('outerwear');
      expect(container.read(productFilterProvider).category, 'outerwear');

      // Tapping "All" category chip passes null
      notifier.setCategory(null);
      expect(container.read(productFilterProvider).category, isNull);
      expect(container.read(productFilterProvider).page, 1);
    });

    test('setCategory with "all" or empty string also clears category', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(productFilterProvider.notifier);
      notifier.setCategory('pants');
      expect(container.read(productFilterProvider).category, 'pants');

      notifier.setCategory('all');
      expect(container.read(productFilterProvider).category, isNull);

      notifier.setCategory('tops');
      expect(container.read(productFilterProvider).category, 'tops');

      notifier.setCategory('   ');
      expect(container.read(productFilterProvider).category, isNull);
    });

    test('setCategory toggles off when same category is tapped again', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(productFilterProvider.notifier);
      notifier.setCategory('shoes');
      expect(container.read(productFilterProvider).category, 'shoes');

      notifier.setCategory('shoes');
      expect(container.read(productFilterProvider).category, isNull);
    });
  });
}

