import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_controller.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_providers.dart';
import 'package:wardrobe_sense/features/cart/data/models/cart_item_model.dart';
import 'package:wardrobe_sense/features/cart/data/models/cart_model.dart';
import 'package:wardrobe_sense/features/cart/data/repositories/cart_repository.dart';
import 'package:wardrobe_sense/features/cart/presentation/providers/cart_providers.dart';
import 'package:wardrobe_sense/features/cart/presentation/screens/cart_screen.dart';

class FakeCartRepository implements CartRepository {
  CartModel cart = const CartModel(items: []);

  @override
  Future<CartModel> getCart() async => cart;

  @override
  Future<CartModel> addItem({
    required String productId,
    required String variantId,
    required int quantity,
  }) async =>
      cart;

  @override
  Future<CartModel> updateItem({
    required String cartItemId,
    required int quantity,
  }) async {
    final updatedItems = cart.items
        .map((item) =>
            item.id == cartItemId ? item.copyWith(quantity: quantity) : item)
        .toList();
    cart = cart.copyWith(items: updatedItems);
    return cart;
  }

  @override
  Future<CartModel> removeItem(String cartItemId) async {
    final updatedItems =
        cart.items.where((item) => item.id != cartItemId).toList();
    cart = cart.copyWith(items: updatedItems);
    return cart;
  }

  @override
  Future<CartModel> clearCart() async {
    cart = const CartModel(items: []);
    return cart;
  }

  @override
  Future<Map<String, dynamic>> validateCart() async => {'isValid': true};
}

class _TestAuthController extends AuthController {
  @override
  AuthState build() => const AuthState.authenticated(
        userId: 'u-1',
        email: 'u1@example.com',
        role: 'CUSTOMER',
        onboardingCompleted: true,
      );
}

void main() {
  group('CartScreen Widget Tests', () {
    late FakeCartRepository fakeRepo;

    setUp(() {
      fakeRepo = FakeCartRepository();
    });

    Widget createWidget() {
      return ProviderScope(
        overrides: [
          cartRepositoryProvider.overrideWithValue(fakeRepo),
          authControllerProvider.overrideWith(_TestAuthController.new),
        ],
        child: const MaterialApp(
          home: CartScreen(),
        ),
      );
    }

    testWidgets('renders empty bag state when cart has no items',
        (tester) async {
      fakeRepo.cart = const CartModel(items: [], totalItems: 0, subtotal: 0);

      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      expect(find.text('Your Bag is Empty'), findsOneWidget);
      expect(find.text('Explore Catalog'), findsOneWidget);
    });

    testWidgets('renders cart items and proceed button when items exist',
        (tester) async {
      fakeRepo.cart = const CartModel(
        id: 'cart-1',
        totalItems: 1,
        subtotal: 550000,
        currency: 'IDR',
        items: [
          CartItemModel(
            id: 'item-1',
            productId: 'p-1',
            productName: 'Cream Overshirt',
            productSlug: 'cream-overshirt',
            brandName: 'Atelier Sense',
            categoryName: 'Tops',
            variantId: 'v-1',
            sku: 'CO-M',
            size: 'M',
            color: 'Cream',
            unitPrice: 550000,
            quantity: 1,
            lineTotal: 550000,
            availableStock: 5,
            isAvailable: true,
          ),
        ],
      );

      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      expect(find.text('Cream Overshirt'), findsOneWidget);
      expect(find.text('Size: M • Cream'), findsOneWidget);
      expect(find.text('PROCEED TO CHECKOUT'), findsOneWidget);
    });
  });
}

