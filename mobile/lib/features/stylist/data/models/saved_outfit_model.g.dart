// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_outfit_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SavedOutfitItemModel _$SavedOutfitItemModelFromJson(
  Map<String, dynamic> json,
) => _SavedOutfitItemModel(
  id: json['id'] as String,
  slot: json['slot'] as String,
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
  status: json['status'] as String? ?? 'ACTIVE',
  wearCount: (json['wearCount'] as num?)?.toInt() ?? 0,
  lastWornAt: json['lastWornAt'] == null
      ? null
      : DateTime.parse(json['lastWornAt'] as String),
  imageUrl: json['imageUrl'] as String?,
);

Map<String, dynamic> _$SavedOutfitItemModelToJson(
  _SavedOutfitItemModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'slot': instance.slot,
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
  'status': instance.status,
  'wearCount': instance.wearCount,
  'lastWornAt': instance.lastWornAt?.toIso8601String(),
  'imageUrl': instance.imageUrl,
};

_SavedOutfitModel _$SavedOutfitModelFromJson(Map<String, dynamic> json) =>
    _SavedOutfitModel(
      id: json['id'] as String,
      name: json['name'] as String?,
      signature: json['signature'] as String,
      score: (json['score'] as num?)?.toDouble(),
      matchPercentages: json['matchPercentages'] as Map<String, dynamic>?,
      explanation: json['explanation'] as String?,
      occasion: json['occasion'] as String?,
      style: json['style'] as String?,
      isFavorite: json['isFavorite'] as bool? ?? false,
      wearCount: (json['wearCount'] as num?)?.toInt() ?? 0,
      lastWornAt: json['lastWornAt'] == null
          ? null
          : DateTime.parse(json['lastWornAt'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      items:
          (json['items'] as List<dynamic>?)
              ?.map(
                (e) => SavedOutfitItemModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <SavedOutfitItemModel>[],
    );

Map<String, dynamic> _$SavedOutfitModelToJson(_SavedOutfitModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'signature': instance.signature,
      'score': instance.score,
      'matchPercentages': instance.matchPercentages,
      'explanation': instance.explanation,
      'occasion': instance.occasion,
      'style': instance.style,
      'isFavorite': instance.isFavorite,
      'wearCount': instance.wearCount,
      'lastWornAt': instance.lastWornAt?.toIso8601String(),
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'items': instance.items,
    };
