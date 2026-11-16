// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wardrobe_image_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WardrobeImageModel _$WardrobeImageModelFromJson(Map<String, dynamic> json) =>
    _WardrobeImageModel(
      id: json['id'] as String,
      wardrobeItemId: json['wardrobeItemId'] as String,
      objectKey: json['objectKey'] as String,
      mimeType: json['mimeType'] as String,
      byteSize: (json['byteSize'] as num).toInt(),
      width: (json['width'] as num).toInt(),
      height: (json['height'] as num).toInt(),
      checksumSha256: json['checksumSha256'] as String?,
      isPrimary: json['isPrimary'] as bool? ?? false,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      url: json['url'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$WardrobeImageModelToJson(_WardrobeImageModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'wardrobeItemId': instance.wardrobeItemId,
      'objectKey': instance.objectKey,
      'mimeType': instance.mimeType,
      'byteSize': instance.byteSize,
      'width': instance.width,
      'height': instance.height,
      'checksumSha256': instance.checksumSha256,
      'isPrimary': instance.isPrimary,
      'sortOrder': instance.sortOrder,
      'url': instance.url,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
