// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProductModel _$ProductModelFromJson(
  Map<String, dynamic> json,
) => _ProductModel(
  id: json['id'] as String,
  name: json['name'] as String,
  slug: json['slug'] as String,
  description: json['description'] as String,
  price: json['price'],
  compareAtPrice: json['compareAtPrice'],
  currency: json['currency'] as String? ?? 'IDR',
  brand: json['brand'] == null
      ? null
      : BrandModel.fromJson(json['brand'] as Map<String, dynamic>),
  category: json['category'] == null
      ? null
      : CategoryModel.fromJson(json['category'] as Map<String, dynamic>),
  wardrobeCategory: json['wardrobeCategory'] as String,
  subcategory: json['subcategory'] as String?,
  primaryColor: json['primaryColor'] as String,
  secondaryColor: json['secondaryColor'] as String?,
  pattern: json['pattern'] as String? ?? 'SOLID',
  material: json['material'] as String?,
  style: json['style'] as String?,
  formality: (json['formality'] as num?)?.toInt(),
  seasons:
      (json['seasons'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  occasions:
      (json['occasions'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
  reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
  status: json['status'] as String? ?? 'PUBLISHED',
  images:
      (json['images'] as List<dynamic>?)
          ?.map((e) => ProductImageModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ProductImageModel>[],
  variants:
      (json['variants'] as List<dynamic>?)
          ?.map((e) => ProductVariantModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ProductVariantModel>[],
  isWishlisted: json['isWishlisted'] as bool? ?? false,
  compatibilityScore: (json['compatibilityScore'] as num?)?.toInt(),
  compatibilityExplanation: json['compatibilityExplanation'] as String?,
  gapRecommendation: json['gapRecommendation'] as String?,
);

Map<String, dynamic> _$ProductModelToJson(_ProductModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'slug': instance.slug,
      'description': instance.description,
      'price': instance.price,
      'compareAtPrice': instance.compareAtPrice,
      'currency': instance.currency,
      'brand': instance.brand,
      'category': instance.category,
      'wardrobeCategory': instance.wardrobeCategory,
      'subcategory': instance.subcategory,
      'primaryColor': instance.primaryColor,
      'secondaryColor': instance.secondaryColor,
      'pattern': instance.pattern,
      'material': instance.material,
      'style': instance.style,
      'formality': instance.formality,
      'seasons': instance.seasons,
      'occasions': instance.occasions,
      'rating': instance.rating,
      'reviewCount': instance.reviewCount,
      'status': instance.status,
      'images': instance.images,
      'variants': instance.variants,
      'isWishlisted': instance.isWishlisted,
      'compatibilityScore': instance.compatibilityScore,
      'compatibilityExplanation': instance.compatibilityExplanation,
      'gapRecommendation': instance.gapRecommendation,
    };
