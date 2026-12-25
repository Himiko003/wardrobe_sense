class ProductReviewModel {
  const ProductReviewModel({
    required this.id,
    required this.productId,
    required this.rating,
    required this.authorName,
    required this.isVerifiedPurchase,
    required this.isMine,
    required this.createdAt,
    this.comment,
    this.photoUrls = const <String>[],
    this.variantLabel,
  });

  final String id;
  final String productId;
  final int rating;
  final String authorName;
  final bool isVerifiedPurchase;
  final bool isMine;
  final DateTime createdAt;
  final String? comment;
  final List<String> photoUrls;
  final String? variantLabel;

  factory ProductReviewModel.fromJson(Map<String, dynamic> json) {
    final rawPhotos = json['photoUrls'];
    final photos = rawPhotos is List
        ? rawPhotos.whereType<String>().toList(growable: false)
        : const <String>[];

    return ProductReviewModel(
      id: (json['id'] as String?) ?? '',
      productId: (json['productId'] as String?) ?? '',
      rating: (json['rating'] as num?)?.toInt() ?? 5,
      authorName: (json['authorName'] as String?) ?? 'Wardrobe Member',
      isVerifiedPurchase: (json['isVerifiedPurchase'] as bool?) ?? false,
      isMine: (json['isMine'] as bool?) ?? false,
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
      comment: json['comment'] as String?,
      photoUrls: photos,
      variantLabel: json['variantLabel'] as String?,
    );
  }
}

class ProductReviewsSummaryModel {
  const ProductReviewsSummaryModel({
    required this.productId,
    required this.averageRating,
    required this.totalReviews,
    required this.ratingBreakdown,
    required this.canReview,
    required this.hasReviewed,
    required this.reviews,
    this.myReview,
  });

  final String productId;
  final double averageRating;
  final int totalReviews;
  final Map<int, int> ratingBreakdown;
  final bool canReview;
  final bool hasReviewed;
  final ProductReviewModel? myReview;
  final List<ProductReviewModel> reviews;

  factory ProductReviewsSummaryModel.fromJson(Map<String, dynamic> json) {
    final rawBreakdown = json['ratingBreakdown'];
    final breakdown = <int, int>{5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    if (rawBreakdown is Map) {
      for (final star in const [5, 4, 3, 2, 1]) {
        final v = rawBreakdown['$star'] ?? rawBreakdown[star];
        if (v is num) {
          breakdown[star] = v.toInt();
        }
      }
    }

    final rawReviews = json['reviews'];
    final reviews = rawReviews is List
        ? rawReviews
            .whereType<Map<String, dynamic>>()
            .map(ProductReviewModel.fromJson)
            .toList(growable: false)
        : const <ProductReviewModel>[];

    final rawMine = json['myReview'];
    return ProductReviewsSummaryModel(
      productId: (json['productId'] as String?) ?? '',
      averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0,
      totalReviews: (json['totalReviews'] as num?)?.toInt() ?? 0,
      ratingBreakdown: breakdown,
      canReview: (json['canReview'] as bool?) ?? false,
      hasReviewed: (json['hasReviewed'] as bool?) ?? false,
      myReview: rawMine is Map<String, dynamic>
          ? ProductReviewModel.fromJson(rawMine)
          : null,
      reviews: reviews,
    );
  }
}
