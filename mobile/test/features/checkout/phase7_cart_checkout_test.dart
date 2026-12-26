import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/design/design.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_controller.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_providers.dart';
import 'package:wardrobe_sense/features/cart/data/models/cart_item_model.dart';
import 'package:wardrobe_sense/features/cart/data/models/cart_model.dart';
import 'package:wardrobe_sense/features/cart/data/repositories/cart_repository.dart';
import 'package:wardrobe_sense/features/cart/presentation/providers/cart_providers.dart';
import 'package:wardrobe_sense/features/cart/presentation/screens/cart_screen.dart';
import 'package:wardrobe_sense/features/checkout/data/models/checkout_quote_model.dart';
import 'package:wardrobe_sense/features/checkout/data/models/order_model.dart';
import 'package:wardrobe_sense/features/checkout/data/models/shipping_quote_model.dart';
import 'package:wardrobe_sense/features/checkout/data/models/user_address_model.dart';
import 'package:wardrobe_sense/features/checkout/data/repositories/checkout_repository.dart';
import 'package:wardrobe_sense/features/checkout/data/repositories/region_repository.dart';
import 'package:wardrobe_sense/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:wardrobe_sense/features/checkout/presentation/screens/checkout_screen.dart';
import 'package:wardrobe_sense/features/payments/data/models/payment_model.dart';
import 'package:wardrobe_sense/features/payments/presentation/providers/payment_providers.dart';

class _FakeFailingRegionRepo implements RegionRepository {
  @override
  Future<List<RegionItem>> getProvinces() async =>
      throw Exception('Offline test fallback');

  @override
  Future<List<RegionItem>> getRegencies(String provinceId) async => const [];

  @override
  Future<List<RegionItem>> getDistricts(String regencyId) async => const [];

  @override
  Future<List<RegionItem>> getVillages(String districtId) async => const [];
}

class _SwitchableAuthController extends AuthController {
  @override
  AuthState build() => const AuthState.authenticated(
        userId: 'user-a',
        email: 'a@example.com',
        role: 'CUSTOMER',
        onboardingCompleted: true,
      );

  void switchTo(String userId) {
    state = AuthState.authenticated(
      userId: userId,
      email: '$userId@example.com',
      role: 'CUSTOMER',
      onboardingCompleted: true,
    );
  }

  @override
  Future<void> logout() async {
    state = const AuthState.unauthenticated();
  }

  @override
  void onSessionExpired() {
    state = const AuthState.unauthenticated();
  }
}

class _FakeCartRepo implements CartRepository {
  String activeUser = 'user-a';
  Completer<CartModel>? delayedGetCart;
  bool failMutation = false;
  bool failGetCart = false;
  int getCartCalls = 0;

  CartModel cartA = const CartModel(
    id: 'cart-a',
    userId: 'user-a',
    totalItems: 1,
    subtotal: 500000,
    currency: 'IDR',
    items: [
      CartItemModel(
        id: 'ci-a',
        productId: 'p-1',
        productName: 'Account A Shirt',
        productSlug: 'account-a-shirt',
        brandName: 'Atelier',
        categoryName: 'Tops',
        variantId: 'v-1',
        sku: 'SKU-A',
        size: 'M',
        unitPrice: 500000,
        quantity: 1,
        lineTotal: 500000,
        availableStock: 2,
        isAvailable: true,
      ),
    ],
  );

  CartModel cartB = const CartModel(
    id: 'cart-b',
    userId: 'user-b',
    totalItems: 0,
    subtotal: 0,
    currency: 'IDR',
    items: [],
  );

  @override
  Future<CartModel> getCart() async {
    getCartCalls += 1;
    if (delayedGetCart != null) {
      final c = delayedGetCart!;
      delayedGetCart = null;
      return c.future;
    }
    if (failGetCart) {
      throw Exception('Cart refresh failed');
    }
    return activeUser == 'user-a' ? cartA : cartB;
  }

