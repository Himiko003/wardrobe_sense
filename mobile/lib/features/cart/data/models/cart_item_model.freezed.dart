// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cart_item_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CartItemModel {

 String get id; String get productId; String get productName; String get productSlug; String get brandName; String get categoryName; String? get imageUrl; String get variantId; String get sku; String get size; String? get color; num get unitPrice; int get quantity; num get lineTotal; int get availableStock; bool get isAvailable; DateTime? get createdAt;
/// Create a copy of CartItemModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartItemModelCopyWith<CartItemModel> get copyWith => _$CartItemModelCopyWithImpl<CartItemModel>(this as CartItemModel, _$identity);

  /// Serializes this CartItemModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CartItemModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartItemModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.productName, _this.productName) || other.productName == _this.productName)&&(identical(other.productSlug, _this.productSlug) || other.productSlug == _this.productSlug)&&(identical(other.brandName, _this.brandName) || other.brandName == _this.brandName)&&(identical(other.categoryName, _this.categoryName) || other.categoryName == _this.categoryName)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.variantId, _this.variantId) || other.variantId == _this.variantId)&&(identical(other.sku, _this.sku) || other.sku == _this.sku)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.unitPrice, _this.unitPrice) || other.unitPrice == _this.unitPrice)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.lineTotal, _this.lineTotal) || other.lineTotal == _this.lineTotal)&&(identical(other.availableStock, _this.availableStock) || other.availableStock == _this.availableStock)&&(identical(other.isAvailable, _this.isAvailable) || other.isAvailable == _this.isAvailable)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CartItemModel;
  return Object.hash(runtimeType,_this.id,_this.productId,_this.productName,_this.productSlug,_this.brandName,_this.categoryName,_this.imageUrl,_this.variantId,_this.sku,_this.size,_this.color,_this.unitPrice,_this.quantity,_this.lineTotal,_this.availableStock,_this.isAvailable,_this.createdAt);
}

