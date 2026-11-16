// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wardrobe_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WardrobeItemModel _$WardrobeItemModelFromJson(Map<String, dynamic> json) =>
    _WardrobeItemModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      name: json['name'] as String,
      category: $enumDecode(_$WardrobeCategoryEnumMap, json['category']),
      subcategory: json['subcategory'] as String?,
      primaryColor: json['primaryColor'] as String,
      secondaryColor: json['secondaryColor'] as String?,
      pattern: $enumDecode(_$WardrobePatternEnumMap, json['pattern']),
      material: json['material'] as String?,
      style: $enumDecodeNullable(_$WardrobeStyleEnumMap, json['style']),
      formality: (json['formality'] as num?)?.toInt(),
      seasons:
          (json['seasons'] as List<dynamic>?)
              ?.map((e) => $enumDecode(_$WardrobeSeasonEnumMap, e))
              .toList() ??
          const <WardrobeSeason>[],
      occasions:
          (json['occasions'] as List<dynamic>?)
              ?.map((e) => $enumDecode(_$WardrobeOccasionEnumMap, e))
              .toList() ??
          const <WardrobeOccasion>[],
      size: json['size'] as String?,
      brand: json['brand'] as String?,
      purchasePrice: json['purchasePrice'] as String?,
      currency: json['currency'] as String,
      purchaseDate: json['purchaseDate'] == null
          ? null
          : DateTime.parse(json['purchaseDate'] as String),
      isFavorite: json['isFavorite'] as bool? ?? false,
      status: $enumDecode(_$WardrobeItemStatusEnumMap, json['status']),
      wearCount: (json['wearCount'] as num?)?.toInt() ?? 0,
      lastWornAt: json['lastWornAt'] == null
          ? null
          : DateTime.parse(json['lastWornAt'] as String),
      notes: json['notes'] as String?,
      archivedAt: json['archivedAt'] == null
          ? null
          : DateTime.parse(json['archivedAt'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      images:
          (json['images'] as List<dynamic>?)
              ?.map(
                (e) => WardrobeImageModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <WardrobeImageModel>[],
      wearHistory:
          (json['wearHistory'] as List<dynamic>?)
              ?.map((e) => WearHistoryModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <WearHistoryModel>[],
    );

Map<String, dynamic> _$WardrobeItemModelToJson(
  _WardrobeItemModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'userId': instance.userId,
  'name': instance.name,
  'category': _$WardrobeCategoryEnumMap[instance.category]!,
  'subcategory': instance.subcategory,
  'primaryColor': instance.primaryColor,
  'secondaryColor': instance.secondaryColor,
  'pattern': _$WardrobePatternEnumMap[instance.pattern]!,
  'material': instance.material,
  'style': _$WardrobeStyleEnumMap[instance.style],
  'formality': instance.formality,
  'seasons': instance.seasons.map((e) => _$WardrobeSeasonEnumMap[e]!).toList(),
  'occasions': instance.occasions
      .map((e) => _$WardrobeOccasionEnumMap[e]!)
      .toList(),
  'size': instance.size,
  'brand': instance.brand,
  'purchasePrice': instance.purchasePrice,
  'currency': instance.currency,
  'purchaseDate': instance.purchaseDate?.toIso8601String(),
  'isFavorite': instance.isFavorite,
  'status': _$WardrobeItemStatusEnumMap[instance.status]!,
  'wearCount': instance.wearCount,
  'lastWornAt': instance.lastWornAt?.toIso8601String(),
  'notes': instance.notes,
  'archivedAt': instance.archivedAt?.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  'images': instance.images,
  'wearHistory': instance.wearHistory,
};

const _$WardrobeCategoryEnumMap = {
  WardrobeCategory.tops: 'TOPS',
  WardrobeCategory.bottoms: 'BOTTOMS',
  WardrobeCategory.outerwear: 'OUTERWEAR',
  WardrobeCategory.footwear: 'FOOTWEAR',
  WardrobeCategory.accessories: 'ACCESSORIES',
};

const _$WardrobePatternEnumMap = {
  WardrobePattern.solid: 'SOLID',
  WardrobePattern.striped: 'STRIPED',
  WardrobePattern.checked: 'CHECKED',
  WardrobePattern.plaid: 'PLAID',
  WardrobePattern.graphic: 'GRAPHIC',
  WardrobePattern.floral: 'FLORAL',
  WardrobePattern.camouflage: 'CAMOUFLAGE',
  WardrobePattern.abstract: 'ABSTRACT',
  WardrobePattern.colorblock: 'COLORBLOCK',
  WardrobePattern.other: 'OTHER',
};

const _$WardrobeStyleEnumMap = {
  WardrobeStyle.casual: 'CASUAL',
  WardrobeStyle.smartCasual: 'SMART_CASUAL',
  WardrobeStyle.formal: 'FORMAL',
  WardrobeStyle.streetwear: 'STREETWEAR',
  WardrobeStyle.sporty: 'SPORTY',
  WardrobeStyle.minimal: 'MINIMAL',
  WardrobeStyle.vintage: 'VINTAGE',
  WardrobeStyle.workwear: 'WORKWEAR',
  WardrobeStyle.preppy: 'PREPPY',
  WardrobeStyle.other: 'OTHER',
};

const _$WardrobeSeasonEnumMap = {
  WardrobeSeason.allSeason: 'ALL_SEASON',
  WardrobeSeason.spring: 'SPRING',
  WardrobeSeason.summer: 'SUMMER',
  WardrobeSeason.autumn: 'AUTUMN',
  WardrobeSeason.winter: 'WINTER',
};

const _$WardrobeOccasionEnumMap = {
  WardrobeOccasion.campus: 'CAMPUS',
  WardrobeOccasion.casual: 'CASUAL',
  WardrobeOccasion.work: 'WORK',
  WardrobeOccasion.dinner: 'DINNER',
  WardrobeOccasion.formalEvent: 'FORMAL_EVENT',
  WardrobeOccasion.party: 'PARTY',
  WardrobeOccasion.sport: 'SPORT',
  WardrobeOccasion.travel: 'TRAVEL',
  WardrobeOccasion.outdoor: 'OUTDOOR',
  WardrobeOccasion.daily: 'DAILY',
  WardrobeOccasion.other: 'OTHER',
};

const _$WardrobeItemStatusEnumMap = {
  WardrobeItemStatus.active: 'ACTIVE',
  WardrobeItemStatus.unavailable: 'UNAVAILABLE',
  WardrobeItemStatus.archived: 'ARCHIVED',
};
