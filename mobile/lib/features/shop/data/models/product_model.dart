import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/image_url_resolver.dart';
import 'brand_model.dart';
import 'category_model.dart';
import 'product_image_model.dart';
import 'product_variant_model.dart';

part 'product_model.freezed.dart';
part 'product_model.g.dart';

@freezed
abstract class ProductModel with _$ProductModel {
  const ProductModel._();

  const factory ProductModel({
    required String id,
    required String name,
    required String slug,
    required String description,
    required dynamic price,
    dynamic compareAtPrice,
    @Default('IDR') String currency,
    BrandModel? brand,
    CategoryModel? category,
    required String wardrobeCategory,
    String? subcategory,
    required String primaryColor,
    String? secondaryColor,
    @Default('SOLID') String pattern,
    String? material,
    String? style,
    int? formality,
    @Default(<String>[]) List<String> seasons,
    @Default(<String>[]) List<String> occasions,
    @Default(0.0) double rating,
    @Default(0) int reviewCount,
    @Default('PUBLISHED') String status,
    @Default(<ProductImageModel>[]) List<ProductImageModel> images,
    @Default(<ProductVariantModel>[]) List<ProductVariantModel> variants,
    @Default(false) bool isWishlisted,
    int? compatibilityScore,
    String? compatibilityExplanation,
    String? gapRecommendation,
  }) = _ProductModel;

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);

  double get numericPrice {
    if (price is num) return (price as num).toDouble();
    if (price is String) return double.tryParse(price as String) ?? 0.0;
    return 0.0;
  }

  double? get numericCompareAtPrice {
    if (compareAtPrice == null) return null;
    if (compareAtPrice is num) return (compareAtPrice as num).toDouble();
    if (compareAtPrice is String) return double.tryParse(compareAtPrice as String);
    return null;
  }

  String get formattedPrice {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(numericPrice);
  }

  String? get formattedCompareAtPrice {
    final comp = numericCompareAtPrice;
    if (comp == null || comp <= numericPrice) return null;
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(comp);
  }

  String formatPrice(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: '$currency ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  String get primaryImageUrl {
    final primary = images.where((img) => img.isPrimary).firstOrNull;
    final raw =
        primary?.imageUrl ?? (images.isNotEmpty ? images.first.imageUrl : '');
    if (raw.trim().isEmpty) return '';
    return resolveImageUrl(raw) ?? raw;
  }
}

