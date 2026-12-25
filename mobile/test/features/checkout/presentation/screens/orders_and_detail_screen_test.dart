import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_controller.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_providers.dart';
import 'package:wardrobe_sense/features/checkout/data/models/checkout_quote_model.dart';
import 'package:wardrobe_sense/features/checkout/data/models/order_model.dart';
import 'package:wardrobe_sense/features/checkout/data/models/shipping_quote_model.dart';
import 'package:wardrobe_sense/features/checkout/data/models/user_address_model.dart';
import 'package:wardrobe_sense/features/checkout/data/repositories/checkout_repository.dart';
import 'package:wardrobe_sense/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:wardrobe_sense/features/checkout/presentation/screens/order_detail_screen.dart';
import 'package:wardrobe_sense/features/checkout/presentation/screens/orders_screen.dart';
import 'package:wardrobe_sense/features/payments/data/models/payment_model.dart';
import 'package:wardrobe_sense/features/payments/data/repositories/payment_repository.dart';
import 'package:wardrobe_sense/features/payments/data/services/hosted_checkout_launcher.dart';
import 'package:wardrobe_sense/features/payments/presentation/providers/payment_providers.dart';
import 'package:wardrobe_sense/features/payments/presentation/providers/payment_sync_controller.dart';

class _OrdersAuthController extends AuthController {
  @override
  AuthState build() => const AuthState.authenticated(
        userId: 'orders-test-user',
        email: 'orders@wardrobesense.com',
        role: 'CUSTOMER',
        onboardingCompleted: true,
      );
}

class _OrdersCheckoutRepo implements CheckoutRepository {
  List<OrderModel> orders = <OrderModel>[];
  bool shouldFail = false;

  @override
  Future<List<OrderModel>> getOrders() async {
    if (shouldFail) throw Exception('Failed to load orders');
    return orders;
  }

  @override
  Future<OrderModel> getOrderById(String orderId) async {
    return orders.firstWhere((o) => o.id == orderId);
  }

  @override
  Future<OrderModel> cancelOrder(String orderId) async {
    final idx = orders.indexWhere((o) => o.id == orderId);
    final updated = orders[idx].copyWith(status: 'CANCELLED');
    orders[idx] = updated;
    return updated;
  }

  @override
  Future<OrderModel> createOrder({
    required String addressId,
    required String courierCode,
    required String serviceCode,
    String? quoteId,
    String? notes,
    String? voucherCode,
  }) =>
      throw UnimplementedError();

  @override
  Future<UserAddressModel> createAddress(Map<String, dynamic> data) =>
      throw UnimplementedError();

  @override
  Future<UserAddressModel> updateAddress(
    String addressId,
    Map<String, dynamic> data,
  ) =>
      throw UnimplementedError();

  @override
  Future<void> deleteAddress(String addressId) => throw UnimplementedError();

  @override
  Future<List<UserAddressModel>> getAddresses() => throw UnimplementedError();

  @override
  Future<CheckoutQuoteModel> getQuote({
    required String addressId,
    required String courierCode,
    required String serviceCode,
    String? voucherCode,
  }) =>
      throw UnimplementedError();

  @override
  Future<List<ShippingQuoteModel>> getShippingOptions(String addressId) =>
      throw UnimplementedError();

  @override
  Future<UserAddressModel> setDefaultAddress(String addressId) =>
      throw UnimplementedError();
}

class _OrdersPaymentRepo implements PaymentRepository {
  List<PaymentModel> payments = <PaymentModel>[];

  @override
  Future<PaymentModel> createPaymentForOrder(
    String orderId, {
    PaymentChannelGroup? channelGroup,
    String? idempotencyKey,
  }) async =>
      payments.first;

  @override
  Future<PaymentModel> getPaymentById(String paymentId) async => payments.first;

  @override
  Future<List<PaymentModel>> listOrderPayments(String orderId) async =>
      payments;

  @override
  Future<PaymentModel> retryPayment(
    String paymentId, {
    PaymentChannelGroup? channelGroup,
    String? idempotencyKey,
  }) async =>
      payments.first;

  @override
  Future<PaymentModel> syncPaymentStatus(String paymentId) async =>
      payments.first;
}

class _NoopLauncher implements HostedCheckoutLauncher {
  @override
  Future<HostedCheckoutLaunchResult> launch(
    String hostedUrl, {
    bool openMockUrlInBrowser = false,
  }) async {
    return HostedCheckoutLaunchResult(
      outcome: HostedCheckoutLaunchOutcome.launched,
      uri: Uri.parse(hostedUrl),
    );
  }
}

