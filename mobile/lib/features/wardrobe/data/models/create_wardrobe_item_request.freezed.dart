// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_wardrobe_item_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateWardrobeItemRequest {

 String get name; WardrobeCategory get category; String? get subcategory; String get primaryColor; String? get secondaryColor; WardrobePattern? get pattern; String? get material; WardrobeStyle? get style; int? get formality; List<WardrobeSeason>? get seasons; List<WardrobeOccasion>? get occasions; String? get size; String? get brand; String? get purchasePrice; String? get currency; DateTime? get purchaseDate; String? get notes;
/// Create a copy of CreateWardrobeItemRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateWardrobeItemRequestCopyWith<CreateWardrobeItemRequest> get copyWith => _$CreateWardrobeItemRequestCopyWithImpl<CreateWardrobeItemRequest>(this as CreateWardrobeItemRequest, _$identity);

  /// Serializes this CreateWardrobeItemRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CreateWardrobeItemRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateWardrobeItemRequest&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.subcategory, _this.subcategory) || other.subcategory == _this.subcategory)&&(identical(other.primaryColor, _this.primaryColor) || other.primaryColor == _this.primaryColor)&&(identical(other.secondaryColor, _this.secondaryColor) || other.secondaryColor == _this.secondaryColor)&&(identical(other.pattern, _this.pattern) || other.pattern == _this.pattern)&&(identical(other.material, _this.material) || other.material == _this.material)&&(identical(other.style, _this.style) || other.style == _this.style)&&(identical(other.formality, _this.formality) || other.formality == _this.formality)&&const DeepCollectionEquality().equals(other.seasons, _this.seasons)&&const DeepCollectionEquality().equals(other.occasions, _this.occasions)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.brand, _this.brand) || other.brand == _this.brand)&&(identical(other.purchasePrice, _this.purchasePrice) || other.purchasePrice == _this.purchasePrice)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.purchaseDate, _this.purchaseDate) || other.purchaseDate == _this.purchaseDate)&&(identical(other.notes, _this.notes) || other.notes == _this.notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CreateWardrobeItemRequest;
  return Object.hash(runtimeType,_this.name,_this.category,_this.subcategory,_this.primaryColor,_this.secondaryColor,_this.pattern,_this.material,_this.style,_this.formality,const DeepCollectionEquality().hash(_this.seasons),const DeepCollectionEquality().hash(_this.occasions),_this.size,_this.brand,_this.purchasePrice,_this.currency,_this.purchaseDate,_this.notes);
}

@override
String toString() {
  final _this = this as CreateWardrobeItemRequest;
  return 'CreateWardrobeItemRequest(name: ${_this.name}, category: ${_this.category}, subcategory: ${_this.subcategory}, primaryColor: ${_this.primaryColor}, secondaryColor: ${_this.secondaryColor}, pattern: ${_this.pattern}, material: ${_this.material}, style: ${_this.style}, formality: ${_this.formality}, seasons: ${_this.seasons}, occasions: ${_this.occasions}, size: ${_this.size}, brand: ${_this.brand}, purchasePrice: ${_this.purchasePrice}, currency: ${_this.currency}, purchaseDate: ${_this.purchaseDate}, notes: ${_this.notes})';
}


}

