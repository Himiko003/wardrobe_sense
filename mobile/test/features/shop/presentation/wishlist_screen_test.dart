import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_controller.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_providers.dart';
import 'package:wardrobe_sense/features/shop/data/models/wishlist_item_model.dart';
import 'package:wardrobe_sense/features/shop/presentation/providers/shop_providers.dart';
import 'package:wardrobe_sense/features/shop/presentation/screens/wishlist_screen.dart';

import '../shop_test_fixtures.dart';

class _TestAuthController extends AuthController {
  @override
  AuthState build() => const AuthState.authenticated(
        userId: 'user-test',
        email: 'test@example.com',
        role: 'CUSTOMER',
        onboardingCompleted: true,
      );
}

void main() {
  group('WishlistScreen Widget Tests', () {
    testWidgets('renders empty state when wishlist has no items',
        (tester) async {
      final fakeRepo = FakeCatalogRepository(
        wishlist: <WishlistItemModel>[],
      );

      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            catalogRepositoryProvider.overrideWithValue(fakeRepo),
            authControllerProvider.overrideWith(_TestAuthController.new),
          ],
          child: const MaterialApp(
            home: WishlistScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('WISHLIST'), findsOneWidget);
      expect(find.text('Your wishlist is empty'), findsOneWidget);
      expect(find.text('Explore Collection'), findsOneWidget);
    });

    testWidgets('renders saved items grid when wishlist has items',
        (tester) async {
      final fakeRepo = FakeCatalogRepository();

      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            catalogRepositoryProvider.overrideWithValue(fakeRepo),
            authControllerProvider.overrideWith(_TestAuthController.new),
          ],
          child: const MaterialApp(
            home: WishlistScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('WISHLIST'), findsOneWidget);
      expect(find.text('1 PIECE SAVED'), findsOneWidget);
      expect(find.text('Minimal White Leather Sneakers'), findsWidgets);
    });
  });
}

