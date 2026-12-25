import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_controller.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_providers.dart';
import 'package:wardrobe_sense/features/cart/data/models/cart_model.dart';
import 'package:wardrobe_sense/features/cart/data/repositories/cart_repository.dart';
import 'package:wardrobe_sense/features/cart/presentation/providers/cart_providers.dart';
import 'package:wardrobe_sense/features/shop/presentation/providers/shop_providers.dart';
import 'package:wardrobe_sense/features/shop/presentation/screens/product_detail_screen.dart';

import '../shop_test_fixtures.dart';

class _FakeCartRepo implements CartRepository {
  CartModel cart = const CartModel(items: []);

  @override
  Future<CartModel> getCart() async => cart;

  @override
  Future<CartModel> addItem({
    required String productId,
    required String variantId,
    int quantity = 1,
  }) async =>
      cart;

  @override
  Future<CartModel> updateItem({
    required String cartItemId,
    required int quantity,
  }) async =>
      cart;

  @override
  Future<CartModel> removeItem(String cartItemId) async => cart;

  @override
  Future<CartModel> clearCart() async => const CartModel(items: []);

  @override
  Future<Map<String, dynamic>> validateCart() async => {'isValid': true};
}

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
  group('ProductDetailScreen Widget Tests', () {
    late FakeCatalogRepository fakeRepository;
    late _FakeCartRepo fakeCartRepo;

    setUp(() {
      fakeRepository = FakeCatalogRepository();
      fakeCartRepo = _FakeCartRepo();
    });

    Widget createTestWidget({String idOrSlug = 'prod-1'}) {
      return ProviderScope(
        overrides: [
          catalogRepositoryProvider.overrideWithValue(fakeRepository),
          cartRepositoryProvider.overrideWithValue(fakeCartRepo),
          authControllerProvider.overrideWith(_TestAuthController.new),
        ],
        child: MaterialApp(
          home: ProductDetailScreen(idOrSlug: idOrSlug),
        ),
      );
    }

    testWidgets('renders product info, price, and size chips',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('STUDIO MINIMAL'), findsWidgets);
      expect(find.text('Cream Linen Overshirt'), findsOneWidget);
      expect(find.text('Rp 649.000'), findsWidgets);
      expect(find.text('SELECT SIZE'), findsOneWidget);

      // Sizing chips
      expect(find.text('S'), findsOneWidget);
      expect(find.text('M'), findsOneWidget);
      expect(find.text('L'), findsOneWidget);
    });

    testWidgets(
        'renders wardrobe compatibility card, breakdown scores, and paired closet items',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Compatibility Card
      expect(find.text('WARDROBE COMPATIBILITY'), findsOneWidget);
      expect(find.text('92% MATCH'), findsOneWidget);
      expect(
        find.textContaining('Seamlessly pairs with 4 items in your wardrobe'),
        findsOneWidget,
      );

      // Metrics
      expect(find.text('Color Harmony'), findsOneWidget);
      expect(find.text('Style Fit'), findsOneWidget);
      expect(find.text('Occasion'), findsOneWidget);
      expect(find.text('95%'), findsOneWidget); // Color Harmony score
      expect(find.text('90%'), findsOneWidget); // Style Fit score

      // Paired items closet rail
      expect(find.text('PAIRS SEAMLESSLY WITH YOUR CLOSET'), findsOneWidget);
      expect(find.text('Relaxed Fit Chinos'), findsOneWidget);
      expect(find.text('White Leather Sneakers'), findsOneWidget);
    });

    testWidgets('tapping Add to Bag shows SnackBar confirmation',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final addToBagButton = find.text('Add to Bag');
      expect(addToBagButton, findsOneWidget);

      await tester.tap(addToBagButton, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Added "Cream Linen Overshirt"'),
        findsOneWidget,
      );
    });
  });
}