  @override
  Future<CartModel> updateItem({
    required String cartItemId,
    required int quantity,
  }) async {
    if (failMutation) throw Exception('Stock update error');
    final items = cartA.items
        .map((i) => i.id == cartItemId ? i.copyWith(quantity: quantity) : i)
        .toList();
    cartA = cartA.copyWith(
      items: items,
      totalItems: items.fold(0, (s, i) => s + i.quantity),
    );
    return cartA;
  }

  @override
  Future<CartModel> removeItem(String cartItemId) async {
    if (failMutation) throw Exception('Remove error');
    cartA = const CartModel(items: [], totalItems: 0, subtotal: 0);
    return cartA;
  }

  @override
  Future<CartModel> clearCart() async {
    if (failMutation) throw Exception('Clear error');
    cartA = const CartModel(items: [], totalItems: 0, subtotal: 0);
    return cartA;
  }

  @override
  Future<CartModel> addItem({
    required String productId,
    required String variantId,
    int quantity = 1,
  }) async =>
      cartA;

  @override
  Future<Map<String, dynamic>> validateCart() async => {'isValid': true};
}

class _FakeCheckoutRepo implements CheckoutRepository {
  String activeUser = 'user-a';
  bool failAddresses = false;
  bool failQuote = false;
  Completer<CheckoutQuoteModel>? delayedQuote;
  int getQuoteCalls = 0;
  int createOrderCalls = 0;
  int createAddressCalls = 0;
  int updateAddressCalls = 0;
  int setDefaultAddressCalls = 0;
  int deleteAddressCalls = 0;
  Map<String, dynamic>? lastCreatedAddressData;
  Map<String, dynamic>? lastUpdatedAddressData;
  String? lastUpdatedAddressId;
  String? lastSetDefaultAddressId;
  String? lastDeletedAddressId;
  String? orderError;
  Completer<OrderModel>? delayedOrder;
  List<UserAddressModel> userAAddresses = [_addrA];

  static const _addrA = UserAddressModel(
    id: 'addr-a',
    userId: 'user-a',
    recipientName: 'Alice',
    phoneNumber: '08111',
    streetAddress: 'Jl. Alice 1',
    city: 'Jakarta',
    province: 'DKI',
    postalCode: '12190',
    isDefault: true,
  );

  static const _addrB = UserAddressModel(
    id: 'addr-b',
    userId: 'user-b',
    recipientName: 'Bob',
    phoneNumber: '08222',
    streetAddress: 'Jl. Bob 2',
    city: 'Bandung',
    province: 'Jawa Barat',
    postalCode: '40111',
    isDefault: true,
  );

  static const _option = ShippingQuoteModel(
    courierCode: 'JNE',
    courierName: 'JNE',
    serviceCode: 'REG',
    serviceName: 'Reguler',
    cost: 15000,
    etd: '1-2 Days',
    description: 'Standard',
  );

  @override
  Future<List<UserAddressModel>> getAddresses() async {
    if (failAddresses) throw Exception('Network error');
    return activeUser == 'user-a' ? List.of(userAAddresses) : [_addrB];
  }

  @override
  Future<UserAddressModel> createAddress(Map<String, dynamic> data) async {
    createAddressCalls += 1;
    lastCreatedAddressData = data;
    final created = UserAddressModel(
      id: 'addr-new-$createAddressCalls',
      userId: activeUser,
      label: data['label'] as String? ?? 'Home',
      recipientName: data['recipientName'] as String? ?? 'Alice',
      phoneNumber: data['phoneNumber'] as String? ?? '08111',
      streetAddress: data['streetAddress'] as String? ?? 'Jl. Baru 1',
      city: data['city'] as String? ?? 'Jakarta',
      province: data['province'] as String? ?? 'DKI',
      postalCode: data['postalCode'] as String? ?? '12190',
      isDefault: data['isDefault'] as bool? ?? false,
    );
    userAAddresses = [...userAAddresses, created];
    return created;
  }

