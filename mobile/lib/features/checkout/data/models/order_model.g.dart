// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OrderItemModel _$OrderItemModelFromJson(Map<String, dynamic> json) =>
    _OrderItemModel(
      id: json['id'] as String,
      productId: json['productId'] as String,
      variantId: json['variantId'] as String,
      productName: json['productName'] as String,
      productSlug: json['productSlug'] as String,
      sku: json['sku'] as String,
      size: json['size'] as String,
      color: json['color'] as String?,
      unitPrice: json['unitPrice'] as num,
      quantity: (json['quantity'] as num).toInt(),
      subtotal: json['subtotal'] as num,
      imageUrl: json['imageUrl'] as String?,
    );

Map<String, dynamic> _$OrderItemModelToJson(_OrderItemModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'productId': instance.productId,
      'variantId': instance.variantId,
      'productName': instance.productName,
      'productSlug': instance.productSlug,
      'sku': instance.sku,
      'size': instance.size,
      'color': instance.color,
      'unitPrice': instance.unitPrice,
      'quantity': instance.quantity,
      'subtotal': instance.subtotal,
      'imageUrl': instance.imageUrl,
    };

_OrderModel _$OrderModelFromJson(Map<String, dynamic> json) => _OrderModel(
  id: json['id'] as String,
  orderNumber: json['orderNumber'] as String,
  status: json['status'] as String,
  currency: json['currency'] as String? ?? 'IDR',
  subtotal: json['subtotal'] as num,
  shippingFee: json['shippingFee'] as num,
  discountAmount: json['discountAmount'] as num? ?? 0,
  totalAmount: json['totalAmount'] as num,
  shippingProvider: json['shippingProvider'] as String,
  shippingService: json['shippingService'] as String,
  shippingAddress: json['shippingAddress'] as Map<String, dynamic>?,
  notes: json['notes'] as String?,
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <OrderItemModel>[],
  itemsCount: (json['itemsCount'] as num?)?.toInt(),
  firstItemName: json['firstItemName'] as String?,
  firstItemImage: json['firstItemImage'] as String?,
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$OrderModelToJson(_OrderModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'orderNumber': instance.orderNumber,
      'status': instance.status,
      'currency': instance.currency,
      'subtotal': instance.subtotal,
      'shippingFee': instance.shippingFee,
      'discountAmount': instance.discountAmount,
      'totalAmount': instance.totalAmount,
      'shippingProvider': instance.shippingProvider,
      'shippingService': instance.shippingService,
      'shippingAddress': instance.shippingAddress,
      'notes': instance.notes,
      'items': instance.items,
      'itemsCount': instance.itemsCount,
      'firstItemName': instance.firstItemName,
      'firstItemImage': instance.firstItemImage,
      'createdAt': instance.createdAt?.toIso8601String(),
    };
