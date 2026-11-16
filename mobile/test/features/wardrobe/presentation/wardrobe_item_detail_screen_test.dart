import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_enums.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_item_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/repositories/wardrobe_repository.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/providers/wardrobe_dependencies.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/screens/wardrobe_item_detail_screen.dart';

class MockWardrobeRepository extends Mock
    implements WardrobeRepository {}

WardrobeItemModel _item() {
  final now = DateTime.utc(2026, 1, 1);

  return WardrobeItemModel(
    id: 'item-1',
    userId: 'user-1',
    name: 'Black T-Shirt',
    category: WardrobeCategory.tops,
    primaryColor: 'Black',
    pattern: WardrobePattern.solid,
    currency: 'IDR',
    status: WardrobeItemStatus.active,
    wearCount: 7,
    notes: 'Everyday essential.',
    createdAt: now,
    updatedAt: now,
  );
}

Widget _buildTestApp({
  required Widget child,
  required WardrobeRepository repository,
}) {
  return ProviderScope(
    overrides: [
      wardrobeRepositoryProvider.overrideWithValue(
        repository,
      ),
    ],
    child: MaterialApp(
      home: child,
    ),
  );
}

void main() {
  const userId = 'user-1';
  const itemId = 'item-1';

  late MockWardrobeRepository repository;

  setUp(() {
    repository = MockWardrobeRepository();
  });

  testWidgets(
    'shows a session gate when no user is supplied',
    (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          repository: repository,
          child: const WardrobeItemDetailScreen(
            itemId: itemId,
          ),
        ),
      );

      expect(
        find.text('Sign in to view this item'),
        findsOneWidget,
      );

      verifyNever(
        () => repository.getItem(userId: any(named: 'userId'), itemId: any(named: 'itemId')),
      );
    },
  );

  testWidgets(
    'loads and displays the authoritative item',
    (tester) async {
      final item = _item();

      when(
        () => repository.getItem(userId: userId, itemId: itemId),
      ).thenAnswer(
        (_) async => item,
      );

      await tester.pumpWidget(
        _buildTestApp(
          repository: repository,
          child: const WardrobeItemDetailScreen(
            userId: userId,
            itemId: itemId,
          ),
        ),
      );

      await tester.pumpAndSettle();
      await tester.drag(
        find.byType(ListView),
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Black T-Shirt'),
        findsOneWidget,
      );
      expect(
        find.text('7'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('Everyday essential.'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Everyday essential.'),
        findsOneWidget,
      );

      verify(
        () => repository.getItem(userId: userId, itemId: itemId),
      ).called(1);
    },
  );

  testWidgets(
    'shows a retry state when item loading fails',
    (tester) async {
      when(
        () => repository.getItem(userId: userId, itemId: itemId),
      ).thenThrow(
        Exception('Unable to load item'),
      );

      await tester.pumpWidget(
        _buildTestApp(
          repository: repository,
          child: const WardrobeItemDetailScreen(
            userId: userId,
            itemId: itemId,
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('Couldn\'t load this item'),
        findsOneWidget,
      );
      expect(
        find.text('Try again'),
        findsOneWidget,
      );
    },
  );
}
