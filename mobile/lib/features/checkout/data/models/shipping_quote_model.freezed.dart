// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shipping_quote_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ShippingQuoteModel {

 String get courierCode; String get courierName; String get serviceCode; String get serviceName; num get cost; String get etd; String get description; String get provider; bool get isSimulated; String? get zone; int? get totalWeightGrams; int? get billableWeightKg;
/// Create a copy of ShippingQuoteModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShippingQuoteModelCopyWith<ShippingQuoteModel> get copyWith => _$ShippingQuoteModelCopyWithImpl<ShippingQuoteModel>(this as ShippingQuoteModel, _$identity);

  /// Serializes this ShippingQuoteModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ShippingQuoteModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShippingQuoteModel&&(identical(other.courierCode, _this.courierCode) || other.courierCode == _this.courierCode)&&(identical(other.courierName, _this.courierName) || other.courierName == _this.courierName)&&(identical(other.serviceCode, _this.serviceCode) || other.serviceCode == _this.serviceCode)&&(identical(other.serviceName, _this.serviceName) || other.serviceName == _this.serviceName)&&(identical(other.cost, _this.cost) || other.cost == _this.cost)&&(identical(other.etd, _this.etd) || other.etd == _this.etd)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.provider, _this.provider) || other.provider == _this.provider)&&(identical(other.isSimulated, _this.isSimulated) || other.isSimulated == _this.isSimulated)&&(identical(other.zone, _this.zone) || other.zone == _this.zone)&&(identical(other.totalWeightGrams, _this.totalWeightGrams) || other.totalWeightGrams == _this.totalWeightGrams)&&(identical(other.billableWeightKg, _this.billableWeightKg) || other.billableWeightKg == _this.billableWeightKg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ShippingQuoteModel;
  return Object.hash(runtimeType,_this.courierCode,_this.courierName,_this.serviceCode,_this.serviceName,_this.cost,_this.etd,_this.description,_this.provider,_this.isSimulated,_this.zone,_this.totalWeightGrams,_this.billableWeightKg);
}

@override
String toString() {
  final _this = this as ShippingQuoteModel;
  return 'ShippingQuoteModel(courierCode: ${_this.courierCode}, courierName: ${_this.courierName}, serviceCode: ${_this.serviceCode}, serviceName: ${_this.serviceName}, cost: ${_this.cost}, etd: ${_this.etd}, description: ${_this.description}, provider: ${_this.provider}, isSimulated: ${_this.isSimulated}, zone: ${_this.zone}, totalWeightGrams: ${_this.totalWeightGrams}, billableWeightKg: ${_this.billableWeightKg})';
}


}

