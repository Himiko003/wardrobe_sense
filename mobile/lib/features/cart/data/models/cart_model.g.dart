// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CartModel _$CartModelFromJson(Map<String, dynamic> json) => _CartModel(
  id: json['id'] as String?,
  userId: json['userId'] as String?,
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => CartItemModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <CartItemModel>[],
  totalItems: (json['totalItems'] as num?)?.toInt() ?? 0,
  subtotal: json['subtotal'] as num? ?? 0,
  currency: json['currency'] as String? ?? 'IDR',
);

Map<String, dynamic> _$CartModelToJson(_CartModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'items': instance.items,
      'totalItems': instance.totalItems,
      'subtotal': instance.subtotal,
      'currency': instance.currency,
    };
