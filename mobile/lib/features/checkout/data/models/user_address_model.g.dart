// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_address_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserAddressModel _$UserAddressModelFromJson(Map<String, dynamic> json) =>
    _UserAddressModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      label: json['label'] as String? ?? 'Home',
      recipientName: json['recipientName'] as String,
      phoneNumber: json['phoneNumber'] as String,
      streetAddress: json['streetAddress'] as String,
      subdistrict: json['subdistrict'] as String?,
      district: json['district'] as String?,
      city: json['city'] as String,
      province: json['province'] as String,
      postalCode: json['postalCode'] as String,
      country: json['country'] as String? ?? 'ID',
      isDefault: json['isDefault'] as bool? ?? false,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$UserAddressModelToJson(_UserAddressModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'label': instance.label,
      'recipientName': instance.recipientName,
      'phoneNumber': instance.phoneNumber,
      'streetAddress': instance.streetAddress,
      'subdistrict': instance.subdistrict,
      'district': instance.district,
      'city': instance.city,
      'province': instance.province,
      'postalCode': instance.postalCode,
      'country': instance.country,
      'isDefault': instance.isDefault,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };
