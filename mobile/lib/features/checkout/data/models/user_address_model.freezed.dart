// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_address_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserAddressModel {

 String get id; String get userId; String get label; String get recipientName; String get phoneNumber; String get streetAddress; String? get subdistrict; String? get district; String get city; String get province; String get postalCode; String get country; bool get isDefault; DateTime? get createdAt; DateTime? get updatedAt;
/// Create a copy of UserAddressModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserAddressModelCopyWith<UserAddressModel> get copyWith => _$UserAddressModelCopyWithImpl<UserAddressModel>(this as UserAddressModel, _$identity);

  /// Serializes this UserAddressModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UserAddressModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserAddressModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.recipientName, _this.recipientName) || other.recipientName == _this.recipientName)&&(identical(other.phoneNumber, _this.phoneNumber) || other.phoneNumber == _this.phoneNumber)&&(identical(other.streetAddress, _this.streetAddress) || other.streetAddress == _this.streetAddress)&&(identical(other.subdistrict, _this.subdistrict) || other.subdistrict == _this.subdistrict)&&(identical(other.district, _this.district) || other.district == _this.district)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.province, _this.province) || other.province == _this.province)&&(identical(other.postalCode, _this.postalCode) || other.postalCode == _this.postalCode)&&(identical(other.country, _this.country) || other.country == _this.country)&&(identical(other.isDefault, _this.isDefault) || other.isDefault == _this.isDefault)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserAddressModel;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.label,_this.recipientName,_this.phoneNumber,_this.streetAddress,_this.subdistrict,_this.district,_this.city,_this.province,_this.postalCode,_this.country,_this.isDefault,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as UserAddressModel;
  return 'UserAddressModel(id: ${_this.id}, userId: ${_this.userId}, label: ${_this.label}, recipientName: ${_this.recipientName}, phoneNumber: ${_this.phoneNumber}, streetAddress: ${_this.streetAddress}, subdistrict: ${_this.subdistrict}, district: ${_this.district}, city: ${_this.city}, province: ${_this.province}, postalCode: ${_this.postalCode}, country: ${_this.country}, isDefault: ${_this.isDefault}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $UserAddressModelCopyWith<$Res>  {
  factory $UserAddressModelCopyWith(UserAddressModel value, $Res Function(UserAddressModel) _then) = _$UserAddressModelCopyWithImpl;
