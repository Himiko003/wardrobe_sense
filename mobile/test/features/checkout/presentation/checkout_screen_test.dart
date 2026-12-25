import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_controller.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_providers.dart';
import 'package:wardrobe_sense/features/cart/data/models/cart_item_model.dart';
import 'package:wardrobe_sense/features/cart/data/models/cart_model.dart';
import 'package:wardrobe_sense/features/cart/data/repositories/cart_repository.dart';
import 'package:wardrobe_sense/features/cart/presentation/providers/cart_providers.dart';
import 'package:wardrobe_sense/features/checkout/data/models/checkout_quote_model.dart';
import 'package:wardrobe_sense/features/checkout/data/models/order_model.dart';
import 'package:wardrobe_sense/features/checkout/data/models/shipping_quote_model.dart';
import 'package:wardrobe_sense/features/checkout/data/models/user_address_model.dart';
import 'package:wardrobe_sense/features/checkout/data/repositories/checkout_repository.dart';
import 'package:wardrobe_sense/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:wardrobe_sense/features/checkout/presentation/screens/checkout_screen.dart';

class FakeCheckoutRepository implements CheckoutRepository {
  List<UserAddressModel> addresses = [
    const UserAddressModel(
      id: 'addr-1',
      userId: 'u-1',
      recipientName: 'Febriyan',
      phoneNumber: '08123456789',
      streetAddress: 'Jl. Sudirman 10',
      city: 'Jakarta',
      province: 'DKI Jakarta',
      postalCode: '10220',
      isDefault: true,
    ),
  ];

  List<ShippingQuoteModel> shippingOptions = [
    const ShippingQuoteModel(
      courierCode: 'JNE',
      courierName: 'JNE Express',
      serviceCode: 'REG',
      serviceName: 'Reguler Service',
      cost: 12000,
      etd: '1-2 Days',
      description: 'Standard reliable delivery',
    ),
  ];

  @override
  Future<List<UserAddressModel>> getAddresses() async => addresses;

  @override
  Future<UserAddressModel> createAddress(Map<String, dynamic> data) async =>
      addresses.first;

  @override
  Future<UserAddressModel> updateAddress(
    String addressId,
    Map<String, dynamic> data,
  ) async =>
      addresses.first;

  @override
  Future<UserAddressModel> setDefaultAddress(String addressId) async =>
      addresses.first;

  @override
  Future<void> deleteAddress(String addressId) async {}

  @override
  Future<List<ShippingQuoteModel>> getShippingOptions(String addressId) async =>
      shippingOptions;

  @override
  Future<CheckoutQuoteModel> getQuote({
    required String addressId,
    required String courierCode,
    required String serviceCode,
    String? voucherCode,
  }) async {
    return CheckoutQuoteModel(
      subtotal: 500000,
      shippingFee: 12000,
      shippingOption: shippingOptions.first,
      totalAmount: 512000,
    );
  }

  @override
  Future<OrderModel> createOrder({
    required String addressId,
    required String courierCode,
    required String serviceCode,
    String? quoteId,
    String? notes,
    String? voucherCode,
  }) async {
    return const OrderModel(
      id: 'o-1',
      orderNumber: 'WS-20261008-TEST',
      status: 'PENDING_PAYMENT',
      subtotal: 500000,
      shippingFee: 12000,
      totalAmount: 512000,
      shippingProvider: 'JNE',
      shippingService: 'REG',
    );
  }

  @override
  Future<List<OrderModel>> getOrders() async => [];

  @override
  Future<OrderModel> getOrderById(String orderId) async =>
      throw UnimplementedError();

  @override
  Future<OrderModel> cancelOrder(String orderId) async =>
      throw UnimplementedError();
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

class _FakeCartRepo implements CartRepository {
  @override
  Future<CartModel> getCart() async => const CartModel(
        id: 'cart-1',
        totalItems: 1,
        subtotal: 500000,
        currency: 'IDR',
        items: [
          CartItemModel(
            id: 'ci-1',
            productId: 'p-1',
            productName: 'Cream Overshirt',
            productSlug: 'cream-overshirt',
            brandName: 'Atelier Sense',
            categoryName: 'Tops',
            variantId: 'v-1',
            sku: 'CO-M',
            size: 'M',
            unitPrice: 500000,
            quantity: 1,
            lineTotal: 500000,
            availableStock: 5,
            isAvailable: true,
          ),
        ],
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('CheckoutScreen Widget Tests', () {
    late FakeCheckoutRepository fakeRepo;

    setUp(() {
      fakeRepo = FakeCheckoutRepository();
    });

    Widget createWidget() {
      return ProviderScope(
        overrides: [
          checkoutRepositoryProvider.overrideWithValue(fakeRepo),
          cartRepositoryProvider.overrideWithValue(_FakeCartRepo()),
          authControllerProvider.overrideWith(_TestAuthController.new),
        ],
        child: const MaterialApp(
          home: CheckoutScreen(),
        ),
      );
    }

    testWidgets('renders checkout screen with address and place order button',
        (tester) async {
      await tester.pumpWidget(createWidget());
      await tester.pumpAndSettle();

      expect(find.text('CHECKOUT'), findsOneWidget);
      expect(find.text('Febriyan'), findsOneWidget);
      expect(find.text('DEFAULT'), findsOneWidget);
      expect(find.text('PLACE ORDER'), findsOneWidget);
      expect(find.text('ALL PAYMENT METHODS'), findsOneWidget);
      expect(find.text('QRIS'), findsOneWidget);
    });
  });
}

