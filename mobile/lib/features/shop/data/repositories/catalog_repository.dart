import 'dart:typed_data';

import '../datasources/catalog_remote_data_source.dart';
import '../models/brand_model.dart';
import '../models/category_model.dart';
import '../models/product_compatibility_model.dart';
import '../models/product_list_response_model.dart';
import '../models/product_model.dart';
import '../models/product_review_model.dart';
import '../models/wishlist_item_model.dart';

abstract interface class CatalogRepository {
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
  });

  Future<ProductModel> getProductByIdOrSlug(String idOrSlug);

  Future<ProductCompatibilityModel> getProductCompatibility(String productId);

  Future<List<ProductModel>> getRecommendedProducts({int limit = 8});

  Future<List<CategoryModel>> getCategories();

  Future<List<BrandModel>> getBrands();

  Future<List<WishlistItemModel>> getWishlist();

  Future<bool> toggleWishlist(String productId, bool isCurrentlyWishlisted);

  Future<ProductReviewsSummaryModel> getProductReviews(
    String idOrSlug, {
    String? orderId,
  });

  Future<ProductReviewModel> createProductReview({
    required String idOrSlug,
    required int rating,
    String? orderId,
    String? comment,
    List<String> photoUrls = const <String>[],
  });

  Future<String> uploadReviewPhoto({
    required Uint8List bytes,
    required String filename,
    String mimeType = 'image/jpeg',
  });
}

final class DefaultCatalogRepository implements CatalogRepository {
  DefaultCatalogRepository(this._remote);

  final CatalogRemoteDataSource _remote;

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
  }) {
    return _remote.getProducts(
      category: category,
      brand: brand,
      style: style,
      minPrice: minPrice,
      maxPrice: maxPrice,
      search: search,
      sort: sort,
      page: page,
      limit: limit,
    );
  }

  @override
  Future<ProductModel> getProductByIdOrSlug(String idOrSlug) {
    return _remote.getProductByIdOrSlug(idOrSlug);
  }

  @override
  Future<ProductCompatibilityModel> getProductCompatibility(String productId) {
    return _remote.getProductCompatibility(productId);
  }

  @override
  Future<List<ProductModel>> getRecommendedProducts({int limit = 8}) {
    return _remote.getRecommendedProducts(limit: limit);
  }

  @override
  Future<List<CategoryModel>> getCategories() {
    return _remote.getCategories();
  }

  @override
  Future<List<BrandModel>> getBrands() {
    return _remote.getBrands();
  }

  @override
  Future<List<WishlistItemModel>> getWishlist() {
    return _remote.getWishlist();
  }

  @override
  Future<bool> toggleWishlist(String productId, bool isCurrentlyWishlisted) async {
    if (isCurrentlyWishlisted) {
      await _remote.removeFromWishlist(productId);
      return false;
    } else {
      await _remote.addToWishlist(productId);
      return true;
    }
  }

  @override
  Future<ProductReviewsSummaryModel> getProductReviews(
    String idOrSlug, {
    String? orderId,
  }) {
    return _remote.getProductReviews(idOrSlug, orderId: orderId);
  }

  @override
  Future<ProductReviewModel> createProductReview({
    required String idOrSlug,
    required int rating,
    String? orderId,
    String? comment,
    List<String> photoUrls = const <String>[],
  }) {
    return _remote.createProductReview(
      idOrSlug: idOrSlug,
      rating: rating,
      orderId: orderId,
      comment: comment,
      photoUrls: photoUrls,
    );
  }

  @override
  Future<String> uploadReviewPhoto({
    required Uint8List bytes,
    required String filename,
    String mimeType = 'image/jpeg',
  }) {
    return _remote.uploadReviewPhoto(
      bytes: bytes,
      filename: filename,
      mimeType: mimeType,
    );
  }
}

