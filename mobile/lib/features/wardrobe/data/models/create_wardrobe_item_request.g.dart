// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_wardrobe_item_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateWardrobeItemRequest _$CreateWardrobeItemRequestFromJson(
  Map<String, dynamic> json,
) => _CreateWardrobeItemRequest(
  name: json['name'] as String,
  category: $enumDecode(_$WardrobeCategoryEnumMap, json['category']),
  subcategory: json['subcategory'] as String?,
  primaryColor: json['primaryColor'] as String,
  secondaryColor: json['secondaryColor'] as String?,
  pattern: $enumDecodeNullable(_$WardrobePatternEnumMap, json['pattern']),
  material: json['material'] as String?,
  style: $enumDecodeNullable(_$WardrobeStyleEnumMap, json['style']),
  formality: (json['formality'] as num?)?.toInt(),
  seasons: (json['seasons'] as List<dynamic>?)
      ?.map((e) => $enumDecode(_$WardrobeSeasonEnumMap, e))
      .toList(),
  occasions: (json['occasions'] as List<dynamic>?)
      ?.map((e) => $enumDecode(_$WardrobeOccasionEnumMap, e))
      .toList(),
  size: json['size'] as String?,
  brand: json['brand'] as String?,
  purchasePrice: json['purchasePrice'] as String?,
  currency: json['currency'] as String?,
  purchaseDate: json['purchaseDate'] == null
      ? null
      : DateTime.parse(json['purchaseDate'] as String),
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$CreateWardrobeItemRequestToJson(
  _CreateWardrobeItemRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'category': _$WardrobeCategoryEnumMap[instance.category]!,
  'subcategory': instance.subcategory,
  'primaryColor': instance.primaryColor,
  'secondaryColor': instance.secondaryColor,
  'pattern': _$WardrobePatternEnumMap[instance.pattern],
  'material': instance.material,
  'style': _$WardrobeStyleEnumMap[instance.style],
  'formality': instance.formality,
  'seasons': instance.seasons?.map((e) => _$WardrobeSeasonEnumMap[e]!).toList(),
  'occasions': instance.occasions
      ?.map((e) => _$WardrobeOccasionEnumMap[e]!)
      .toList(),
  'size': instance.size,
  'brand': instance.brand,
  'purchasePrice': instance.purchasePrice,
  'currency': instance.currency,
  'purchaseDate': instance.purchaseDate?.toIso8601String(),
  'notes': instance.notes,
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