@override
String toString() {
  final _this = this as CartItemModel;
  return 'CartItemModel(id: ${_this.id}, productId: ${_this.productId}, productName: ${_this.productName}, productSlug: ${_this.productSlug}, brandName: ${_this.brandName}, categoryName: ${_this.categoryName}, imageUrl: ${_this.imageUrl}, variantId: ${_this.variantId}, sku: ${_this.sku}, size: ${_this.size}, color: ${_this.color}, unitPrice: ${_this.unitPrice}, quantity: ${_this.quantity}, lineTotal: ${_this.lineTotal}, availableStock: ${_this.availableStock}, isAvailable: ${_this.isAvailable}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $CartItemModelCopyWith<$Res>  {
  factory $CartItemModelCopyWith(CartItemModel value, $Res Function(CartItemModel) _then) = _$CartItemModelCopyWithImpl;
@useResult
$Res call({
 String id, String productId, String productName, String productSlug, String brandName, String categoryName, String? imageUrl, String variantId, String sku, String size, String? color, num unitPrice, int quantity, num lineTotal, int availableStock, bool isAvailable, DateTime? createdAt
});




}
/// @nodoc
class _$CartItemModelCopyWithImpl<$Res>
    implements $CartItemModelCopyWith<$Res> {
  _$CartItemModelCopyWithImpl(this._self, this._then);

  final CartItemModel _self;
  final $Res Function(CartItemModel) _then;

/// Create a copy of CartItemModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? productId = null,Object? productName = null,Object? productSlug = null,Object? brandName = null,Object? categoryName = null,Object? imageUrl = freezed,Object? variantId = null,Object? sku = null,Object? size = null,Object? color = freezed,Object? unitPrice = null,Object? quantity = null,Object? lineTotal = null,Object? availableStock = null,Object? isAvailable = null,Object? createdAt = freezed,}) {
  return _then(CartItemModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,productSlug: null == productSlug ? _self.productSlug : productSlug // ignore: cast_nullable_to_non_nullable
as String,brandName: null == brandName ? _self.brandName : brandName // ignore: cast_nullable_to_non_nullable
as String,categoryName: null == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,variantId: null == variantId ? _self.variantId : variantId // ignore: cast_nullable_to_non_nullable
as String,sku: null == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as num,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,lineTotal: null == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as num,availableStock: null == availableStock ? _self.availableStock : availableStock // ignore: cast_nullable_to_non_nullable
as int,isAvailable: null == isAvailable ? _self.isAvailable : isAvailable // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [CartItemModel].
extension CartItemModelPatterns on CartItemModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CartItemModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CartItemModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CartItemModel value)  $default,){
final _that = this;
switch (_that) {
case _CartItemModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CartItemModel value)?  $default,){
final _that = this;
switch (_that) {
case _CartItemModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String productId,  String productName,  String productSlug,  String brandName,  String categoryName,  String? imageUrl,  String variantId,  String sku,  String size,  String? color,  num unitPrice,  int quantity,  num lineTotal,  int availableStock,  bool isAvailable,  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CartItemModel() when $default != null:
return $default(_that.id,_that.productId,_that.productName,_that.productSlug,_that.brandName,_that.categoryName,_that.imageUrl,_that.variantId,_that.sku,_that.size,_that.color,_that.unitPrice,_that.quantity,_that.lineTotal,_that.availableStock,_that.isAvailable,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String productId,  String productName,  String productSlug,  String brandName,  String categoryName,  String? imageUrl,  String variantId,  String sku,  String size,  String? color,  num unitPrice,  int quantity,  num lineTotal,  int availableStock,  bool isAvailable,  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _CartItemModel():
return $default(_that.id,_that.productId,_that.productName,_that.productSlug,_that.brandName,_that.categoryName,_that.imageUrl,_that.variantId,_that.sku,_that.size,_that.color,_that.unitPrice,_that.quantity,_that.lineTotal,_that.availableStock,_that.isAvailable,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String productId,  String productName,  String productSlug,  String brandName,  String categoryName,  String? imageUrl,  String variantId,  String sku,  String size,  String? color,  num unitPrice,  int quantity,  num lineTotal,  int availableStock,  bool isAvailable,  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _CartItemModel() when $default != null:
return $default(_that.id,_that.productId,_that.productName,_that.productSlug,_that.brandName,_that.categoryName,_that.imageUrl,_that.variantId,_that.sku,_that.size,_that.color,_that.unitPrice,_that.quantity,_that.lineTotal,_that.availableStock,_that.isAvailable,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CartItemModel extends CartItemModel {
  const _CartItemModel({required this.id, required this.productId, required this.productName, required this.productSlug, required this.brandName, required this.categoryName, this.imageUrl, required this.variantId, required this.sku, required this.size, this.color, required this.unitPrice, required this.quantity, required this.lineTotal, this.availableStock = 0, this.isAvailable = true, this.createdAt}): super._();
  factory _CartItemModel.fromJson(Map<String, dynamic> json) => _$CartItemModelFromJson(json);

@override final  String id;
@override final  String productId;
@override final  String productName;
@override final  String productSlug;
@override final  String brandName;
@override final  String categoryName;
@override final  String? imageUrl;
@override final  String variantId;
@override final  String sku;
@override final  String size;
@override final  String? color;
@override final  num unitPrice;
@override final  int quantity;
@override final  num lineTotal;
@override@JsonKey() final  int availableStock;
@override@JsonKey() final  bool isAvailable;
@override final  DateTime? createdAt;

/// Create a copy of CartItemModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CartItemModelCopyWith<_CartItemModel> get copyWith => __$CartItemModelCopyWithImpl<_CartItemModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CartItemModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CartItemModel&&(identical(other.id, id) || other.id == id)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.productSlug, productSlug) || other.productSlug == productSlug)&&(identical(other.brandName, brandName) || other.brandName == brandName)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.variantId, variantId) || other.variantId == variantId)&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.size, size) || other.size == size)&&(identical(other.color, color) || other.color == color)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.lineTotal, lineTotal) || other.lineTotal == lineTotal)&&(identical(other.availableStock, availableStock) || other.availableStock == availableStock)&&(identical(other.isAvailable, isAvailable) || other.isAvailable == isAvailable)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,productId,productName,productSlug,brandName,categoryName,imageUrl,variantId,sku,size,color,unitPrice,quantity,lineTotal,availableStock,isAvailable,createdAt);
}

@override
String toString() {
    return 'CartItemModel(id: $id, productId: $productId, productName: $productName, productSlug: $productSlug, brandName: $brandName, categoryName: $categoryName, imageUrl: $imageUrl, variantId: $variantId, sku: $sku, size: $size, color: $color, unitPrice: $unitPrice, quantity: $quantity, lineTotal: $lineTotal, availableStock: $availableStock, isAvailable: $isAvailable, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$CartItemModelCopyWith<$Res> implements $CartItemModelCopyWith<$Res> {
  factory _$CartItemModelCopyWith(_CartItemModel value, $Res Function(_CartItemModel) _then) = __$CartItemModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String productId, String productName, String productSlug, String brandName, String categoryName, String? imageUrl, String variantId, String sku, String size, String? color, num unitPrice, int quantity, num lineTotal, int availableStock, bool isAvailable, DateTime? createdAt
});




}
/// @nodoc
class __$CartItemModelCopyWithImpl<$Res>
    implements _$CartItemModelCopyWith<$Res> {
  __$CartItemModelCopyWithImpl(this._self, this._then);

  final _CartItemModel _self;
  final $Res Function(_CartItemModel) _then;

/// Create a copy of CartItemModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? productId = null,Object? productName = null,Object? productSlug = null,Object? brandName = null,Object? categoryName = null,Object? imageUrl = freezed,Object? variantId = null,Object? sku = null,Object? size = null,Object? color = freezed,Object? unitPrice = null,Object? quantity = null,Object? lineTotal = null,Object? availableStock = null,Object? isAvailable = null,Object? createdAt = freezed,}) {
  return _then(_CartItemModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,productSlug: null == productSlug ? _self.productSlug : productSlug // ignore: cast_nullable_to_non_nullable
as String,brandName: null == brandName ? _self.brandName : brandName // ignore: cast_nullable_to_non_nullable
as String,categoryName: null == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,variantId: null == variantId ? _self.variantId : variantId // ignore: cast_nullable_to_non_nullable
as String,sku: null == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as num,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,lineTotal: null == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as num,availableStock: null == availableStock ? _self.availableStock : availableStock // ignore: cast_nullable_to_non_nullable
as int,isAvailable: null == isAvailable ? _self.isAvailable : isAvailable // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
