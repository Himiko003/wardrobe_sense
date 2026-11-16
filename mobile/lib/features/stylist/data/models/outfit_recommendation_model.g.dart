// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outfit_recommendation_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OutfitItemDto _$OutfitItemDtoFromJson(Map<String, dynamic> json) =>
    _OutfitItemDto(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      subcategory: json['subcategory'] as String?,
      primaryColor: json['primaryColor'] as String,
      secondaryColor: json['secondaryColor'] as String?,
      pattern: json['pattern'] as String,
      material: json['material'] as String?,
      style: json['style'] as String?,
      formality: (json['formality'] as num?)?.toInt(),
      isFavorite: json['isFavorite'] as bool? ?? false,
      wearCount: (json['wearCount'] as num?)?.toInt() ?? 0,
      imageUrl: json['imageUrl'] as String?,
    );

Map<String, dynamic> _$OutfitItemDtoToJson(_OutfitItemDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'category': instance.category,
      'subcategory': instance.subcategory,
      'primaryColor': instance.primaryColor,
      'secondaryColor': instance.secondaryColor,
      'pattern': instance.pattern,
      'material': instance.material,
      'style': instance.style,
      'formality': instance.formality,
      'isFavorite': instance.isFavorite,
      'wearCount': instance.wearCount,
      'imageUrl': instance.imageUrl,
    };

_MatchPercentagesDto _$MatchPercentagesDtoFromJson(Map<String, dynamic> json) =>
    _MatchPercentagesDto(
      styleMatch: (json['styleMatch'] as num?)?.toInt() ?? 0,
      colorHarmony: (json['colorHarmony'] as num?)?.toInt() ?? 0,
      occasionMatch: (json['occasionMatch'] as num?)?.toInt() ?? 0,
      weatherMatch: (json['weatherMatch'] as num?)?.toInt() ?? 0,
      personalPreference: (json['personalPreference'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$MatchPercentagesDtoToJson(
  _MatchPercentagesDto instance,
) => <String, dynamic>{
  'styleMatch': instance.styleMatch,
  'colorHarmony': instance.colorHarmony,
  'occasionMatch': instance.occasionMatch,
  'weatherMatch': instance.weatherMatch,
  'personalPreference': instance.personalPreference,
};

_OutfitRecommendationModel _$OutfitRecommendationModelFromJson(
  Map<String, dynamic> json,
) => _OutfitRecommendationModel(
  signature: json['signature'] as String,
  score: (json['score'] as num).toDouble(),
  matchPercentages: MatchPercentagesDto.fromJson(
    json['matchPercentages'] as Map<String, dynamic>,
  ),
  explanation: json['explanation'] as String,
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => OutfitItemDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <OutfitItemDto>[],
);

Map<String, dynamic> _$OutfitRecommendationModelToJson(
  _OutfitRecommendationModel instance,
) => <String, dynamic>{
  'signature': instance.signature,
  'score': instance.score,
  'matchPercentages': instance.matchPercentages,
  'explanation': instance.explanation,
  'items': instance.items,
};
