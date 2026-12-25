import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/auth/data/models/user_preferences.dart';
import 'package:wardrobe_sense/features/auth/data/repositories/auth_repository.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_controller.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_providers.dart';
import 'package:wardrobe_sense/features/checkout/data/models/order_model.dart';
import 'package:wardrobe_sense/features/checkout/data/repositories/checkout_repository.dart';
import 'package:wardrobe_sense/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:wardrobe_sense/features/checkout/presentation/screens/orders_screen.dart';
import 'package:wardrobe_sense/features/profile/presentation/screens/profile_screen.dart';
import 'package:wardrobe_sense/features/profile/presentation/widgets/style_preferences_sheet.dart';

class _TestAuthController extends AuthController {
  _TestAuthController([this._initial = const AuthState.authenticated(
    userId: 'user-a',
    email: 'a@wardrobesense.com',
    displayName: 'Aria Vance',
    role: 'CUSTOMER',
    onboardingCompleted: true,
  )]);

  final AuthState _initial;

  @override
  AuthState build() => _initial;

  void setUser(String userId, String email) {
    state = AuthState.authenticated(
      userId: userId,
      email: email,
      displayName: 'User $userId',
      role: 'CUSTOMER',
      onboardingCompleted: true,
    );
  }

  @override
  Future<void> logout() async {
    state = const AuthState.unauthenticated();
  }
}

class _FakeCheckoutRepo implements CheckoutRepository {
  String activeUser = 'user-a';

  final List<OrderModel> ordersA = [
    const OrderModel(
      id: 'ord-1',
      orderNumber: 'WS-20261218-UNPAID',
      status: 'PENDING_PAYMENT',
      subtotal: 450000,
      shippingFee: 15000,
      totalAmount: 465000,
      shippingProvider: 'JNE',
      shippingService: 'REG',
      itemsCount: 1,
      firstItemName: 'Sage Linen Shirt',
    ),
    const OrderModel(
      id: 'ord-2',
      orderNumber: 'WS-20261218-PAID',
      status: 'PAID',
      subtotal: 800000,
      shippingFee: 20000,
      totalAmount: 820000,
      shippingProvider: 'SICEPAT',
      shippingService: 'BEST',
      itemsCount: 2,
      firstItemName: 'Ivory Pleated Trousers',
      shipment: OrderShipmentSummaryModel(
        id: 'ship-2',
        status: 'PACKING',
        trackingNumber: 'WS-SIM-998877',
        isSimulated: true,
      ),
    ),
  ];

  final List<OrderModel> ordersB = [
    const OrderModel(
      id: 'ord-b1',
      orderNumber: 'WS-20261218-USERB',
      status: 'DELIVERED',
      subtotal: 300000,
      shippingFee: 12000,
      totalAmount: 312000,
      shippingProvider: 'JNE',
      shippingService: 'REG',
      itemsCount: 1,
      firstItemName: 'Charcoal Overshirt',
    ),
  ];

