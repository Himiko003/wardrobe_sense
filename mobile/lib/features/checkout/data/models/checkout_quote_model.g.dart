// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checkout_quote_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CheckoutQuoteModel _$CheckoutQuoteModelFromJson(Map<String, dynamic> json) =>
    _CheckoutQuoteModel(
      subtotal: json['subtotal'] as num,
      shippingFee: json['shippingFee'] as num,
      shippingOption: ShippingQuoteModel.fromJson(
        json['shippingOption'] as Map<String, dynamic>,
      ),
      discountAmount: json['discountAmount'] as num? ?? 0,
      totalAmount: json['totalAmount'] as num,
      currency: json['currency'] as String? ?? 'IDR',
    );

Map<String, dynamic> _$CheckoutQuoteModelToJson(_CheckoutQuoteModel instance) =>
    <String, dynamic>{
      'subtotal': instance.subtotal,
      'shippingFee': instance.shippingFee,
      'shippingOption': instance.shippingOption,
      'discountAmount': instance.discountAmount,
      'totalAmount': instance.totalAmount,
      'currency': instance.currency,
    };
