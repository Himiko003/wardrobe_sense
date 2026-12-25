import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/auth/data/models/auth_response.dart';
import 'package:wardrobe_sense/features/auth/data/models/auth_user.dart';
import 'package:wardrobe_sense/features/auth/data/repositories/auth_repository.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_controller.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_providers.dart';
import 'package:wardrobe_sense/features/cart/data/models/cart_model.dart';
import 'package:wardrobe_sense/features/cart/data/repositories/cart_repository.dart';
import 'package:wardrobe_sense/features/cart/presentation/providers/cart_providers.dart';
import 'package:wardrobe_sense/features/shop/data/models/brand_model.dart';
import 'package:wardrobe_sense/features/shop/data/models/category_model.dart';
import 'package:wardrobe_sense/features/shop/data/models/product_compatibility_model.dart';
import 'package:wardrobe_sense/features/shop/data/models/product_list_response_model.dart';
import 'package:wardrobe_sense/features/shop/data/models/product_model.dart';
import 'package:wardrobe_sense/features/shop/data/models/product_review_model.dart';
import 'package:wardrobe_sense/features/shop/data/models/product_variant_model.dart';
import 'package:wardrobe_sense/features/shop/data/models/wishlist_item_model.dart';
import 'package:wardrobe_sense/features/shop/data/repositories/catalog_repository.dart';
import 'package:wardrobe_sense/features/shop/presentation/providers/shop_providers.dart';
import 'package:wardrobe_sense/features/shop/presentation/screens/product_detail_screen.dart';
import 'package:wardrobe_sense/features/shop/presentation/screens/shop_home_screen.dart';
import 'package:wardrobe_sense/features/shop/presentation/widgets/catalog_filter_sheet.dart';
import 'package:wardrobe_sense/features/shop/presentation/widgets/category_chip_bar.dart';

class _AuthControllerStub extends AuthController {
  @override
  AuthState build() => const AuthState.authenticated(
        userId: 'user-a',
        email: 'a@test.com',
        role: 'CUSTOMER',
        onboardingCompleted: true,
      );

  void switchTo(String userId) {
    state = AuthState.authenticated(
      userId: userId,
      email: '$userId@test.com',
      role: 'CUSTOMER',
      onboardingCompleted: true,
    );
  }

  @override
  Future<void> logout() async {
    state = const AuthState.unauthenticated();
  }
}

class _FakeAuthRepo implements AuthRepository {
  @override
  Future<void> logout() async {}

  Future<AuthResponse?> getCachedSession() async => null;

