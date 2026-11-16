import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_enums.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_item_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_page_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/repositories/wardrobe_repository.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/providers/wardrobe_dependencies.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/screens/wardrobe_item_detail_screen.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/screens/wardrobe_screen.dart';

class MockWardrobeRepository extends Mock implements WardrobeRepository {}

WardrobeItemModel _item({
  String id = 'item-1',
  String name = 'Black T-Shirt',
}) {
  final now = DateTime.utc(2026, 1, 1);

  return WardrobeItemModel(
    id: id,
    userId: 'user-1',
    name: name,
    category: WardrobeCategory.tops,
    primaryColor: 'Black',
    pattern: WardrobePattern.solid,
    currency: 'IDR',
    status: WardrobeItemStatus.active,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  const userId = 'user-1';

  testWidgets(
    'tapping a wardrobe card navigates to the matching item detail route',
    (tester) async {
      final repository = MockWardrobeRepository();
      final item = _item();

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
          items: [item],
          page: 1,
          limit: 20,
          total: 1,
          totalPages: 1,
        ),
      );

      when(
        () => repository.getItem(
          userId: userId,
          itemId: item.id,
        ),
      ).thenAnswer((_) async => item);

      final router = GoRouter(
        initialLocation: '/wardrobe',
        routes: [
          GoRoute(
            path: '/wardrobe',
            builder: (context, state) {
              return const WardrobeScreen(userId: userId);
            },
            routes: [
              GoRoute(
                path: ':itemId',
                builder: (context, state) {
                  final itemId = state.pathParameters['itemId']!;
                  final routeUserId =
                      state.extra is String ? state.extra as String : null;

                  return WardrobeItemDetailScreen(
                    itemId: itemId,
                    userId: routeUserId,
                  );
                },
              ),
            ],
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            wardrobeRepositoryProvider.overrideWithValue(repository),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            builder: (context, child) {
              return Material(
                child: child ?? const SizedBox.shrink(),
              );
            },
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text(item.name), findsOneWidget);

      final card = find.ancestor(
        of: find.text(item.name),
        matching: find.byType(InkWell),
      );

      expect(card, findsOneWidget);

      await tester.ensureVisible(card);
      await tester.tap(card);
      await tester.pumpAndSettle();

      verify(
        () => repository.getItem(
          userId: userId,
          itemId: item.id,
        ),
      ).called(1);

      expect(
        find.byType(WardrobeItemDetailScreen),
        findsOneWidget,
      );
    },
  );
}