import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wardrobe_sense/design/design.dart';

import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_enums.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_item_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/repositories/wardrobe_repository.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/providers/wardrobe_dependencies.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/screens/wardrobe_item_detail_screen.dart';

class MockWardrobeRepository extends Mock implements WardrobeRepository {}

WardrobeItemModel _item({
  WardrobeItemStatus status = WardrobeItemStatus.active,
}) {
  final now = DateTime.utc(2026, 1, 1);

  return WardrobeItemModel(
    id: 'item-1',
    userId: 'user-1',
    name: 'Black T-Shirt',
    category: WardrobeCategory.tops,
    primaryColor: 'Black',
    pattern: WardrobePattern.solid,
    currency: 'IDR',
    status: status,
    createdAt: now,
    updatedAt: now,
  );
}

Widget _testApp({
  required MockWardrobeRepository repository,
  required WardrobeItemModel item,
}) {
  return ProviderScope(
    overrides: [
      wardrobeRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      home: WardrobeItemDetailScreen(
        itemId: item.id,
        userId: item.userId,
      ),
    ),
  );
}

void main() {
  const userId = 'user-1';
  const itemId = 'item-1';

  testWidgets(
    'mark as worn invokes repository and surfaces failure safely',
    (tester) async {
      final repository = MockWardrobeRepository();
      final item = _item();

      when(
        () => repository.getItem(
          userId: userId,
          itemId: itemId,
        ),
      ).thenAnswer((_) async => item);

      when(
        () => repository.recordWear(
          userId: userId,
          itemId: itemId,
        ),
      ).thenAnswer(
        (_) async => throw StateError('simulated wear failure'),
      );

      await tester.pumpWidget(
        _testApp(
          repository: repository,
          item: item,
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byTooltip('Item actions'), findsOneWidget);

      await tester.tap(find.byTooltip('Item actions'));
      await tester.pumpAndSettle();

      expect(find.text('Mark as worn'), findsOneWidget);

      await tester.tap(find.text('Mark as worn'));
      await tester.pumpAndSettle();

      verify(
        () => repository.recordWear(
          userId: userId,
          itemId: itemId,
        ),
      ).called(1);

      expect(
        find.text('Could not update this wardrobe item.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'archive confirms and invokes repository before leaving detail screen',
    (tester) async {
      final repository = MockWardrobeRepository();
      final item = _item();

      when(
        () => repository.getItem(
          userId: userId,
          itemId: itemId,
        ),
      ).thenAnswer((_) async => item);

      when(
        () => repository.archiveItem(
          userId: userId,
          itemId: itemId,
        ),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(
        _testApp(
          repository: repository,
          item: item,
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Item actions'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Archive'));
      await tester.pumpAndSettle();

      expect(find.text('Archive item?'), findsOneWidget);

      await tester.tap(
        find.widgetWithText(AppButton, 'Archive'),
      );
      await tester.pumpAndSettle();

      verify(
        () => repository.archiveItem(
          userId: userId,
          itemId: itemId,
        ),
      ).called(1);

      expect(
        find.byTooltip('Item actions'),
        findsNothing,
      );
    },
  );

  testWidgets(
    'restore invokes repository for an archived item',
    (tester) async {
      final repository = MockWardrobeRepository();
      final item = _item(
        status: WardrobeItemStatus.archived,
      );

      when(
        () => repository.getItem(
          userId: userId,
          itemId: itemId,
        ),
      ).thenAnswer((_) async => item);

      when(
        () => repository.restoreItem(
          userId: userId,
          itemId: itemId,
        ),
      ).thenAnswer((_) async => item);

      await tester.pumpWidget(
        _testApp(
          repository: repository,
          item: item,
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Item actions'));
      await tester.pumpAndSettle();

      expect(find.text('Restore'), findsOneWidget);

      await tester.tap(find.text('Restore'));
      await tester.pumpAndSettle();

      verify(
        () => repository.restoreItem(
          userId: userId,
          itemId: itemId,
        ),
      ).called(1);

      expect(
        find.text('Item restored.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'delete permanently confirms and invokes repository before leaving detail screen',
    (tester) async {
      final repository = MockWardrobeRepository();
      final item = _item();

      when(
        () => repository.getItem(
          userId: userId,
          itemId: itemId,
        ),
      ).thenAnswer((_) async => item);

      when(
        () => repository.deleteItemPermanently(
          userId: userId,
          itemId: itemId,
        ),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(
        _testApp(
          repository: repository,
          item: item,
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Item actions'));
      await tester.pumpAndSettle();

      expect(find.text('Delete permanently'), findsOneWidget);

      await tester.tap(find.text('Delete permanently'));
      await tester.pumpAndSettle();

      expect(find.text('Delete permanently?'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      verify(
        () => repository.deleteItemPermanently(
          userId: userId,
          itemId: itemId,
        ),
      ).called(1);

      expect(find.byTooltip('Item actions'), findsNothing);
    },
  );
}