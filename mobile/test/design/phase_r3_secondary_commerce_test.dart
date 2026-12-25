import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/core/localization/widgets/language_selector_button.dart';
import 'package:wardrobe_sense/design/design.dart';
import 'package:wardrobe_sense/features/ai/data/datasources/ai_remote_data_source.dart';
import 'package:wardrobe_sense/features/ai/data/models/clothing_analysis_model.dart';
import 'package:wardrobe_sense/features/ai/data/models/outfit_critique_model.dart';
import 'package:wardrobe_sense/features/ai/data/models/stylist_chat_model.dart';
import 'package:wardrobe_sense/features/ai/data/repositories/ai_repository.dart';
import 'package:wardrobe_sense/features/ai/presentation/providers/ai_providers.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_controller.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_providers.dart';
import 'package:wardrobe_sense/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:wardrobe_sense/features/auth/presentation/screens/login_screen.dart';
import 'package:wardrobe_sense/features/auth/presentation/screens/register_screen.dart';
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
import 'package:wardrobe_sense/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:wardrobe_sense/features/checkout/presentation/screens/checkout_screen.dart';
import 'package:wardrobe_sense/features/checkout/presentation/screens/order_detail_screen.dart';
import 'package:wardrobe_sense/features/checkout/presentation/screens/orders_screen.dart';
import 'package:wardrobe_sense/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:wardrobe_sense/features/payments/data/models/payment_model.dart';
import 'package:wardrobe_sense/features/payments/data/repositories/payment_repository.dart';
import 'package:wardrobe_sense/features/payments/data/services/hosted_checkout_launcher.dart';
import 'package:wardrobe_sense/features/payments/presentation/providers/payment_providers.dart';
import 'package:wardrobe_sense/features/payments/presentation/providers/payment_sync_controller.dart';
import 'package:wardrobe_sense/features/payments/presentation/widgets/payment_dossier_cards.dart';
import 'package:wardrobe_sense/features/payments/presentation/widgets/payment_status_badge.dart';
import 'package:wardrobe_sense/features/profile/presentation/screens/profile_screen.dart';
import 'package:wardrobe_sense/features/stylist/data/datasources/stylist_remote_data_source.dart';
import 'package:wardrobe_sense/features/stylist/data/models/outfit_recommendation_model.dart';
import 'package:wardrobe_sense/features/stylist/data/models/saved_outfit_model.dart';
import 'package:wardrobe_sense/features/stylist/data/models/wardrobe_gap_report_model.dart';
import 'package:wardrobe_sense/features/stylist/presentation/providers/stylist_providers.dart';
import 'package:wardrobe_sense/features/stylist/presentation/screens/saved_outfits_screen.dart';
import 'package:wardrobe_sense/features/stylist/presentation/screens/stylist_chat_screen.dart';
import 'package:wardrobe_sense/features/stylist/presentation/screens/stylist_screen.dart';

class _FakeAuthController extends AuthController {
  @override
  AuthState build() => const AuthState.authenticated(
        userId: 'r3-user-1',
        email: 'alex@wardrobesense.com',
        role: 'CUSTOMER',
        onboardingCompleted: true,
        displayName: 'Alex Morgan',
      );
}

class _FakeUnauthController extends AuthController {
  @override
  AuthState build() => const AuthState.unauthenticated();
}

class _FakeStylistRemoteDataSource implements StylistRemoteDataSource {
  @override
  Future<List<OutfitRecommendationModel>> generateOutfits({
    String? occasion,
    String? style,
    double? temperatureC,
    String? condition,
    String? timeOfDay,
    int? targetFormality,
    String? anchorItemId,
    List<String>? excludeSignatures,
    int limit = 3,
  }) async =>
      const [
        OutfitRecommendationModel(
          signature: 'linen-shirt|pleated-trouser',
          score: 91,
          matchPercentages: MatchPercentagesDto(
            styleMatch: 92,
            colorHarmony: 90,
            occasionMatch: 94,
            weatherMatch: 89,
            personalPreference: 88,
          ),
          explanation: 'Relaxed sage tailoring balanced for warm campus days.',
          items: [
            OutfitItemDto(
              id: 'top-1',
              name: 'Sage Linen Shirt',
              category: 'TOPS',
              primaryColor: 'Sage',
              pattern: 'SOLID',
            ),
            OutfitItemDto(
              id: 'bot-1',
              name: 'Sand Pleated Trousers',
              category: 'BOTTOMS',
              primaryColor: 'Sand',
              pattern: 'SOLID',
            ),
          ],
        ),
      ];