/// @nodoc
abstract mixin class $ShippingQuoteModelCopyWith<$Res>  {
  factory $ShippingQuoteModelCopyWith(ShippingQuoteModel value, $Res Function(ShippingQuoteModel) _then) = _$ShippingQuoteModelCopyWithImpl;
@useResult
$Res call({
 String courierCode, String courierName, String serviceCode, String serviceName, num cost, String etd, String description, String provider, bool isSimulated, String? zone, int? totalWeightGrams, int? billableWeightKg
});




}
/// @nodoc
class _$ShippingQuoteModelCopyWithImpl<$Res>
    implements $ShippingQuoteModelCopyWith<$Res> {
  _$ShippingQuoteModelCopyWithImpl(this._self, this._then);

  final ShippingQuoteModel _self;
  final $Res Function(ShippingQuoteModel) _then;

/// Create a copy of ShippingQuoteModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? courierCode = null,Object? courierName = null,Object? serviceCode = null,Object? serviceName = null,Object? cost = null,Object? etd = null,Object? description = null,Object? provider = null,Object? isSimulated = null,Object? zone = freezed,Object? totalWeightGrams = freezed,Object? billableWeightKg = freezed,}) {
  return _then(ShippingQuoteModel(
courierCode: null == courierCode ? _self.courierCode : courierCode // ignore: cast_nullable_to_non_nullable
as String,courierName: null == courierName ? _self.courierName : courierName // ignore: cast_nullable_to_non_nullable
as String,serviceCode: null == serviceCode ? _self.serviceCode : serviceCode // ignore: cast_nullable_to_non_nullable
as String,serviceName: null == serviceName ? _self.serviceName : serviceName // ignore: cast_nullable_to_non_nullable
as String,cost: null == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as num,etd: null == etd ? _self.etd : etd // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,isSimulated: null == isSimulated ? _self.isSimulated : isSimulated // ignore: cast_nullable_to_non_nullable
as bool,zone: freezed == zone ? _self.zone : zone // ignore: cast_nullable_to_non_nullable
as String?,totalWeightGrams: freezed == totalWeightGrams ? _self.totalWeightGrams : totalWeightGrams // ignore: cast_nullable_to_non_nullable
as int?,billableWeightKg: freezed == billableWeightKg ? _self.billableWeightKg : billableWeightKg // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ShippingQuoteModel].
extension ShippingQuoteModelPatterns on ShippingQuoteModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShippingQuoteModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShippingQuoteModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShippingQuoteModel value)  $default,){
final _that = this;
switch (_that) {
case _ShippingQuoteModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShippingQuoteModel value)?  $default,){
final _that = this;
switch (_that) {
case _ShippingQuoteModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String courierCode,  String courierName,  String serviceCode,  String serviceName,  num cost,  String etd,  String description,  String provider,  bool isSimulated,  String? zone,  int? totalWeightGrams,  int? billableWeightKg)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShippingQuoteModel() when $default != null:
return $default(_that.courierCode,_that.courierName,_that.serviceCode,_that.serviceName,_that.cost,_that.etd,_that.description,_that.provider,_that.isSimulated,_that.zone,_that.totalWeightGrams,_that.billableWeightKg);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String courierCode,  String courierName,  String serviceCode,  String serviceName,  num cost,  String etd,  String description,  String provider,  bool isSimulated,  String? zone,  int? totalWeightGrams,  int? billableWeightKg)  $default,) {final _that = this;
switch (_that) {
case _ShippingQuoteModel():
return $default(_that.courierCode,_that.courierName,_that.serviceCode,_that.serviceName,_that.cost,_that.etd,_that.description,_that.provider,_that.isSimulated,_that.zone,_that.totalWeightGrams,_that.billableWeightKg);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String courierCode,  String courierName,  String serviceCode,  String serviceName,  num cost,  String etd,  String description,  String provider,  bool isSimulated,  String? zone,  int? totalWeightGrams,  int? billableWeightKg)?  $default,) {final _that = this;
switch (_that) {
case _ShippingQuoteModel() when $default != null:
return $default(_that.courierCode,_that.courierName,_that.serviceCode,_that.serviceName,_that.cost,_that.etd,_that.description,_that.provider,_that.isSimulated,_that.zone,_that.totalWeightGrams,_that.billableWeightKg);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShippingQuoteModel implements ShippingQuoteModel {
  const _ShippingQuoteModel({required this.courierCode, required this.courierName, required this.serviceCode, required this.serviceName, required this.cost, required this.etd, required this.description, this.provider = 'MOCK', this.isSimulated = true, this.zone, this.totalWeightGrams, this.billableWeightKg});
  factory _ShippingQuoteModel.fromJson(Map<String, dynamic> json) => _$ShippingQuoteModelFromJson(json);

@override final  String courierCode;
@override final  String courierName;
@override final  String serviceCode;
@override final  String serviceName;
@override final  num cost;
@override final  String etd;
@override final  String description;
@override@JsonKey() final  String provider;
@override@JsonKey() final  bool isSimulated;
@override final  String? zone;
@override final  int? totalWeightGrams;
@override final  int? billableWeightKg;

/// Create a copy of ShippingQuoteModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShippingQuoteModelCopyWith<_ShippingQuoteModel> get copyWith => __$ShippingQuoteModelCopyWithImpl<_ShippingQuoteModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShippingQuoteModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShippingQuoteModel&&(identical(other.courierCode, courierCode) || other.courierCode == courierCode)&&(identical(other.courierName, courierName) || other.courierName == courierName)&&(identical(other.serviceCode, serviceCode) || other.serviceCode == serviceCode)&&(identical(other.serviceName, serviceName) || other.serviceName == serviceName)&&(identical(other.cost, cost) || other.cost == cost)&&(identical(other.etd, etd) || other.etd == etd)&&(identical(other.description, description) || other.description == description)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.isSimulated, isSimulated) || other.isSimulated == isSimulated)&&(identical(other.zone, zone) || other.zone == zone)&&(identical(other.totalWeightGrams, totalWeightGrams) || other.totalWeightGrams == totalWeightGrams)&&(identical(other.billableWeightKg, billableWeightKg) || other.billableWeightKg == billableWeightKg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,courierCode,courierName,serviceCode,serviceName,cost,etd,description,provider,isSimulated,zone,totalWeightGrams,billableWeightKg);
}

@override
String toString() {
    return 'ShippingQuoteModel(courierCode: $courierCode, courierName: $courierName, serviceCode: $serviceCode, serviceName: $serviceName, cost: $cost, etd: $etd, description: $description, provider: $provider, isSimulated: $isSimulated, zone: $zone, totalWeightGrams: $totalWeightGrams, billableWeightKg: $billableWeightKg)';
}


}

/// @nodoc
abstract mixin class _$ShippingQuoteModelCopyWith<$Res> implements $ShippingQuoteModelCopyWith<$Res> {
  factory _$ShippingQuoteModelCopyWith(_ShippingQuoteModel value, $Res Function(_ShippingQuoteModel) _then) = __$ShippingQuoteModelCopyWithImpl;
@override @useResult
$Res call({
 String courierCode, String courierName, String serviceCode, String serviceName, num cost, String etd, String description, String provider, bool isSimulated, String? zone, int? totalWeightGrams, int? billableWeightKg
});




}
/// @nodoc
class __$ShippingQuoteModelCopyWithImpl<$Res>
    implements _$ShippingQuoteModelCopyWith<$Res> {
  __$ShippingQuoteModelCopyWithImpl(this._self, this._then);

  final _ShippingQuoteModel _self;
  final $Res Function(_ShippingQuoteModel) _then;

/// Create a copy of ShippingQuoteModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? courierCode = null,Object? courierName = null,Object? serviceCode = null,Object? serviceName = null,Object? cost = null,Object? etd = null,Object? description = null,Object? provider = null,Object? isSimulated = null,Object? zone = freezed,Object? totalWeightGrams = freezed,Object? billableWeightKg = freezed,}) {
  return _then(_ShippingQuoteModel(
courierCode: null == courierCode ? _self.courierCode : courierCode // ignore: cast_nullable_to_non_nullable
as String,courierName: null == courierName ? _self.courierName : courierName // ignore: cast_nullable_to_non_nullable
as String,serviceCode: null == serviceCode ? _self.serviceCode : serviceCode // ignore: cast_nullable_to_non_nullable
as String,serviceName: null == serviceName ? _self.serviceName : serviceName // ignore: cast_nullable_to_non_nullable
as String,cost: null == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as num,etd: null == etd ? _self.etd : etd // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,isSimulated: null == isSimulated ? _self.isSimulated : isSimulated // ignore: cast_nullable_to_non_nullable
as bool,zone: freezed == zone ? _self.zone : zone // ignore: cast_nullable_to_non_nullable
as String?,totalWeightGrams: freezed == totalWeightGrams ? _self.totalWeightGrams : totalWeightGrams // ignore: cast_nullable_to_non_nullable
as int?,billableWeightKg: freezed == billableWeightKg ? _self.billableWeightKg : billableWeightKg // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
