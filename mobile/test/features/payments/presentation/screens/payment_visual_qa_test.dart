import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/app/theme/app_theme.dart';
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
import 'package:wardrobe_sense/features/checkout/presentation/screens/order_detail_screen.dart';
import 'package:wardrobe_sense/features/checkout/presentation/screens/orders_screen.dart';
import 'package:wardrobe_sense/features/payments/data/models/payment_model.dart';
import 'package:wardrobe_sense/features/payments/data/repositories/payment_repository.dart';
import 'package:wardrobe_sense/features/payments/data/services/hosted_checkout_launcher.dart';
import 'package:wardrobe_sense/features/payments/presentation/providers/payment_providers.dart';
import 'package:wardrobe_sense/features/payments/presentation/providers/payment_sync_controller.dart';
import 'package:wardrobe_sense/features/payments/presentation/screens/payment_status_screen.dart';

class _QaAuthController extends AuthController {
  @override
  AuthState build() => const AuthState.authenticated(
        userId: 'u-qa',
        email: 'qa@example.com',
        role: 'CUSTOMER',
        onboardingCompleted: true,
      );
}

class _QaCartRepo implements CartRepository {
  final CartModel cart = const CartModel(
    id: 'cart-qa',
    userId: 'u-qa',
    items: <CartItemModel>[
      CartItemModel(
        id: 'ci-1',
        variantId: 'var-1',
        productId: 'prod-1',
        productName: 'Botanical Sage Tailored Blazer',
        productSlug: 'botanical-sage-blazer',
        brandName: 'ATELIER SORA',
        categoryName: 'Outerwear',
        sku: 'WS-BLZ-M',
        size: 'M',
        color: 'Sage Green',
        unitPrice: 1250000,
        quantity: 1,
        lineTotal: 1250000,
        availableStock: 12,
      ),
    ],
    totalItems: 1,
    subtotal: 1250000,
  );

  @override
  Future<CartModel> addItem({
    required String productId,
    required String variantId,
    required int quantity,
  }) async =>
      cart;

  @override
  Future<CartModel> clearCart() async => cart;

  @override
  Future<CartModel> getCart() async => cart;

  @override
  Future<CartModel> removeItem(String cartItemId) async => cart;

  @override
  Future<CartModel> updateItem({
    required String cartItemId,
    required int quantity,
  }) async =>
      cart;

  @override
  Future<Map<String, dynamic>> validateCart() async =>
      const <String, dynamic>{'valid': true};
}

class _QaCheckoutRepo implements CheckoutRepository {
  OrderModel order = OrderModel(
    id: 'ord-qa-1',
    orderNumber: 'WS-20261206-QA01',
    status: 'PENDING_PAYMENT',
    subtotal: 1250000,
    shippingFee: 18000,
    totalAmount: 1268000,
    shippingProvider: 'JNE',
    shippingService: 'REG',
    paymentExpiresAt: DateTime.now().toUtc().add(const Duration(hours: 23)),
    createdAt: DateTime.now().toUtc(),
    shippingAddress: const <String, dynamic>{
      'recipientName': 'Alex Morgan',
      'phoneNumber': '+62 812-3456-7890',
      'streetAddress': 'Jl. Kemang Raya No. 42, Bangka',
      'city': 'Jakarta Selatan',
      'province': 'DKI Jakarta',
      'postalCode': '12730',
    },
    items: const <OrderItemModel>[
      OrderItemModel(
        id: 'oi-1',
        productId: 'prod-1',
        variantId: 'var-1',
        productName: 'Botanical Sage Tailored Blazer',
        productSlug: 'botanical-sage-blazer',
        sku: 'WS-BLZ-M',
        size: 'M',
        color: 'Sage Green',
        unitPrice: 1250000,
        quantity: 1,
        subtotal: 1250000,
      ),
    ],
  );

  @override
  Future<List<UserAddressModel>> getAddresses() async => const <UserAddressModel>[
        UserAddressModel(
          id: 'addr-1',
          userId: 'u-qa',
          recipientName: 'Alex Morgan',
          phoneNumber: '+62 812-3456-7890',
          streetAddress: 'Jl. Kemang Raya No. 42, Bangka',
          city: 'Jakarta Selatan',
          province: 'DKI Jakarta',
          postalCode: '12730',
          isDefault: true,
        ),
      ];

  @override
  Future<List<ShippingQuoteModel>> getShippingOptions(String addressId) async =>
      const <ShippingQuoteModel>[
        ShippingQuoteModel(
          courierCode: 'JNE',
          courierName: 'JNE Express',
          serviceCode: 'REG',
          serviceName: 'Reguler',
          cost: 18000,
          etd: '1-2 Days',
          description: 'Insured boutique dispatch',
        ),
      ];

