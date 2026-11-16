// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CartItemModel _$CartItemModelFromJson(Map<String, dynamic> json) =>
    _CartItemModel(
      id: json['id'] as String,
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      productSlug: json['productSlug'] as String,
      brandName: json['brandName'] as String,
      categoryName: json['categoryName'] as String,
      imageUrl: json['imageUrl'] as String?,
      variantId: json['variantId'] as String,
      sku: json['sku'] as String,
      size: json['size'] as String,
      color: json['color'] as String?,
      unitPrice: json['unitPrice'] as num,
      quantity: (json['quantity'] as num).toInt(),
      lineTotal: json['lineTotal'] as num,
      availableStock: (json['availableStock'] as num?)?.toInt() ?? 0,
      isAvailable: json['isAvailable'] as bool? ?? true,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$CartItemModelToJson(_CartItemModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'productId': instance.productId,
      'productName': instance.productName,
      'productSlug': instance.productSlug,
      'brandName': instance.brandName,
      'categoryName': instance.categoryName,
      'imageUrl': instance.imageUrl,
      'variantId': instance.variantId,
      'sku': instance.sku,
      'size': instance.size,
      'color': instance.color,
      'unitPrice': instance.unitPrice,
      'quantity': instance.quantity,
      'lineTotal': instance.lineTotal,
      'availableStock': instance.availableStock,
      'isAvailable': instance.isAvailable,
      'createdAt': instance.createdAt?.toIso8601String(),
    };
