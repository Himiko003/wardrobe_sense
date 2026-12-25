import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/checkout/data/models/checkout_quote_model.dart';
import 'package:wardrobe_sense/features/checkout/data/models/order_model.dart';
import 'package:wardrobe_sense/features/checkout/data/models/shipping_quote_model.dart';
import 'package:wardrobe_sense/features/checkout/data/models/user_address_model.dart';
import 'package:wardrobe_sense/features/checkout/data/repositories/checkout_repository.dart';
import 'package:wardrobe_sense/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:wardrobe_sense/features/checkout/presentation/screens/order_detail_screen.dart';
import 'package:wardrobe_sense/features/payments/data/models/payment_model.dart';
import 'package:wardrobe_sense/features/payments/data/repositories/payment_repository.dart';
import 'package:wardrobe_sense/features/payments/data/services/hosted_checkout_launcher.dart';
import 'package:wardrobe_sense/features/payments/presentation/providers/payment_providers.dart';

class _E6CheckoutRepo implements CheckoutRepository {
  _E6CheckoutRepo(this.order);
  final OrderModel order;

  @override
  Future<List<OrderModel>> getOrders() async => <OrderModel>[order];

  @override
  Future<OrderModel> getOrderById(String orderId) async => order;

  @override
  Future<OrderModel> cancelOrder(String orderId) async => order;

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

class _E6PaymentRepo implements PaymentRepository {
  @override
  Future<PaymentModel> createPaymentForOrder(
    String orderId, {
    PaymentChannelGroup? channelGroup,
    String? idempotencyKey,
  }) =>
      throw UnimplementedError();

  @override
  Future<PaymentModel> getPaymentById(String paymentId) =>
      throw UnimplementedError();

  @override
  Future<List<PaymentModel>> listOrderPayments(String orderId) async =>
      <PaymentModel>[];

  @override
  Future<PaymentModel> retryPayment(
    String paymentId, {
    PaymentChannelGroup? channelGroup,
    String? idempotencyKey,
  }) =>
      throw UnimplementedError();

  @override
  Future<PaymentModel> syncPaymentStatus(String paymentId) =>
      throw UnimplementedError();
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
  testWidgets(
      'OrderDetailScreen renders simulated shipment tracking card with WS-SIM resi and parcel weight',
      (tester) async {
    const order = OrderModel(
      id: 'ord-e6-1',
      orderNumber: 'WS-20261212-E6UI',
      status: 'SHIPPED',
      subtotal: 500000,
      shippingFee: 24000,
      totalAmount: 524000,
      shippingProvider: 'JNE',
      shippingService: 'REG',
      shippingWeightGrams: 1500,
      shippingEtd: '1-2 Days',
      shipment: OrderShipmentSummaryModel(
        id: 'ship-e6-1',
        provider: 'MOCK',
        courierCode: 'JNE',
        serviceCode: 'REG',
        status: 'SHIPPED',
        trackingNumber: 'WS-SIM-20261212-ABC123',
        isSimulated: true,
        etd: '1-2 Days',
        trackingEvents: <Map<String, dynamic>>[
          <String, dynamic>{
            'status': 'SHIPPED',
            'title': 'Dispatched with Simulated Courier',
            'location': 'Jakarta Selatan Hub (Simulated)',
            'description': 'Parcel handed over to simulated carrier.',
          },
        ],
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          checkoutRepositoryProvider.overrideWithValue(_E6CheckoutRepo(order)),
          paymentRepositoryProvider.overrideWithValue(_E6PaymentRepo()),
          hostedCheckoutLauncherProvider.overrideWithValue(_NoopLauncher()),
        ],
        child: const MaterialApp(
          home: OrderDetailScreen(orderId: 'ord-e6-1'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('SHIPMENT & TRACKING'), findsOneWidget);
    expect(find.text('SIMULATED LOGISTICS'), findsOneWidget);
    expect(find.text('WS-SIM-20261212-ABC123'), findsOneWidget);
    expect(find.textContaining('1500g'), findsOneWidget);
    expect(find.text('Dispatched with Simulated Courier'), findsOneWidget);
  });
}
