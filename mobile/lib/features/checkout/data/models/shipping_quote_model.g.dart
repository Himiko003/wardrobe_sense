// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shipping_quote_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ShippingQuoteModel _$ShippingQuoteModelFromJson(Map<String, dynamic> json) =>
    _ShippingQuoteModel(
      courierCode: json['courierCode'] as String,
      courierName: json['courierName'] as String,
      serviceCode: json['serviceCode'] as String,
      serviceName: json['serviceName'] as String,
      cost: json['cost'] as num,
      etd: json['etd'] as String,
      description: json['description'] as String,
      provider: json['provider'] as String? ?? 'MOCK',
      isSimulated: json['isSimulated'] as bool? ?? true,
      zone: json['zone'] as String?,
      totalWeightGrams: (json['totalWeightGrams'] as num?)?.toInt(),
      billableWeightKg: (json['billableWeightKg'] as num?)?.toInt(),
    );

Map<String, dynamic> _$ShippingQuoteModelToJson(_ShippingQuoteModel instance) =>
    <String, dynamic>{
      'courierCode': instance.courierCode,
      'courierName': instance.courierName,
      'serviceCode': instance.serviceCode,
      'serviceName': instance.serviceName,
      'cost': instance.cost,
      'etd': instance.etd,
      'description': instance.description,
      'provider': instance.provider,
      'isSimulated': instance.isSimulated,
      'zone': instance.zone,
      'totalWeightGrams': instance.totalWeightGrams,
      'billableWeightKg': instance.billableWeightKg,
    };