  @override
  Future<List<SavedOutfitModel>> getSavedOutfits({
    bool? isFavorite,
    String? occasion,
    String? style,
    int page = 1,
    int limit = 20,
  }) async =>
      [
        SavedOutfitModel(
          id: 'saved-1',
          name: 'Studio Look',
          signature: 'top-1|bot-1',
          score: 91,
          explanation: 'Clean everyday linen ensemble.',
          createdAt: DateTime(2026, 12, 6),
          updatedAt: DateTime(2026, 12, 6),
          items: const [
            SavedOutfitItemModel(
              id: 'top-1',
              slot: 'TOPS',
              name: 'Sage Linen Shirt',
              category: 'TOPS',
              primaryColor: 'Sage',
              pattern: 'SOLID',
            ),
          ],
        ),
      ];

  @override
  Future<WardrobeGapReportModel> getWardrobeGaps() async =>
      const WardrobeGapReportModel(
        summary: 'Balanced core essentials.',
        totalItems: 2,
        stats: WardrobeGapStatsModel(),
      );

  @override
  Future<SavedOutfitModel> getOutfit(String id) async =>
      throw UnimplementedError();

  @override
  Future<SavedOutfitModel> saveOutfit({
    String? name,
    required String signature,
    double? score,
    Map<String, dynamic>? matchPercentages,
    String? explanation,
    String? occasion,
    String? style,
    required List<Map<String, dynamic>> items,
  }) async =>
      throw UnimplementedError();

  @override
  Future<SavedOutfitModel> updateOutfit(
    String id, {
    String? name,
    bool? isFavorite,
  }) async =>
      throw UnimplementedError();

  @override
  Future<void> deleteOutfit(String id) async {}

  @override
  Future<SavedOutfitModel> recordOutfitWear(
    String id, {
    String? notes,
    String? occasion,
  }) async =>
      throw UnimplementedError();
}

class _FakeAiDataSource implements AiRemoteDataSource {
  @override
  Future<ClothingAnalysisModel> analyzeClothing({
    required String filePath,
    String? filename,
  }) async =>
      throw UnimplementedError();

  @override
  Future<StylistChatResponseModel> chatWithStylist({
    required String message,
    List<StylistMessageModel> history = const [],
  }) async =>
      const StylistChatResponseModel(
        reply: 'Pair the Sage Linen Shirt with light neutral trousers.',
        suggestedItemIds: ['top-1'],
        referencedGaps: [],
      );

  @override
  Future<OutfitCritiqueModel> critiqueOutfit({
    required List<String> itemIds,
    String occasion = 'CASUAL',
    double temperatureC = 25.0,
  }) async =>
      throw UnimplementedError();
}

class _FakeCartRepo implements CartRepository {
  final CartModel cart = const CartModel(
    id: 'cart-r3',
    totalItems: 1,
    subtotal: 529000,
    currency: 'IDR',
    items: [
      CartItemModel(
        id: 'ci-1',
        productId: 'p-1',
        productName: 'Beige Relaxed Wide Chinos',
        productSlug: 'beige-chinos',
        brandName: 'AESTHETIC WORKS',
        categoryName: 'Bottoms',
        variantId: 'v-1',
        sku: 'BW-30',
        size: '30',
        color: 'Warm Beige',
        unitPrice: 529000,
        quantity: 1,
        lineTotal: 529000,
        availableStock: 8,
        isAvailable: true,
      ),
    ],
  );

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
  }) async =>
      cart;

  @override
  Future<CartModel> removeItem(String cartItemId) async =>
      const CartModel(items: []);

  @override
  Future<CartModel> clearCart() async => const CartModel(items: []);

  @override
  Future<Map<String, dynamic>> validateCart() async =>
      const {'isValid': true};
}

