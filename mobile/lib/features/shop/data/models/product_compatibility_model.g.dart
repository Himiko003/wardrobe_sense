// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_compatibility_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PairedWardrobeItemModel _$PairedWardrobeItemModelFromJson(
  Map<String, dynamic> json,
) => _PairedWardrobeItemModel(
  id: json['id'] as String,
  name: json['name'] as String,
  category: json['category'] as String,
  subcategory: json['subcategory'] as String?,
  primaryColor: json['primaryColor'] as String,
  imageUrl: json['imageUrl'] as String?,
);

Map<String, dynamic> _$PairedWardrobeItemModelToJson(
  _PairedWardrobeItemModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'category': instance.category,
  'subcategory': instance.subcategory,
  'primaryColor': instance.primaryColor,
  'imageUrl': instance.imageUrl,
};

_ProductCompatibilityModel _$ProductCompatibilityModelFromJson(
  Map<String, dynamic> json,
) => _ProductCompatibilityModel(
  productId: json['productId'] as String,
  overallScore: (json['overallScore'] as num).toInt(),
  colorScore: (json['colorScore'] as num).toInt(),
  styleScore: (json['styleScore'] as num).toInt(),
  occasionScore: (json['occasionScore'] as num).toInt(),
  gapScore: (json['gapScore'] as num).toInt(),
  duplicatePenalty: (json['duplicatePenalty'] as num?)?.toInt() ?? 0,
  pairedItemIds:
      (json['pairedItemIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  pairedItemCount: (json['pairedItemCount'] as num?)?.toInt() ?? 0,
  explanation: json['explanation'] as String,
  gapRecommendation: json['gapRecommendation'] as String?,
  pairedItems:
      (json['pairedItems'] as List<dynamic>?)
          ?.map(
            (e) => PairedWardrobeItemModel.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <PairedWardrobeItemModel>[],
);

Map<String, dynamic> _$ProductCompatibilityModelToJson(
  _ProductCompatibilityModel instance,
) => <String, dynamic>{
  'productId': instance.productId,
  'overallScore': instance.overallScore,
  'colorScore': instance.colorScore,
  'styleScore': instance.styleScore,
  'occasionScore': instance.occasionScore,
  'gapScore': instance.gapScore,
  'duplicatePenalty': instance.duplicatePenalty,
  'pairedItemIds': instance.pairedItemIds,
  'pairedItemCount': instance.pairedItemCount,
  'explanation': instance.explanation,
  'gapRecommendation': instance.gapRecommendation,
  'pairedItems': instance.pairedItems,
};
