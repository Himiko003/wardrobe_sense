import 'package:freezed_annotation/freezed_annotation.dart';

part 'outfit_recommendation_model.freezed.dart';
part 'outfit_recommendation_model.g.dart';

@freezed
abstract class OutfitItemDto with _$OutfitItemDto {
  const factory OutfitItemDto({
    required String id,
    required String name,
    required String category,
    String? subcategory,
    required String primaryColor,
    String? secondaryColor,
    required String pattern,
    String? material,
    String? style,
    int? formality,
    @Default(false) bool isFavorite,
    @Default(0) int wearCount,
    String? imageUrl,
  }) = _OutfitItemDto;

  factory OutfitItemDto.fromJson(Map<String, dynamic> json) =>
      _$OutfitItemDtoFromJson(json);
}

@freezed
abstract class MatchPercentagesDto with _$MatchPercentagesDto {
  const factory MatchPercentagesDto({
    @Default(0) int styleMatch,
    @Default(0) int colorHarmony,
    @Default(0) int occasionMatch,
    @Default(0) int weatherMatch,
    @Default(0) int personalPreference,
  }) = _MatchPercentagesDto;

  factory MatchPercentagesDto.fromJson(Map<String, dynamic> json) =>
      _$MatchPercentagesDtoFromJson(json);
}

@freezed
abstract class OutfitRecommendationModel with _$OutfitRecommendationModel {
  const factory OutfitRecommendationModel({
    required String signature,
    required double score,
    required MatchPercentagesDto matchPercentages,
    required String explanation,
    @Default(<OutfitItemDto>[]) List<OutfitItemDto> items,
  }) = _OutfitRecommendationModel;

  factory OutfitRecommendationModel.fromJson(Map<String, dynamic> json) =>
      _$OutfitRecommendationModelFromJson(json);
}
