// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'checkout_quote_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CheckoutQuoteModel {

 String? get quoteId; DateTime? get expiresAt; int? get totalWeightGrams; int? get billableWeightKg; bool get isSimulated; String get shippingProvider; num get subtotal; num get shippingFee; ShippingQuoteModel get shippingOption; num get discountAmount; num get totalAmount; String get currency;
/// Create a copy of CheckoutQuoteModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckoutQuoteModelCopyWith<CheckoutQuoteModel> get copyWith => _$CheckoutQuoteModelCopyWithImpl<CheckoutQuoteModel>(this as CheckoutQuoteModel, _$identity);

  /// Serializes this CheckoutQuoteModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CheckoutQuoteModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckoutQuoteModel&&(identical(other.quoteId, _this.quoteId) || other.quoteId == _this.quoteId)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.totalWeightGrams, _this.totalWeightGrams) || other.totalWeightGrams == _this.totalWeightGrams)&&(identical(other.billableWeightKg, _this.billableWeightKg) || other.billableWeightKg == _this.billableWeightKg)&&(identical(other.isSimulated, _this.isSimulated) || other.isSimulated == _this.isSimulated)&&(identical(other.shippingProvider, _this.shippingProvider) || other.shippingProvider == _this.shippingProvider)&&(identical(other.subtotal, _this.subtotal) || other.subtotal == _this.subtotal)&&(identical(other.shippingFee, _this.shippingFee) || other.shippingFee == _this.shippingFee)&&(identical(other.shippingOption, _this.shippingOption) || other.shippingOption == _this.shippingOption)&&(identical(other.discountAmount, _this.discountAmount) || other.discountAmount == _this.discountAmount)&&(identical(other.totalAmount, _this.totalAmount) || other.totalAmount == _this.totalAmount)&&(identical(other.currency, _this.currency) || other.currency == _this.currency));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CheckoutQuoteModel;
  return Object.hash(runtimeType,_this.quoteId,_this.expiresAt,_this.totalWeightGrams,_this.billableWeightKg,_this.isSimulated,_this.shippingProvider,_this.subtotal,_this.shippingFee,_this.shippingOption,_this.discountAmount,_this.totalAmount,_this.currency);
}

@override
String toString() {
  final _this = this as CheckoutQuoteModel;
  return 'CheckoutQuoteModel(quoteId: ${_this.quoteId}, expiresAt: ${_this.expiresAt}, totalWeightGrams: ${_this.totalWeightGrams}, billableWeightKg: ${_this.billableWeightKg}, isSimulated: ${_this.isSimulated}, shippingProvider: ${_this.shippingProvider}, subtotal: ${_this.subtotal}, shippingFee: ${_this.shippingFee}, shippingOption: ${_this.shippingOption}, discountAmount: ${_this.discountAmount}, totalAmount: ${_this.totalAmount}, currency: ${_this.currency})';
}


}

