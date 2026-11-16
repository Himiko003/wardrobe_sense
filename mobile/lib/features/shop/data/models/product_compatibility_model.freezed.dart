// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product_compatibility_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PairedWardrobeItemModel {

 String get id; String get name; String get category; String? get subcategory; String get primaryColor; String? get imageUrl;
/// Create a copy of PairedWardrobeItemModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PairedWardrobeItemModelCopyWith<PairedWardrobeItemModel> get copyWith => _$PairedWardrobeItemModelCopyWithImpl<PairedWardrobeItemModel>(this as PairedWardrobeItemModel, _$identity);

  /// Serializes this PairedWardrobeItemModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PairedWardrobeItemModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PairedWardrobeItemModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.subcategory, _this.subcategory) || other.subcategory == _this.subcategory)&&(identical(other.primaryColor, _this.primaryColor) || other.primaryColor == _this.primaryColor)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PairedWardrobeItemModel;
  return Object.hash(runtimeType,_this.id,_this.name,_this.category,_this.subcategory,_this.primaryColor,_this.imageUrl);
}

@override
String toString() {
  final _this = this as PairedWardrobeItemModel;
  return 'PairedWardrobeItemModel(id: ${_this.id}, name: ${_this.name}, category: ${_this.category}, subcategory: ${_this.subcategory}, primaryColor: ${_this.primaryColor}, imageUrl: ${_this.imageUrl})';
}


}

