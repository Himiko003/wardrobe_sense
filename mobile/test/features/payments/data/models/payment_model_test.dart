import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/checkout/data/models/order_model.dart';
import 'package:wardrobe_sense/features/payments/data/models/payment_model.dart';

void main() {
  group('PaymentModel Serialization & Helpers', () {
    test('parses complete backend PaymentResponseDto JSON cleanly', () {
      final json = <String, dynamic>{
        'id': 'pay-1',
        'orderId': 'ord-1',
        'orderNumber': 'WS-20261206-1001',
        'provider': 'XENDIT',
        'referenceId': 'WS-PAY-20261206-ABC123',
        'providerSessionId': 'ps-staging-123',
        'providerPaymentRef': 'pr-staging-999',
        'amount': 512000,
        'currency': 'IDR',
        'status': 'PENDING',
        'attemptNumber': 1,
        'hostedUrl': 'https://checkout-staging.xendit.co/sessions/ps-staging-123',
        'channelGroup': 'QRIS',
        'paymentMethod': 'QRIS',
        'expiresAt': '2026-12-07T12:00:00.000Z',
        'paidAt': null,
        'failureReason': null,
        'requiresReconciliation': false,
        'createdAt': '2026-12-06T12:00:00.000Z',
        'updatedAt': '2026-12-06T12:01:00.000Z',
      };

      final payment = PaymentModel.fromJson(json);

      expect(payment.id, 'pay-1');
      expect(payment.orderId, 'ord-1');
      expect(payment.orderNumber, 'WS-20261206-1001');
      expect(payment.provider, PaymentProviderType.xendit);
      expect(payment.amount, 512000.0);
      expect(payment.status, PaymentStatus.pending);
      expect(payment.channelGroup, PaymentChannelGroup.qris);
      expect(payment.attemptNumber, 1);
      expect(payment.requiresReconciliation, isFalse);

      final roundtrip = PaymentModel.fromJson(payment.toJson());
      expect(roundtrip, payment);
    });

    test('normalizes provider & status variants safely', () {
      expect(PaymentStatus.fromApi('SUCCEEDED'), PaymentStatus.paid);
      expect(PaymentStatus.fromApi('COMPLETED'), PaymentStatus.paid);
      expect(PaymentStatus.fromApi('CANCELED'), PaymentStatus.cancelled);
      expect(PaymentStatus.fromApi('ACTIVE'), PaymentStatus.pending);
      expect(PaymentStatus.fromApi('AUTHORIZING'), PaymentStatus.processing);
      expect(PaymentStatus.fromApi('WEIRD_NEW_STATE'), PaymentStatus.unknown);
      expect(PaymentProviderType.fromApi('MOCK'), PaymentProviderType.mock);
    });

    test('canContinueAt and isRetryEligibleForOrder enforce backend rules', () {
      final now = DateTime.utc(2026, 12, 6, 12, 0);
      final activePayment = PaymentModel(
        id: 'p-1',
        orderId: 'o-1',
        provider: PaymentProviderType.mock,
        referenceId: 'WS-PAY-1',
        amount: 250000,
        status: PaymentStatus.pending,
        attemptNumber: 1,
        hostedUrl: 'https://mock-checkout.wardrobesense.local/sessions/1',
        expiresAt: now.add(const Duration(minutes: 30)),
        createdAt: now,
        updatedAt: now,
      );

      expect(activePayment.canContinueAt(now), isTrue);
      expect(
        activePayment.canContinueAt(now.add(const Duration(minutes: 45))),
        isFalse,
      );
      expect(activePayment.isRetryEligibleForOrder('PENDING_PAYMENT'), isFalse);

      final failedPayment = activePayment.copyWith(status: PaymentStatus.failed);
      expect(failedPayment.isRetryEligibleForOrder('PENDING_PAYMENT'), isTrue);
      expect(failedPayment.isRetryEligibleForOrder('CANCELLED'), isFalse);
      expect(failedPayment.isRetryEligibleForOrder('PAID'), isFalse);

      final reconciled = failedPayment.copyWith(requiresReconciliation: true);
      expect(reconciled.isRetryEligibleForOrder('PENDING_PAYMENT'), isFalse);
    });

    test('OrderModel parses payment metadata and latestPayment summary', () {
      final orderJson = <String, dynamic>{
        'id': 'ord-99',
        'orderNumber': 'WS-20261206-9999',
        'status': 'PENDING_PAYMENT',
        'currency': 'IDR',
        'subtotal': 400000,
        'shippingFee': 15000,
        'discountAmount': 0,
        'totalAmount': 415000,
        'shippingProvider': 'JNE',
        'shippingService': 'REG',
        'paymentExpiresAt': '2026-12-07T12:00:00.000Z',
        'latestPayment': <String, dynamic>{
          'id': 'pay-99',
          'referenceId': 'WS-PAY-99',
          'provider': 'XENDIT',
          'status': 'PENDING',
          'attemptNumber': 1,
          'hostedUrl': 'https://checkout-staging.xendit.co/sessions/ps-99',
          'expiresAt': '2026-12-06T13:00:00.000Z',
        },
      };

      final order = OrderModel.fromJson(orderJson);

      expect(order.paymentExpiresAt, DateTime.utc(2026, 12, 7, 12));
      expect(order.latestPayment, isNotNull);
      expect(order.latestPayment!.id, 'pay-99');
      expect(order.latestPayment!.provider, 'XENDIT');
      expect(order.latestPayment!.status, 'PENDING');
    });
  });
}