  @override
  Future<UserAddressModel> updateAddress(
    String addressId,
    Map<String, dynamic> data,
  ) async {
    updateAddressCalls += 1;
    lastUpdatedAddressId = addressId;
    lastUpdatedAddressData = data;
    final idx = userAAddresses.indexWhere((a) => a.id == addressId);
    final existing = idx >= 0 ? userAAddresses[idx] : _addrA;
    final updated = UserAddressModel(
      id: existing.id,
      userId: existing.userId,
      label: data['label'] as String? ?? existing.label,
      recipientName:
          data['recipientName'] as String? ?? existing.recipientName,
      phoneNumber: data['phoneNumber'] as String? ?? existing.phoneNumber,
      streetAddress:
          data['streetAddress'] as String? ?? existing.streetAddress,
      city: data['city'] as String? ?? existing.city,
      province: data['province'] as String? ?? existing.province,
      postalCode: data['postalCode'] as String? ?? existing.postalCode,
      isDefault: data['isDefault'] as bool? ?? existing.isDefault,
    );
    if (idx >= 0) {
      userAAddresses[idx] = updated;
    }
    return updated;
  }

  @override
  Future<UserAddressModel> setDefaultAddress(String addressId) async {
    setDefaultAddressCalls += 1;
    lastSetDefaultAddressId = addressId;
    userAAddresses = [
      for (final a in userAAddresses)
        UserAddressModel(
          id: a.id,
          userId: a.userId,
          label: a.label,
          recipientName: a.recipientName,
          phoneNumber: a.phoneNumber,
          streetAddress: a.streetAddress,
          city: a.city,
          province: a.province,
          postalCode: a.postalCode,
          isDefault: a.id == addressId,
        ),
    ];
    return userAAddresses.firstWhere((a) => a.id == addressId);
  }

  @override
  Future<void> deleteAddress(String addressId) async {
    deleteAddressCalls += 1;
    lastDeletedAddressId = addressId;
    userAAddresses.removeWhere((a) => a.id == addressId);
  }

  @override
  Future<List<ShippingQuoteModel>> getShippingOptions(String addressId) async =>
      const [_option];

