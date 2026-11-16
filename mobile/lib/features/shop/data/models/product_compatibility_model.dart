import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_compatibility_model.freezed.dart';
part 'product_compatibility_model.g.dart';

@freezed
abstract class PairedWardrobeItemModel with _$PairedWardrobeItemModel {
  const factory PairedWardrobeItemModel({
    required String id,
    required String name,
    required String category,
    String? subcategory,
    required String primaryColor,
    String? imageUrl,
  }) = _PairedWardrobeItemModel;

  factory PairedWardrobeItemModel.fromJson(Map<String, dynamic> json) =>
      _$PairedWardrobeItemModelFromJson(json);
}

@freezed
abstract class ProductCompatibilityModel with _$ProductCompatibilityModel {
  const factory ProductCompatibilityModel({
    required String productId,
    required int overallScore,
    required int colorScore,
    required int styleScore,
    required int occasionScore,
    required int gapScore,
    @Default(0) int duplicatePenalty,
    @Default(<String>[]) List<String> pairedItemIds,
    @Default(0) int pairedItemCount,
    required String explanation,
    String? gapRecommendation,
    @Default(<PairedWardrobeItemModel>[]) List<PairedWardrobeItemModel> pairedItems,
  }) = _ProductCompatibilityModel;

  factory ProductCompatibilityModel.fromJson(Map<String, dynamic> json) =>
      _$ProductCompatibilityModelFromJson(json);
}