  @override
  Future<List<OrderModel>> getOrders() async =>
      activeUser == 'user-a' ? ordersA : ordersB;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthRepo implements AuthRepository {
  UserPreferences prefs = const UserPreferences(
    preferredStyles: ['MINIMAL', 'CASUAL'],
    preferredColors: ['Noir Void', 'Chalk White', 'Military Olive'],
    occasions: ['DAILY', 'WORK'],
  );

  int updatePreferencesCalls = 0;
  List<String>? lastStyles;
  List<String>? lastColors;
  List<String>? lastOccasions;

  @override
  Future<UserPreferences> getPreferences() async => prefs;

  @override
  Future<UserPreferences> updatePreferences({
    required List<String> preferredStyles,
    required List<String> preferredColors,
    required List<String> occasions,
  }) async {
    updatePreferencesCalls += 1;
    lastStyles = preferredStyles;
    lastColors = preferredColors;
    lastOccasions = occasions;
    prefs = UserPreferences(
      preferredStyles: preferredStyles,
      preferredColors: preferredColors,
      occasions: occasions,
    );
    return prefs;
  }

  @override
  Future<DateTime?> getEmailVerifiedAt() async => DateTime(2026, 12, 1);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('Phase 9 — Orders & Personalization', () {
    test('ordersListProvider isolates orders by userId and clears on logout',
        () async {
      final fakeCheckout = _FakeCheckoutRepo();
      final container = ProviderContainer(
        overrides: [
          checkoutRepositoryProvider.overrideWithValue(fakeCheckout),
          authControllerProvider.overrideWith(_TestAuthController.new),
        ],
      );
      addTearDown(container.dispose);

      final userAOrders = await container.read(ordersListProvider.future);
      expect(userAOrders.map((o) => o.orderNumber), contains('WS-20261218-UNPAID'));

      fakeCheckout.activeUser = 'user-b';
      (container.read(authControllerProvider.notifier) as _TestAuthController)
          .setUser('user-b', 'b@wardrobesense.com');

      final userBOrders = await container.read(ordersListProvider.future);
      expect(userBOrders.map((o) => o.orderNumber), ['WS-20261218-USERB']);

      await (container.read(authControllerProvider.notifier)
              as _TestAuthController)
          .logout();
      final loggedOutOrders = await container.read(ordersListProvider.future);
      expect(loggedOutOrders, isEmpty);
    });

    testWidgets(
        'OrdersScreen filters orders by status and shows simulated tracking number',
        (tester) async {
      final fakeCheckout = _FakeCheckoutRepo();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            checkoutRepositoryProvider.overrideWithValue(fakeCheckout),
            authControllerProvider.overrideWith(_TestAuthController.new),
          ],
          child: const MaterialApp(home: OrdersScreen()),
        ),
      );
      await tester.pumpAndSettle();

      // Both orders visible initially under All (2)
      expect(find.text('All (2)'), findsOneWidget);
      expect(find.text('WS-20261218-UNPAID'), findsOneWidget);
      expect(find.text('WS-20261218-PAID'), findsOneWidget);
      expect(find.text('Resi: WS-SIM-998877 (Simulated)'), findsOneWidget);

      // Filter to Unpaid (1)
      await tester.tap(find.text('Unpaid (1)'));
      await tester.pumpAndSettle();
      expect(find.text('WS-20261218-UNPAID'), findsOneWidget);
      expect(find.text('WS-20261218-PAID'), findsNothing);

      // Filter to Shipped (empty) -> shows empty state and SHOW ALL ORDERS
      await tester.tap(find.text('Shipped'));
      await tester.pumpAndSettle();
      expect(find.text('No Shipped Orders'), findsOneWidget);
      await tester.tap(find.text('SHOW ALL ORDERS'));
      await tester.pumpAndSettle();
      expect(find.text('WS-20261218-PAID'), findsOneWidget);
    });

    testWidgets(
        'ProfileScreen displays saved preferences and StylePreferencesSheet saves & invalidates preferences',
        (tester) async {
      final fakeAuth = _FakeAuthRepo();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(fakeAuth),
            authControllerProvider.overrideWith(_TestAuthController.new),
          ],
          child: const MaterialApp(home: ProfileScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('CURATOR PROFILE • ARIA VANCE'), findsOneWidget);
      expect(find.text('Minimal'), findsOneWidget);
      expect(find.text('Saved Looks'), findsOneWidget);

      // Open Style Preferences sheet
      await tester.tap(find.text('Style Preferences'));
      await tester.pumpAndSettle();
      expect(find.byType(StylePreferencesSheet), findsOneWidget);

      // Toggle Streetwear style & Dinner occasion
      await tester.ensureVisible(find.text('Streetwear'));
      await tester.tap(find.text('Streetwear'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Dinner'));
      await tester.tap(find.text('Dinner'));
      await tester.pumpAndSettle();

      final saveBtn = find.text('SAVE PREFERENCES');
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(fakeAuth.updatePreferencesCalls, 1);
      expect(fakeAuth.lastStyles, contains('STREETWEAR'));
      expect(fakeAuth.lastOccasions, contains('DINNER'));
      expect(find.text('Style preferences saved successfully'), findsOneWidget);
      expect(find.text('Streetwear'), findsOneWidget);
    });
  });
}