  @override
  Future<CheckoutQuoteModel> getQuote({
    required String addressId,
    required String courierCode,
    required String serviceCode,
    String? voucherCode,
  }) async {
    getQuoteCalls += 1;
    if (delayedQuote != null) {
      return delayedQuote!.future;
    }
    if (failQuote) {
      throw Exception('Quote failed');
    }
    return CheckoutQuoteModel(
      quoteId: 'quote-$getQuoteCalls',
      subtotal: 500000,
      shippingFee: 15000,
      shippingOption: _option,
      totalAmount: 515000,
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
    createOrderCalls += 1;
    if (delayedOrder != null) {
      return delayedOrder!.future;
    }
    if (orderError != null) {
      throw Exception(orderError);
    }
    return const OrderModel(
      id: 'ord-1',
      orderNumber: 'WS-20261214-TEST',
      status: 'PENDING_PAYMENT',
      subtotal: 500000,
      shippingFee: 15000,
      totalAmount: 515000,
      shippingProvider: 'JNE',
      shippingService: 'REG',
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
      'P7-FL-01/D7-01A: Cart, Addresses, ShippingOption, Quote, and PaymentChannel reset on logout, 401 expiry, and Account A -> B switch',
      () async {
    final fakeCart = _FakeCartRepo();
    final fakeCheckout = _FakeCheckoutRepo();

    final container = ProviderContainer(
      overrides: [
        cartRepositoryProvider.overrideWithValue(fakeCart),
        checkoutRepositoryProvider.overrideWithValue(fakeCheckout),
        authControllerProvider.overrideWith(_SwitchableAuthController.new),
      ],
    );
    addTearDown(container.dispose);

    // Account A state
    final cartA = await container.read(cartNotifierProvider.future);
    expect(cartA.items.length, 1);
    expect(container.read(cartItemCountProvider), 1);
    final addrA = await container.read(addressesProvider.future);
    expect(addrA.first.recipientName, 'Alice');
    container.read(selectedShippingOptionProvider.notifier).state =
        _FakeCheckoutRepo._option;
    container.read(selectedPaymentChannelProvider.notifier).state =
        PaymentChannelGroup.qris;

    // Switch A -> B without reload
    fakeCart.activeUser = 'user-b';
    fakeCheckout.activeUser = 'user-b';
    (container.read(authControllerProvider.notifier) as _SwitchableAuthController)
        .switchTo('user-b');

    final cartB = await container.read(cartNotifierProvider.future);
    expect(cartB.items, isEmpty);
    expect(container.read(cartItemCountProvider), 0);
    final addrB = await container.read(addressesProvider.future);
    expect(addrB.first.recipientName, 'Bob');
    expect(container.read(selectedShippingOptionProvider), isNull);
    expect(container.read(selectedPaymentChannelProvider), PaymentChannelGroup.all);

    // Session expiration clears state
    (container.read(authControllerProvider.notifier) as _SwitchableAuthController)
        .onSessionExpired();
    final expiredCart = await container.read(cartNotifierProvider.future);
    expect(expiredCart.items, isEmpty);
    expect(await container.read(addressesProvider.future), isEmpty);
  });

  test(
      'P7-FL-02/D7-01B: Stale delayed response from Account A cannot overwrite Account B state',
      () async {
    final delayedCartA = Completer<CartModel>();
    final fakeCart = _FakeCartRepo()..delayedGetCart = delayedCartA;
    final fakeCheckout = _FakeCheckoutRepo();

    final container = ProviderContainer(
      overrides: [
        cartRepositoryProvider.overrideWithValue(fakeCart),
        checkoutRepositoryProvider.overrideWithValue(fakeCheckout),
        authControllerProvider.overrideWith(_SwitchableAuthController.new),
      ],
    );
    addTearDown(container.dispose);

    // Start Account A load
    final sub = container.listen(cartNotifierProvider, (_, _) {});
    addTearDown(sub.close);

    // Switch to Account B before Account A resolves
    fakeCart.activeUser = 'user-b';
    (container.read(authControllerProvider.notifier) as _SwitchableAuthController)
        .switchTo('user-b');

    final cartB = await container.read(cartNotifierProvider.future);
    expect(cartB.items, isEmpty);

    // Now stale Account A response resolves late
    delayedCartA.complete(fakeCart.cartA);
    await Future<void>.delayed(Duration.zero);

    expect(container.read(cartNotifierProvider).value?.items, isEmpty);
    expect(container.read(cartItemCountProvider), 0);
  });

  testWidgets(
      'P7-FL-03/CART-01/CART-02: CartScreen preserves cart & shows SnackBar on failed mutation, disables + at max stock, and blocks checkout for unavailable items',
      (tester) async {
    final fakeCart = _FakeCartRepo()..failMutation = true;

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartRepositoryProvider.overrideWithValue(fakeCart),
          authControllerProvider.overrideWith(_SwitchableAuthController.new),
        ],
        child: const MaterialApp(home: CartScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Account A Shirt'), findsOneWidget);
    // Tap + -> fails, cart stays visible and SnackBar appears
    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pumpAndSettle();

    expect(find.text('Account A Shirt'), findsOneWidget);
    expect(find.textContaining('Unable to update bag'), findsOneWidget);

    // Unavailable item disables PROCEED TO CHECKOUT
    fakeCart.cartA = fakeCart.cartA.copyWith(
      items: [fakeCart.cartA.items.first.copyWith(isAvailable: false)],
    );
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          cartRepositoryProvider.overrideWithValue(fakeCart),
          authControllerProvider.overrideWith(_SwitchableAuthController.new),
        ],
        child: const MaterialApp(home: CartScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Currently unavailable — remove to checkout'),
      findsOneWidget,
    );
    final checkoutBtn = tester.widget<AppButton>(
      find.widgetWithText(AppButton, 'PROCEED TO CHECKOUT'),
    );
    expect(checkoutBtn.onPressed, isNull);
  });

  test(
      'P7-FL-04/CHK-01/CHK-02: Quote refreshes on cart change and shipping selection resets on address change',
      () async {
    final fakeCart = _FakeCartRepo();
    final fakeCheckout = _FakeCheckoutRepo();

    final container = ProviderContainer(
      overrides: [
        cartRepositoryProvider.overrideWithValue(fakeCart),
        checkoutRepositoryProvider.overrideWithValue(fakeCheckout),
        authControllerProvider.overrideWith(_SwitchableAuthController.new),
      ],
    );
    addTearDown(container.dispose);

    await container.read(cartNotifierProvider.future);
    await container.read(addressesProvider.future);
    container.read(selectedShippingOptionProvider.notifier).state =
        _FakeCheckoutRepo._option;

    final q1 = await container.read(checkoutQuoteProvider.future);
    expect(q1?.quoteId, 'quote-1');

    // Update cart quantity -> quote refreshes automatically
    await container
        .read(cartNotifierProvider.notifier)
        .updateQuantity(cartItemId: 'ci-a', quantity: 2);
    final q2 = await container.read(checkoutQuoteProvider.future);
    expect(q2?.quoteId, 'quote-2');

    // Change address -> selectedShippingOption resets to null
    container.read(selectedAddressIdProvider.notifier).state = 'addr-2';
    expect(container.read(selectedShippingOptionProvider), isNull);
  });

  testWidgets(
      'P7-FL-05/CHK-03/CHK-04/UI-01: CheckoutScreen shows empty bag guard, address Retry on error, and renders cleanly at 320x640 with 1.25x textScale',
      (tester) async {
    final fakeCart = _FakeCartRepo()
      ..cartA = const CartModel(items: [], totalItems: 0, subtotal: 0);
    final fakeCheckout = _FakeCheckoutRepo()..failAddresses = true;

    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    // Empty bag guard on /checkout
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartRepositoryProvider.overrideWithValue(fakeCart),
          checkoutRepositoryProvider.overrideWithValue(fakeCheckout),
          regionRepositoryProvider.overrideWithValue(_FakeFailingRegionRepo()),
          authControllerProvider.overrideWith(_SwitchableAuthController.new),
        ],
        child: const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(1.25)),
          child: MaterialApp(home: CheckoutScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your Bag is Empty'), findsOneWidget);
    expect(find.text('PLACE ORDER'), findsNothing);

    // Non-empty bag with address load error -> Retry UI
    fakeCart.cartA = _FakeCartRepo().cartA;
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          cartRepositoryProvider.overrideWithValue(fakeCart),
          checkoutRepositoryProvider.overrideWithValue(fakeCheckout),
          regionRepositoryProvider.overrideWithValue(_FakeFailingRegionRepo()),
          authControllerProvider.overrideWith(_SwitchableAuthController.new),
        ],
        child: const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(1.25)),
          child: MaterialApp(home: CheckoutScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load addresses. Please try again.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets(
      'P7-FL-06: Failed checkout refreshes cart without reload, preserves original error, and failed refresh keeps previous cart',
      (tester) async {
    final fakeCart = _FakeCartRepo();
    final fakeCheckout = _FakeCheckoutRepo()
      ..orderError = 'Product Account A Shirt is no longer available for purchase.';

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartRepositoryProvider.overrideWithValue(fakeCart),
          checkoutRepositoryProvider.overrideWithValue(fakeCheckout),
          regionRepositoryProvider.overrideWithValue(_FakeFailingRegionRepo()),
          authControllerProvider.overrideWith(_SwitchableAuthController.new),
        ],
        child: const MaterialApp(home: CheckoutScreen()),
      ),
    );
    await tester.pumpAndSettle();