void main() {
  group('OrdersScreen & OrderDetailScreen Widget Tests', () {
    late _OrdersCheckoutRepo checkoutRepo;
    late _OrdersPaymentRepo paymentRepo;

    setUp(() {
      checkoutRepo = _OrdersCheckoutRepo();
      paymentRepo = _OrdersPaymentRepo();
    });

    testWidgets('OrdersScreen handles empty, error, and populated states',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_OrdersAuthController.new),
            checkoutRepositoryProvider.overrideWithValue(checkoutRepo),
          ],
          child: const MaterialApp(home: OrdersScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No Orders Yet'), findsOneWidget);

      // Error state + Retry
      checkoutRepo.shouldFail = true;
      await tester.pumpWidget(
        ProviderScope(
          key: const ValueKey('orders_error'),
          overrides: [
            authControllerProvider.overrideWith(_OrdersAuthController.new),
            checkoutRepositoryProvider.overrideWithValue(checkoutRepo),
          ],
          child: const MaterialApp(home: OrdersScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Orders Unavailable'), findsOneWidget);

      // Populated list with pending & paid orders
      checkoutRepo.shouldFail = false;
      checkoutRepo.orders = <OrderModel>[
        const OrderModel(
          id: 'o-pending',
          orderNumber: 'WS-20261206-0001',
          status: 'PENDING_PAYMENT',
          subtotal: 300000,
          shippingFee: 15000,
          totalAmount: 315000,
          shippingProvider: 'JNE',
          shippingService: 'REG',
          firstItemName: 'Botanical Jacket',
          itemsCount: 1,
        ),
        const OrderModel(
          id: 'o-paid',
          orderNumber: 'WS-20261206-0002',
          status: 'PAID',
          subtotal: 500000,
          shippingFee: 15000,
          totalAmount: 515000,
          shippingProvider: 'JNE',
          shippingService: 'YES',
          firstItemName: 'Tailored Trouser',
          itemsCount: 1,
        ),
      ];

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('WS-20261206-0001'), findsOneWidget);
      expect(find.text('Botanical Jacket'), findsOneWidget);
      expect(find.text('PAY NOW'), findsOneWidget);
      expect(find.text('WS-20261206-0002'), findsOneWidget);
      expect(find.text('Tailored Trouser'), findsOneWidget);
    });

    testWidgets(
        'OrderDetailScreen shows payment actions for unpaid order & hides for PAID/CANCELLED',
        (tester) async {
      final now = DateTime.now().toUtc();
      checkoutRepo.orders = <OrderModel>[
        OrderModel(
          id: 'o-1',
          orderNumber: 'WS-20261206-D1',
          status: 'PENDING_PAYMENT',
          subtotal: 300000,
          shippingFee: 15000,
          totalAmount: 315000,
          shippingProvider: 'JNE',
          shippingService: 'REG',
          paymentExpiresAt: now.add(const Duration(hours: 20)),
        ),
      ];
      paymentRepo.payments = <PaymentModel>[
        PaymentModel(
          id: 'p-1',
          orderId: 'o-1',
          provider: PaymentProviderType.mock,
          referenceId: 'WS-PAY-D1',
          amount: 315000,
          status: PaymentStatus.pending,
          attemptNumber: 1,
          hostedUrl: 'https://mock-checkout.wardrobesense.local/sessions/m1',
          expiresAt: now.add(const Duration(minutes: 40)),
          createdAt: now,
          updatedAt: now,
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            checkoutRepositoryProvider.overrideWithValue(checkoutRepo),
            paymentRepositoryProvider.overrideWithValue(paymentRepo),
            hostedCheckoutLauncherProvider.overrideWithValue(_NoopLauncher()),
            paymentPollingConfigProvider.overrideWithValue(
              const PaymentPollingConfig(
                backoffDelays: <Duration>[Duration(minutes: 10)],
              ),
            ),
          ],
          child: const MaterialApp(home: OrderDetailScreen(orderId: 'o-1')),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('FULFILLMENT LIFECYCLE'), findsOneWidget);
      expect(find.text('PAYMENT ATTEMPTS (1)'), findsOneWidget);
      expect(find.byKey(const Key('continue_payment_btn')), findsOneWidget);
      expect(find.byKey(const Key('check_payment_status_btn')), findsOneWidget);
      expect(find.byKey(const Key('cancel_order_btn')), findsOneWidget);

      // Transition order & payment to PAID -> payment actions disallowed
      checkoutRepo.orders = <OrderModel>[
        checkoutRepo.orders.first.copyWith(status: 'PAID'),
      ];
      paymentRepo.payments = <PaymentModel>[
        paymentRepo.payments.first.copyWith(status: PaymentStatus.paid),
      ];

      await tester.ensureVisible(find.byKey(const Key('check_payment_status_btn')));
      await tester.tap(find.byKey(const Key('check_payment_status_btn')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('continue_payment_btn')), findsNothing);
      expect(find.byKey(const Key('pay_now_btn')), findsNothing);
      expect(find.byKey(const Key('retry_payment_btn')), findsNothing);
      expect(find.byKey(const Key('cancel_order_btn')), findsNothing);
    });
  });
}
