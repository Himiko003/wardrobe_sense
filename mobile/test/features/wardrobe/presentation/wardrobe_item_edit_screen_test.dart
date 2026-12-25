import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wardrobe_sense/design/design.dart';

import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_enums.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_item_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/repositories/wardrobe_repository.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/providers/wardrobe_dependencies.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/screens/wardrobe_item_edit_screen.dart';

class MockWardrobeRepository extends Mock implements WardrobeRepository {}

WardrobeItemModel _item() {
  final now = DateTime.utc(2026, 1, 1);

  return WardrobeItemModel(
    id: 'item-1',
    userId: 'user-1',
    name: 'Black T-Shirt',
    category: WardrobeCategory.tops,
    subcategory: 'T-Shirt',
    primaryColor: 'Black',
    secondaryColor: 'White',
    pattern: WardrobePattern.solid,
    material: 'Cotton',
    style: WardrobeStyle.casual,
    formality: 2,
    seasons: const [WardrobeSeason.summer],
    occasions: const [WardrobeOccasion.casual],
    size: 'M',
    brand: 'Example',
    purchasePrice: '150000',
    currency: 'IDR',
    purchaseDate: DateTime.utc(2026, 1, 1),
    isFavorite: true,
    status: WardrobeItemStatus.active,
    notes: 'Original note',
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
      home: WardrobeItemEditScreen(
        item: item,
        userId: item.userId,
      ),
    ),
  );
}

Finder _field(String label) {
  return find.byWidgetPredicate(
    (widget) =>
        widget is TextField &&
        widget.decoration?.labelText == label,
  );
}

Finder _notesField() {
  return find.byWidgetPredicate(
    (widget) =>
        widget is TextField &&
        widget.decoration?.hintText == 'Add notes about this item',
  );
}

Future<void> _scrollUntilFound(
  WidgetTester tester,
  Finder finder, {
  int maxScrolls = 12,
}) async {
  for (var index = 0; index < maxScrolls; index++) {
    if (finder.evaluate().isNotEmpty) {
      return;
    }

    await tester.drag(
      find.byType(ListView),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
  }

  expect(finder, findsOneWidget);
}

Future<void> _scrollToStart(WidgetTester tester) async {
  for (var index = 0; index < 12; index++) {
    await tester.drag(
      find.byType(ListView),
      const Offset(0, 700),
    );
    await tester.pumpAndSettle();
  }
}

Future<void> _enterField(
  WidgetTester tester,
  String label,
  String value,
) async {
  final finder = _field(label);

  await _scrollUntilFound(tester, finder);
  await tester.enterText(finder, value);
}

Future<void> _enterNotes(
  WidgetTester tester,
  String value,
) async {
  final finder = _notesField();

  await _scrollUntilFound(tester, finder);
  await tester.enterText(finder, value);
}

Future<void> _tapSave(WidgetTester tester) async {
  final finder = find.widgetWithText(
    AppButton,
    'Save changes',
  );

  await _scrollUntilFound(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  const userId = 'user-1';
  const itemId = 'item-1';

  testWidgets(
    'invalid name prevents update submission',
    (tester) async {
      final repository = MockWardrobeRepository();
      final item = _item();

      await tester.pumpWidget(
        _testApp(
          repository: repository,
          item: item,
        ),
      );

      await tester.pumpAndSettle();

      await _enterField(tester, 'Name', '');

      await _tapSave(tester);

      await _scrollToStart(tester);

      expect(find.text('Name is required'), findsOneWidget);

      verifyNever(
        () => repository.updateItem(
          userId: userId,
          itemId: itemId,
          changes: any(named: 'changes'),
        ),
      );
    },
  );

  testWidgets(
    'save builds the PATCH payload and returns the updated item',
    (tester) async {
      final repository = MockWardrobeRepository();
      final item = _item();

      when(
        () => repository.updateItem(
          userId: userId,
          itemId: itemId,
          changes: any(named: 'changes'),
        ),
      ).thenAnswer((_) async => item);

      await tester.pumpWidget(
        _testApp(
          repository: repository,
          item: item,
        ),
      );

      await tester.pumpAndSettle();

      await _enterField(
        tester,
        'Name',
        'Blue Oversized Tee',
      );

      await _enterField(
        tester,
        'Primary color',
        'Blue',
      );

      await _enterField(
        tester,
        'Purchase price',
        '175000,50',
      );

      await _enterNotes(
        tester,
        'Updated note',
      );

      await _tapSave(tester);

      final captured = verify(
        () => repository.updateItem(
          userId: userId,
          itemId: itemId,
          changes: captureAny(named: 'changes'),
        ),
      ).captured.single as Map<String, dynamic>;

      expect(captured['name'], 'Blue Oversized Tee');
      expect(captured['category'], 'TOPS');
      expect(captured['primaryColor'], 'Blue');
      expect(captured['pattern'], 'SOLID');
      expect(captured['style'], 'CASUAL');
      expect(captured['formality'], 2);
      expect(captured['seasons'], ['SUMMER']);
      expect(captured['occasions'], ['CASUAL']);
      expect(captured['purchasePrice'], '175000.50');
      expect(captured['currency'], 'IDR');
      expect(captured['isFavorite'], true);
      expect(captured['notes'], 'Updated note');

      expect(find.text('Edit Item'), findsNothing);
    },
  );

  testWidgets(
    'repository failure keeps the edit screen open',
    (tester) async {
      final repository = MockWardrobeRepository();
      final item = _item();

      when(
        () => repository.updateItem(
          userId: userId,
          itemId: itemId,
          changes: any(named: 'changes'),
        ),
      ).thenThrow(StateError('simulated update failure'));

      await tester.pumpWidget(
        _testApp(
          repository: repository,
          item: item,
        ),
      );

      await tester.pumpAndSettle();

      await _tapSave(tester);

      expect(find.text('Edit Item'), findsOneWidget);
      expect(
        find.text('Could not save this wardrobe item.'),
        findsOneWidget,
      );
    },
  );
}