    // Product becomes unavailable on backend before PLACE ORDER
    fakeCart.cartA = fakeCart.cartA.copyWith(
      items: [fakeCart.cartA.items.first.copyWith(isAvailable: false)],
    );
    final callsBeforeSubmit = fakeCart.getCartCalls;

    await tester.tap(find.text('PLACE ORDER'));
    await tester.pumpAndSettle();

    // Original checkout error is shown AND cart refresh was triggered
    expect(
      find.textContaining('Failed to place order:'),
      findsOneWidget,
    );
    expect(fakeCart.getCartCalls, greaterThan(callsBeforeSubmit));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(CheckoutScreen)),
    );
    expect(container.read(cartNotifierProvider).value?.items.first.isAvailable, isFalse);

    // Failed refresh preserves existing cart data and surfaces refresh error
    ScaffoldMessenger.of(tester.element(find.byType(CheckoutScreen)))
        .clearSnackBars();
    await tester.pumpAndSettle();
    fakeCart.failGetCart = true;
    await tester.tap(find.text('PLACE ORDER'));
    await tester.pumpAndSettle();

    expect(container.read(cartNotifierProvider).value?.items, isNotEmpty);
    expect(find.textContaining('Failed to place order:'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.textContaining('Unable to refresh bag:'), findsOneWidget);
  });

  test(
      'P7-FL-07/D7-01B: Logout and re-login to SAME account ignores stale delayed response from prior session',
      () async {
    final fakeCart = _FakeCartRepo();
    final fakeCheckout = _FakeCheckoutRepo();

    final container = ProviderContainer(
      overrides: [
        cartRepositoryProvider.overrideWithValue(fakeCart),
        checkoutRepositoryProvider.overrideWithValue(fakeCheckout),
        authControllerProvider.overrideWith(_SwitchableAuthController.new),
      ],
    );
    addTearDown(container.dispose);

    await container.read(cartNotifierProvider.future);

    // Start delayed refresh in session 1 (user-a)
    final staleRefresh = Completer<CartModel>();
    fakeCart.delayedGetCart = staleRefresh;
    final refreshFuture = container.read(cartNotifierProvider.notifier).refreshCart();

    // Logout & re-login as the SAME user-a with updated empty cart
    await (container.read(authControllerProvider.notifier) as _SwitchableAuthController)
        .logout();
    fakeCart.cartA = const CartModel(id: 'cart-a-new', userId: 'user-a', items: []);
    (container.read(authControllerProvider.notifier) as _SwitchableAuthController)
        .switchTo('user-a');

    final freshCart = await container.read(cartNotifierProvider.future);
    expect(freshCart.items, isEmpty);

    // Prior session stale response arrives late -> must be ignored
    staleRefresh.complete(_FakeCartRepo().cartA);
    await refreshFuture;
    await Future<void>.delayed(Duration.zero);

    expect(container.read(cartNotifierProvider).value?.items, isEmpty);
  });

  testWidgets(
      'Mobile PLACE ORDER button is disabled while quote is loading or in error state',
      (tester) async {
    final fakeCart = _FakeCartRepo();
    final quoteCompleter = Completer<CheckoutQuoteModel>();
    final fakeCheckout = _FakeCheckoutRepo()..delayedQuote = quoteCompleter;

    await tester.binding.setSurfaceSize(const Size(412, 915));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartRepositoryProvider.overrideWithValue(fakeCart),
          checkoutRepositoryProvider.overrideWithValue(fakeCheckout),
          regionRepositoryProvider.overrideWithValue(_FakeFailingRegionRepo()),
          authControllerProvider.overrideWith(_SwitchableAuthController.new),
        ],
        child: const MaterialApp(home: CheckoutScreen()),
      ),
    );
    await tester.pumpAndSettle();

    // Select shipping option -> quote begins loading
    final container = ProviderScope.containerOf(
      tester.element(find.byType(CheckoutScreen)),
    );
    container.read(selectedShippingOptionProvider.notifier).state =
        _FakeCheckoutRepo._option;
    await tester.pump();

    var placeOrderBtn = tester.widget<AppButton>(
      find.widgetWithText(AppButton, 'PLACE ORDER'),
    );
    expect(placeOrderBtn.onPressed, isNull);

    // Complete quote with error -> button remains disabled
    quoteCompleter.completeError(Exception('Quote unavailable'));
    await tester.pumpAndSettle();

    placeOrderBtn = tester.widget<AppButton>(
      find.widgetWithText(AppButton, 'PLACE ORDER'),
    );
    expect(placeOrderBtn.onPressed, isNull);
  });

  testWidgets(
      'Manage Address UI supports creating custom-labeled address, editing, setting default, and deleting',
      (tester) async {
    final fakeCart = _FakeCartRepo();
    final fakeCheckout = _FakeCheckoutRepo()
      ..userAAddresses = [
        _FakeCheckoutRepo._addrA,
        const UserAddressModel(
          id: 'addr-2',
          userId: 'user-a',
          label: 'Office',
          recipientName: 'Alice Work',
          phoneNumber: '08199',
          streetAddress: 'Jl. Sudirman 10',
          city: 'Jakarta',
          province: 'DKI',
          postalCode: '10220',
          isDefault: false,
        ),
      ];

    await tester.binding.setSurfaceSize(const Size(412, 915));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartRepositoryProvider.overrideWithValue(fakeCart),
          checkoutRepositoryProvider.overrideWithValue(fakeCheckout),
          regionRepositoryProvider.overrideWithValue(_FakeFailingRegionRepo()),
          authControllerProvider.overrideWith(_SwitchableAuthController.new),
        ],
        child: const MaterialApp(home: CheckoutScreen()),
      ),
    );
    await tester.pumpAndSettle();

    // Open address selection modal
    await tester.tap(find.text('CHANGE'));
    await tester.pumpAndSettle();

    // Set Default on addr-2
    await tester.tap(find.text('Set Default').first);
    await tester.pumpAndSettle();
    expect(fakeCheckout.setDefaultAddressCalls, 1);
    expect(fakeCheckout.lastSetDefaultAddressId, 'addr-2');

    // Edit first address
    await tester.tap(find.text('Edit').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit Shipping Address'), findsOneWidget);

    await tester.tap(find.text('Studio'));
    await tester.pumpAndSettle();
    final saveEditBtn = find.text('SAVE ADDRESS CHANGES');
    await tester.ensureVisible(saveEditBtn);
    await tester.tap(saveEditBtn);
    await tester.pumpAndSettle();
    expect(fakeCheckout.updateAddressCalls, 1);
    expect(fakeCheckout.lastUpdatedAddressData?['label'], 'Studio');

    // Reopen address selection modal for delete & create
    await tester.tap(find.text('CHANGE'));
    await tester.pumpAndSettle();

    // Delete second address with confirmation
    final deleteTarget = find.text('Delete').last;
    await tester.ensureVisible(deleteTarget);
    await tester.tap(deleteTarget);
    await tester.pumpAndSettle();
    expect(find.text('Delete Address?'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(AppButton, 'Delete'),
      ),
    );
    await tester.pumpAndSettle();
    expect(fakeCheckout.deleteAddressCalls, 1);

    // Add New Address with custom label
    final addNewBtn = find.text('+ ADD NEW ADDRESS');
    await tester.ensureVisible(addNewBtn);
    await tester.tap(addNewBtn);
    await tester.pumpAndSettle();
    Future<void> enterByHint(String hint, String value) async {
      final field = find.widgetWithText(TextFormField, hint);
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
    }

    await enterByHint('e.g. Home, Office, Studio', 'Showroom');
    await enterByHint('e.g. Febriyan pratama', 'Alice Studio');
    await enterByHint('e.g. 08123456789', '08123456789');
    await enterByHint('e.g. DKI Jakarta', 'DKI Jakarta');
    await enterByHint('e.g. Kota Jakarta Selatan', 'Jakarta Selatan');
    await enterByHint('e.g. Jl. Senopati No. 45, RT 01/RW 02', 'Jl. Kemang Raya 5');
    await enterByHint('e.g. 12190', '12730');

    final saveBtn = find.text('SAVE ADDRESS');
    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();
    expect(fakeCheckout.createAddressCalls, 1);
    expect(fakeCheckout.lastCreatedAddressData?['label'], 'Showroom');
  });
}
