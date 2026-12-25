// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clothing_analysis_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClothingAnalysisModel _$ClothingAnalysisModelFromJson(
  Map<String, dynamic> json,
) => _ClothingAnalysisModel(
  analysisSource: json['analysisSource'] as String? ?? 'FALLBACK',
  category: json['category'] as String,
  subcategory: json['subcategory'] as String,
  name: json['name'] as String,
  primaryColor: json['primaryColor'] as String,
  secondaryColor: json['secondaryColor'] as String?,
  pattern: json['pattern'] as String,
  material: json['material'] as String,
  style: json['style'] as String,
  formality: (json['formality'] as num).toInt(),
  seasons:
      (json['seasons'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  occasions:
      (json['occasions'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
  notes: json['notes'] as String,
);

Map<String, dynamic> _$ClothingAnalysisModelToJson(
  _ClothingAnalysisModel instance,
) => <String, dynamic>{
  'analysisSource': instance.analysisSource,
  'category': instance.category,
  'subcategory': instance.subcategory,
  'name': instance.name,
  'primaryColor': instance.primaryColor,
  'secondaryColor': instance.secondaryColor,
  'pattern': instance.pattern,
  'material': instance.material,
  'style': instance.style,
  'formality': instance.formality,
  'seasons': instance.seasons,
  'occasions': instance.occasions,
  'confidence': instance.confidence,
  'notes': instance.notes,
};