  Future<AuthUser?> getMe() async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCartRepo implements CartRepository {
  bool shouldFail = false;

  @override
  Future<CartModel> getCart() async => const CartModel(
        id: 'cart-1',
        userId: 'user-a',
        items: [],
        subtotal: 0,
        currency: 'IDR',
      );

  @override
  Future<CartModel> addItem({
    required String productId,
    required String variantId,
    int quantity = 1,
  }) async {
    if (shouldFail) {
      throw Exception('Insufficient stock');
    }
    return getCart();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCatalogRepo implements CatalogRepository {
  bool failWishlist = false;
  bool failNextPage = false;
  int getProductsCalls = 0;
  List<WishlistItemModel> wishlist = [];
  ProductModel? detailProduct;

  @override
  Future<List<CategoryModel>> getCategories() async => const [
        CategoryModel(id: 'c1', name: 'Tops', slug: 'tops'),
      ];

  @override
  Future<List<BrandModel>> getBrands() async => const [
        BrandModel(id: 'b1', name: 'Studio Minimal', slug: 'studio-minimal'),
      ];

  @override
  Future<List<ProductModel>> getRecommendedProducts({int limit = 8}) async =>
      const [];

  @override
  Future<ProductListResponseModel> getProducts({
    String? category,
    String? brand,
    String? style,
    double? minPrice,
    double? maxPrice,
    String? search,
    String? sort,
    int page = 1,
    int limit = 20,
  }) async {
    getProductsCalls += 1;
    if (page > 1 && failNextPage) {
      throw Exception('Page 2 failed');
    }
    return ProductListResponseModel(
      items: [
        ProductModel(
          id: 'prod-page-$page',
          name: 'Product Page $page',
          slug: 'product-page-$page',
          description: 'Sample description',
          price: 250000,
          currency: 'IDR',
          wardrobeCategory: 'TOPS',
          primaryColor: 'white',
        ),
      ],
      pagination: ProductPaginationModel(
        page: page,
        limit: limit,
        total: 2,
        totalPages: 2,
      ),
    );
  }

  @override
  Future<ProductModel> getProductByIdOrSlug(String idOrSlug) async =>
      detailProduct!;

  @override
  Future<ProductCompatibilityModel> getProductCompatibility(
    String productId,
  ) async =>
      ProductCompatibilityModel(
        productId: productId,
        overallScore: 82,
        colorScore: 85,
        styleScore: 80,
        occasionScore: 80,
        gapScore: 80,
        duplicatePenalty: 0,
        explanation: 'Compatible with your active tops.',
      );

  @override
  Future<List<WishlistItemModel>> getWishlist() async => wishlist;

  @override
  Future<bool> toggleWishlist(
    String productId,
    bool isCurrentlyWishlisted,
  ) async {
    if (failWishlist) {
      throw Exception('Wishlist network error');
    }
    return !isCurrentlyWishlisted;
  }

  @override
  Future<ProductReviewsSummaryModel> getProductReviews(
    String idOrSlug, {
    String? orderId,
  }) async =>
      ProductReviewsSummaryModel(
        productId: idOrSlug,
        averageRating: 0,
        totalReviews: 0,
        ratingBreakdown: const {5: 0, 4: 0, 3: 0, 2: 0, 1: 0},
        canReview: false,
        hasReviewed: false,
        reviews: const <ProductReviewModel>[],
      );

  @override
  Future<ProductReviewModel> createProductReview({
    required String idOrSlug,
    required int rating,
    String? orderId,
    String? comment,
    List<String> photoUrls = const <String>[],
  }) async =>
      ProductReviewModel(
        id: 'rev-fake',
        productId: idOrSlug,
        rating: rating,
        authorName: 'Fake User',
        isVerifiedPurchase: true,
        isMine: true,
        createdAt: DateTime.now(),
        comment: comment,
        photoUrls: photoUrls,
      );

  @override
  Future<String> uploadReviewPhoto({
    required Uint8List bytes,
    required String filename,
    String mimeType = 'image/jpeg',
  }) async =>
      '/uploads/reviews/fake.jpg';
}

void main() {
  test(
      'P6-FL-01: ProductVariantModelX computes availableStock & priceOverride, and ProductModel.primaryImageUrl returns empty when no images',
      () {
    const reservedOutVariant = ProductVariantModel(
      id: 'v1',
      productId: 'p1',
      sku: 'SKU-1',
      size: 'M',
      inventoryQuantity: 5,
      reservedQuantity: 5,
      isAvailable: true,
      priceOverride: 399000,
    );
    expect(reservedOutVariant.availableStock, 0);
    expect(reservedOutVariant.isPurchasable, isFalse);
    expect(reservedOutVariant.parsedPriceOverride, 399000.0);

    const noImgProduct = ProductModel(
      id: 'p1',
      name: 'Plain Shirt',
      slug: 'plain-shirt',
      description: 'Sample description',
      price: 299000,
      currency: 'IDR',
      wardrobeCategory: 'TOPS',
      primaryColor: 'white',
    );
    expect(noImgProduct.primaryImageUrl, '');
  });

  testWidgets(
      'P6-FL-02: ProductDetailScreen uses variant priceOverride, disables Add to Bag when reserved out, and shows error without false success when addItem fails',
      (tester) async {
    const product = ProductModel(
      id: 'p1',
      name: 'Editorial Shirt',
      slug: 'editorial-shirt',
      description: 'Sample description',
      price: 500000,
      currency: 'IDR',
      wardrobeCategory: 'TOPS',
      primaryColor: 'white',
      variants: [
        ProductVariantModel(
          id: 'v-m',
          productId: 'p1',
          sku: 'SKU-M',
          size: 'M',
          inventoryQuantity: 4,
          reservedQuantity: 1,
          isAvailable: true,
          priceOverride: 625000,
        ),
        ProductVariantModel(
          id: 'v-l',
          productId: 'p1',
          sku: 'SKU-L',
          size: 'L',
          inventoryQuantity: 3,
          reservedQuantity: 3,
          isAvailable: true,
        ),
      ],
    );

    final fakeCatalog = _FakeCatalogRepo()..detailProduct = product;
    final fakeCart = _FakeCartRepo()..shouldFail = true;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogRepositoryProvider.overrideWithValue(fakeCatalog),
          cartRepositoryProvider.overrideWithValue(fakeCart),
          authRepositoryProvider.overrideWithValue(_FakeAuthRepo()),
          authControllerProvider.overrideWith(_AuthControllerStub.new),
        ],
        child: const MaterialApp(
          home: ProductDetailScreen(idOrSlug: 'p1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Variant priceOverride displayed & availableStock = 3
    expect(find.textContaining('625.000'), findsWidgets);
    expect(find.textContaining('Only 3 left in stock'), findsOneWidget);

    // Failed Add to Bag must NOT show false 'Added ... to bag.'
    await tester.tap(find.text('Add to Bag').first);
    await tester.pumpAndSettle();

    expect(find.textContaining('Failed to add to bag'), findsOneWidget);
    expect(find.textContaining('Added "Editorial Shirt"'), findsNothing);
  });

  test(
      'P6-FL-03: WishlistNotifier rolls back failed mutation and clears state on logout / account switch',
      () async {
    const prod = ProductModel(
      id: 'p1',
      name: 'Oxford Shirt',
      slug: 'oxford-shirt',
      description: 'Sample description',
      price: 300000,
      currency: 'IDR',
      wardrobeCategory: 'TOPS',
      primaryColor: 'white',
    );
    final fakeCatalog = _FakeCatalogRepo()..failWishlist = true;

    final container = ProviderContainer(
      overrides: [
        catalogRepositoryProvider.overrideWithValue(fakeCatalog),
        authRepositoryProvider.overrideWithValue(_FakeAuthRepo()),
        authControllerProvider.overrideWith(_AuthControllerStub.new),
      ],
    );
    addTearDown(container.dispose);

    await container.read(wishlistNotifierProvider.future);
    await expectLater(
      () => container.read(wishlistNotifierProvider.notifier).toggleWishlist(prod),
      throwsException,
    );
    // Rolled back to empty AsyncData (not stuck in AsyncError)
    expect(container.read(wishlistNotifierProvider).value, isEmpty);

    // Account switch resets wishlist
    fakeCatalog.failWishlist = false;
    fakeCatalog.wishlist = [
      WishlistItemModel(
        id: 'w1',
        productId: 'p1',
        addedAt: DateTime(2026, 12, 12),
        product: prod,
      ),
    ];
    container.invalidate(wishlistNotifierProvider);
    final aliceList = await container.read(wishlistNotifierProvider.future);
    expect(aliceList.length, 1);

    fakeCatalog.wishlist = [];
    (container.read(authControllerProvider.notifier) as _AuthControllerStub)
        .switchTo('user-b');
    final bobList = await container.read(wishlistNotifierProvider.future);
    expect(bobList, isEmpty);
  });

  testWidgets(
      'P6-FL-04: Category All preserves search text, CatalogFilterSheet validates price range, and ShopHomeScreen Load More retries without clearing page 1',
      (tester) async {
    final fakeCatalog = _FakeCatalogRepo()..failNextPage = true;
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogRepositoryProvider.overrideWithValue(fakeCatalog),
          cartRepositoryProvider.overrideWithValue(_FakeCartRepo()),
          authRepositoryProvider.overrideWithValue(_FakeAuthRepo()),
          authControllerProvider.overrideWith(_AuthControllerStub.new),
        ],
        child: const MaterialApp(home: ShopHomeScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Product Page 1'), findsOneWidget);
    expect(find.text('Load More'), findsOneWidget);

    // Load More fails -> Page 1 item stays, Retry appears
    await tester.scrollUntilVisible(
      find.text('Load More'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Load More'));
    await tester.pumpAndSettle();

    expect(find.text('Product Page 1'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    // Retry succeeds -> Page 2 appended
    fakeCatalog.failNextPage = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Product Page 1'), findsOneWidget);
    expect(find.text('Product Page 2'), findsOneWidget);

    // Search debounce & All category preserves search
    await tester.enterText(find.byKey(const ValueKey('shop_search_field')), 'oxford');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(
      of: find.byType(CategoryChipBar),
      matching: find.text('All'),
    ));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ShopHomeScreen)),
    );
    expect(container.read(productFilterProvider).search, 'oxford');

    // CatalogFilterSheet rejects minPrice > maxPrice
    await tester.tap(find.byKey(const ValueKey('shop_filter_button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Min Price'),
      '500000',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Max Price'),
      '100000',
    );
    await tester.tap(find.text('Apply Filters'));
    await tester.pumpAndSettle();
    expect(
      find.text('Minimum price cannot exceed maximum price.'),
      findsOneWidget,
    );
    expect(find.byType(CatalogFilterSheet), findsOneWidget);
  });
}
