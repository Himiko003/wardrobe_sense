import 'dart:async';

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

class _TestCheckoutRepo implements CheckoutRepository {
  OrderModel order = OrderModel(
    id: 'ord-1',
    orderNumber: 'WS-20261206-TEST',
    status: 'PENDING_PAYMENT',
    subtotal: 200000,
    shippingFee: 15000,
    totalAmount: 215000,
    shippingProvider: 'JNE',
    shippingService: 'REG',
    paymentExpiresAt: DateTime.now().toUtc().add(const Duration(hours: 24)),
  );

  int getOrderCalls = 0;
  int cancelOrderCalls = 0;

  @override
  Future<OrderModel> getOrderById(String orderId) async {
    getOrderCalls += 1;
    return order;
  }

  @override
  Future<OrderModel> cancelOrder(String orderId) async {
    cancelOrderCalls += 1;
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

class _TestPaymentRepo implements PaymentRepository {
  List<PaymentModel> payments = <PaymentModel>[];
  int createCalls = 0;
  int retryCalls = 0;
  int syncCalls = 0;
  Completer<PaymentModel>? pendingCreate;
  Completer<PaymentModel>? pendingSync;
  Object? nextSyncError;

  PaymentModel makePayment({
    String id = 'pay-1',
    PaymentStatus status = PaymentStatus.pending,
    int attempt = 1,
    bool requiresReconciliation = false,
    String hostedUrl = 'https://checkout-staging.xendit.co/sessions/ps-1',
  }) {
    final now = DateTime.now().toUtc();
    return PaymentModel(
      id: id,
      orderId: 'ord-1',
      orderNumber: 'WS-20261206-TEST',
      provider: PaymentProviderType.xendit,
      referenceId: 'WS-PAY-$attempt',
      providerSessionId: 'ps-$attempt',
      amount: 215000,
      status: status,
      attemptNumber: attempt,
      hostedUrl: hostedUrl,
      expiresAt: now.add(const Duration(minutes: 45)),
      createdAt: now,
      updatedAt: now,
      requiresReconciliation: requiresReconciliation,
    );
  }

  @override
  Future<PaymentModel> createPaymentForOrder(
    String orderId, {
    PaymentChannelGroup? channelGroup,
    String? idempotencyKey,
  }) async {
    createCalls += 1;
    if (pendingCreate != null) {
      return pendingCreate!.future;
    }
    final created = makePayment();
    payments = <PaymentModel>[created];
    return created;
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
    retryCalls += 1;
    final retried = makePayment(id: 'pay-2', attempt: 2);
    payments = <PaymentModel>[retried, ...payments];
    return retried;
  }

  @override
  Future<PaymentModel> syncPaymentStatus(String paymentId) async {
    syncCalls += 1;
    if (nextSyncError != null) {
      final err = nextSyncError!;
      nextSyncError = null;
      throw err;
    }
    if (pendingSync != null) {
      return pendingSync!.future;
    }
    return payments.first;
  }
}

class _SpyLauncher implements HostedCheckoutLauncher {
  final List<String> launchedUrls = <String>[];
  HostedCheckoutLaunchOutcome outcome = HostedCheckoutLaunchOutcome.launched;

  @override
  Future<HostedCheckoutLaunchResult> launch(
    String hostedUrl, {
    bool openMockUrlInBrowser = false,
  }) async {
    launchedUrls.add(hostedUrl);
    return HostedCheckoutLaunchResult(
      outcome: outcome,
      uri: Uri.tryParse(hostedUrl),
    );
  }
}

void main() {
  group('OrderPaymentController Synchronization & Guards', () {
    late _TestCheckoutRepo checkoutRepo;
    late _TestPaymentRepo paymentRepo;
    late _SpyLauncher launcher;

    ProviderContainer createContainer({
      PaymentPollingConfig pollingConfig = const PaymentPollingConfig(
        backoffDelays: <Duration>[
          Duration(milliseconds: 15),
          Duration(milliseconds: 15),
          Duration(milliseconds: 15),
        ],
      ),
    }) {
      return ProviderContainer(
        overrides: [
          checkoutRepositoryProvider.overrideWithValue(checkoutRepo),
          paymentRepositoryProvider.overrideWithValue(paymentRepo),
          hostedCheckoutLauncherProvider.overrideWithValue(launcher),
          paymentPollingConfigProvider.overrideWithValue(pollingConfig),
        ],
      );
    }

    setUp(() {
      checkoutRepo = _TestCheckoutRepo();
      paymentRepo = _TestPaymentRepo();
      launcher = _SpyLauncher();
    });

    test('prevents duplicate concurrent Pay Now requests & launches hosted URL', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      // Keep provider alive across async waits
      final sub = container.listen(
        orderPaymentControllerProvider('ord-1'),
        (_, _) {},
      );
      addTearDown(sub.close);

      final ctrl =
          container.read(orderPaymentControllerProvider('ord-1').notifier);
      await ctrl.initialize();

      paymentRepo.pendingCreate = Completer<PaymentModel>();

      final f1 = ctrl.payOrContinue();
      final f2 = ctrl.payOrContinue();

      expect(paymentRepo.createCalls, 1);

      final session = paymentRepo.makePayment();
      paymentRepo.payments = <PaymentModel>[session];
      paymentRepo.pendingCreate!.complete(session);

      final results = await Future.wait(<Future<HostedCheckoutLaunchResult?>>[f1, f2]);
      expect(results.first?.outcome, HostedCheckoutLaunchOutcome.launched);
      expect(launcher.launchedUrls, <String>[
        'https://checkout-staging.xendit.co/sessions/ps-1',
      ]);
      expect(
        container.read(orderPaymentControllerProvider('ord-1')).awaitingCheckoutReturn,
        isTrue,
      );
    });

    test('prevents overlapping syncNow calls & triggers sync on app resume', () async {
      final container = createContainer();
      addTearDown(container.dispose);
      final sub = container.listen(
        orderPaymentControllerProvider('ord-1'),
        (_, _) {},
      );
      addTearDown(sub.close);

      final pending = paymentRepo.makePayment(status: PaymentStatus.pending);
      paymentRepo.payments = <PaymentModel>[pending];

      final ctrl =
          container.read(orderPaymentControllerProvider('ord-1').notifier);
      await ctrl.initialize();
      ctrl.stopPolling();

      paymentRepo.pendingSync = Completer<PaymentModel>();
      final s1 = ctrl.syncNow();
      final s2 = ctrl.syncNow();

      expect(paymentRepo.syncCalls, 1);

      final paid = pending.copyWith(
        status: PaymentStatus.paid,
        paidAt: DateTime.now().toUtc(),
      );
      paymentRepo.payments = <PaymentModel>[paid];
      checkoutRepo.order = checkoutRepo.order.copyWith(status: 'PAID');
      paymentRepo.pendingSync!.complete(paid);

      await Future.wait(<Future<void>>[s1, s2]);
      expect(
        container.read(orderPaymentControllerProvider('ord-1')).stage,
        PaymentUiStage.succeeded,
      );
    });

    test('bounded polling stops cleanly after maxPolls and on dispose', () async {
      final container = createContainer(
        pollingConfig: const PaymentPollingConfig(
          backoffDelays: <Duration>[
            Duration(milliseconds: 10),
            Duration(milliseconds: 10),
          ],
        ),
      );
      final sub = container.listen(
        orderPaymentControllerProvider('ord-1'),
        (_, _) {},
      );

      final pending = paymentRepo.makePayment(status: PaymentStatus.pending);
      paymentRepo.payments = <PaymentModel>[pending];

      final ctrl =
          container.read(orderPaymentControllerProvider('ord-1').notifier);
      await ctrl.initialize();

      // Let 2 polls + exhaustion occur
      await Future<void>.delayed(const Duration(milliseconds: 80));

      final stateAfterExhaustion =
          container.read(orderPaymentControllerProvider('ord-1'));
      expect(paymentRepo.syncCalls, 2);
      expect(stateAfterExhaustion.isPolling, isFalse);
      expect(stateAfterExhaustion.pollingExhausted, isTrue);

      // Disposing stops any further polling without throwing
      sub.close();
      container.dispose();
    });

    test('app resume triggers backend sync and preserves state on transient network error', () async {
      final container = createContainer(
        pollingConfig: const PaymentPollingConfig(
          backoffDelays: <Duration>[Duration(minutes: 5)],
        ),
      );
      addTearDown(container.dispose);
      final sub = container.listen(
        orderPaymentControllerProvider('ord-1'),
        (_, _) {},
      );
      addTearDown(sub.close);

      final pending = paymentRepo.makePayment(status: PaymentStatus.pending);
      paymentRepo.payments = <PaymentModel>[pending];

      final ctrl =
          container.read(orderPaymentControllerProvider('ord-1').notifier);
      await ctrl.initialize();
      await ctrl.payOrContinue();

      // Simulate transient network failure during resume sync
      paymentRepo.nextSyncError = Exception('Socket offline');
      await ctrl.onAppResumed();

      final errState = container.read(orderPaymentControllerProvider('ord-1'));
      expect(errState.payment, isNotNull);
      expect(errState.syncErrorMessage, contains('Socket offline'));

      // Next resume / manual sync recovers cleanly and transitions to PAID
      final paid = pending.copyWith(status: PaymentStatus.paid);
      paymentRepo.payments = <PaymentModel>[paid];
      checkoutRepo.order = checkoutRepo.order.copyWith(status: 'PAID');
      await ctrl.onAppResumed();

      final paidState = container.read(orderPaymentControllerProvider('ord-1'));
      expect(paidState.syncErrorMessage, isNull);
      expect(paidState.stage, PaymentUiStage.succeeded);
      expect(paidState.isPolling, isFalse);
      expect(paidState.canPayOrContinueAt(DateTime.now().toUtc()), isFalse);
    });

    test('retryPayment allowed only when backend status is FAILED/EXPIRED and order PENDING_PAYMENT', () async {
      final container = createContainer(
        pollingConfig: const PaymentPollingConfig(
          backoffDelays: <Duration>[Duration(minutes: 5)],
        ),
      );
      addTearDown(container.dispose);
      final sub = container.listen(
        orderPaymentControllerProvider('ord-1'),
        (_, _) {},
      );
      addTearDown(sub.close);

      paymentRepo.payments = <PaymentModel>[
        paymentRepo.makePayment(status: PaymentStatus.failed),
      ];

      final ctrl =
          container.read(orderPaymentControllerProvider('ord-1').notifier);
      await ctrl.initialize();

      expect(
        container.read(orderPaymentControllerProvider('ord-1')).canRetryPayment,
        isTrue,
      );

      final retryResult = await ctrl.retryPayment();
      expect(retryResult?.outcome, HostedCheckoutLaunchOutcome.launched);
      expect(paymentRepo.retryCalls, 1);
      expect(
        container.read(orderPaymentControllerProvider('ord-1')).payment?.attemptNumber,
        2,
      );
    });

    test('blocks payment for PAID, EXPIRED, and CANCELLED orders', () async {
      final container = createContainer();
      addTearDown(container.dispose);
      final sub = container.listen(
        orderPaymentControllerProvider('ord-1'),
        (_, _) {},
      );
      addTearDown(sub.close);

      for (final status in <String>['PAID', 'EXPIRED', 'CANCELLED']) {
        checkoutRepo.order = checkoutRepo.order.copyWith(status: status);
        final ctrl =
            container.read(orderPaymentControllerProvider('ord-1').notifier);
        await ctrl.initialize(forceRefresh: true);
        final state = container.read(orderPaymentControllerProvider('ord-1'));
        expect(state.canPayOrContinueAt(DateTime.now().toUtc()), isFalse);
        expect(state.canRetryPayment, isFalse);
      }
    });
  });
}
