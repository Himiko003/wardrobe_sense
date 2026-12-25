import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../models/brand_model.dart';
import '../models/category_model.dart';
import '../models/product_compatibility_model.dart';
import '../models/product_list_response_model.dart';
import '../models/product_model.dart';
import '../models/product_review_model.dart';
import '../models/wishlist_item_model.dart';

abstract interface class CatalogRemoteDataSource {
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

  Future<void> addToWishlist(String productId);

  Future<void> removeFromWishlist(String productId);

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

final class DioCatalogRemoteDataSource implements CatalogRemoteDataSource {
  DioCatalogRemoteDataSource(this._dio);

  final Dio _dio;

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
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (category != null && category.isNotEmpty) {
      queryParams['category'] = category;
    }
    if (brand != null && brand.isNotEmpty) queryParams['brand'] = brand;
    if (style != null && style.isNotEmpty) queryParams['style'] = style;
    if (minPrice != null) queryParams['minPrice'] = minPrice;
    if (maxPrice != null) queryParams['maxPrice'] = maxPrice;
    if (search != null && search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }
    if (sort != null && sort.isNotEmpty) queryParams['sort'] = sort;

    final response = await _dio.get<Map<String, dynamic>>(
      '/catalog/products',
      queryParameters: queryParams,
    );

    return ProductListResponseModel.fromJson(response.data!);
  }

  @override
  Future<ProductModel> getProductByIdOrSlug(String idOrSlug) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/catalog/products/$idOrSlug',
    );
    return ProductModel.fromJson(response.data!);
  }

  @override
  Future<ProductCompatibilityModel> getProductCompatibility(
    String productId,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/catalog/products/$productId/compatibility',
    );
    return ProductCompatibilityModel.fromJson(response.data!);
  }

  @override
  Future<List<ProductModel>> getRecommendedProducts({int limit = 8}) async {
    final response = await _dio.get<List<dynamic>>(
      '/catalog/recommended',
      queryParameters: {'limit': limit},
    );
    final data = response.data ?? <dynamic>[];
    return data
        .map((item) => ProductModel.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    final response = await _dio.get<List<dynamic>>('/catalog/categories');
    final data = response.data ?? <dynamic>[];
    return data
        .map((item) => CategoryModel.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<List<BrandModel>> getBrands() async {
    final response = await _dio.get<List<dynamic>>('/catalog/brands');
    final data = response.data ?? <dynamic>[];
    return data
        .map((item) => BrandModel.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<List<WishlistItemModel>> getWishlist() async {
    final response = await _dio.get<List<dynamic>>('/wishlist');
    final data = response.data ?? <dynamic>[];
    return data
        .map((item) => WishlistItemModel.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<void> addToWishlist(String productId) async {
    await _dio.post<dynamic>(
      '/wishlist/$productId',
      data: <String, dynamic>{},
    );
  }

  @override
  Future<void> removeFromWishlist(String productId) async {
    await _dio.delete<dynamic>(
      '/wishlist/$productId',
      data: <String, dynamic>{},
    );
  }

  @override
  Future<ProductReviewsSummaryModel> getProductReviews(
    String idOrSlug, {
    String? orderId,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/catalog/products/$idOrSlug/reviews',
      queryParameters: <String, dynamic>{
        if (orderId != null && orderId.isNotEmpty) 'orderId': orderId,
      },
    );
    return ProductReviewsSummaryModel.fromJson(response.data!);
  }

  @override
  Future<ProductReviewModel> createProductReview({
    required String idOrSlug,
    required int rating,
    String? orderId,
    String? comment,
    List<String> photoUrls = const <String>[],
  }) async {
    final payload = <String, dynamic>{
      'rating': rating,
      if (orderId != null && orderId.isNotEmpty) 'orderId': orderId,
      if (comment != null && comment.trim().isNotEmpty) 'comment': comment.trim(),
      if (photoUrls.isNotEmpty) 'photoUrls': photoUrls,
    };
    final response = await _dio.post<Map<String, dynamic>>(
      '/catalog/products/$idOrSlug/reviews',
      data: payload,
    );
    final reviewJson = response.data!['review'] as Map<String, dynamic>;
    return ProductReviewModel.fromJson(reviewJson);
  }

  @override
  Future<String> uploadReviewPhoto({
    required Uint8List bytes,
    required String filename,
    String mimeType = 'image/jpeg',
  }) async {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        bytes,
        filename: filename,
        contentType: DioMediaType.parse(mimeType),
      ),
    });
    final response = await _dio.post<Map<String, dynamic>>(
      '/catalog/reviews/upload-photo',
      data: formData,
    );
    return (response.data?['imageUrl'] as String?) ?? '';
  }
}