  @override
  Future<CheckoutQuoteModel> getQuote({
    required String addressId,
    required String courierCode,
    required String serviceCode,
    String? voucherCode,
  }) async =>
      const CheckoutQuoteModel(
        subtotal: 1250000,
        shippingFee: 18000,
        shippingOption: ShippingQuoteModel(
          courierCode: 'JNE',
          courierName: 'JNE Express',
          serviceCode: 'REG',
          serviceName: 'Reguler',
          cost: 18000,
          etd: '1-2 Days',
          description: 'Insured boutique dispatch',
        ),
        totalAmount: 1268000,
      );

  @override
  Future<OrderModel> createOrder({
    required String addressId,
    required String courierCode,
    required String serviceCode,
    String? quoteId,
    String? notes,
    String? voucherCode,
  }) async =>
      order;

  @override
  Future<List<OrderModel>> getOrders() async => <OrderModel>[
        order,
        OrderModel(
          id: 'ord-qa-2',
          orderNumber: 'WS-20261205-QA02',
          status: 'PAID',
          subtotal: 780000,
          shippingFee: 15000,
          totalAmount: 795000,
          shippingProvider: 'SICEPAT',
          shippingService: 'BEST',
          firstItemName: 'Oatmeal Pleated Trousers',
          itemsCount: 1,
          createdAt: DateTime.now().toUtc().subtract(const Duration(days: 1)),
        ),
      ];

  @override
  Future<OrderModel> getOrderById(String orderId) async => order;

  @override
  Future<OrderModel> cancelOrder(String orderId) async =>
      order.copyWith(status: 'CANCELLED');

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
  Future<UserAddressModel> setDefaultAddress(String addressId) =>
      throw UnimplementedError();
}

class _QaPaymentRepo implements PaymentRepository {
  List<PaymentModel> payments = <PaymentModel>[];

