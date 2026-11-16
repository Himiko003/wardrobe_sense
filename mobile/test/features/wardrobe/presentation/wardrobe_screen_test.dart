import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_enums.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_item_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_page_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/repositories/wardrobe_repository.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/providers/wardrobe_dependencies.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/screens/wardrobe_screen.dart';

class MockWardrobeRepository extends Mock
    implements WardrobeRepository {}

WardrobeItemModel _item({
  String id = 'item-1',
  String name = 'Black T-Shirt',
  WardrobeCategory category = WardrobeCategory.tops,
}) {
  final now = DateTime.utc(2026, 1, 1);

  return WardrobeItemModel(
    id: id,
    userId: 'user-1',
    name: name,
    category: category,
    primaryColor: 'Black',
    pattern: WardrobePattern.solid,
    currency: 'IDR',
    status: WardrobeItemStatus.active,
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
      home: Scaffold(
        body: child,
      ),
    ),
  );
}

void main() {
  const userId = 'user-1';

  late MockWardrobeRepository repository;

  setUp(() {
    repository = MockWardrobeRepository();
  });

  testWidgets(
    'shows sign-in gate when no authenticated user is supplied',
    (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          repository: repository,
          child: const WardrobeScreen(),
        ),
      );

      expect(
        find.text('Sign in to view your wardrobe'),
        findsOneWidget,
      );
      expect(
        find.text('Go to sign in'),
        findsOneWidget,
      );

      verifyNever(
        () => repository.getItems(
          userId: any(named: 'userId'),
          q: any(named: 'q'),
          category: any(named: 'category'),
          status: any(named: 'status'),
          isFavorite: any(named: 'isFavorite'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          sortBy: any(named: 'sortBy'),
          sortOrder: any(named: 'sortOrder'),
        ),
      );
    },
  );

  testWidgets(
    'loads and displays wardrobe items through the repository',
    (tester) async {
      when(
        () => repository.getItems(
          userId: userId,
          q: null,
          category: null,
          status: null,
          isFavorite: null,
          page: 1,
          limit: 20,
          sortBy: 'createdAt',
          sortOrder: 'desc',
        ),
      ).thenAnswer(
        (_) async => WardrobePageModel(
          items: [
            _item(),
            _item(
              id: 'item-2',
              name: 'Blue Jeans',
              category: WardrobeCategory.bottoms,
            ),
          ],
          page: 1,
          limit: 20,
          total: 2,
          totalPages: 1,
        ),
      );

      await tester.pumpWidget(
        _buildTestApp(
          repository: repository,
          child: const WardrobeScreen(
            userId: userId,
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('My Wardrobe'),
        findsWidgets,
      );
      expect(
        find.text('2 items in your wardrobe'),
        findsOneWidget,
      );
      expect(
        find.text('Black T-Shirt'),
        findsOneWidget,
      );
      expect(
        find.text('Blue Jeans'),
        findsOneWidget,
      );
      expect(
        find.text('All'),
        findsOneWidget,
      );
      expect(
        find.text('Tops'),
        findsWidgets,
      );
      expect(
        find.text('Bottoms'),
        findsWidgets,
      );

      verify(
        () => repository.getItems(
          userId: userId,
          q: null,
          category: null,
          status: null,
          isFavorite: null,
          page: 1,
          limit: 20,
          sortBy: 'createdAt',
          sortOrder: 'desc',
        ),
      ).called(1);
    },
  );

  testWidgets(
    'shows the empty wardrobe state when no items exist',
    (tester) async {
      when(
        () => repository.getItems(
          userId: userId,
          q: null,
          category: null,
          status: null,
          isFavorite: null,
          page: 1,
          limit: 20,
          sortBy: 'createdAt',
          sortOrder: 'desc',
        ),
      ).thenAnswer(
        (_) async => const WardrobePageModel(
          items: [],
          page: 1,
          limit: 20,
          total: 0,
          totalPages: 0,
        ),
      );

      await tester.pumpWidget(
        _buildTestApp(
          repository: repository,
          child: const WardrobeScreen(
            userId: userId,
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('Your wardrobe is empty'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Add your first clothing item to start building your digital wardrobe.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'shows an error state when the initial wardrobe load fails',
    (tester) async {
      when(
        () => repository.getItems(
          userId: userId,
          q: null,
          category: null,
          status: null,
          isFavorite: null,
          page: 1,
          limit: 20,
          sortBy: 'createdAt',
          sortOrder: 'desc',
        ),
      ).thenThrow(
        Exception('Unable to load wardrobe'),
      );

      await tester.pumpWidget(
        _buildTestApp(
          repository: repository,
          child: const WardrobeScreen(
            userId: userId,
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.text("Couldn't load your wardrobe"),
        findsOneWidget,
      );
      expect(
        find.text('Try again'),
        findsOneWidget,
      );
    },
  );
}
