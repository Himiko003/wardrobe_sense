import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_controller.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_providers.dart';
import 'package:wardrobe_sense/features/checkout/data/models/order_model.dart';
import 'package:wardrobe_sense/features/payments/presentation/widgets/payment_dossier_cards.dart';
import 'package:wardrobe_sense/features/shop/data/models/product_review_model.dart';
import 'package:wardrobe_sense/features/shop/presentation/providers/shop_providers.dart';
import 'package:wardrobe_sense/features/shop/presentation/widgets/product_reviews_section.dart';

import 'shop_test_fixtures.dart';

class _GuestAuth extends AuthController {
  @override
  AuthState build() => const AuthState.unauthenticated();
}

class _MemberAuth extends AuthController {
  @override
  AuthState build() => const AuthState.authenticated(
        userId: 'user-1',
        email: 'user1@mailinator.com',
        role: 'CUSTOMER',
        onboardingCompleted: true,
      );
}

class _ReviewRepo extends FakeCatalogRepository {
  _ReviewRepo({required this.summary});

  final ProductReviewsSummaryModel summary;
  int? submittedRating;
  String? submittedOrderId;
  String? submittedComment;
  List<String>? submittedPhotos;

  @override
  Future<ProductReviewsSummaryModel> getProductReviews(
    String idOrSlug, {
    String? orderId,
  }) async =>
      summary;

  @override
  Future<ProductReviewModel> createProductReview({
    required String idOrSlug,
    required int rating,
    String? orderId,
    String? comment,
    List<String> photoUrls = const <String>[],
  }) async {
    submittedRating = rating;
    submittedOrderId = orderId;
    submittedComment = comment;
    submittedPhotos = photoUrls;
    return ProductReviewModel(
      id: 'rev-new',
      productId: idOrSlug,
      rating: rating,
      authorName: 'User One',
      isVerifiedPurchase: true,
      isMine: true,
      createdAt: DateTime.now(),
      comment: comment,
      photoUrls: photoUrls,
    );
  }
}

void main() {
  group('ProductReviewsSection', () {
    testWidgets('shows rating summary and reviews on ProductDetail',
        (tester) async {
      final repo = _ReviewRepo(
        summary: ProductReviewsSummaryModel(
          productId: kTestProduct1.id,
          averageRating: 4.5,
          totalReviews: 2,
          ratingBreakdown: const {5: 1, 4: 1, 3: 0, 2: 0, 1: 0},
          canReview: false,
          hasReviewed: false,
          reviews: [
            ProductReviewModel(
              id: 'r1',
              productId: kTestProduct1.id,
              rating: 5,
              authorName: 'Sora',
              isVerifiedPurchase: true,
              isMine: false,
              createdAt: DateTime(2026, 12, 24),
              comment: 'Linen quality is great!',
              variantLabel: 'Size M',
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_GuestAuth.new),
            catalogRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ProductReviewsSection(product: kTestProduct1),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('4.5'), findsOneWidget);
      expect(find.text('2 reviews'), findsOneWidget);
      expect(find.text('Sora'), findsOneWidget);
      expect(find.text('Verified Purchase'), findsOneWidget);
      expect(find.text('Linen quality is great!'), findsOneWidget);
    });

    testWidgets(
        'OrderItemsSummaryCard shows Write Review only when DELIVERED and submits star + optional comment',
        (tester) async {
      final repo = _ReviewRepo(
        summary: ProductReviewsSummaryModel(
          productId: kTestProduct1.id,
          averageRating: 0,
          totalReviews: 0,
          ratingBreakdown: const {5: 0, 4: 0, 3: 0, 2: 0, 1: 0},
          canReview: true,
          hasReviewed: false,
          reviews: const <ProductReviewModel>[],
        ),
      );

      final deliveredOrder = OrderModel(
        id: 'ord-1',
        orderNumber: 'WS-ORD-001',
        status: 'DELIVERED',
        currency: 'IDR',
        subtotal: 649000,
        shippingFee: 20000,
        totalAmount: 669000,
        shippingProvider: 'MOCK',
        shippingService: 'REG',
        items: [
          OrderItemModel(
            id: 'oi-1',
            productId: kTestProduct1.id,
            variantId: 'var-m',
            productName: kTestProduct1.name,
            productSlug: kTestProduct1.slug,
            sku: 'SKU-M',
            size: 'M',
            quantity: 1,
            unitPrice: 649000,
            subtotal: 649000,
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_MemberAuth.new),
            catalogRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: OrderItemsSummaryCard(
                  order: deliveredOrder,
                  enableReviewActions: true,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Write Review'));
      await tester.pumpAndSettle();

      expect(find.text('YOUR RATING'), findsOneWidget);
      expect(find.text('COMMENT (OPTIONAL)'), findsOneWidget);
      expect(find.text('PHOTOS (OPTIONAL, UP TO 5)'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Super comfy fit');
      await tester.tap(find.text('Submit Review'));
      await tester.pumpAndSettle();

      expect(repo.submittedRating, 5);
      expect(repo.submittedOrderId, 'ord-1');
      expect(repo.submittedComment, 'Super comfy fit');
      expect(repo.submittedPhotos, isEmpty);
    });
  });
}