/// @nodoc
abstract mixin class $CreateWardrobeItemRequestCopyWith<$Res>  {
  factory $CreateWardrobeItemRequestCopyWith(CreateWardrobeItemRequest value, $Res Function(CreateWardrobeItemRequest) _then) = _$CreateWardrobeItemRequestCopyWithImpl;
@useResult
$Res call({
 String name, WardrobeCategory category, String? subcategory, String primaryColor, String? secondaryColor, WardrobePattern? pattern, String? material, WardrobeStyle? style, int? formality, List<WardrobeSeason>? seasons, List<WardrobeOccasion>? occasions, String? size, String? brand, String? purchasePrice, String? currency, DateTime? purchaseDate, String? notes
});




}
/// @nodoc
class _$CreateWardrobeItemRequestCopyWithImpl<$Res>
    implements $CreateWardrobeItemRequestCopyWith<$Res> {
  _$CreateWardrobeItemRequestCopyWithImpl(this._self, this._then);

  final CreateWardrobeItemRequest _self;
  final $Res Function(CreateWardrobeItemRequest) _then;

/// Create a copy of CreateWardrobeItemRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? category = null,Object? subcategory = freezed,Object? primaryColor = null,Object? secondaryColor = freezed,Object? pattern = freezed,Object? material = freezed,Object? style = freezed,Object? formality = freezed,Object? seasons = freezed,Object? occasions = freezed,Object? size = freezed,Object? brand = freezed,Object? purchasePrice = freezed,Object? currency = freezed,Object? purchaseDate = freezed,Object? notes = freezed,}) {
  return _then(CreateWardrobeItemRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as WardrobeCategory,subcategory: freezed == subcategory ? _self.subcategory : subcategory // ignore: cast_nullable_to_non_nullable
as String?,primaryColor: null == primaryColor ? _self.primaryColor : primaryColor // ignore: cast_nullable_to_non_nullable
as String,secondaryColor: freezed == secondaryColor ? _self.secondaryColor : secondaryColor // ignore: cast_nullable_to_non_nullable
as String?,pattern: freezed == pattern ? _self.pattern : pattern // ignore: cast_nullable_to_non_nullable
as WardrobePattern?,material: freezed == material ? _self.material : material // ignore: cast_nullable_to_non_nullable
as String?,style: freezed == style ? _self.style : style // ignore: cast_nullable_to_non_nullable
as WardrobeStyle?,formality: freezed == formality ? _self.formality : formality // ignore: cast_nullable_to_non_nullable
as int?,seasons: freezed == seasons ? _self.seasons : seasons // ignore: cast_nullable_to_non_nullable
as List<WardrobeSeason>?,occasions: freezed == occasions ? _self.occasions : occasions // ignore: cast_nullable_to_non_nullable
as List<WardrobeOccasion>?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as String?,purchasePrice: freezed == purchasePrice ? _self.purchasePrice : purchasePrice // ignore: cast_nullable_to_non_nullable
as String?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,purchaseDate: freezed == purchaseDate ? _self.purchaseDate : purchaseDate // ignore: cast_nullable_to_non_nullable
as DateTime?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateWardrobeItemRequest].
extension CreateWardrobeItemRequestPatterns on CreateWardrobeItemRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateWardrobeItemRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateWardrobeItemRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateWardrobeItemRequest value)  $default,){
final _that = this;
switch (_that) {
case _CreateWardrobeItemRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateWardrobeItemRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CreateWardrobeItemRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  WardrobeCategory category,  String? subcategory,  String primaryColor,  String? secondaryColor,  WardrobePattern? pattern,  String? material,  WardrobeStyle? style,  int? formality,  List<WardrobeSeason>? seasons,  List<WardrobeOccasion>? occasions,  String? size,  String? brand,  String? purchasePrice,  String? currency,  DateTime? purchaseDate,  String? notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateWardrobeItemRequest() when $default != null:
return $default(_that.name,_that.category,_that.subcategory,_that.primaryColor,_that.secondaryColor,_that.pattern,_that.material,_that.style,_that.formality,_that.seasons,_that.occasions,_that.size,_that.brand,_that.purchasePrice,_that.currency,_that.purchaseDate,_that.notes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  WardrobeCategory category,  String? subcategory,  String primaryColor,  String? secondaryColor,  WardrobePattern? pattern,  String? material,  WardrobeStyle? style,  int? formality,  List<WardrobeSeason>? seasons,  List<WardrobeOccasion>? occasions,  String? size,  String? brand,  String? purchasePrice,  String? currency,  DateTime? purchaseDate,  String? notes)  $default,) {final _that = this;
switch (_that) {
case _CreateWardrobeItemRequest():
return $default(_that.name,_that.category,_that.subcategory,_that.primaryColor,_that.secondaryColor,_that.pattern,_that.material,_that.style,_that.formality,_that.seasons,_that.occasions,_that.size,_that.brand,_that.purchasePrice,_that.currency,_that.purchaseDate,_that.notes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  WardrobeCategory category,  String? subcategory,  String primaryColor,  String? secondaryColor,  WardrobePattern? pattern,  String? material,  WardrobeStyle? style,  int? formality,  List<WardrobeSeason>? seasons,  List<WardrobeOccasion>? occasions,  String? size,  String? brand,  String? purchasePrice,  String? currency,  DateTime? purchaseDate,  String? notes)?  $default,) {final _that = this;
switch (_that) {
case _CreateWardrobeItemRequest() when $default != null:
return $default(_that.name,_that.category,_that.subcategory,_that.primaryColor,_that.secondaryColor,_that.pattern,_that.material,_that.style,_that.formality,_that.seasons,_that.occasions,_that.size,_that.brand,_that.purchasePrice,_that.currency,_that.purchaseDate,_that.notes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateWardrobeItemRequest implements CreateWardrobeItemRequest {
  const _CreateWardrobeItemRequest({required this.name, required this.category, this.subcategory, required this.primaryColor, this.secondaryColor, this.pattern, this.material, this.style, this.formality,  List<WardrobeSeason>? seasons,  List<WardrobeOccasion>? occasions, this.size, this.brand, this.purchasePrice, this.currency, this.purchaseDate, this.notes}): _seasons = seasons,_occasions = occasions;
  factory _CreateWardrobeItemRequest.fromJson(Map<String, dynamic> json) => _$CreateWardrobeItemRequestFromJson(json);

@override final  String name;
@override final  WardrobeCategory category;
@override final  String? subcategory;
@override final  String primaryColor;
@override final  String? secondaryColor;
@override final  WardrobePattern? pattern;
@override final  String? material;
@override final  WardrobeStyle? style;
@override final  int? formality;
 final  List<WardrobeSeason>? _seasons;
@override List<WardrobeSeason>? get seasons {
  final value = _seasons;
  if (value == null) return null;
  if (_seasons is EqualUnmodifiableListView) return _seasons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<WardrobeOccasion>? _occasions;
@override List<WardrobeOccasion>? get occasions {
  final value = _occasions;
  if (value == null) return null;
  if (_occasions is EqualUnmodifiableListView) return _occasions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? size;
@override final  String? brand;
@override final  String? purchasePrice;
@override final  String? currency;
@override final  DateTime? purchaseDate;
@override final  String? notes;

/// Create a copy of CreateWardrobeItemRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateWardrobeItemRequestCopyWith<_CreateWardrobeItemRequest> get copyWith => __$CreateWardrobeItemRequestCopyWithImpl<_CreateWardrobeItemRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateWardrobeItemRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateWardrobeItemRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.subcategory, subcategory) || other.subcategory == subcategory)&&(identical(other.primaryColor, primaryColor) || other.primaryColor == primaryColor)&&(identical(other.secondaryColor, secondaryColor) || other.secondaryColor == secondaryColor)&&(identical(other.pattern, pattern) || other.pattern == pattern)&&(identical(other.material, material) || other.material == material)&&(identical(other.style, style) || other.style == style)&&(identical(other.formality, formality) || other.formality == formality)&&const DeepCollectionEquality().equals(other.seasons, _seasons)&&const DeepCollectionEquality().equals(other.occasions, _occasions)&&(identical(other.size, size) || other.size == size)&&(identical(other.brand, brand) || other.brand == brand)&&(identical(other.purchasePrice, purchasePrice) || other.purchasePrice == purchasePrice)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.purchaseDate, purchaseDate) || other.purchaseDate == purchaseDate)&&(identical(other.notes, notes) || other.notes == notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,category,subcategory,primaryColor,secondaryColor,pattern,material,style,formality,const DeepCollectionEquality().hash(_seasons),const DeepCollectionEquality().hash(_occasions),size,brand,purchasePrice,currency,purchaseDate,notes);
}

@override
String toString() {
    return 'CreateWardrobeItemRequest(name: $name, category: $category, subcategory: $subcategory, primaryColor: $primaryColor, secondaryColor: $secondaryColor, pattern: $pattern, material: $material, style: $style, formality: $formality, seasons: $seasons, occasions: $occasions, size: $size, brand: $brand, purchasePrice: $purchasePrice, currency: $currency, purchaseDate: $purchaseDate, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$CreateWardrobeItemRequestCopyWith<$Res> implements $CreateWardrobeItemRequestCopyWith<$Res> {
  factory _$CreateWardrobeItemRequestCopyWith(_CreateWardrobeItemRequest value, $Res Function(_CreateWardrobeItemRequest) _then) = __$CreateWardrobeItemRequestCopyWithImpl;
@override @useResult
$Res call({
 String name, WardrobeCategory category, String? subcategory, String primaryColor, String? secondaryColor, WardrobePattern? pattern, String? material, WardrobeStyle? style, int? formality, List<WardrobeSeason>? seasons, List<WardrobeOccasion>? occasions, String? size, String? brand, String? purchasePrice, String? currency, DateTime? purchaseDate, String? notes
});




}
/// @nodoc
class __$CreateWardrobeItemRequestCopyWithImpl<$Res>
    implements _$CreateWardrobeItemRequestCopyWith<$Res> {
  __$CreateWardrobeItemRequestCopyWithImpl(this._self, this._then);

  final _CreateWardrobeItemRequest _self;
  final $Res Function(_CreateWardrobeItemRequest) _then;

/// Create a copy of CreateWardrobeItemRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? category = null,Object? subcategory = freezed,Object? primaryColor = null,Object? secondaryColor = freezed,Object? pattern = freezed,Object? material = freezed,Object? style = freezed,Object? formality = freezed,Object? seasons = freezed,Object? occasions = freezed,Object? size = freezed,Object? brand = freezed,Object? purchasePrice = freezed,Object? currency = freezed,Object? purchaseDate = freezed,Object? notes = freezed,}) {
  return _then(_CreateWardrobeItemRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as WardrobeCategory,subcategory: freezed == subcategory ? _self.subcategory : subcategory // ignore: cast_nullable_to_non_nullable
as String?,primaryColor: null == primaryColor ? _self.primaryColor : primaryColor // ignore: cast_nullable_to_non_nullable
as String,secondaryColor: freezed == secondaryColor ? _self.secondaryColor : secondaryColor // ignore: cast_nullable_to_non_nullable
as String?,pattern: freezed == pattern ? _self.pattern : pattern // ignore: cast_nullable_to_non_nullable
as WardrobePattern?,material: freezed == material ? _self.material : material // ignore: cast_nullable_to_non_nullable
as String?,style: freezed == style ? _self.style : style // ignore: cast_nullable_to_non_nullable
as WardrobeStyle?,formality: freezed == formality ? _self.formality : formality // ignore: cast_nullable_to_non_nullable
as int?,seasons: freezed == seasons ? _self._seasons : seasons // ignore: cast_nullable_to_non_nullable
as List<WardrobeSeason>?,occasions: freezed == occasions ? _self._occasions : occasions // ignore: cast_nullable_to_non_nullable
as List<WardrobeOccasion>?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as String?,purchasePrice: freezed == purchasePrice ? _self.purchasePrice : purchasePrice // ignore: cast_nullable_to_non_nullable
as String?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,purchaseDate: freezed == purchaseDate ? _self.purchaseDate : purchaseDate // ignore: cast_nullable_to_non_nullable
as DateTime?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
