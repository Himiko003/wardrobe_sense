// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wardrobe_page_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WardrobePageModel _$WardrobePageModelFromJson(Map<String, dynamic> json) =>
    _WardrobePageModel(
      items:
          (json['items'] as List<dynamic>?)
              ?.map(
                (e) => WardrobeItemModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <WardrobeItemModel>[],
      page: (json['page'] as num).toInt(),
      limit: (json['limit'] as num).toInt(),
      total: (json['total'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
    );

Map<String, dynamic> _$WardrobePageModelToJson(_WardrobePageModel instance) =>
    <String, dynamic>{
      'items': instance.items,
      'page': instance.page,
      'limit': instance.limit,
      'total': instance.total,
      'totalPages': instance.totalPages,
    };