/// @nodoc
abstract mixin class $CheckoutQuoteModelCopyWith<$Res>  {
  factory $CheckoutQuoteModelCopyWith(CheckoutQuoteModel value, $Res Function(CheckoutQuoteModel) _then) = _$CheckoutQuoteModelCopyWithImpl;
@useResult
$Res call({
 String? quoteId, DateTime? expiresAt, int? totalWeightGrams, int? billableWeightKg, bool isSimulated, String shippingProvider, num subtotal, num shippingFee, ShippingQuoteModel shippingOption, num discountAmount, num totalAmount, String currency
});


$ShippingQuoteModelCopyWith<$Res> get shippingOption;

}
/// @nodoc
class _$CheckoutQuoteModelCopyWithImpl<$Res>
    implements $CheckoutQuoteModelCopyWith<$Res> {
  _$CheckoutQuoteModelCopyWithImpl(this._self, this._then);

  final CheckoutQuoteModel _self;
  final $Res Function(CheckoutQuoteModel) _then;

/// Create a copy of CheckoutQuoteModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? quoteId = freezed,Object? expiresAt = freezed,Object? totalWeightGrams = freezed,Object? billableWeightKg = freezed,Object? isSimulated = null,Object? shippingProvider = null,Object? subtotal = null,Object? shippingFee = null,Object? shippingOption = null,Object? discountAmount = null,Object? totalAmount = null,Object? currency = null,}) {
  return _then(CheckoutQuoteModel(
quoteId: freezed == quoteId ? _self.quoteId : quoteId // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,totalWeightGrams: freezed == totalWeightGrams ? _self.totalWeightGrams : totalWeightGrams // ignore: cast_nullable_to_non_nullable
as int?,billableWeightKg: freezed == billableWeightKg ? _self.billableWeightKg : billableWeightKg // ignore: cast_nullable_to_non_nullable
as int?,isSimulated: null == isSimulated ? _self.isSimulated : isSimulated // ignore: cast_nullable_to_non_nullable
as bool,shippingProvider: null == shippingProvider ? _self.shippingProvider : shippingProvider // ignore: cast_nullable_to_non_nullable
as String,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as num,shippingFee: null == shippingFee ? _self.shippingFee : shippingFee // ignore: cast_nullable_to_non_nullable
as num,shippingOption: null == shippingOption ? _self.shippingOption : shippingOption // ignore: cast_nullable_to_non_nullable
as ShippingQuoteModel,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as num,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as num,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of CheckoutQuoteModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShippingQuoteModelCopyWith<$Res> get shippingOption {
  
  return $ShippingQuoteModelCopyWith<$Res>(_self.shippingOption, (value) {
    return _then(_self.copyWith(shippingOption: value));
  });
}
}


/// Adds pattern-matching-related methods to [CheckoutQuoteModel].
extension CheckoutQuoteModelPatterns on CheckoutQuoteModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckoutQuoteModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckoutQuoteModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckoutQuoteModel value)  $default,){
final _that = this;
switch (_that) {
case _CheckoutQuoteModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckoutQuoteModel value)?  $default,){
final _that = this;
switch (_that) {
case _CheckoutQuoteModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? quoteId,  DateTime? expiresAt,  int? totalWeightGrams,  int? billableWeightKg,  bool isSimulated,  String shippingProvider,  num subtotal,  num shippingFee,  ShippingQuoteModel shippingOption,  num discountAmount,  num totalAmount,  String currency)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckoutQuoteModel() when $default != null:
return $default(_that.quoteId,_that.expiresAt,_that.totalWeightGrams,_that.billableWeightKg,_that.isSimulated,_that.shippingProvider,_that.subtotal,_that.shippingFee,_that.shippingOption,_that.discountAmount,_that.totalAmount,_that.currency);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? quoteId,  DateTime? expiresAt,  int? totalWeightGrams,  int? billableWeightKg,  bool isSimulated,  String shippingProvider,  num subtotal,  num shippingFee,  ShippingQuoteModel shippingOption,  num discountAmount,  num totalAmount,  String currency)  $default,) {final _that = this;
switch (_that) {
case _CheckoutQuoteModel():
return $default(_that.quoteId,_that.expiresAt,_that.totalWeightGrams,_that.billableWeightKg,_that.isSimulated,_that.shippingProvider,_that.subtotal,_that.shippingFee,_that.shippingOption,_that.discountAmount,_that.totalAmount,_that.currency);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? quoteId,  DateTime? expiresAt,  int? totalWeightGrams,  int? billableWeightKg,  bool isSimulated,  String shippingProvider,  num subtotal,  num shippingFee,  ShippingQuoteModel shippingOption,  num discountAmount,  num totalAmount,  String currency)?  $default,) {final _that = this;
switch (_that) {
case _CheckoutQuoteModel() when $default != null:
return $default(_that.quoteId,_that.expiresAt,_that.totalWeightGrams,_that.billableWeightKg,_that.isSimulated,_that.shippingProvider,_that.subtotal,_that.shippingFee,_that.shippingOption,_that.discountAmount,_that.totalAmount,_that.currency);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CheckoutQuoteModel extends CheckoutQuoteModel {
  const _CheckoutQuoteModel({this.quoteId, this.expiresAt, this.totalWeightGrams, this.billableWeightKg, this.isSimulated = true, this.shippingProvider = 'MOCK', required this.subtotal, required this.shippingFee, required this.shippingOption, this.discountAmount = 0, required this.totalAmount, this.currency = 'IDR'}): super._();
  factory _CheckoutQuoteModel.fromJson(Map<String, dynamic> json) => _$CheckoutQuoteModelFromJson(json);

@override final  String? quoteId;
@override final  DateTime? expiresAt;
@override final  int? totalWeightGrams;
@override final  int? billableWeightKg;
@override@JsonKey() final  bool isSimulated;
@override@JsonKey() final  String shippingProvider;
@override final  num subtotal;
@override final  num shippingFee;
@override final  ShippingQuoteModel shippingOption;
@override@JsonKey() final  num discountAmount;
@override final  num totalAmount;
@override@JsonKey() final  String currency;

/// Create a copy of CheckoutQuoteModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckoutQuoteModelCopyWith<_CheckoutQuoteModel> get copyWith => __$CheckoutQuoteModelCopyWithImpl<_CheckoutQuoteModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CheckoutQuoteModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckoutQuoteModel&&(identical(other.quoteId, quoteId) || other.quoteId == quoteId)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.totalWeightGrams, totalWeightGrams) || other.totalWeightGrams == totalWeightGrams)&&(identical(other.billableWeightKg, billableWeightKg) || other.billableWeightKg == billableWeightKg)&&(identical(other.isSimulated, isSimulated) || other.isSimulated == isSimulated)&&(identical(other.shippingProvider, shippingProvider) || other.shippingProvider == shippingProvider)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.shippingFee, shippingFee) || other.shippingFee == shippingFee)&&(identical(other.shippingOption, shippingOption) || other.shippingOption == shippingOption)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.currency, currency) || other.currency == currency));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,quoteId,expiresAt,totalWeightGrams,billableWeightKg,isSimulated,shippingProvider,subtotal,shippingFee,shippingOption,discountAmount,totalAmount,currency);
}

@override
String toString() {
    return 'CheckoutQuoteModel(quoteId: $quoteId, expiresAt: $expiresAt, totalWeightGrams: $totalWeightGrams, billableWeightKg: $billableWeightKg, isSimulated: $isSimulated, shippingProvider: $shippingProvider, subtotal: $subtotal, shippingFee: $shippingFee, shippingOption: $shippingOption, discountAmount: $discountAmount, totalAmount: $totalAmount, currency: $currency)';
}


}

/// @nodoc
abstract mixin class _$CheckoutQuoteModelCopyWith<$Res> implements $CheckoutQuoteModelCopyWith<$Res> {
  factory _$CheckoutQuoteModelCopyWith(_CheckoutQuoteModel value, $Res Function(_CheckoutQuoteModel) _then) = __$CheckoutQuoteModelCopyWithImpl;
@override @useResult
$Res call({
 String? quoteId, DateTime? expiresAt, int? totalWeightGrams, int? billableWeightKg, bool isSimulated, String shippingProvider, num subtotal, num shippingFee, ShippingQuoteModel shippingOption, num discountAmount, num totalAmount, String currency
});


@override $ShippingQuoteModelCopyWith<$Res> get shippingOption;

}
/// @nodoc
class __$CheckoutQuoteModelCopyWithImpl<$Res>
    implements _$CheckoutQuoteModelCopyWith<$Res> {
  __$CheckoutQuoteModelCopyWithImpl(this._self, this._then);

  final _CheckoutQuoteModel _self;
  final $Res Function(_CheckoutQuoteModel) _then;

/// Create a copy of CheckoutQuoteModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? quoteId = freezed,Object? expiresAt = freezed,Object? totalWeightGrams = freezed,Object? billableWeightKg = freezed,Object? isSimulated = null,Object? shippingProvider = null,Object? subtotal = null,Object? shippingFee = null,Object? shippingOption = null,Object? discountAmount = null,Object? totalAmount = null,Object? currency = null,}) {
  return _then(_CheckoutQuoteModel(
quoteId: freezed == quoteId ? _self.quoteId : quoteId // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,totalWeightGrams: freezed == totalWeightGrams ? _self.totalWeightGrams : totalWeightGrams // ignore: cast_nullable_to_non_nullable
as int?,billableWeightKg: freezed == billableWeightKg ? _self.billableWeightKg : billableWeightKg // ignore: cast_nullable_to_non_nullable
as int?,isSimulated: null == isSimulated ? _self.isSimulated : isSimulated // ignore: cast_nullable_to_non_nullable
as bool,shippingProvider: null == shippingProvider ? _self.shippingProvider : shippingProvider // ignore: cast_nullable_to_non_nullable
as String,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as num,shippingFee: null == shippingFee ? _self.shippingFee : shippingFee // ignore: cast_nullable_to_non_nullable
as num,shippingOption: null == shippingOption ? _self.shippingOption : shippingOption // ignore: cast_nullable_to_non_nullable
as ShippingQuoteModel,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as num,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as num,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of CheckoutQuoteModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShippingQuoteModelCopyWith<$Res> get shippingOption {
  
  return $ShippingQuoteModelCopyWith<$Res>(_self.shippingOption, (value) {
    return _then(_self.copyWith(shippingOption: value));
  });
}
}

// dart format on
