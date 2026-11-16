// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_variant_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProductVariantModel _$ProductVariantModelFromJson(Map<String, dynamic> json) =>
    _ProductVariantModel(
      id: json['id'] as String,
      productId: json['productId'] as String,
      sku: json['sku'] as String,
      size: json['size'] as String,
      color: json['color'] as String?,
      priceOverride: json['priceOverride'],
      inventoryQuantity: (json['inventoryQuantity'] as num?)?.toInt() ?? 0,
      reservedQuantity: (json['reservedQuantity'] as num?)?.toInt() ?? 0,
      isAvailable: json['isAvailable'] as bool? ?? true,
    );

Map<String, dynamic> _$ProductVariantModelToJson(
  _ProductVariantModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'productId': instance.productId,
  'sku': instance.sku,
  'size': instance.size,
  'color': instance.color,
  'priceOverride': instance.priceOverride,
  'inventoryQuantity': instance.inventoryQuantity,
  'reservedQuantity': instance.reservedQuantity,
  'isAvailable': instance.isAvailable,
};
