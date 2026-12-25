// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checkout_quote_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CheckoutQuoteModel _$CheckoutQuoteModelFromJson(Map<String, dynamic> json) =>
    _CheckoutQuoteModel(
      quoteId: json['quoteId'] as String?,
      expiresAt: json['expiresAt'] == null
          ? null
          : DateTime.parse(json['expiresAt'] as String),
      totalWeightGrams: (json['totalWeightGrams'] as num?)?.toInt(),
      billableWeightKg: (json['billableWeightKg'] as num?)?.toInt(),
      isSimulated: json['isSimulated'] as bool? ?? true,
      shippingProvider: json['shippingProvider'] as String? ?? 'MOCK',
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
      'quoteId': instance.quoteId,
      'expiresAt': instance.expiresAt?.toIso8601String(),
      'totalWeightGrams': instance.totalWeightGrams,
      'billableWeightKg': instance.billableWeightKg,
      'isSimulated': instance.isSimulated,
      'shippingProvider': instance.shippingProvider,
      'subtotal': instance.subtotal,
      'shippingFee': instance.shippingFee,
      'shippingOption': instance.shippingOption,
      'discountAmount': instance.discountAmount,
      'totalAmount': instance.totalAmount,
      'currency': instance.currency,
    };