@useResult
$Res call({
 String id, String userId, String label, String recipientName, String phoneNumber, String streetAddress, String? subdistrict, String? district, String city, String province, String postalCode, String country, bool isDefault, DateTime? createdAt, DateTime? updatedAt
});




}
/// @nodoc
class _$UserAddressModelCopyWithImpl<$Res>
    implements $UserAddressModelCopyWith<$Res> {
  _$UserAddressModelCopyWithImpl(this._self, this._then);

  final UserAddressModel _self;
  final $Res Function(UserAddressModel) _then;

/// Create a copy of UserAddressModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? label = null,Object? recipientName = null,Object? phoneNumber = null,Object? streetAddress = null,Object? subdistrict = freezed,Object? district = freezed,Object? city = null,Object? province = null,Object? postalCode = null,Object? country = null,Object? isDefault = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(UserAddressModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,recipientName: null == recipientName ? _self.recipientName : recipientName // ignore: cast_nullable_to_non_nullable
as String,phoneNumber: null == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String,streetAddress: null == streetAddress ? _self.streetAddress : streetAddress // ignore: cast_nullable_to_non_nullable
as String,subdistrict: freezed == subdistrict ? _self.subdistrict : subdistrict // ignore: cast_nullable_to_non_nullable
as String?,district: freezed == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String?,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,province: null == province ? _self.province : province // ignore: cast_nullable_to_non_nullable
as String,postalCode: null == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [UserAddressModel].
extension UserAddressModelPatterns on UserAddressModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserAddressModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserAddressModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserAddressModel value)  $default,){
final _that = this;
switch (_that) {
case _UserAddressModel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserAddressModel value)?  $default,){
final _that = this;
switch (_that) {
case _UserAddressModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String userId,  String label,  String recipientName,  String phoneNumber,  String streetAddress,  String? subdistrict,  String? district,  String city,  String province,  String postalCode,  String country,  bool isDefault,  DateTime? createdAt,  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserAddressModel() when $default != null:
return $default(_that.id,_that.userId,_that.label,_that.recipientName,_that.phoneNumber,_that.streetAddress,_that.subdistrict,_that.district,_that.city,_that.province,_that.postalCode,_that.country,_that.isDefault,_that.createdAt,_that.updatedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String userId,  String label,  String recipientName,  String phoneNumber,  String streetAddress,  String? subdistrict,  String? district,  String city,  String province,  String postalCode,  String country,  bool isDefault,  DateTime? createdAt,  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _UserAddressModel():
return $default(_that.id,_that.userId,_that.label,_that.recipientName,_that.phoneNumber,_that.streetAddress,_that.subdistrict,_that.district,_that.city,_that.province,_that.postalCode,_that.country,_that.isDefault,_that.createdAt,_that.updatedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String userId,  String label,  String recipientName,  String phoneNumber,  String streetAddress,  String? subdistrict,  String? district,  String city,  String province,  String postalCode,  String country,  bool isDefault,  DateTime? createdAt,  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _UserAddressModel() when $default != null:
return $default(_that.id,_that.userId,_that.label,_that.recipientName,_that.phoneNumber,_that.streetAddress,_that.subdistrict,_that.district,_that.city,_that.province,_that.postalCode,_that.country,_that.isDefault,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserAddressModel extends UserAddressModel {
  const _UserAddressModel({required this.id, required this.userId, this.label = 'Home', required this.recipientName, required this.phoneNumber, required this.streetAddress, this.subdistrict, this.district, required this.city, required this.province, required this.postalCode, this.country = 'ID', this.isDefault = false, this.createdAt, this.updatedAt}): super._();
  factory _UserAddressModel.fromJson(Map<String, dynamic> json) => _$UserAddressModelFromJson(json);

@override final  String id;
@override final  String userId;
@override@JsonKey() final  String label;
@override final  String recipientName;
@override final  String phoneNumber;
@override final  String streetAddress;
@override final  String? subdistrict;
@override final  String? district;
@override final  String city;
@override final  String province;
@override final  String postalCode;
@override@JsonKey() final  String country;
@override@JsonKey() final  bool isDefault;
@override final  DateTime? createdAt;
@override final  DateTime? updatedAt;

/// Create a copy of UserAddressModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserAddressModelCopyWith<_UserAddressModel> get copyWith => __$UserAddressModelCopyWithImpl<_UserAddressModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserAddressModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserAddressModel&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.label, label) || other.label == label)&&(identical(other.recipientName, recipientName) || other.recipientName == recipientName)&&(identical(other.phoneNumber, phoneNumber) || other.phoneNumber == phoneNumber)&&(identical(other.streetAddress, streetAddress) || other.streetAddress == streetAddress)&&(identical(other.subdistrict, subdistrict) || other.subdistrict == subdistrict)&&(identical(other.district, district) || other.district == district)&&(identical(other.city, city) || other.city == city)&&(identical(other.province, province) || other.province == province)&&(identical(other.postalCode, postalCode) || other.postalCode == postalCode)&&(identical(other.country, country) || other.country == country)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,label,recipientName,phoneNumber,streetAddress,subdistrict,district,city,province,postalCode,country,isDefault,createdAt,updatedAt);
}

@override
String toString() {
    return 'UserAddressModel(id: $id, userId: $userId, label: $label, recipientName: $recipientName, phoneNumber: $phoneNumber, streetAddress: $streetAddress, subdistrict: $subdistrict, district: $district, city: $city, province: $province, postalCode: $postalCode, country: $country, isDefault: $isDefault, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$UserAddressModelCopyWith<$Res> implements $UserAddressModelCopyWith<$Res> {
  factory _$UserAddressModelCopyWith(_UserAddressModel value, $Res Function(_UserAddressModel) _then) = __$UserAddressModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String userId, String label, String recipientName, String phoneNumber, String streetAddress, String? subdistrict, String? district, String city, String province, String postalCode, String country, bool isDefault, DateTime? createdAt, DateTime? updatedAt
});




}
/// @nodoc
class __$UserAddressModelCopyWithImpl<$Res>
    implements _$UserAddressModelCopyWith<$Res> {
  __$UserAddressModelCopyWithImpl(this._self, this._then);

  final _UserAddressModel _self;
  final $Res Function(_UserAddressModel) _then;

/// Create a copy of UserAddressModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? label = null,Object? recipientName = null,Object? phoneNumber = null,Object? streetAddress = null,Object? subdistrict = freezed,Object? district = freezed,Object? city = null,Object? province = null,Object? postalCode = null,Object? country = null,Object? isDefault = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_UserAddressModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,recipientName: null == recipientName ? _self.recipientName : recipientName // ignore: cast_nullable_to_non_nullable
as String,phoneNumber: null == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String,streetAddress: null == streetAddress ? _self.streetAddress : streetAddress // ignore: cast_nullable_to_non_nullable
as String,subdistrict: freezed == subdistrict ? _self.subdistrict : subdistrict // ignore: cast_nullable_to_non_nullable
as String?,district: freezed == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String?,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,province: null == province ? _self.province : province // ignore: cast_nullable_to_non_nullable
as String,postalCode: null == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
