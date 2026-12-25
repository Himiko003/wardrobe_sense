import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/checkout/data/models/checkout_quote_model.dart';
import 'package:wardrobe_sense/features/checkout/data/models/order_model.dart';
import 'package:wardrobe_sense/features/checkout/data/models/shipping_quote_model.dart';
import 'package:wardrobe_sense/features/checkout/data/models/user_address_model.dart';
import 'package:wardrobe_sense/features/checkout/data/repositories/checkout_repository.dart';
import 'package:wardrobe_sense/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:wardrobe_sense/features/payments/data/models/payment_model.dart';
import 'package:wardrobe_sense/features/payments/data/repositories/payment_repository.dart';
import 'package:wardrobe_sense/features/payments/data/services/hosted_checkout_launcher.dart';
import 'package:wardrobe_sense/features/payments/presentation/providers/payment_providers.dart';
import 'package:wardrobe_sense/features/payments/presentation/providers/payment_sync_controller.dart';
import 'package:wardrobe_sense/features/payments/presentation/screens/payment_status_screen.dart';

class _WidgetCheckoutRepo implements CheckoutRepository {
  OrderModel order = OrderModel(
    id: 'ord-w1',
    orderNumber: 'WS-20261206-UI01',
    status: 'PENDING_PAYMENT',
    subtotal: 450000,
    shippingFee: 15000,
    totalAmount: 465000,
    shippingProvider: 'JNE',
    shippingService: 'REG',
    paymentExpiresAt: DateTime.now().toUtc().add(const Duration(hours: 23)),
    items: const <OrderItemModel>[
      OrderItemModel(
        id: 'oi-1',
        productId: 'prod-1',
        variantId: 'var-1',
        productName: 'Sage Linen Atelier Shirt',
        productSlug: 'sage-linen-shirt',
        sku: 'SKU-1',
        size: 'M',
        color: 'Sage',
        unitPrice: 450000,
        quantity: 1,
        subtotal: 450000,
      ),
    ],
  );

  bool failGetOrder = false;
  Completer<OrderModel>? blockGetOrder;

  @override
  Future<OrderModel> getOrderById(String orderId) async {
    if (blockGetOrder != null) return blockGetOrder!.future;
    if (failGetOrder) throw Exception('Server unreachable');
    return order;
  }

  @override
  Future<OrderModel> cancelOrder(String orderId) async {
    order = order.copyWith(status: 'CANCELLED');
    return order;
  }

  @override
  Future<List<OrderModel>> getOrders() async => <OrderModel>[order];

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

class _WidgetPaymentRepo implements PaymentRepository {
  List<PaymentModel> payments = <PaymentModel>[];
  int createCount = 0;
  int syncCount = 0;
  int retryCount = 0;
  Completer<PaymentModel>? blockCreate;

