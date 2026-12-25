// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OrderItemModel {

 String get id; String get productId; String get variantId; String get productName; String get productSlug; String get sku; String get size; String? get color; num get unitPrice; int get quantity; num get subtotal; String? get imageUrl;
/// Create a copy of OrderItemModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderItemModelCopyWith<OrderItemModel> get copyWith => _$OrderItemModelCopyWithImpl<OrderItemModel>(this as OrderItemModel, _$identity);

  /// Serializes this OrderItemModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrderItemModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderItemModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.variantId, _this.variantId) || other.variantId == _this.variantId)&&(identical(other.productName, _this.productName) || other.productName == _this.productName)&&(identical(other.productSlug, _this.productSlug) || other.productSlug == _this.productSlug)&&(identical(other.sku, _this.sku) || other.sku == _this.sku)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.unitPrice, _this.unitPrice) || other.unitPrice == _this.unitPrice)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.subtotal, _this.subtotal) || other.subtotal == _this.subtotal)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderItemModel;
  return Object.hash(runtimeType,_this.id,_this.productId,_this.variantId,_this.productName,_this.productSlug,_this.sku,_this.size,_this.color,_this.unitPrice,_this.quantity,_this.subtotal,_this.imageUrl);
}

@override
String toString() {
  final _this = this as OrderItemModel;
  return 'OrderItemModel(id: ${_this.id}, productId: ${_this.productId}, variantId: ${_this.variantId}, productName: ${_this.productName}, productSlug: ${_this.productSlug}, sku: ${_this.sku}, size: ${_this.size}, color: ${_this.color}, unitPrice: ${_this.unitPrice}, quantity: ${_this.quantity}, subtotal: ${_this.subtotal}, imageUrl: ${_this.imageUrl})';
}


}

