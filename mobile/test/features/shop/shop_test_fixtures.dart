import 'dart:typed_data';

import 'package:wardrobe_sense/features/shop/data/models/brand_model.dart';
import 'package:wardrobe_sense/features/shop/data/models/category_model.dart';
import 'package:wardrobe_sense/features/shop/data/models/product_compatibility_model.dart';
import 'package:wardrobe_sense/features/shop/data/models/product_image_model.dart';
import 'package:wardrobe_sense/features/shop/data/models/product_list_response_model.dart';
import 'package:wardrobe_sense/features/shop/data/models/product_model.dart';
import 'package:wardrobe_sense/features/shop/data/models/product_review_model.dart';
import 'package:wardrobe_sense/features/shop/data/models/product_variant_model.dart';
import 'package:wardrobe_sense/features/shop/data/models/wishlist_item_model.dart';
import 'package:wardrobe_sense/features/shop/data/repositories/catalog_repository.dart';

const kTestBrand = BrandModel(
  id: 'brand-1',
  name: 'Studio Minimal',
  slug: 'studio-minimal',
  description: 'Understated luxury staples.',
);

const kTestCategory = CategoryModel(
  id: 'cat-1',
  name: 'Tops',
  slug: 'tops',
  wardrobeCategory: 'TOPS',
  displayOrder: 1,
);

const kTestVariants = [
  ProductVariantModel(
    id: 'var-s',
    productId: 'prod-1',
    sku: 'SM-COS-S',
    size: 'S',
    inventoryQuantity: 5,
    isAvailable: true,
  ),
  ProductVariantModel(
    id: 'var-m',
    productId: 'prod-1',
    sku: 'SM-COS-M',
    size: 'M',
    inventoryQuantity: 2,
    isAvailable: true,
  ),
  ProductVariantModel(
    id: 'var-l',
    productId: 'prod-1',
    sku: 'SM-COS-L',
    size: 'L',
    inventoryQuantity: 0,
    isAvailable: false,
  ),
];

const kTestProduct1 = ProductModel(
  id: 'prod-1',
  name: 'Cream Linen Overshirt',
  slug: 'cream-linen-overshirt',
  description:
      'Cut from premium French flax linen, tailored for a relaxed architectural silhouette.',
  price: 649000,
  compareAtPrice: 799000,
  currency: 'IDR',
  brand: kTestBrand,
  category: kTestCategory,
  wardrobeCategory: 'TOPS',
  subcategory: 'SHIRTS',
  primaryColor: 'CREAM',
  pattern: 'SOLID',
  material: '100% French Linen',
  style: 'MINIMAL',
  formality: 3,
  seasons: ['SPRING', 'SUMMER', 'ALL_YEAR'],
  occasions: ['CASUAL', 'SMART_CASUAL', 'CAMPUS'],
  rating: 4.8,
  reviewCount: 19,
  images: [
    ProductImageModel(
      id: 'img-1',
      productId: 'prod-1',
      imageUrl: 'https://images.unsplash.com/photo-1598033129183-c4f50c736f10',
      isPrimary: true,
      sortOrder: 0,
    ),
  ],
  variants: kTestVariants,
  isWishlisted: false,
  compatibilityScore: 92,
  compatibilityExplanation:
      'Seamlessly pairs with 4 items in your wardrobe, specifically your Relaxed Fit Chinos and Minimal White Sneakers.',
);

const kTestProduct2 = ProductModel(
  id: 'prod-2',
  name: 'Minimal White Leather Sneakers',
  slug: 'minimal-white-leather-sneakers',
  description: 'Italian nappa leather sneakers with vulcanized rubber soles.',
  price: 980000,
  currency: 'IDR',
  brand: kTestBrand,
  wardrobeCategory: 'SHOES',
  primaryColor: 'WHITE',
  pattern: 'SOLID',
  material: 'Italian Nappa Leather',
  style: 'MINIMAL',
  rating: 4.9,
  reviewCount: 32,
  isWishlisted: true,
  compatibilityScore: 96,
  compatibilityExplanation:
      'Resolves your detected smart-casual footwear gap and pairs across 7 owned outfits.',
);