class _FakeCheckoutRepo implements CheckoutRepository {
  OrderModel order = OrderModel(
    id: 'ord-r3-1',
    orderNumber: 'WS-20261206-AX94',
    status: 'PAID',
    subtotal: 299000,
    shippingFee: 12000,
    totalAmount: 311000,
    shippingProvider: 'JNE',
    shippingService: 'REG',
    paidAt: DateTime(2026, 12, 6, 15, 15),
    createdAt: DateTime(2026, 12, 6, 15, 15),
    items: const [
      OrderItemModel(
        id: 'oi-1',
        productId: 'p-belt',
        variantId: 'v-belt',
        productName: 'Brown Vegetable-Tanned Leather Belt',
        productSlug: 'leather-belt',
        sku: 'BELT-85',
        size: '85CM',
        color: 'Rich Brown',
        unitPrice: 299000,
        quantity: 1,
        subtotal: 299000,
      ),
    ],
  );

  @override
  Future<List<UserAddressModel>> getAddresses() async => const [
        UserAddressModel(
          id: 'addr-1',
          userId: 'r3-user-1',
          recipientName: 'Alex Morgan',
          phoneNumber: '08123456789',
          streetAddress: 'Jl. Senopati No. 45',
          city: 'Jakarta Selatan',
          province: 'DKI Jakarta',
          postalCode: '12190',
          isDefault: true,
        ),
      ];

  @override
  Future<List<ShippingQuoteModel>> getShippingOptions(String addressId) async =>
      const [
        ShippingQuoteModel(
          courierCode: 'JNE',
          courierName: 'JNE Express',
          serviceCode: 'REG',
          serviceName: 'Reguler Service',
          cost: 12000,
          etd: '1-2 Days',
          description: 'Standard nationwide delivery',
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
        subtotal: 529000,
        shippingFee: 12000,
        shippingOption: ShippingQuoteModel(
          courierCode: 'JNE',
          courierName: 'JNE Express',
          serviceCode: 'REG',
          serviceName: 'Reguler Service',
          cost: 12000,
          etd: '1-2 Days',
          description: 'Standard nationwide delivery',
        ),
        totalAmount: 541000,
      );

  @override
  Future<OrderModel> getOrderById(String orderId) async => order;

  @override
  Future<List<OrderModel>> getOrders() async => [order];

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
  Future<OrderModel> cancelOrder(String orderId) async => order;

  @override
  Future<UserAddressModel> createAddress(Map<String, dynamic> data) async =>
      throw UnimplementedError();

  @override
  Future<UserAddressModel> updateAddress(
    String addressId,
    Map<String, dynamic> data,
  ) async =>
      throw UnimplementedError();

  @override
  Future<void> deleteAddress(String addressId) async {}

  @override
  Future<UserAddressModel> setDefaultAddress(String addressId) async =>
      throw UnimplementedError();
}

class _FakePaymentRepo implements PaymentRepository {
  List<PaymentModel> payments = [
    PaymentModel(
      id: 'pay-1',
      orderId: 'ord-r3-1',
      provider: PaymentProviderType.xendit,
      referenceId: 'WS-PAY-20261206-AE0203E3',
      amount: 311000,
      status: PaymentStatus.paid,
      attemptNumber: 1,
      paymentMethod: 'CARDS',
      expiresAt: DateTime(2026, 12, 6, 16, 15),
      paidAt: DateTime(2026, 12, 6, 15, 15),
      createdAt: DateTime(2026, 12, 6, 15, 14),
      updatedAt: DateTime(2026, 12, 6, 15, 15),
    ),
  ];

  @override
  Future<List<PaymentModel>> listOrderPayments(String orderId) async =>
      payments;

  @override
  Future<PaymentModel> getPaymentById(String paymentId) async => payments.first;

  @override
  Future<PaymentModel> syncPaymentStatus(String paymentId) async =>
      payments.first;

  @override
  Future<PaymentModel> createPaymentForOrder(
    String orderId, {
    PaymentChannelGroup? channelGroup,
    String? idempotencyKey,
  }) async =>
      payments.first;