/// @nodoc
abstract mixin class $OrderItemModelCopyWith<$Res>  {
  factory $OrderItemModelCopyWith(OrderItemModel value, $Res Function(OrderItemModel) _then) = _$OrderItemModelCopyWithImpl;
@useResult
$Res call({
 String id, String productId, String variantId, String productName, String productSlug, String sku, String size, String? color, num unitPrice, int quantity, num subtotal, String? imageUrl
});




}
/// @nodoc
class _$OrderItemModelCopyWithImpl<$Res>
    implements $OrderItemModelCopyWith<$Res> {
  _$OrderItemModelCopyWithImpl(this._self, this._then);

  final OrderItemModel _self;
  final $Res Function(OrderItemModel) _then;

/// Create a copy of OrderItemModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? productId = null,Object? variantId = null,Object? productName = null,Object? productSlug = null,Object? sku = null,Object? size = null,Object? color = freezed,Object? unitPrice = null,Object? quantity = null,Object? subtotal = null,Object? imageUrl = freezed,}) {
  return _then(OrderItemModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,variantId: null == variantId ? _self.variantId : variantId // ignore: cast_nullable_to_non_nullable
as String,productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,productSlug: null == productSlug ? _self.productSlug : productSlug // ignore: cast_nullable_to_non_nullable
as String,sku: null == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as num,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as num,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderItemModel].
extension OrderItemModelPatterns on OrderItemModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderItemModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderItemModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderItemModel value)  $default,){
final _that = this;
switch (_that) {
case _OrderItemModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderItemModel value)?  $default,){
final _that = this;
switch (_that) {
case _OrderItemModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String productId,  String variantId,  String productName,  String productSlug,  String sku,  String size,  String? color,  num unitPrice,  int quantity,  num subtotal,  String? imageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderItemModel() when $default != null:
return $default(_that.id,_that.productId,_that.variantId,_that.productName,_that.productSlug,_that.sku,_that.size,_that.color,_that.unitPrice,_that.quantity,_that.subtotal,_that.imageUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String productId,  String variantId,  String productName,  String productSlug,  String sku,  String size,  String? color,  num unitPrice,  int quantity,  num subtotal,  String? imageUrl)  $default,) {final _that = this;
switch (_that) {
case _OrderItemModel():
return $default(_that.id,_that.productId,_that.variantId,_that.productName,_that.productSlug,_that.sku,_that.size,_that.color,_that.unitPrice,_that.quantity,_that.subtotal,_that.imageUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String productId,  String variantId,  String productName,  String productSlug,  String sku,  String size,  String? color,  num unitPrice,  int quantity,  num subtotal,  String? imageUrl)?  $default,) {final _that = this;
switch (_that) {
case _OrderItemModel() when $default != null:
return $default(_that.id,_that.productId,_that.variantId,_that.productName,_that.productSlug,_that.sku,_that.size,_that.color,_that.unitPrice,_that.quantity,_that.subtotal,_that.imageUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderItemModel implements OrderItemModel {
  const _OrderItemModel({required this.id, required this.productId, required this.variantId, required this.productName, required this.productSlug, required this.sku, required this.size, this.color, required this.unitPrice, required this.quantity, required this.subtotal, this.imageUrl});
  factory _OrderItemModel.fromJson(Map<String, dynamic> json) => _$OrderItemModelFromJson(json);

@override final  String id;
@override final  String productId;
@override final  String variantId;
@override final  String productName;
@override final  String productSlug;
@override final  String sku;
@override final  String size;
@override final  String? color;
@override final  num unitPrice;
@override final  int quantity;
@override final  num subtotal;
@override final  String? imageUrl;

/// Create a copy of OrderItemModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderItemModelCopyWith<_OrderItemModel> get copyWith => __$OrderItemModelCopyWithImpl<_OrderItemModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderItemModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderItemModel&&(identical(other.id, id) || other.id == id)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.variantId, variantId) || other.variantId == variantId)&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.productSlug, productSlug) || other.productSlug == productSlug)&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.size, size) || other.size == size)&&(identical(other.color, color) || other.color == color)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,productId,variantId,productName,productSlug,sku,size,color,unitPrice,quantity,subtotal,imageUrl);
}

@override
String toString() {
    return 'OrderItemModel(id: $id, productId: $productId, variantId: $variantId, productName: $productName, productSlug: $productSlug, sku: $sku, size: $size, color: $color, unitPrice: $unitPrice, quantity: $quantity, subtotal: $subtotal, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class _$OrderItemModelCopyWith<$Res> implements $OrderItemModelCopyWith<$Res> {
  factory _$OrderItemModelCopyWith(_OrderItemModel value, $Res Function(_OrderItemModel) _then) = __$OrderItemModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String productId, String variantId, String productName, String productSlug, String sku, String size, String? color, num unitPrice, int quantity, num subtotal, String? imageUrl
});




}
/// @nodoc
class __$OrderItemModelCopyWithImpl<$Res>
    implements _$OrderItemModelCopyWith<$Res> {
  __$OrderItemModelCopyWithImpl(this._self, this._then);

  final _OrderItemModel _self;
  final $Res Function(_OrderItemModel) _then;

/// Create a copy of OrderItemModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? productId = null,Object? variantId = null,Object? productName = null,Object? productSlug = null,Object? sku = null,Object? size = null,Object? color = freezed,Object? unitPrice = null,Object? quantity = null,Object? subtotal = null,Object? imageUrl = freezed,}) {
  return _then(_OrderItemModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,variantId: null == variantId ? _self.variantId : variantId // ignore: cast_nullable_to_non_nullable
as String,productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,productSlug: null == productSlug ? _self.productSlug : productSlug // ignore: cast_nullable_to_non_nullable
as String,sku: null == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as num,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as num,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$OrderPaymentSummaryModel {

 String get id; String get referenceId; String get provider; String get status; int? get attemptNumber; String? get hostedUrl; DateTime? get expiresAt; DateTime? get paidAt; String? get failureReason;
/// Create a copy of OrderPaymentSummaryModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderPaymentSummaryModelCopyWith<OrderPaymentSummaryModel> get copyWith => _$OrderPaymentSummaryModelCopyWithImpl<OrderPaymentSummaryModel>(this as OrderPaymentSummaryModel, _$identity);

  /// Serializes this OrderPaymentSummaryModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrderPaymentSummaryModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderPaymentSummaryModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.referenceId, _this.referenceId) || other.referenceId == _this.referenceId)&&(identical(other.provider, _this.provider) || other.provider == _this.provider)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.attemptNumber, _this.attemptNumber) || other.attemptNumber == _this.attemptNumber)&&(identical(other.hostedUrl, _this.hostedUrl) || other.hostedUrl == _this.hostedUrl)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.paidAt, _this.paidAt) || other.paidAt == _this.paidAt)&&(identical(other.failureReason, _this.failureReason) || other.failureReason == _this.failureReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderPaymentSummaryModel;
  return Object.hash(runtimeType,_this.id,_this.referenceId,_this.provider,_this.status,_this.attemptNumber,_this.hostedUrl,_this.expiresAt,_this.paidAt,_this.failureReason);
}

@override
String toString() {
  final _this = this as OrderPaymentSummaryModel;
  return 'OrderPaymentSummaryModel(id: ${_this.id}, referenceId: ${_this.referenceId}, provider: ${_this.provider}, status: ${_this.status}, attemptNumber: ${_this.attemptNumber}, hostedUrl: ${_this.hostedUrl}, expiresAt: ${_this.expiresAt}, paidAt: ${_this.paidAt}, failureReason: ${_this.failureReason})';
}


}

/// @nodoc
abstract mixin class $OrderPaymentSummaryModelCopyWith<$Res>  {
  factory $OrderPaymentSummaryModelCopyWith(OrderPaymentSummaryModel value, $Res Function(OrderPaymentSummaryModel) _then) = _$OrderPaymentSummaryModelCopyWithImpl;
@useResult
$Res call({
 String id, String referenceId, String provider, String status, int? attemptNumber, String? hostedUrl, DateTime? expiresAt, DateTime? paidAt, String? failureReason
});




}
/// @nodoc
class _$OrderPaymentSummaryModelCopyWithImpl<$Res>
    implements $OrderPaymentSummaryModelCopyWith<$Res> {
  _$OrderPaymentSummaryModelCopyWithImpl(this._self, this._then);

  final OrderPaymentSummaryModel _self;
  final $Res Function(OrderPaymentSummaryModel) _then;

/// Create a copy of OrderPaymentSummaryModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? referenceId = null,Object? provider = null,Object? status = null,Object? attemptNumber = freezed,Object? hostedUrl = freezed,Object? expiresAt = freezed,Object? paidAt = freezed,Object? failureReason = freezed,}) {
  return _then(OrderPaymentSummaryModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,referenceId: null == referenceId ? _self.referenceId : referenceId // ignore: cast_nullable_to_non_nullable
as String,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,attemptNumber: freezed == attemptNumber ? _self.attemptNumber : attemptNumber // ignore: cast_nullable_to_non_nullable
as int?,hostedUrl: freezed == hostedUrl ? _self.hostedUrl : hostedUrl // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,failureReason: freezed == failureReason ? _self.failureReason : failureReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderPaymentSummaryModel].
extension OrderPaymentSummaryModelPatterns on OrderPaymentSummaryModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderPaymentSummaryModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderPaymentSummaryModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderPaymentSummaryModel value)  $default,){
final _that = this;
switch (_that) {
case _OrderPaymentSummaryModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderPaymentSummaryModel value)?  $default,){
final _that = this;
switch (_that) {
case _OrderPaymentSummaryModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String referenceId,  String provider,  String status,  int? attemptNumber,  String? hostedUrl,  DateTime? expiresAt,  DateTime? paidAt,  String? failureReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderPaymentSummaryModel() when $default != null:
return $default(_that.id,_that.referenceId,_that.provider,_that.status,_that.attemptNumber,_that.hostedUrl,_that.expiresAt,_that.paidAt,_that.failureReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String referenceId,  String provider,  String status,  int? attemptNumber,  String? hostedUrl,  DateTime? expiresAt,  DateTime? paidAt,  String? failureReason)  $default,) {final _that = this;
switch (_that) {
case _OrderPaymentSummaryModel():
return $default(_that.id,_that.referenceId,_that.provider,_that.status,_that.attemptNumber,_that.hostedUrl,_that.expiresAt,_that.paidAt,_that.failureReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String referenceId,  String provider,  String status,  int? attemptNumber,  String? hostedUrl,  DateTime? expiresAt,  DateTime? paidAt,  String? failureReason)?  $default,) {final _that = this;
switch (_that) {
case _OrderPaymentSummaryModel() when $default != null:
return $default(_that.id,_that.referenceId,_that.provider,_that.status,_that.attemptNumber,_that.hostedUrl,_that.expiresAt,_that.paidAt,_that.failureReason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderPaymentSummaryModel implements OrderPaymentSummaryModel {
  const _OrderPaymentSummaryModel({required this.id, required this.referenceId, required this.provider, required this.status, this.attemptNumber, this.hostedUrl, this.expiresAt, this.paidAt, this.failureReason});
  factory _OrderPaymentSummaryModel.fromJson(Map<String, dynamic> json) => _$OrderPaymentSummaryModelFromJson(json);

@override final  String id;
@override final  String referenceId;
@override final  String provider;
@override final  String status;
@override final  int? attemptNumber;
@override final  String? hostedUrl;
@override final  DateTime? expiresAt;
@override final  DateTime? paidAt;
@override final  String? failureReason;

/// Create a copy of OrderPaymentSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderPaymentSummaryModelCopyWith<_OrderPaymentSummaryModel> get copyWith => __$OrderPaymentSummaryModelCopyWithImpl<_OrderPaymentSummaryModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderPaymentSummaryModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderPaymentSummaryModel&&(identical(other.id, id) || other.id == id)&&(identical(other.referenceId, referenceId) || other.referenceId == referenceId)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.status, status) || other.status == status)&&(identical(other.attemptNumber, attemptNumber) || other.attemptNumber == attemptNumber)&&(identical(other.hostedUrl, hostedUrl) || other.hostedUrl == hostedUrl)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt)&&(identical(other.failureReason, failureReason) || other.failureReason == failureReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,referenceId,provider,status,attemptNumber,hostedUrl,expiresAt,paidAt,failureReason);
}

@override
String toString() {
    return 'OrderPaymentSummaryModel(id: $id, referenceId: $referenceId, provider: $provider, status: $status, attemptNumber: $attemptNumber, hostedUrl: $hostedUrl, expiresAt: $expiresAt, paidAt: $paidAt, failureReason: $failureReason)';
}


}

/// @nodoc
abstract mixin class _$OrderPaymentSummaryModelCopyWith<$Res> implements $OrderPaymentSummaryModelCopyWith<$Res> {
  factory _$OrderPaymentSummaryModelCopyWith(_OrderPaymentSummaryModel value, $Res Function(_OrderPaymentSummaryModel) _then) = __$OrderPaymentSummaryModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String referenceId, String provider, String status, int? attemptNumber, String? hostedUrl, DateTime? expiresAt, DateTime? paidAt, String? failureReason
});




}
/// @nodoc
class __$OrderPaymentSummaryModelCopyWithImpl<$Res>
    implements _$OrderPaymentSummaryModelCopyWith<$Res> {
  __$OrderPaymentSummaryModelCopyWithImpl(this._self, this._then);

  final _OrderPaymentSummaryModel _self;
  final $Res Function(_OrderPaymentSummaryModel) _then;

/// Create a copy of OrderPaymentSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? referenceId = null,Object? provider = null,Object? status = null,Object? attemptNumber = freezed,Object? hostedUrl = freezed,Object? expiresAt = freezed,Object? paidAt = freezed,Object? failureReason = freezed,}) {
  return _then(_OrderPaymentSummaryModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,referenceId: null == referenceId ? _self.referenceId : referenceId // ignore: cast_nullable_to_non_nullable
as String,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,attemptNumber: freezed == attemptNumber ? _self.attemptNumber : attemptNumber // ignore: cast_nullable_to_non_nullable
as int?,hostedUrl: freezed == hostedUrl ? _self.hostedUrl : hostedUrl // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,failureReason: freezed == failureReason ? _self.failureReason : failureReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$OrderShipmentSummaryModel {

 String get id; String get provider; String? get courierCode; String? get serviceCode; String get status; String? get trackingNumber; bool get isSimulated; String? get etd; List<Map<String, dynamic>> get trackingEvents; DateTime? get shippedAt; DateTime? get deliveredAt;
/// Create a copy of OrderShipmentSummaryModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderShipmentSummaryModelCopyWith<OrderShipmentSummaryModel> get copyWith => _$OrderShipmentSummaryModelCopyWithImpl<OrderShipmentSummaryModel>(this as OrderShipmentSummaryModel, _$identity);

  /// Serializes this OrderShipmentSummaryModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrderShipmentSummaryModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderShipmentSummaryModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.provider, _this.provider) || other.provider == _this.provider)&&(identical(other.courierCode, _this.courierCode) || other.courierCode == _this.courierCode)&&(identical(other.serviceCode, _this.serviceCode) || other.serviceCode == _this.serviceCode)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.trackingNumber, _this.trackingNumber) || other.trackingNumber == _this.trackingNumber)&&(identical(other.isSimulated, _this.isSimulated) || other.isSimulated == _this.isSimulated)&&(identical(other.etd, _this.etd) || other.etd == _this.etd)&&const DeepCollectionEquality().equals(other.trackingEvents, _this.trackingEvents)&&(identical(other.shippedAt, _this.shippedAt) || other.shippedAt == _this.shippedAt)&&(identical(other.deliveredAt, _this.deliveredAt) || other.deliveredAt == _this.deliveredAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderShipmentSummaryModel;
  return Object.hash(runtimeType,_this.id,_this.provider,_this.courierCode,_this.serviceCode,_this.status,_this.trackingNumber,_this.isSimulated,_this.etd,const DeepCollectionEquality().hash(_this.trackingEvents),_this.shippedAt,_this.deliveredAt);
}

@override
String toString() {
  final _this = this as OrderShipmentSummaryModel;
  return 'OrderShipmentSummaryModel(id: ${_this.id}, provider: ${_this.provider}, courierCode: ${_this.courierCode}, serviceCode: ${_this.serviceCode}, status: ${_this.status}, trackingNumber: ${_this.trackingNumber}, isSimulated: ${_this.isSimulated}, etd: ${_this.etd}, trackingEvents: ${_this.trackingEvents}, shippedAt: ${_this.shippedAt}, deliveredAt: ${_this.deliveredAt})';
}


}

/// @nodoc
abstract mixin class $OrderShipmentSummaryModelCopyWith<$Res>  {
  factory $OrderShipmentSummaryModelCopyWith(OrderShipmentSummaryModel value, $Res Function(OrderShipmentSummaryModel) _then) = _$OrderShipmentSummaryModelCopyWithImpl;
@useResult
$Res call({
 String id, String provider, String? courierCode, String? serviceCode, String status, String? trackingNumber, bool isSimulated, String? etd, List<Map<String, dynamic>> trackingEvents, DateTime? shippedAt, DateTime? deliveredAt
});




}
/// @nodoc
class _$OrderShipmentSummaryModelCopyWithImpl<$Res>
    implements $OrderShipmentSummaryModelCopyWith<$Res> {
  _$OrderShipmentSummaryModelCopyWithImpl(this._self, this._then);

  final OrderShipmentSummaryModel _self;
  final $Res Function(OrderShipmentSummaryModel) _then;

/// Create a copy of OrderShipmentSummaryModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? provider = null,Object? courierCode = freezed,Object? serviceCode = freezed,Object? status = null,Object? trackingNumber = freezed,Object? isSimulated = null,Object? etd = freezed,Object? trackingEvents = null,Object? shippedAt = freezed,Object? deliveredAt = freezed,}) {
  return _then(OrderShipmentSummaryModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,courierCode: freezed == courierCode ? _self.courierCode : courierCode // ignore: cast_nullable_to_non_nullable
as String?,serviceCode: freezed == serviceCode ? _self.serviceCode : serviceCode // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,trackingNumber: freezed == trackingNumber ? _self.trackingNumber : trackingNumber // ignore: cast_nullable_to_non_nullable
as String?,isSimulated: null == isSimulated ? _self.isSimulated : isSimulated // ignore: cast_nullable_to_non_nullable
as bool,etd: freezed == etd ? _self.etd : etd // ignore: cast_nullable_to_non_nullable
as String?,trackingEvents: null == trackingEvents ? _self.trackingEvents : trackingEvents // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,shippedAt: freezed == shippedAt ? _self.shippedAt : shippedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deliveredAt: freezed == deliveredAt ? _self.deliveredAt : deliveredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderShipmentSummaryModel].
extension OrderShipmentSummaryModelPatterns on OrderShipmentSummaryModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderShipmentSummaryModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderShipmentSummaryModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderShipmentSummaryModel value)  $default,){
final _that = this;
switch (_that) {
case _OrderShipmentSummaryModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderShipmentSummaryModel value)?  $default,){
final _that = this;
switch (_that) {
case _OrderShipmentSummaryModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String provider,  String? courierCode,  String? serviceCode,  String status,  String? trackingNumber,  bool isSimulated,  String? etd,  List<Map<String, dynamic>> trackingEvents,  DateTime? shippedAt,  DateTime? deliveredAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderShipmentSummaryModel() when $default != null:
return $default(_that.id,_that.provider,_that.courierCode,_that.serviceCode,_that.status,_that.trackingNumber,_that.isSimulated,_that.etd,_that.trackingEvents,_that.shippedAt,_that.deliveredAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String provider,  String? courierCode,  String? serviceCode,  String status,  String? trackingNumber,  bool isSimulated,  String? etd,  List<Map<String, dynamic>> trackingEvents,  DateTime? shippedAt,  DateTime? deliveredAt)  $default,) {final _that = this;
switch (_that) {
case _OrderShipmentSummaryModel():
return $default(_that.id,_that.provider,_that.courierCode,_that.serviceCode,_that.status,_that.trackingNumber,_that.isSimulated,_that.etd,_that.trackingEvents,_that.shippedAt,_that.deliveredAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String provider,  String? courierCode,  String? serviceCode,  String status,  String? trackingNumber,  bool isSimulated,  String? etd,  List<Map<String, dynamic>> trackingEvents,  DateTime? shippedAt,  DateTime? deliveredAt)?  $default,) {final _that = this;
switch (_that) {
case _OrderShipmentSummaryModel() when $default != null:
return $default(_that.id,_that.provider,_that.courierCode,_that.serviceCode,_that.status,_that.trackingNumber,_that.isSimulated,_that.etd,_that.trackingEvents,_that.shippedAt,_that.deliveredAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderShipmentSummaryModel implements OrderShipmentSummaryModel {
  const _OrderShipmentSummaryModel({required this.id, this.provider = 'MOCK', this.courierCode, this.serviceCode, required this.status, this.trackingNumber, this.isSimulated = true, this.etd,  List<Map<String, dynamic>> trackingEvents = const <Map<String, dynamic>>[], this.shippedAt, this.deliveredAt}): _trackingEvents = trackingEvents;
  factory _OrderShipmentSummaryModel.fromJson(Map<String, dynamic> json) => _$OrderShipmentSummaryModelFromJson(json);

@override final  String id;
@override@JsonKey() final  String provider;
@override final  String? courierCode;
@override final  String? serviceCode;
@override final  String status;
@override final  String? trackingNumber;
@override@JsonKey() final  bool isSimulated;
@override final  String? etd;
 final  List<Map<String, dynamic>> _trackingEvents;
@override@JsonKey() List<Map<String, dynamic>> get trackingEvents {
  if (_trackingEvents is EqualUnmodifiableListView) return _trackingEvents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_trackingEvents);
}

@override final  DateTime? shippedAt;
@override final  DateTime? deliveredAt;

/// Create a copy of OrderShipmentSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderShipmentSummaryModelCopyWith<_OrderShipmentSummaryModel> get copyWith => __$OrderShipmentSummaryModelCopyWithImpl<_OrderShipmentSummaryModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderShipmentSummaryModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderShipmentSummaryModel&&(identical(other.id, id) || other.id == id)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.courierCode, courierCode) || other.courierCode == courierCode)&&(identical(other.serviceCode, serviceCode) || other.serviceCode == serviceCode)&&(identical(other.status, status) || other.status == status)&&(identical(other.trackingNumber, trackingNumber) || other.trackingNumber == trackingNumber)&&(identical(other.isSimulated, isSimulated) || other.isSimulated == isSimulated)&&(identical(other.etd, etd) || other.etd == etd)&&const DeepCollectionEquality().equals(other.trackingEvents, _trackingEvents)&&(identical(other.shippedAt, shippedAt) || other.shippedAt == shippedAt)&&(identical(other.deliveredAt, deliveredAt) || other.deliveredAt == deliveredAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,provider,courierCode,serviceCode,status,trackingNumber,isSimulated,etd,const DeepCollectionEquality().hash(_trackingEvents),shippedAt,deliveredAt);
}

@override
String toString() {
    return 'OrderShipmentSummaryModel(id: $id, provider: $provider, courierCode: $courierCode, serviceCode: $serviceCode, status: $status, trackingNumber: $trackingNumber, isSimulated: $isSimulated, etd: $etd, trackingEvents: $trackingEvents, shippedAt: $shippedAt, deliveredAt: $deliveredAt)';
}


}

/// @nodoc
abstract mixin class _$OrderShipmentSummaryModelCopyWith<$Res> implements $OrderShipmentSummaryModelCopyWith<$Res> {
  factory _$OrderShipmentSummaryModelCopyWith(_OrderShipmentSummaryModel value, $Res Function(_OrderShipmentSummaryModel) _then) = __$OrderShipmentSummaryModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String provider, String? courierCode, String? serviceCode, String status, String? trackingNumber, bool isSimulated, String? etd, List<Map<String, dynamic>> trackingEvents, DateTime? shippedAt, DateTime? deliveredAt
});




}
/// @nodoc
class __$OrderShipmentSummaryModelCopyWithImpl<$Res>
    implements _$OrderShipmentSummaryModelCopyWith<$Res> {
  __$OrderShipmentSummaryModelCopyWithImpl(this._self, this._then);

  final _OrderShipmentSummaryModel _self;
  final $Res Function(_OrderShipmentSummaryModel) _then;

/// Create a copy of OrderShipmentSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? provider = null,Object? courierCode = freezed,Object? serviceCode = freezed,Object? status = null,Object? trackingNumber = freezed,Object? isSimulated = null,Object? etd = freezed,Object? trackingEvents = null,Object? shippedAt = freezed,Object? deliveredAt = freezed,}) {
  return _then(_OrderShipmentSummaryModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,courierCode: freezed == courierCode ? _self.courierCode : courierCode // ignore: cast_nullable_to_non_nullable
as String?,serviceCode: freezed == serviceCode ? _self.serviceCode : serviceCode // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,trackingNumber: freezed == trackingNumber ? _self.trackingNumber : trackingNumber // ignore: cast_nullable_to_non_nullable
as String?,isSimulated: null == isSimulated ? _self.isSimulated : isSimulated // ignore: cast_nullable_to_non_nullable
as bool,etd: freezed == etd ? _self.etd : etd // ignore: cast_nullable_to_non_nullable
as String?,trackingEvents: null == trackingEvents ? _self._trackingEvents : trackingEvents // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,shippedAt: freezed == shippedAt ? _self.shippedAt : shippedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deliveredAt: freezed == deliveredAt ? _self.deliveredAt : deliveredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$OrderModel {

 String get id; String get orderNumber; String get status; String get currency; num get subtotal; num get shippingFee; num get discountAmount; num get totalAmount; String get shippingProvider; String get shippingService; int? get shippingWeightGrams; String? get shippingEtd; OrderShipmentSummaryModel? get shipment; Map<String, dynamic>? get shippingAddress; String? get notes; List<OrderItemModel> get items; int? get itemsCount; String? get firstItemName; String? get firstItemImage; DateTime? get paymentExpiresAt; DateTime? get paidAt; DateTime? get cancelledAt; OrderPaymentSummaryModel? get latestPayment; DateTime? get createdAt; DateTime? get updatedAt;
/// Create a copy of OrderModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderModelCopyWith<OrderModel> get copyWith => _$OrderModelCopyWithImpl<OrderModel>(this as OrderModel, _$identity);

  /// Serializes this OrderModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrderModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.orderNumber, _this.orderNumber) || other.orderNumber == _this.orderNumber)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.subtotal, _this.subtotal) || other.subtotal == _this.subtotal)&&(identical(other.shippingFee, _this.shippingFee) || other.shippingFee == _this.shippingFee)&&(identical(other.discountAmount, _this.discountAmount) || other.discountAmount == _this.discountAmount)&&(identical(other.totalAmount, _this.totalAmount) || other.totalAmount == _this.totalAmount)&&(identical(other.shippingProvider, _this.shippingProvider) || other.shippingProvider == _this.shippingProvider)&&(identical(other.shippingService, _this.shippingService) || other.shippingService == _this.shippingService)&&(identical(other.shippingWeightGrams, _this.shippingWeightGrams) || other.shippingWeightGrams == _this.shippingWeightGrams)&&(identical(other.shippingEtd, _this.shippingEtd) || other.shippingEtd == _this.shippingEtd)&&(identical(other.shipment, _this.shipment) || other.shipment == _this.shipment)&&const DeepCollectionEquality().equals(other.shippingAddress, _this.shippingAddress)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.itemsCount, _this.itemsCount) || other.itemsCount == _this.itemsCount)&&(identical(other.firstItemName, _this.firstItemName) || other.firstItemName == _this.firstItemName)&&(identical(other.firstItemImage, _this.firstItemImage) || other.firstItemImage == _this.firstItemImage)&&(identical(other.paymentExpiresAt, _this.paymentExpiresAt) || other.paymentExpiresAt == _this.paymentExpiresAt)&&(identical(other.paidAt, _this.paidAt) || other.paidAt == _this.paidAt)&&(identical(other.cancelledAt, _this.cancelledAt) || other.cancelledAt == _this.cancelledAt)&&(identical(other.latestPayment, _this.latestPayment) || other.latestPayment == _this.latestPayment)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderModel;
  return Object.hashAll([runtimeType,_this.id,_this.orderNumber,_this.status,_this.currency,_this.subtotal,_this.shippingFee,_this.discountAmount,_this.totalAmount,_this.shippingProvider,_this.shippingService,_this.shippingWeightGrams,_this.shippingEtd,_this.shipment,const DeepCollectionEquality().hash(_this.shippingAddress),_this.notes,const DeepCollectionEquality().hash(_this.items),_this.itemsCount,_this.firstItemName,_this.firstItemImage,_this.paymentExpiresAt,_this.paidAt,_this.cancelledAt,_this.latestPayment,_this.createdAt,_this.updatedAt]);
}

@override
String toString() {
  final _this = this as OrderModel;
  return 'OrderModel(id: ${_this.id}, orderNumber: ${_this.orderNumber}, status: ${_this.status}, currency: ${_this.currency}, subtotal: ${_this.subtotal}, shippingFee: ${_this.shippingFee}, discountAmount: ${_this.discountAmount}, totalAmount: ${_this.totalAmount}, shippingProvider: ${_this.shippingProvider}, shippingService: ${_this.shippingService}, shippingWeightGrams: ${_this.shippingWeightGrams}, shippingEtd: ${_this.shippingEtd}, shipment: ${_this.shipment}, shippingAddress: ${_this.shippingAddress}, notes: ${_this.notes}, items: ${_this.items}, itemsCount: ${_this.itemsCount}, firstItemName: ${_this.firstItemName}, firstItemImage: ${_this.firstItemImage}, paymentExpiresAt: ${_this.paymentExpiresAt}, paidAt: ${_this.paidAt}, cancelledAt: ${_this.cancelledAt}, latestPayment: ${_this.latestPayment}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $OrderModelCopyWith<$Res>  {
  factory $OrderModelCopyWith(OrderModel value, $Res Function(OrderModel) _then) = _$OrderModelCopyWithImpl;
@useResult
$Res call({
 String id, String orderNumber, String status, String currency, num subtotal, num shippingFee, num discountAmount, num totalAmount, String shippingProvider, String shippingService, int? shippingWeightGrams, String? shippingEtd, OrderShipmentSummaryModel? shipment, Map<String, dynamic>? shippingAddress, String? notes, List<OrderItemModel> items, int? itemsCount, String? firstItemName, String? firstItemImage, DateTime? paymentExpiresAt, DateTime? paidAt, DateTime? cancelledAt, OrderPaymentSummaryModel? latestPayment, DateTime? createdAt, DateTime? updatedAt
});


$OrderShipmentSummaryModelCopyWith<$Res>? get shipment;$OrderPaymentSummaryModelCopyWith<$Res>? get latestPayment;

}
/// @nodoc
class _$OrderModelCopyWithImpl<$Res>
    implements $OrderModelCopyWith<$Res> {
  _$OrderModelCopyWithImpl(this._self, this._then);

  final OrderModel _self;
  final $Res Function(OrderModel) _then;

/// Create a copy of OrderModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? orderNumber = null,Object? status = null,Object? currency = null,Object? subtotal = null,Object? shippingFee = null,Object? discountAmount = null,Object? totalAmount = null,Object? shippingProvider = null,Object? shippingService = null,Object? shippingWeightGrams = freezed,Object? shippingEtd = freezed,Object? shipment = freezed,Object? shippingAddress = freezed,Object? notes = freezed,Object? items = null,Object? itemsCount = freezed,Object? firstItemName = freezed,Object? firstItemImage = freezed,Object? paymentExpiresAt = freezed,Object? paidAt = freezed,Object? cancelledAt = freezed,Object? latestPayment = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(OrderModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderNumber: null == orderNumber ? _self.orderNumber : orderNumber // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as num,shippingFee: null == shippingFee ? _self.shippingFee : shippingFee // ignore: cast_nullable_to_non_nullable
as num,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as num,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as num,shippingProvider: null == shippingProvider ? _self.shippingProvider : shippingProvider // ignore: cast_nullable_to_non_nullable
as String,shippingService: null == shippingService ? _self.shippingService : shippingService // ignore: cast_nullable_to_non_nullable
as String,shippingWeightGrams: freezed == shippingWeightGrams ? _self.shippingWeightGrams : shippingWeightGrams // ignore: cast_nullable_to_non_nullable
as int?,shippingEtd: freezed == shippingEtd ? _self.shippingEtd : shippingEtd // ignore: cast_nullable_to_non_nullable
as String?,shipment: freezed == shipment ? _self.shipment : shipment // ignore: cast_nullable_to_non_nullable
as OrderShipmentSummaryModel?,shippingAddress: freezed == shippingAddress ? _self.shippingAddress : shippingAddress // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<OrderItemModel>,itemsCount: freezed == itemsCount ? _self.itemsCount : itemsCount // ignore: cast_nullable_to_non_nullable
as int?,firstItemName: freezed == firstItemName ? _self.firstItemName : firstItemName // ignore: cast_nullable_to_non_nullable
as String?,firstItemImage: freezed == firstItemImage ? _self.firstItemImage : firstItemImage // ignore: cast_nullable_to_non_nullable
as String?,paymentExpiresAt: freezed == paymentExpiresAt ? _self.paymentExpiresAt : paymentExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,latestPayment: freezed == latestPayment ? _self.latestPayment : latestPayment // ignore: cast_nullable_to_non_nullable
as OrderPaymentSummaryModel?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of OrderModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderShipmentSummaryModelCopyWith<$Res>? get shipment {
    if (_self.shipment == null) {
    return null;
  }

  return $OrderShipmentSummaryModelCopyWith<$Res>(_self.shipment!, (value) {
    return _then(_self.copyWith(shipment: value));
  });
}/// Create a copy of OrderModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderPaymentSummaryModelCopyWith<$Res>? get latestPayment {
    if (_self.latestPayment == null) {
    return null;
  }

  return $OrderPaymentSummaryModelCopyWith<$Res>(_self.latestPayment!, (value) {
    return _then(_self.copyWith(latestPayment: value));
  });
}
}


/// Adds pattern-matching-related methods to [OrderModel].
extension OrderModelPatterns on OrderModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderModel value)  $default,){
final _that = this;
switch (_that) {
case _OrderModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderModel value)?  $default,){
final _that = this;
switch (_that) {
case _OrderModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String orderNumber,  String status,  String currency,  num subtotal,  num shippingFee,  num discountAmount,  num totalAmount,  String shippingProvider,  String shippingService,  int? shippingWeightGrams,  String? shippingEtd,  OrderShipmentSummaryModel? shipment,  Map<String, dynamic>? shippingAddress,  String? notes,  List<OrderItemModel> items,  int? itemsCount,  String? firstItemName,  String? firstItemImage,  DateTime? paymentExpiresAt,  DateTime? paidAt,  DateTime? cancelledAt,  OrderPaymentSummaryModel? latestPayment,  DateTime? createdAt,  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderModel() when $default != null:
return $default(_that.id,_that.orderNumber,_that.status,_that.currency,_that.subtotal,_that.shippingFee,_that.discountAmount,_that.totalAmount,_that.shippingProvider,_that.shippingService,_that.shippingWeightGrams,_that.shippingEtd,_that.shipment,_that.shippingAddress,_that.notes,_that.items,_that.itemsCount,_that.firstItemName,_that.firstItemImage,_that.paymentExpiresAt,_that.paidAt,_that.cancelledAt,_that.latestPayment,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String orderNumber,  String status,  String currency,  num subtotal,  num shippingFee,  num discountAmount,  num totalAmount,  String shippingProvider,  String shippingService,  int? shippingWeightGrams,  String? shippingEtd,  OrderShipmentSummaryModel? shipment,  Map<String, dynamic>? shippingAddress,  String? notes,  List<OrderItemModel> items,  int? itemsCount,  String? firstItemName,  String? firstItemImage,  DateTime? paymentExpiresAt,  DateTime? paidAt,  DateTime? cancelledAt,  OrderPaymentSummaryModel? latestPayment,  DateTime? createdAt,  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _OrderModel():
return $default(_that.id,_that.orderNumber,_that.status,_that.currency,_that.subtotal,_that.shippingFee,_that.discountAmount,_that.totalAmount,_that.shippingProvider,_that.shippingService,_that.shippingWeightGrams,_that.shippingEtd,_that.shipment,_that.shippingAddress,_that.notes,_that.items,_that.itemsCount,_that.firstItemName,_that.firstItemImage,_that.paymentExpiresAt,_that.paidAt,_that.cancelledAt,_that.latestPayment,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String orderNumber,  String status,  String currency,  num subtotal,  num shippingFee,  num discountAmount,  num totalAmount,  String shippingProvider,  String shippingService,  int? shippingWeightGrams,  String? shippingEtd,  OrderShipmentSummaryModel? shipment,  Map<String, dynamic>? shippingAddress,  String? notes,  List<OrderItemModel> items,  int? itemsCount,  String? firstItemName,  String? firstItemImage,  DateTime? paymentExpiresAt,  DateTime? paidAt,  DateTime? cancelledAt,  OrderPaymentSummaryModel? latestPayment,  DateTime? createdAt,  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _OrderModel() when $default != null:
return $default(_that.id,_that.orderNumber,_that.status,_that.currency,_that.subtotal,_that.shippingFee,_that.discountAmount,_that.totalAmount,_that.shippingProvider,_that.shippingService,_that.shippingWeightGrams,_that.shippingEtd,_that.shipment,_that.shippingAddress,_that.notes,_that.items,_that.itemsCount,_that.firstItemName,_that.firstItemImage,_that.paymentExpiresAt,_that.paidAt,_that.cancelledAt,_that.latestPayment,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderModel extends OrderModel {
  const _OrderModel({required this.id, required this.orderNumber, required this.status, this.currency = 'IDR', required this.subtotal, required this.shippingFee, this.discountAmount = 0, required this.totalAmount, required this.shippingProvider, required this.shippingService, this.shippingWeightGrams, this.shippingEtd, this.shipment,  Map<String, dynamic>? shippingAddress, this.notes,  List<OrderItemModel> items = const <OrderItemModel>[], this.itemsCount, this.firstItemName, this.firstItemImage, this.paymentExpiresAt, this.paidAt, this.cancelledAt, this.latestPayment, this.createdAt, this.updatedAt}): _shippingAddress = shippingAddress,_items = items,super._();
  factory _OrderModel.fromJson(Map<String, dynamic> json) => _$OrderModelFromJson(json);

@override final  String id;
@override final  String orderNumber;
@override final  String status;
@override@JsonKey() final  String currency;
@override final  num subtotal;
@override final  num shippingFee;
@override@JsonKey() final  num discountAmount;
@override final  num totalAmount;
@override final  String shippingProvider;
@override final  String shippingService;
@override final  int? shippingWeightGrams;
@override final  String? shippingEtd;
@override final  OrderShipmentSummaryModel? shipment;
 final  Map<String, dynamic>? _shippingAddress;
@override Map<String, dynamic>? get shippingAddress {
  final value = _shippingAddress;
  if (value == null) return null;
  if (_shippingAddress is EqualUnmodifiableMapView) return _shippingAddress;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override final  String? notes;
 final  List<OrderItemModel> _items;
@override@JsonKey() List<OrderItemModel> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int? itemsCount;
@override final  String? firstItemName;
@override final  String? firstItemImage;
@override final  DateTime? paymentExpiresAt;
@override final  DateTime? paidAt;
@override final  DateTime? cancelledAt;
@override final  OrderPaymentSummaryModel? latestPayment;
@override final  DateTime? createdAt;
@override final  DateTime? updatedAt;

/// Create a copy of OrderModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderModelCopyWith<_OrderModel> get copyWith => __$OrderModelCopyWithImpl<_OrderModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderModel&&(identical(other.id, id) || other.id == id)&&(identical(other.orderNumber, orderNumber) || other.orderNumber == orderNumber)&&(identical(other.status, status) || other.status == status)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.shippingFee, shippingFee) || other.shippingFee == shippingFee)&&(identical(other.discountAmount, discountAmount) || other.discountAmount == discountAmount)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.shippingProvider, shippingProvider) || other.shippingProvider == shippingProvider)&&(identical(other.shippingService, shippingService) || other.shippingService == shippingService)&&(identical(other.shippingWeightGrams, shippingWeightGrams) || other.shippingWeightGrams == shippingWeightGrams)&&(identical(other.shippingEtd, shippingEtd) || other.shippingEtd == shippingEtd)&&(identical(other.shipment, shipment) || other.shipment == shipment)&&const DeepCollectionEquality().equals(other.shippingAddress, _shippingAddress)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.itemsCount, itemsCount) || other.itemsCount == itemsCount)&&(identical(other.firstItemName, firstItemName) || other.firstItemName == firstItemName)&&(identical(other.firstItemImage, firstItemImage) || other.firstItemImage == firstItemImage)&&(identical(other.paymentExpiresAt, paymentExpiresAt) || other.paymentExpiresAt == paymentExpiresAt)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt)&&(identical(other.cancelledAt, cancelledAt) || other.cancelledAt == cancelledAt)&&(identical(other.latestPayment, latestPayment) || other.latestPayment == latestPayment)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,orderNumber,status,currency,subtotal,shippingFee,discountAmount,totalAmount,shippingProvider,shippingService,shippingWeightGrams,shippingEtd,shipment,const DeepCollectionEquality().hash(_shippingAddress),notes,const DeepCollectionEquality().hash(_items),itemsCount,firstItemName,firstItemImage,paymentExpiresAt,paidAt,cancelledAt,latestPayment,createdAt,updatedAt]);
}

@override
String toString() {
    return 'OrderModel(id: $id, orderNumber: $orderNumber, status: $status, currency: $currency, subtotal: $subtotal, shippingFee: $shippingFee, discountAmount: $discountAmount, totalAmount: $totalAmount, shippingProvider: $shippingProvider, shippingService: $shippingService, shippingWeightGrams: $shippingWeightGrams, shippingEtd: $shippingEtd, shipment: $shipment, shippingAddress: $shippingAddress, notes: $notes, items: $items, itemsCount: $itemsCount, firstItemName: $firstItemName, firstItemImage: $firstItemImage, paymentExpiresAt: $paymentExpiresAt, paidAt: $paidAt, cancelledAt: $cancelledAt, latestPayment: $latestPayment, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$OrderModelCopyWith<$Res> implements $OrderModelCopyWith<$Res> {
  factory _$OrderModelCopyWith(_OrderModel value, $Res Function(_OrderModel) _then) = __$OrderModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String orderNumber, String status, String currency, num subtotal, num shippingFee, num discountAmount, num totalAmount, String shippingProvider, String shippingService, int? shippingWeightGrams, String? shippingEtd, OrderShipmentSummaryModel? shipment, Map<String, dynamic>? shippingAddress, String? notes, List<OrderItemModel> items, int? itemsCount, String? firstItemName, String? firstItemImage, DateTime? paymentExpiresAt, DateTime? paidAt, DateTime? cancelledAt, OrderPaymentSummaryModel? latestPayment, DateTime? createdAt, DateTime? updatedAt
});


@override $OrderShipmentSummaryModelCopyWith<$Res>? get shipment;@override $OrderPaymentSummaryModelCopyWith<$Res>? get latestPayment;

}
/// @nodoc
class __$OrderModelCopyWithImpl<$Res>
    implements _$OrderModelCopyWith<$Res> {
  __$OrderModelCopyWithImpl(this._self, this._then);

  final _OrderModel _self;
  final $Res Function(_OrderModel) _then;

/// Create a copy of OrderModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? orderNumber = null,Object? status = null,Object? currency = null,Object? subtotal = null,Object? shippingFee = null,Object? discountAmount = null,Object? totalAmount = null,Object? shippingProvider = null,Object? shippingService = null,Object? shippingWeightGrams = freezed,Object? shippingEtd = freezed,Object? shipment = freezed,Object? shippingAddress = freezed,Object? notes = freezed,Object? items = null,Object? itemsCount = freezed,Object? firstItemName = freezed,Object? firstItemImage = freezed,Object? paymentExpiresAt = freezed,Object? paidAt = freezed,Object? cancelledAt = freezed,Object? latestPayment = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_OrderModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderNumber: null == orderNumber ? _self.orderNumber : orderNumber // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as num,shippingFee: null == shippingFee ? _self.shippingFee : shippingFee // ignore: cast_nullable_to_non_nullable
as num,discountAmount: null == discountAmount ? _self.discountAmount : discountAmount // ignore: cast_nullable_to_non_nullable
as num,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as num,shippingProvider: null == shippingProvider ? _self.shippingProvider : shippingProvider // ignore: cast_nullable_to_non_nullable
as String,shippingService: null == shippingService ? _self.shippingService : shippingService // ignore: cast_nullable_to_non_nullable
as String,shippingWeightGrams: freezed == shippingWeightGrams ? _self.shippingWeightGrams : shippingWeightGrams // ignore: cast_nullable_to_non_nullable
as int?,shippingEtd: freezed == shippingEtd ? _self.shippingEtd : shippingEtd // ignore: cast_nullable_to_non_nullable
as String?,shipment: freezed == shipment ? _self.shipment : shipment // ignore: cast_nullable_to_non_nullable
as OrderShipmentSummaryModel?,shippingAddress: freezed == shippingAddress ? _self._shippingAddress : shippingAddress // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<OrderItemModel>,itemsCount: freezed == itemsCount ? _self.itemsCount : itemsCount // ignore: cast_nullable_to_non_nullable
as int?,firstItemName: freezed == firstItemName ? _self.firstItemName : firstItemName // ignore: cast_nullable_to_non_nullable
as String?,firstItemImage: freezed == firstItemImage ? _self.firstItemImage : firstItemImage // ignore: cast_nullable_to_non_nullable
as String?,paymentExpiresAt: freezed == paymentExpiresAt ? _self.paymentExpiresAt : paymentExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,latestPayment: freezed == latestPayment ? _self.latestPayment : latestPayment // ignore: cast_nullable_to_non_nullable
as OrderPaymentSummaryModel?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of OrderModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderShipmentSummaryModelCopyWith<$Res>? get shipment {
    if (_self.shipment == null) {
    return null;
  }

  return $OrderShipmentSummaryModelCopyWith<$Res>(_self.shipment!, (value) {
    return _then(_self.copyWith(shipment: value));
  });
}/// Create a copy of OrderModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderPaymentSummaryModelCopyWith<$Res>? get latestPayment {
    if (_self.latestPayment == null) {
    return null;
  }

  return $OrderPaymentSummaryModelCopyWith<$Res>(_self.latestPayment!, (value) {
    return _then(_self.copyWith(latestPayment: value));
  });
}
}

// dart format on