const kTestCompatibility = ProductCompatibilityModel(
  productId: 'prod-1',
  overallScore: 92,
  colorScore: 95,
  styleScore: 90,
  occasionScore: 91,
  gapScore: 85,
  duplicatePenalty: 0,
  pairedItemIds: ['owned-1', 'owned-2'],
  pairedItemCount: 2,
  explanation:
      'Seamlessly pairs with 4 items in your wardrobe, specifically your Relaxed Fit Chinos and Minimal White Sneakers.',
  gapRecommendation: 'Enhances your smart-casual lightweight tops coverage',
  pairedItems: [
    PairedWardrobeItemModel(
      id: 'owned-1',
      name: 'Relaxed Fit Chinos',
      category: 'BOTTOMS',
      primaryColor: 'BEIGE',
      imageUrl: 'https://images.unsplash.com/photo-1473966968600-fa801b869a1a',
    ),
    PairedWardrobeItemModel(
      id: 'owned-2',
      name: 'White Leather Sneakers',
      category: 'SHOES',
      primaryColor: 'WHITE',
    ),
  ],
);

class FakeCatalogRepository implements CatalogRepository {
  FakeCatalogRepository({
    List<ProductModel>? products,
    List<ProductModel>? recommended,
    List<CategoryModel>? categories,
    List<BrandModel>? brands,
    List<WishlistItemModel>? wishlist,
    ProductCompatibilityModel? compatibility,
  })  : _products = products ?? [kTestProduct1, kTestProduct2],
        _recommended = recommended ?? [kTestProduct1],
        _categories = categories ?? [kTestCategory],
        _brands = brands ?? [kTestBrand],
        _wishlist = wishlist ??
            [
              WishlistItemModel(
                id: 'wish-1',
                productId: kTestProduct2.id,
                addedAt: DateTime.parse('2026-10-06T12:00:00Z'),
                product: kTestProduct2,
              ),
            ],
        _compatibility = compatibility ?? kTestCompatibility;

  final List<ProductModel> _products;
  final List<ProductModel> _recommended;
  final List<CategoryModel> _categories;
  final List<BrandModel> _brands;
  List<WishlistItemModel> _wishlist;
  final ProductCompatibilityModel _compatibility;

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
    return ProductListResponseModel(
      items: _products,
      pagination: ProductPaginationModel(
        page: page,
        limit: limit,
        total: _products.length,
        totalPages: 1,
      ),
    );
  }

  @override
  Future<ProductModel> getProductByIdOrSlug(String idOrSlug) async {
    final found = _products.where((p) => p.id == idOrSlug || p.slug == idOrSlug);
    if (found.isNotEmpty) return found.first;
    return kTestProduct1;
  }

  @override
  Future<ProductCompatibilityModel> getProductCompatibility(
      String productId) async {
    return _compatibility;
  }

  @override
  Future<List<ProductModel>> getRecommendedProducts({int limit = 8}) async {
    return _recommended;
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    return _categories;
  }

  @override
  Future<List<BrandModel>> getBrands() async {
    return _brands;
  }

  @override
  Future<List<WishlistItemModel>> getWishlist() async {
    return _wishlist;
  }

  @override
  Future<bool> toggleWishlist(
      String productId, bool isCurrentlyWishlisted) async {
    if (isCurrentlyWishlisted) {
      _wishlist = _wishlist.where((w) => w.productId != productId).toList();
      return false;
    } else {
      final product = _products.firstWhere(
        (p) => p.id == productId,
        orElse: () => kTestProduct1,
      );
      _wishlist = [
        WishlistItemModel(
          id: 'wish-${DateTime.now().millisecondsSinceEpoch}',
          productId: productId,
          addedAt: DateTime.now(),
          product: product,
        ),
        ..._wishlist,
      ];
      return true;
    }
  }

  @override
  Future<ProductReviewsSummaryModel> getProductReviews(
    String idOrSlug, {
    String? orderId,
  }) async {
    return ProductReviewsSummaryModel(
      productId: kTestProduct1.id,
      averageRating: 0,
      totalReviews: 0,
      ratingBreakdown: const {5: 0, 4: 0, 3: 0, 2: 0, 1: 0},
      canReview: false,
      hasReviewed: false,
      reviews: const <ProductReviewModel>[],
    );
  }

  @override
  Future<ProductReviewModel> createProductReview({
    required String idOrSlug,
    required int rating,
    String? orderId,
    String? comment,
    List<String> photoUrls = const <String>[],
  }) async {
    return ProductReviewModel(
      id: 'rev-test',
      productId: kTestProduct1.id,
      rating: rating,
      authorName: 'Test User',
      isVerifiedPurchase: true,
      isMine: true,
      createdAt: DateTime.now(),
      comment: comment,
      photoUrls: photoUrls,
    );
  }

  @override
  Future<String> uploadReviewPhoto({
    required Uint8List bytes,
    required String filename,
    String mimeType = 'image/jpeg',
  }) async {
    return '/uploads/reviews/test.jpg';
  }
}