/// @nodoc
abstract mixin class $PairedWardrobeItemModelCopyWith<$Res>  {
  factory $PairedWardrobeItemModelCopyWith(PairedWardrobeItemModel value, $Res Function(PairedWardrobeItemModel) _then) = _$PairedWardrobeItemModelCopyWithImpl;
@useResult
$Res call({
 String id, String name, String category, String? subcategory, String primaryColor, String? imageUrl
});




}
/// @nodoc
class _$PairedWardrobeItemModelCopyWithImpl<$Res>
    implements $PairedWardrobeItemModelCopyWith<$Res> {
  _$PairedWardrobeItemModelCopyWithImpl(this._self, this._then);

  final PairedWardrobeItemModel _self;
  final $Res Function(PairedWardrobeItemModel) _then;

/// Create a copy of PairedWardrobeItemModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? category = null,Object? subcategory = freezed,Object? primaryColor = null,Object? imageUrl = freezed,}) {
  return _then(PairedWardrobeItemModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,subcategory: freezed == subcategory ? _self.subcategory : subcategory // ignore: cast_nullable_to_non_nullable
as String?,primaryColor: null == primaryColor ? _self.primaryColor : primaryColor // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PairedWardrobeItemModel].
extension PairedWardrobeItemModelPatterns on PairedWardrobeItemModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PairedWardrobeItemModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PairedWardrobeItemModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PairedWardrobeItemModel value)  $default,){
final _that = this;
switch (_that) {
case _PairedWardrobeItemModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PairedWardrobeItemModel value)?  $default,){
final _that = this;
switch (_that) {
case _PairedWardrobeItemModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String category,  String? subcategory,  String primaryColor,  String? imageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PairedWardrobeItemModel() when $default != null:
return $default(_that.id,_that.name,_that.category,_that.subcategory,_that.primaryColor,_that.imageUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String category,  String? subcategory,  String primaryColor,  String? imageUrl)  $default,) {final _that = this;
switch (_that) {
case _PairedWardrobeItemModel():
return $default(_that.id,_that.name,_that.category,_that.subcategory,_that.primaryColor,_that.imageUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String category,  String? subcategory,  String primaryColor,  String? imageUrl)?  $default,) {final _that = this;
switch (_that) {
case _PairedWardrobeItemModel() when $default != null:
return $default(_that.id,_that.name,_that.category,_that.subcategory,_that.primaryColor,_that.imageUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PairedWardrobeItemModel implements PairedWardrobeItemModel {
  const _PairedWardrobeItemModel({required this.id, required this.name, required this.category, this.subcategory, required this.primaryColor, this.imageUrl});
  factory _PairedWardrobeItemModel.fromJson(Map<String, dynamic> json) => _$PairedWardrobeItemModelFromJson(json);

@override final  String id;
@override final  String name;
@override final  String category;
@override final  String? subcategory;
@override final  String primaryColor;
@override final  String? imageUrl;

/// Create a copy of PairedWardrobeItemModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PairedWardrobeItemModelCopyWith<_PairedWardrobeItemModel> get copyWith => __$PairedWardrobeItemModelCopyWithImpl<_PairedWardrobeItemModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PairedWardrobeItemModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PairedWardrobeItemModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.subcategory, subcategory) || other.subcategory == subcategory)&&(identical(other.primaryColor, primaryColor) || other.primaryColor == primaryColor)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,category,subcategory,primaryColor,imageUrl);
}

@override
String toString() {
    return 'PairedWardrobeItemModel(id: $id, name: $name, category: $category, subcategory: $subcategory, primaryColor: $primaryColor, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class _$PairedWardrobeItemModelCopyWith<$Res> implements $PairedWardrobeItemModelCopyWith<$Res> {
  factory _$PairedWardrobeItemModelCopyWith(_PairedWardrobeItemModel value, $Res Function(_PairedWardrobeItemModel) _then) = __$PairedWardrobeItemModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String category, String? subcategory, String primaryColor, String? imageUrl
});




}
/// @nodoc
class __$PairedWardrobeItemModelCopyWithImpl<$Res>
    implements _$PairedWardrobeItemModelCopyWith<$Res> {
  __$PairedWardrobeItemModelCopyWithImpl(this._self, this._then);

  final _PairedWardrobeItemModel _self;
  final $Res Function(_PairedWardrobeItemModel) _then;

/// Create a copy of PairedWardrobeItemModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? category = null,Object? subcategory = freezed,Object? primaryColor = null,Object? imageUrl = freezed,}) {
  return _then(_PairedWardrobeItemModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,subcategory: freezed == subcategory ? _self.subcategory : subcategory // ignore: cast_nullable_to_non_nullable
as String?,primaryColor: null == primaryColor ? _self.primaryColor : primaryColor // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ProductCompatibilityModel {

 String get productId; int get overallScore; int get colorScore; int get styleScore; int get occasionScore; int get gapScore; int get duplicatePenalty; List<String> get pairedItemIds; int get pairedItemCount; String get explanation; String? get gapRecommendation; List<PairedWardrobeItemModel> get pairedItems;
/// Create a copy of ProductCompatibilityModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductCompatibilityModelCopyWith<ProductCompatibilityModel> get copyWith => _$ProductCompatibilityModelCopyWithImpl<ProductCompatibilityModel>(this as ProductCompatibilityModel, _$identity);

  /// Serializes this ProductCompatibilityModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProductCompatibilityModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductCompatibilityModel&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.overallScore, _this.overallScore) || other.overallScore == _this.overallScore)&&(identical(other.colorScore, _this.colorScore) || other.colorScore == _this.colorScore)&&(identical(other.styleScore, _this.styleScore) || other.styleScore == _this.styleScore)&&(identical(other.occasionScore, _this.occasionScore) || other.occasionScore == _this.occasionScore)&&(identical(other.gapScore, _this.gapScore) || other.gapScore == _this.gapScore)&&(identical(other.duplicatePenalty, _this.duplicatePenalty) || other.duplicatePenalty == _this.duplicatePenalty)&&const DeepCollectionEquality().equals(other.pairedItemIds, _this.pairedItemIds)&&(identical(other.pairedItemCount, _this.pairedItemCount) || other.pairedItemCount == _this.pairedItemCount)&&(identical(other.explanation, _this.explanation) || other.explanation == _this.explanation)&&(identical(other.gapRecommendation, _this.gapRecommendation) || other.gapRecommendation == _this.gapRecommendation)&&const DeepCollectionEquality().equals(other.pairedItems, _this.pairedItems));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProductCompatibilityModel;
  return Object.hash(runtimeType,_this.productId,_this.overallScore,_this.colorScore,_this.styleScore,_this.occasionScore,_this.gapScore,_this.duplicatePenalty,const DeepCollectionEquality().hash(_this.pairedItemIds),_this.pairedItemCount,_this.explanation,_this.gapRecommendation,const DeepCollectionEquality().hash(_this.pairedItems));
}

@override
String toString() {
  final _this = this as ProductCompatibilityModel;
  return 'ProductCompatibilityModel(productId: ${_this.productId}, overallScore: ${_this.overallScore}, colorScore: ${_this.colorScore}, styleScore: ${_this.styleScore}, occasionScore: ${_this.occasionScore}, gapScore: ${_this.gapScore}, duplicatePenalty: ${_this.duplicatePenalty}, pairedItemIds: ${_this.pairedItemIds}, pairedItemCount: ${_this.pairedItemCount}, explanation: ${_this.explanation}, gapRecommendation: ${_this.gapRecommendation}, pairedItems: ${_this.pairedItems})';
}


}

/// @nodoc
abstract mixin class $ProductCompatibilityModelCopyWith<$Res>  {
  factory $ProductCompatibilityModelCopyWith(ProductCompatibilityModel value, $Res Function(ProductCompatibilityModel) _then) = _$ProductCompatibilityModelCopyWithImpl;
@useResult
$Res call({
 String productId, int overallScore, int colorScore, int styleScore, int occasionScore, int gapScore, int duplicatePenalty, List<String> pairedItemIds, int pairedItemCount, String explanation, String? gapRecommendation, List<PairedWardrobeItemModel> pairedItems
});




}
/// @nodoc
class _$ProductCompatibilityModelCopyWithImpl<$Res>
    implements $ProductCompatibilityModelCopyWith<$Res> {
  _$ProductCompatibilityModelCopyWithImpl(this._self, this._then);

  final ProductCompatibilityModel _self;
  final $Res Function(ProductCompatibilityModel) _then;

/// Create a copy of ProductCompatibilityModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productId = null,Object? overallScore = null,Object? colorScore = null,Object? styleScore = null,Object? occasionScore = null,Object? gapScore = null,Object? duplicatePenalty = null,Object? pairedItemIds = null,Object? pairedItemCount = null,Object? explanation = null,Object? gapRecommendation = freezed,Object? pairedItems = null,}) {
  return _then(ProductCompatibilityModel(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,overallScore: null == overallScore ? _self.overallScore : overallScore // ignore: cast_nullable_to_non_nullable
as int,colorScore: null == colorScore ? _self.colorScore : colorScore // ignore: cast_nullable_to_non_nullable
as int,styleScore: null == styleScore ? _self.styleScore : styleScore // ignore: cast_nullable_to_non_nullable
as int,occasionScore: null == occasionScore ? _self.occasionScore : occasionScore // ignore: cast_nullable_to_non_nullable
as int,gapScore: null == gapScore ? _self.gapScore : gapScore // ignore: cast_nullable_to_non_nullable
as int,duplicatePenalty: null == duplicatePenalty ? _self.duplicatePenalty : duplicatePenalty // ignore: cast_nullable_to_non_nullable
as int,pairedItemIds: null == pairedItemIds ? _self.pairedItemIds : pairedItemIds // ignore: cast_nullable_to_non_nullable
as List<String>,pairedItemCount: null == pairedItemCount ? _self.pairedItemCount : pairedItemCount // ignore: cast_nullable_to_non_nullable
as int,explanation: null == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as String,gapRecommendation: freezed == gapRecommendation ? _self.gapRecommendation : gapRecommendation // ignore: cast_nullable_to_non_nullable
as String?,pairedItems: null == pairedItems ? _self.pairedItems : pairedItems // ignore: cast_nullable_to_non_nullable
as List<PairedWardrobeItemModel>,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductCompatibilityModel].
extension ProductCompatibilityModelPatterns on ProductCompatibilityModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductCompatibilityModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductCompatibilityModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductCompatibilityModel value)  $default,){
final _that = this;
switch (_that) {
case _ProductCompatibilityModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductCompatibilityModel value)?  $default,){
final _that = this;
switch (_that) {
case _ProductCompatibilityModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String productId,  int overallScore,  int colorScore,  int styleScore,  int occasionScore,  int gapScore,  int duplicatePenalty,  List<String> pairedItemIds,  int pairedItemCount,  String explanation,  String? gapRecommendation,  List<PairedWardrobeItemModel> pairedItems)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductCompatibilityModel() when $default != null:
return $default(_that.productId,_that.overallScore,_that.colorScore,_that.styleScore,_that.occasionScore,_that.gapScore,_that.duplicatePenalty,_that.pairedItemIds,_that.pairedItemCount,_that.explanation,_that.gapRecommendation,_that.pairedItems);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String productId,  int overallScore,  int colorScore,  int styleScore,  int occasionScore,  int gapScore,  int duplicatePenalty,  List<String> pairedItemIds,  int pairedItemCount,  String explanation,  String? gapRecommendation,  List<PairedWardrobeItemModel> pairedItems)  $default,) {final _that = this;
switch (_that) {
case _ProductCompatibilityModel():
return $default(_that.productId,_that.overallScore,_that.colorScore,_that.styleScore,_that.occasionScore,_that.gapScore,_that.duplicatePenalty,_that.pairedItemIds,_that.pairedItemCount,_that.explanation,_that.gapRecommendation,_that.pairedItems);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String productId,  int overallScore,  int colorScore,  int styleScore,  int occasionScore,  int gapScore,  int duplicatePenalty,  List<String> pairedItemIds,  int pairedItemCount,  String explanation,  String? gapRecommendation,  List<PairedWardrobeItemModel> pairedItems)?  $default,) {final _that = this;
switch (_that) {
case _ProductCompatibilityModel() when $default != null:
return $default(_that.productId,_that.overallScore,_that.colorScore,_that.styleScore,_that.occasionScore,_that.gapScore,_that.duplicatePenalty,_that.pairedItemIds,_that.pairedItemCount,_that.explanation,_that.gapRecommendation,_that.pairedItems);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProductCompatibilityModel implements ProductCompatibilityModel {
  const _ProductCompatibilityModel({required this.productId, required this.overallScore, required this.colorScore, required this.styleScore, required this.occasionScore, required this.gapScore, this.duplicatePenalty = 0,  List<String> pairedItemIds = const <String>[], this.pairedItemCount = 0, required this.explanation, this.gapRecommendation,  List<PairedWardrobeItemModel> pairedItems = const <PairedWardrobeItemModel>[]}): _pairedItemIds = pairedItemIds,_pairedItems = pairedItems;
  factory _ProductCompatibilityModel.fromJson(Map<String, dynamic> json) => _$ProductCompatibilityModelFromJson(json);

@override final  String productId;
@override final  int overallScore;
@override final  int colorScore;
@override final  int styleScore;
@override final  int occasionScore;
@override final  int gapScore;
@override@JsonKey() final  int duplicatePenalty;
 final  List<String> _pairedItemIds;
@override@JsonKey() List<String> get pairedItemIds {
  if (_pairedItemIds is EqualUnmodifiableListView) return _pairedItemIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pairedItemIds);
}

@override@JsonKey() final  int pairedItemCount;
@override final  String explanation;
@override final  String? gapRecommendation;
 final  List<PairedWardrobeItemModel> _pairedItems;
@override@JsonKey() List<PairedWardrobeItemModel> get pairedItems {
  if (_pairedItems is EqualUnmodifiableListView) return _pairedItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pairedItems);
}


/// Create a copy of ProductCompatibilityModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductCompatibilityModelCopyWith<_ProductCompatibilityModel> get copyWith => __$ProductCompatibilityModelCopyWithImpl<_ProductCompatibilityModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductCompatibilityModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductCompatibilityModel&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.overallScore, overallScore) || other.overallScore == overallScore)&&(identical(other.colorScore, colorScore) || other.colorScore == colorScore)&&(identical(other.styleScore, styleScore) || other.styleScore == styleScore)&&(identical(other.occasionScore, occasionScore) || other.occasionScore == occasionScore)&&(identical(other.gapScore, gapScore) || other.gapScore == gapScore)&&(identical(other.duplicatePenalty, duplicatePenalty) || other.duplicatePenalty == duplicatePenalty)&&const DeepCollectionEquality().equals(other.pairedItemIds, _pairedItemIds)&&(identical(other.pairedItemCount, pairedItemCount) || other.pairedItemCount == pairedItemCount)&&(identical(other.explanation, explanation) || other.explanation == explanation)&&(identical(other.gapRecommendation, gapRecommendation) || other.gapRecommendation == gapRecommendation)&&const DeepCollectionEquality().equals(other.pairedItems, _pairedItems));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,productId,overallScore,colorScore,styleScore,occasionScore,gapScore,duplicatePenalty,const DeepCollectionEquality().hash(_pairedItemIds),pairedItemCount,explanation,gapRecommendation,const DeepCollectionEquality().hash(_pairedItems));
}

@override
String toString() {
    return 'ProductCompatibilityModel(productId: $productId, overallScore: $overallScore, colorScore: $colorScore, styleScore: $styleScore, occasionScore: $occasionScore, gapScore: $gapScore, duplicatePenalty: $duplicatePenalty, pairedItemIds: $pairedItemIds, pairedItemCount: $pairedItemCount, explanation: $explanation, gapRecommendation: $gapRecommendation, pairedItems: $pairedItems)';
}


}

/// @nodoc
abstract mixin class _$ProductCompatibilityModelCopyWith<$Res> implements $ProductCompatibilityModelCopyWith<$Res> {
  factory _$ProductCompatibilityModelCopyWith(_ProductCompatibilityModel value, $Res Function(_ProductCompatibilityModel) _then) = __$ProductCompatibilityModelCopyWithImpl;
@override @useResult
$Res call({
 String productId, int overallScore, int colorScore, int styleScore, int occasionScore, int gapScore, int duplicatePenalty, List<String> pairedItemIds, int pairedItemCount, String explanation, String? gapRecommendation, List<PairedWardrobeItemModel> pairedItems
});




}
/// @nodoc
class __$ProductCompatibilityModelCopyWithImpl<$Res>
    implements _$ProductCompatibilityModelCopyWith<$Res> {
  __$ProductCompatibilityModelCopyWithImpl(this._self, this._then);

  final _ProductCompatibilityModel _self;
  final $Res Function(_ProductCompatibilityModel) _then;

/// Create a copy of ProductCompatibilityModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productId = null,Object? overallScore = null,Object? colorScore = null,Object? styleScore = null,Object? occasionScore = null,Object? gapScore = null,Object? duplicatePenalty = null,Object? pairedItemIds = null,Object? pairedItemCount = null,Object? explanation = null,Object? gapRecommendation = freezed,Object? pairedItems = null,}) {
  return _then(_ProductCompatibilityModel(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,overallScore: null == overallScore ? _self.overallScore : overallScore // ignore: cast_nullable_to_non_nullable
as int,colorScore: null == colorScore ? _self.colorScore : colorScore // ignore: cast_nullable_to_non_nullable
as int,styleScore: null == styleScore ? _self.styleScore : styleScore // ignore: cast_nullable_to_non_nullable
as int,occasionScore: null == occasionScore ? _self.occasionScore : occasionScore // ignore: cast_nullable_to_non_nullable
as int,gapScore: null == gapScore ? _self.gapScore : gapScore // ignore: cast_nullable_to_non_nullable
as int,duplicatePenalty: null == duplicatePenalty ? _self.duplicatePenalty : duplicatePenalty // ignore: cast_nullable_to_non_nullable
as int,pairedItemIds: null == pairedItemIds ? _self._pairedItemIds : pairedItemIds // ignore: cast_nullable_to_non_nullable
as List<String>,pairedItemCount: null == pairedItemCount ? _self.pairedItemCount : pairedItemCount // ignore: cast_nullable_to_non_nullable
as int,explanation: null == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as String,gapRecommendation: freezed == gapRecommendation ? _self.gapRecommendation : gapRecommendation // ignore: cast_nullable_to_non_nullable
as String?,pairedItems: null == pairedItems ? _self._pairedItems : pairedItems // ignore: cast_nullable_to_non_nullable
as List<PairedWardrobeItemModel>,
  ));
}


}

// dart format on
