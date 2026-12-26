import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_address_model.freezed.dart';
part 'user_address_model.g.dart';

@freezed
abstract class UserAddressModel with _$UserAddressModel {
  const UserAddressModel._();

  const factory UserAddressModel({
    required String id,
    required String userId,
    @Default('Home') String label,
    required String recipientName,
    required String phoneNumber,
    required String streetAddress,
    String? subdistrict,
    String? district,
    required String city,
    required String province,
    required String postalCode,
    @Default('ID') String country,
    @Default(false) bool isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _UserAddressModel;

  factory UserAddressModel.fromJson(Map<String, dynamic> json) =>
      _$UserAddressModelFromJson(json);

  String get fullAddress {
    final parts = <String>[
      streetAddress,
      if (subdistrict != null && subdistrict!.trim().isNotEmpty)
        subdistrict!.trim(),
      if (district != null && district!.trim().isNotEmpty) district!.trim(),
      city,
      '$province $postalCode',
    ];
    return parts.join(', ');
  }
}