  PaymentModel makeAttempt({
    String id = 'pay-w1',
    PaymentStatus status = PaymentStatus.pending,
    int attempt = 1,
    String? failureReason,
    bool requiresReconciliation = false,
  }) {
    final now = DateTime.now().toUtc();
    return PaymentModel(
      id: id,
      orderId: 'ord-w1',
      orderNumber: 'WS-20261206-UI01',
      provider: PaymentProviderType.xendit,
      referenceId: 'WS-PAY-UI-$attempt',
      providerSessionId: 'ps-ui-$attempt',
      amount: 465000,
      status: status,
      attemptNumber: attempt,
      hostedUrl: 'https://checkout-staging.xendit.co/sessions/ps-ui-$attempt',
      channelGroup: PaymentChannelGroup.all,
      paymentMethod: status == PaymentStatus.paid ? 'QRIS' : null,
      expiresAt: now.add(const Duration(minutes: 55)),
      paidAt: status == PaymentStatus.paid ? now : null,
      failureReason: failureReason,
      requiresReconciliation: requiresReconciliation,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  Future<PaymentModel> createPaymentForOrder(
    String orderId, {
    PaymentChannelGroup? channelGroup,
    String? idempotencyKey,
  }) async {
    createCount += 1;
    if (blockCreate != null) return blockCreate!.future;
    final p = makeAttempt();
    payments = <PaymentModel>[p];
    return p;
  }

  @override
  Future<List<PaymentModel>> listOrderPayments(String orderId) async =>
      payments;

  @override
  Future<PaymentModel> getPaymentById(String paymentId) async => payments.first;

  @override
  Future<PaymentModel> retryPayment(
    String paymentId, {
    PaymentChannelGroup? channelGroup,
    String? idempotencyKey,
  }) async {
    retryCount += 1;
    final p = makeAttempt(id: 'pay-w2', attempt: 2);
    payments = <PaymentModel>[p, ...payments];
    return p;
  }

  @override
  Future<PaymentModel> syncPaymentStatus(String paymentId) async {
    syncCount += 1;
    return payments.first;
  }
}

class _FakeLauncher implements HostedCheckoutLauncher {
  final List<String> opened = <String>[];

  @override
  Future<HostedCheckoutLaunchResult> launch(
    String hostedUrl, {
    bool openMockUrlInBrowser = false,
  }) async {
    opened.add(hostedUrl);
    return HostedCheckoutLaunchResult(
      outcome: HostedCheckoutLaunchOutcome.launched,
      uri: Uri.parse(hostedUrl),
    );
  }
}

void main() {
  group('PaymentStatusScreen Widget Tests', () {
    late _WidgetCheckoutRepo checkoutRepo;
    late _WidgetPaymentRepo paymentRepo;
    late _FakeLauncher launcher;

    setUp(() {
      checkoutRepo = _WidgetCheckoutRepo();
      paymentRepo = _WidgetPaymentRepo();
      launcher = _FakeLauncher();
    });

    Widget wrapScreen({OrderModel? initialOrder}) {
      return ProviderScope(
        overrides: [
          checkoutRepositoryProvider.overrideWithValue(checkoutRepo),
          paymentRepositoryProvider.overrideWithValue(paymentRepo),
          hostedCheckoutLauncherProvider.overrideWithValue(launcher),
          paymentPollingConfigProvider.overrideWithValue(
            const PaymentPollingConfig(
              backoffDelays: <Duration>[Duration(minutes: 10)],
            ),
          ),
        ],
        child: MaterialApp(
          home: PaymentStatusScreen(
            orderId: 'ord-w1',
            initialOrder: initialOrder,
          ),
        ),
      );
    }

    testWidgets('shows loading skeleton then error & retry state on failure',
        (tester) async {
      checkoutRepo.blockGetOrder = Completer<OrderModel>();
      await tester.pumpWidget(wrapScreen());
      await tester.pump();

      expect(find.text('VERIFYING PAYMENT'), findsOneWidget);

      checkoutRepo.blockGetOrder!.completeError(Exception('Network down'));
      await tester.pumpAndSettle();

      expect(find.text('Payment Unavailable'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      checkoutRepo.blockGetOrder = null;
      checkoutRepo.failGetOrder = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('READY FOR PAYMENT'), findsOneWidget);
      expect(find.text('PAY NOW'), findsOneWidget);
    });

    testWidgets(
        'renders summary, prevents double-tap on PAY NOW, launches checkout & syncs on resume',
        (tester) async {
      await tester.pumpWidget(wrapScreen(initialOrder: checkoutRepo.order));
      await tester.pumpAndSettle();

      expect(find.text('READY FOR PAYMENT'), findsOneWidget);
      expect(find.text('WS-20261206-UI01'), findsOneWidget);
      expect(find.text('Sage Linen Atelier Shirt'), findsOneWidget);
      expect(find.byKey(const Key('pay_now_btn')), findsOneWidget);

      paymentRepo.blockCreate = Completer<PaymentModel>();
      await tester.ensureVisible(find.byKey(const Key('pay_now_btn')));
      await tester.tap(find.byKey(const Key('pay_now_btn')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('pay_now_btn')));
      await tester.pump();

      expect(paymentRepo.createCount, 1);

      final created = paymentRepo.makeAttempt(status: PaymentStatus.pending);
      paymentRepo.payments = <PaymentModel>[created];
      paymentRepo.blockCreate!.complete(created);
      await tester.pumpAndSettle();

      expect(launcher.opened, <String>[
        'https://checkout-staging.xendit.co/sessions/ps-ui-1',
      ]);
      expect(find.text('AWAITING PAYMENT'), findsOneWidget);
      expect(find.byKey(const Key('continue_payment_btn')), findsOneWidget);
      expect(find.byKey(const Key('check_payment_status_btn')), findsOneWidget);

      // Simulate backend confirming payment and app resuming from browser
      paymentRepo.payments = <PaymentModel>[
        created.copyWith(status: PaymentStatus.paid, paymentMethod: 'QRIS'),
      ];
      checkoutRepo.order = checkoutRepo.order.copyWith(status: 'PAID');

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(paymentRepo.syncCount, 1);
      expect(find.text('PAYMENT CONFIRMED'), findsOneWidget);
      expect(find.byKey(const Key('pay_now_btn')), findsNothing);
      expect(find.byKey(const Key('retry_payment_btn')), findsNothing);
    });

    testWidgets('renders FAILED state with Retry Payment & triggers retry',
        (tester) async {
      paymentRepo.payments = <PaymentModel>[
        paymentRepo.makeAttempt(
          status: PaymentStatus.failed,
          failureReason: 'Card declined by issuer',
        ),
      ];

      await tester.pumpWidget(wrapScreen());
      await tester.pumpAndSettle();

      expect(find.text('PAYMENT UNSUCCESSFUL'), findsOneWidget);
      expect(find.text('Card declined by issuer'), findsOneWidget);
      expect(find.byKey(const Key('retry_payment_btn')), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('retry_payment_btn')));
      await tester.tap(find.byKey(const Key('retry_payment_btn')));
      await tester.pumpAndSettle();

      expect(paymentRepo.retryCount, 1);
      expect(find.text('AWAITING PAYMENT'), findsOneWidget);
    });

    testWidgets('renders EXPIRED, CANCELLED, and RECONCILIATION states cleanly',
        (tester) async {
      // Expired
      paymentRepo.payments = <PaymentModel>[
        paymentRepo.makeAttempt(status: PaymentStatus.expired),
      ];
      await tester.pumpWidget(wrapScreen());
      await tester.pumpAndSettle();
      expect(find.text('PAYMENT EXPIRED'), findsOneWidget);
      expect(find.byKey(const Key('retry_payment_btn')), findsOneWidget);

      // Cancelled
      checkoutRepo.order = checkoutRepo.order.copyWith(status: 'CANCELLED');
      paymentRepo.payments = <PaymentModel>[
        paymentRepo.makeAttempt(status: PaymentStatus.cancelled),
      ];
      await tester.pumpWidget(ProviderScope(
        key: const ValueKey('cancelled'),
        overrides: [
          checkoutRepositoryProvider.overrideWithValue(checkoutRepo),
          paymentRepositoryProvider.overrideWithValue(paymentRepo),
          hostedCheckoutLauncherProvider.overrideWithValue(launcher),
          paymentPollingConfigProvider.overrideWithValue(
            const PaymentPollingConfig(
              backoffDelays: <Duration>[Duration(minutes: 10)],
            ),
          ),
        ],
        child: const MaterialApp(
          home: PaymentStatusScreen(orderId: 'ord-w1'),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.text('ORDER CANCELLED'), findsOneWidget);
      expect(find.byKey(const Key('pay_now_btn')), findsNothing);
      expect(find.byKey(const Key('retry_payment_btn')), findsNothing);

      // Reconciliation Required
      paymentRepo.payments = <PaymentModel>[
        paymentRepo.makeAttempt(
          status: PaymentStatus.paid,
          requiresReconciliation: true,
        ),
      ];
      await tester.pumpWidget(ProviderScope(
        key: const ValueKey('reconciliation'),
        overrides: [
          checkoutRepositoryProvider.overrideWithValue(checkoutRepo),
          paymentRepositoryProvider.overrideWithValue(paymentRepo),
          hostedCheckoutLauncherProvider.overrideWithValue(launcher),
          paymentPollingConfigProvider.overrideWithValue(
            const PaymentPollingConfig(
              backoffDelays: <Duration>[Duration(minutes: 10)],
            ),
          ),
        ],
        child: const MaterialApp(
          home: PaymentStatusScreen(orderId: 'ord-w1'),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.text('RECONCILIATION REQUIRED'), findsOneWidget);
      expect(find.byKey(const Key('check_payment_status_btn')), findsOneWidget);
    });
  });
}