  PaymentModel makePayment(
    PaymentStatus status, {
    String? failureReason,
    bool requiresReconciliation = false,
  }) {
    final now = DateTime.now().toUtc();
    return PaymentModel(
      id: 'pay-qa-1',
      orderId: 'ord-qa-1',
      orderNumber: 'WS-20261206-QA01',
      provider: PaymentProviderType.xendit,
      referenceId: 'WS-PAY-20261206-QA01',
      providerSessionId: 'ps-qa-staging-1',
      amount: 1268000,
      status: status,
      attemptNumber: 1,
      hostedUrl: 'https://checkout-staging.xendit.co/sessions/ps-qa-staging-1',
      channelGroup: PaymentChannelGroup.qris,
      paymentMethod: status == PaymentStatus.paid ? 'QRIS' : null,
      expiresAt: now.add(const Duration(minutes: 58)),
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

class _QaLauncher implements HostedCheckoutLauncher {
  @override
  Future<HostedCheckoutLaunchResult> launch(
    String hostedUrl, {
    bool openMockUrlInBrowser = false,
  }) async =>
      HostedCheckoutLaunchResult(
        outcome: HostedCheckoutLaunchOutcome.launched,
        uri: Uri.parse(hostedUrl),
      );
}

void main() {
  const bool saveScreenshots = bool.fromEnvironment('CAPTURE_QA_SCREENSHOTS');
  final boundaryKey = GlobalKey();

  Future<void> captureIfEnabled(
    WidgetTester tester,
    String fileName,
  ) async {
    if (!saveScreenshots) return;
    await tester.runAsync(() async {
      final boundary =
          boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final bytes = byteData!.buffer.asUint8List();
      final outDir = Directory('../docs/screenshots/phase_d');
      if (!outDir.existsSync()) {
        outDir.createSync(recursive: true);
      }
      final outFile = File('${outDir.path}/$fileName');
      await outFile.writeAsBytes(bytes);
    });
  }

  Future<void> pumpViewport(
    WidgetTester tester, {
    required Size size,
    required double textScale,
    required Widget child,
    required List<dynamic> overrides,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: overrides.cast(),
        child: MaterialApp(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          builder: (context, widget) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
            ),
            child: RepaintBoundary(
              key: boundaryKey,
              child: widget ?? const SizedBox.shrink(),
            ),
          ),
          home: child,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('Phase D Responsive Visual QA', () {
    late _QaCartRepo cartRepo;
    late _QaCheckoutRepo checkoutRepo;
    late _QaPaymentRepo paymentRepo;
    late _QaLauncher launcher;

    setUp(() {
      cartRepo = _QaCartRepo();
      checkoutRepo = _QaCheckoutRepo();
      paymentRepo = _QaPaymentRepo();
      launcher = _QaLauncher();
    });

    List<dynamic> baseOverrides() => [
          cartRepositoryProvider.overrideWithValue(cartRepo),
          checkoutRepositoryProvider.overrideWithValue(checkoutRepo),
          paymentRepositoryProvider.overrideWithValue(paymentRepo),
          authControllerProvider.overrideWith(_QaAuthController.new),
          hostedCheckoutLauncherProvider.overrideWithValue(launcher),
          paymentPollingConfigProvider.overrideWithValue(
            const PaymentPollingConfig(
              backoffDelays: <Duration>[Duration(minutes: 10)],
            ),
          ),
        ];

    testWidgets('CheckoutScreen renders cleanly across 390x844 and narrow 320x640 with 1.25x text',
        (tester) async {
      await pumpViewport(
        tester,
        size: const Size(390, 844),
        textScale: 1.0,
        overrides: baseOverrides(),
        child: const CheckoutScreen(),
      );
      await captureIfEnabled(tester, '01_checkout_channel_selection.png');

      await pumpViewport(
        tester,
        size: const Size(320, 640),
        textScale: 1.25,
        overrides: baseOverrides(),
        child: const CheckoutScreen(),
      );
      expect(find.text('PLACE ORDER'), findsOneWidget);
    });

    testWidgets('PaymentStatusScreen renders all lifecycle states cleanly and captures screenshots',
        (tester) async {
      // 1. Awaiting Initiation (Payment Summary + Pay Now)
      await pumpViewport(
        tester,
        size: const Size(390, 844),
        textScale: 1.0,
        overrides: baseOverrides(),
        child: PaymentStatusScreen(
          orderId: 'ord-qa-1',
          initialOrder: checkoutRepo.order,
        ),
      );
      await captureIfEnabled(tester, '02_payment_summary_pay_now.png');

      // 2. Pending Hosted Checkout
      paymentRepo.payments = <PaymentModel>[
        paymentRepo.makePayment(PaymentStatus.pending),
      ];
      await pumpViewport(
        tester,
        size: const Size(390, 844),
        textScale: 1.0,
        overrides: baseOverrides(),
        child: const PaymentStatusScreen(orderId: 'ord-qa-1'),
      );
      await captureIfEnabled(tester, '03_payment_pending_sync.png');

      // 3. Payment Failed (+ Retry Payment)
      paymentRepo.payments = <PaymentModel>[
        paymentRepo.makePayment(
          PaymentStatus.failed,
          failureReason: 'Issuer declined authorization',
        ),
      ];
      await pumpViewport(
        tester,
        size: const Size(390, 844),
        textScale: 1.0,
        overrides: baseOverrides(),
        child: const PaymentStatusScreen(orderId: 'ord-qa-1'),
      );
      await captureIfEnabled(tester, '04_payment_failed_retry.png');

      // 4. Paid Confirmed
      checkoutRepo.order = checkoutRepo.order.copyWith(status: 'PAID');
      paymentRepo.payments = <PaymentModel>[
        paymentRepo.makePayment(PaymentStatus.paid),
      ];
      await pumpViewport(
        tester,
        size: const Size(390, 844),
        textScale: 1.0,
        overrides: baseOverrides(),
        child: const PaymentStatusScreen(orderId: 'ord-qa-1'),
      );
      await captureIfEnabled(tester, '05_payment_confirmed_paid.png');

      // 5. Reconciliation Alert on narrow 320x640 + 1.25x scale
      paymentRepo.payments = <PaymentModel>[
        paymentRepo.makePayment(
          PaymentStatus.paid,
          requiresReconciliation: true,
        ),
      ];
      await pumpViewport(
        tester,
        size: const Size(320, 640),
        textScale: 1.25,
        overrides: baseOverrides(),
        child: const PaymentStatusScreen(orderId: 'ord-qa-1'),
      );
      expect(find.text('RECONCILIATION REQUIRED'), findsOneWidget);
    });

    testWidgets('OrdersScreen & OrderDetailScreen render cleanly without overflow',
        (tester) async {
      await pumpViewport(
        tester,
        size: const Size(390, 844),
        textScale: 1.0,
        overrides: baseOverrides(),
        child: const OrdersScreen(),
      );
      await captureIfEnabled(tester, '06_orders_archive.png');

      paymentRepo.payments = <PaymentModel>[
        paymentRepo.makePayment(PaymentStatus.pending),
      ];
      await pumpViewport(
        tester,
        size: const Size(390, 844),
        textScale: 1.0,
        overrides: baseOverrides(),
        child: const OrderDetailScreen(orderId: 'ord-qa-1'),
      );
      await captureIfEnabled(tester, '07_order_detail_dossier.png');
    });
  });
}