  @override
  Future<PaymentModel> retryPayment(
    String paymentId, {
    PaymentChannelGroup? channelGroup,
    String? idempotencyKey,
  }) async =>
      payments.first;
}

class _NoopLauncher implements HostedCheckoutLauncher {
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

Future<void> _pumpViewport(
  WidgetTester tester, {
  required Size size,
  required double textScale,
  required Widget child,
  List<dynamic> overrides = const [],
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
        theme: ThemeData.light(),
        debugShowCheckedModeBanner: false,
        builder: (context, widget) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: widget ?? const SizedBox.shrink(),
        ),
        home: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Phase R3 — Auth & Onboarding Anti-Slop & Responsive Layout', () {
    testWidgets(
      'Login, Register & ForgotPassword remove ISSUE 01/sparkle/dispatch clutter across 320px (1.25x) and 1280px',
      (tester) async {
        for (final size in [const Size(320, 640), const Size(1280, 800)]) {
          final scale = size.width == 320 ? 1.25 : 1.0;
          await _pumpViewport(
            tester,
            size: size,
            textScale: scale,
            overrides: [
              authControllerProvider.overrideWith(_FakeUnauthController.new),
            ],
            child: const LoginScreen(),
          );
          expect(find.text('WARDROBE SENSE // ISSUE 01'), findsNothing);
          expect(find.text('ACCOUNT VERIFICATION'), findsNothing);
          expect(find.byIcon(Icons.auto_awesome), findsNothing);
          expect(tester.takeException(), isNull);

          await _pumpViewport(
            tester,
            size: size,
            textScale: scale,
            overrides: [
              authControllerProvider.overrideWith(_FakeUnauthController.new),
            ],
            child: const RegisterScreen(),
          );
          expect(find.text('ATELIER REGISTRATION'), findsNothing);
          expect(find.text('NEW CURATOR PASS'), findsNothing);
          expect(find.byIcon(Icons.auto_awesome), findsNothing);
          expect(tester.takeException(), isNull);

          await _pumpViewport(
            tester,
            size: size,
            textScale: scale,
            child: const ForgotPasswordScreen(),
          );
          expect(find.text('CREDENTIAL DISPATCH'), findsNothing);
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'Onboarding removes Aurora/ChromeOrb/PHILOSOPHY // 01 slop while preserving stepper at 320px & 1280px',
      (tester) async {
        await _pumpViewport(
          tester,
          size: const Size(320, 640),
          textScale: 1.25,
          overrides: [
            authControllerProvider.overrideWith(_FakeAuthController.new),
          ],
          child: const OnboardingScreen(),
        );
        expect(find.byType(AuroraBackground), findsNothing);
        expect(find.byType(ChromeOrb), findsNothing);
        expect(find.byType(ExplodedStack), findsNothing);
        expect(find.text('PHILOSOPHY // 01'), findsNothing);
        expect(find.text('PHASE 01 / 05'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await _pumpViewport(
          tester,
          size: const Size(1280, 800),
          textScale: 1.0,
          overrides: [
            authControllerProvider.overrideWith(_FakeAuthController.new),
          ],
          child: const OnboardingScreen(),
        );
        expect(find.text('CONTINUE'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Phase R3 — AI Stylist & Profile Editorial Clarity', () {
    testWidgets(
      'StylistScreen clarifies STYLE TARGET with All Styles, removes ACTIVE badge & sparkles across desktop/mobile',
      (tester) async {
        final fakeStylist = _FakeStylistRemoteDataSource();
        for (final size in [const Size(320, 640), const Size(1280, 800)]) {
          await _pumpViewport(
            tester,
            size: size,
            textScale: size.width == 320 ? 1.25 : 1.0,
            overrides: [
              stylistRemoteDataSourceProvider.overrideWithValue(fakeStylist),
            ],
            child: const StylistScreen(),
          );
          expect(find.text('STYLE TARGET'), findsOneWidget);
          expect(find.text('All Styles'), findsOneWidget);
          expect(find.text('ACTIVE'), findsNothing);
          expect(find.byIcon(Icons.auto_awesome), findsNothing);
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'StylistChatScreen & SavedOutfitsScreen remove sparkles and render cleanly across desktop/mobile',
      (tester) async {
        final fakeAi = _FakeAiDataSource();
        final fakeStylist = _FakeStylistRemoteDataSource();

        await _pumpViewport(
          tester,
          size: const Size(1280, 800),
          textScale: 1.0,
          overrides: [
            aiRepositoryProvider.overrideWithValue(DefaultAiRepository(fakeAi)),
          ],
          child: const StylistChatScreen(),
        );
        expect(find.byIcon(Icons.auto_awesome), findsNothing);
        expect(find.text('WS'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await _pumpViewport(
          tester,
          size: const Size(1280, 800),
          textScale: 1.0,
          overrides: [
            stylistRemoteDataSourceProvider.overrideWithValue(fakeStylist),
          ],
          child: const SavedOutfitsScreen(),
        );
        expect(find.text('Studio Look'), findsOneWidget);
        expect(find.byTooltip('Favorite look'), findsOneWidget);
        expect(find.byTooltip('Delete saved look'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ProfileScreen separates Developer system settings and removes globe emoji across mobile & desktop',
      (tester) async {
        for (final size in [const Size(320, 640), const Size(1280, 800)]) {
          await _pumpViewport(
            tester,
            size: size,
            textScale: size.width == 320 ? 1.25 : 1.0,
            overrides: [
              authControllerProvider.overrideWith(_FakeAuthController.new),
            ],
            child: const ProfileScreen(),
          );
          expect(find.text('Alex Morgan'), findsOneWidget);
          expect(find.byType(LanguageSelectorButton), findsOneWidget);
          expect(find.text('🌐'), findsNothing);
          expect(find.textContaining('DEVELOPER'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );
  });

  group('Phase R3 — Commerce & Payment Deduplication', () {
    testWidgets(
      'CartScreen & CheckoutScreen remove ISSUE 01 chrome and render 2-column desktop cleanly',
      (tester) async {
        final cartRepo = _FakeCartRepo();
        final checkoutRepo = _FakeCheckoutRepo();

        for (final size in [const Size(320, 640), const Size(1280, 800)]) {
          final scale = size.width == 320 ? 1.25 : 1.0;

          await _pumpViewport(
            tester,
            size: size,
            textScale: scale,
            overrides: [
              cartRepositoryProvider.overrideWithValue(cartRepo),
              authControllerProvider.overrideWith(_FakeAuthController.new),
            ],
            child: const CartScreen(),
          );
          expect(find.text('INVOICE PREVIEW // ISSUE 01'), findsNothing);
          expect(find.text('PROCEED TO CHECKOUT'), findsOneWidget);
          expect(tester.takeException(), isNull);

          await _pumpViewport(
            tester,
            size: size,
            textScale: scale,
            overrides: [
              cartRepositoryProvider.overrideWithValue(cartRepo),
              checkoutRepositoryProvider.overrideWithValue(checkoutRepo),
              authControllerProvider.overrideWith(_FakeAuthController.new),
            ],
            child: const CheckoutScreen(),
          );
          expect(find.text('INVOICE BREAKDOWN // ISSUE 01'), findsNothing);
          expect(find.text('01'), findsNothing);
          expect(find.text('INSTANT'), findsNothing);
          expect(find.text('PLACE ORDER'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'OrderDetailScreen deduplicates PAID badge when order and payment agree, and OrdersScreen renders cleanly',
      (tester) async {
        final checkoutRepo = _FakeCheckoutRepo();
        final paymentRepo = _FakePaymentRepo();

        await _pumpViewport(
          tester,
          size: const Size(1280, 800),
          textScale: 1.0,
          overrides: [
            checkoutRepositoryProvider.overrideWithValue(checkoutRepo),
            paymentRepositoryProvider.overrideWithValue(paymentRepo),
            hostedCheckoutLauncherProvider.overrideWithValue(_NoopLauncher()),
            paymentPollingConfigProvider.overrideWithValue(
              const PaymentPollingConfig(
                backoffDelays: [Duration(minutes: 10)],
              ),
            ),
          ],
          child: const OrderDetailScreen(orderId: 'ord-r3-1'),
        );
        expect(find.text('PURCHASED ARCHIVES (1)'), findsNothing);
        expect(find.text('ORDER ITEMS (1)'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(PaymentSessionSummaryCard),
            matching: find.byType(PaymentStatusBadge),
          ),
          findsNothing,
        );
        expect(find.byType(PaymentStatusBadge), findsNWidgets(2)); // 1 in Timeline + 1 in Attempt #1 log
        expect(tester.takeException(), isNull);

        await _pumpViewport(
          tester,
          size: const Size(1280, 800),
          textScale: 1.0,
          overrides: [
            checkoutRepositoryProvider.overrideWithValue(checkoutRepo),
          ],
          child: const OrdersScreen(),
        );
        expect(find.text('ORDER ARCHIVE'), findsNothing);
        expect(find.text('MY ORDERS'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
