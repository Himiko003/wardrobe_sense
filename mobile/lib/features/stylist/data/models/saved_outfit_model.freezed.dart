// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'saved_outfit_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SavedOutfitItemModel {

 String get id; String get slot; String get name; String get category; String? get subcategory; String get primaryColor; String? get secondaryColor; String get pattern; String? get material; String? get style; int? get formality; bool get isFavorite; String get status; int get wearCount; DateTime? get lastWornAt; String? get imageUrl;
/// Create a copy of SavedOutfitItemModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedOutfitItemModelCopyWith<SavedOutfitItemModel> get copyWith => _$SavedOutfitItemModelCopyWithImpl<SavedOutfitItemModel>(this as SavedOutfitItemModel, _$identity);

  /// Serializes this SavedOutfitItemModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SavedOutfitItemModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedOutfitItemModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.slot, _this.slot) || other.slot == _this.slot)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.subcategory, _this.subcategory) || other.subcategory == _this.subcategory)&&(identical(other.primaryColor, _this.primaryColor) || other.primaryColor == _this.primaryColor)&&(identical(other.secondaryColor, _this.secondaryColor) || other.secondaryColor == _this.secondaryColor)&&(identical(other.pattern, _this.pattern) || other.pattern == _this.pattern)&&(identical(other.material, _this.material) || other.material == _this.material)&&(identical(other.style, _this.style) || other.style == _this.style)&&(identical(other.formality, _this.formality) || other.formality == _this.formality)&&(identical(other.isFavorite, _this.isFavorite) || other.isFavorite == _this.isFavorite)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.wearCount, _this.wearCount) || other.wearCount == _this.wearCount)&&(identical(other.lastWornAt, _this.lastWornAt) || other.lastWornAt == _this.lastWornAt)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SavedOutfitItemModel;
  return Object.hash(runtimeType,_this.id,_this.slot,_this.name,_this.category,_this.subcategory,_this.primaryColor,_this.secondaryColor,_this.pattern,_this.material,_this.style,_this.formality,_this.isFavorite,_this.status,_this.wearCount,_this.lastWornAt,_this.imageUrl);
}

@override
String toString() {
  final _this = this as SavedOutfitItemModel;
  return 'SavedOutfitItemModel(id: ${_this.id}, slot: ${_this.slot}, name: ${_this.name}, category: ${_this.category}, subcategory: ${_this.subcategory}, primaryColor: ${_this.primaryColor}, secondaryColor: ${_this.secondaryColor}, pattern: ${_this.pattern}, material: ${_this.material}, style: ${_this.style}, formality: ${_this.formality}, isFavorite: ${_this.isFavorite}, status: ${_this.status}, wearCount: ${_this.wearCount}, lastWornAt: ${_this.lastWornAt}, imageUrl: ${_this.imageUrl})';
}


}

/// @nodoc
abstract mixin class $SavedOutfitItemModelCopyWith<$Res>  {
  factory $SavedOutfitItemModelCopyWith(SavedOutfitItemModel value, $Res Function(SavedOutfitItemModel) _then) = _$SavedOutfitItemModelCopyWithImpl;
@useResult
$Res call({
 String id, String slot, String name, String category, String? subcategory, String primaryColor, String? secondaryColor, String pattern, String? material, String? style, int? formality, bool isFavorite, String status, int wearCount, DateTime? lastWornAt, String? imageUrl
});




}
/// @nodoc
class _$SavedOutfitItemModelCopyWithImpl<$Res>
    implements $SavedOutfitItemModelCopyWith<$Res> {
  _$SavedOutfitItemModelCopyWithImpl(this._self, this._then);

  final SavedOutfitItemModel _self;
  final $Res Function(SavedOutfitItemModel) _then;

/// Create a copy of SavedOutfitItemModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slot = null,Object? name = null,Object? category = null,Object? subcategory = freezed,Object? primaryColor = null,Object? secondaryColor = freezed,Object? pattern = null,Object? material = freezed,Object? style = freezed,Object? formality = freezed,Object? isFavorite = null,Object? status = null,Object? wearCount = null,Object? lastWornAt = freezed,Object? imageUrl = freezed,}) {
  return _then(SavedOutfitItemModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slot: null == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,subcategory: freezed == subcategory ? _self.subcategory : subcategory // ignore: cast_nullable_to_non_nullable
as String?,primaryColor: null == primaryColor ? _self.primaryColor : primaryColor // ignore: cast_nullable_to_non_nullable
as String,secondaryColor: freezed == secondaryColor ? _self.secondaryColor : secondaryColor // ignore: cast_nullable_to_non_nullable
as String?,pattern: null == pattern ? _self.pattern : pattern // ignore: cast_nullable_to_non_nullable
as String,material: freezed == material ? _self.material : material // ignore: cast_nullable_to_non_nullable
as String?,style: freezed == style ? _self.style : style // ignore: cast_nullable_to_non_nullable
as String?,formality: freezed == formality ? _self.formality : formality // ignore: cast_nullable_to_non_nullable
as int?,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,wearCount: null == wearCount ? _self.wearCount : wearCount // ignore: cast_nullable_to_non_nullable
as int,lastWornAt: freezed == lastWornAt ? _self.lastWornAt : lastWornAt // ignore: cast_nullable_to_non_nullable
as DateTime?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SavedOutfitItemModel].
extension SavedOutfitItemModelPatterns on SavedOutfitItemModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SavedOutfitItemModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SavedOutfitItemModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SavedOutfitItemModel value)  $default,){
final _that = this;
switch (_that) {
case _SavedOutfitItemModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SavedOutfitItemModel value)?  $default,){
final _that = this;
switch (_that) {
case _SavedOutfitItemModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String slot,  String name,  String category,  String? subcategory,  String primaryColor,  String? secondaryColor,  String pattern,  String? material,  String? style,  int? formality,  bool isFavorite,  String status,  int wearCount,  DateTime? lastWornAt,  String? imageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SavedOutfitItemModel() when $default != null:
return $default(_that.id,_that.slot,_that.name,_that.category,_that.subcategory,_that.primaryColor,_that.secondaryColor,_that.pattern,_that.material,_that.style,_that.formality,_that.isFavorite,_that.status,_that.wearCount,_that.lastWornAt,_that.imageUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String slot,  String name,  String category,  String? subcategory,  String primaryColor,  String? secondaryColor,  String pattern,  String? material,  String? style,  int? formality,  bool isFavorite,  String status,  int wearCount,  DateTime? lastWornAt,  String? imageUrl)  $default,) {final _that = this;
switch (_that) {
case _SavedOutfitItemModel():
return $default(_that.id,_that.slot,_that.name,_that.category,_that.subcategory,_that.primaryColor,_that.secondaryColor,_that.pattern,_that.material,_that.style,_that.formality,_that.isFavorite,_that.status,_that.wearCount,_that.lastWornAt,_that.imageUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String slot,  String name,  String category,  String? subcategory,  String primaryColor,  String? secondaryColor,  String pattern,  String? material,  String? style,  int? formality,  bool isFavorite,  String status,  int wearCount,  DateTime? lastWornAt,  String? imageUrl)?  $default,) {final _that = this;
switch (_that) {
case _SavedOutfitItemModel() when $default != null:
return $default(_that.id,_that.slot,_that.name,_that.category,_that.subcategory,_that.primaryColor,_that.secondaryColor,_that.pattern,_that.material,_that.style,_that.formality,_that.isFavorite,_that.status,_that.wearCount,_that.lastWornAt,_that.imageUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SavedOutfitItemModel implements SavedOutfitItemModel {
  const _SavedOutfitItemModel({required this.id, required this.slot, required this.name, required this.category, this.subcategory, required this.primaryColor, this.secondaryColor, required this.pattern, this.material, this.style, this.formality, this.isFavorite = false, this.status = 'ACTIVE', this.wearCount = 0, this.lastWornAt, this.imageUrl});
  factory _SavedOutfitItemModel.fromJson(Map<String, dynamic> json) => _$SavedOutfitItemModelFromJson(json);

@override final  String id;
@override final  String slot;
@override final  String name;
@override final  String category;
@override final  String? subcategory;
@override final  String primaryColor;
@override final  String? secondaryColor;
@override final  String pattern;
@override final  String? material;
@override final  String? style;
@override final  int? formality;
@override@JsonKey() final  bool isFavorite;
@override@JsonKey() final  String status;
@override@JsonKey() final  int wearCount;
@override final  DateTime? lastWornAt;
@override final  String? imageUrl;

/// Create a copy of SavedOutfitItemModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedOutfitItemModelCopyWith<_SavedOutfitItemModel> get copyWith => __$SavedOutfitItemModelCopyWithImpl<_SavedOutfitItemModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SavedOutfitItemModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedOutfitItemModel&&(identical(other.id, id) || other.id == id)&&(identical(other.slot, slot) || other.slot == slot)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.subcategory, subcategory) || other.subcategory == subcategory)&&(identical(other.primaryColor, primaryColor) || other.primaryColor == primaryColor)&&(identical(other.secondaryColor, secondaryColor) || other.secondaryColor == secondaryColor)&&(identical(other.pattern, pattern) || other.pattern == pattern)&&(identical(other.material, material) || other.material == material)&&(identical(other.style, style) || other.style == style)&&(identical(other.formality, formality) || other.formality == formality)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&(identical(other.status, status) || other.status == status)&&(identical(other.wearCount, wearCount) || other.wearCount == wearCount)&&(identical(other.lastWornAt, lastWornAt) || other.lastWornAt == lastWornAt)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,slot,name,category,subcategory,primaryColor,secondaryColor,pattern,material,style,formality,isFavorite,status,wearCount,lastWornAt,imageUrl);
}

@override
String toString() {
    return 'SavedOutfitItemModel(id: $id, slot: $slot, name: $name, category: $category, subcategory: $subcategory, primaryColor: $primaryColor, secondaryColor: $secondaryColor, pattern: $pattern, material: $material, style: $style, formality: $formality, isFavorite: $isFavorite, status: $status, wearCount: $wearCount, lastWornAt: $lastWornAt, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class _$SavedOutfitItemModelCopyWith<$Res> implements $SavedOutfitItemModelCopyWith<$Res> {
  factory _$SavedOutfitItemModelCopyWith(_SavedOutfitItemModel value, $Res Function(_SavedOutfitItemModel) _then) = __$SavedOutfitItemModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String slot, String name, String category, String? subcategory, String primaryColor, String? secondaryColor, String pattern, String? material, String? style, int? formality, bool isFavorite, String status, int wearCount, DateTime? lastWornAt, String? imageUrl
});




}
/// @nodoc
class __$SavedOutfitItemModelCopyWithImpl<$Res>
    implements _$SavedOutfitItemModelCopyWith<$Res> {
  __$SavedOutfitItemModelCopyWithImpl(this._self, this._then);

  final _SavedOutfitItemModel _self;
  final $Res Function(_SavedOutfitItemModel) _then;

/// Create a copy of SavedOutfitItemModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slot = null,Object? name = null,Object? category = null,Object? subcategory = freezed,Object? primaryColor = null,Object? secondaryColor = freezed,Object? pattern = null,Object? material = freezed,Object? style = freezed,Object? formality = freezed,Object? isFavorite = null,Object? status = null,Object? wearCount = null,Object? lastWornAt = freezed,Object? imageUrl = freezed,}) {
  return _then(_SavedOutfitItemModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,slot: null == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,subcategory: freezed == subcategory ? _self.subcategory : subcategory // ignore: cast_nullable_to_non_nullable
as String?,primaryColor: null == primaryColor ? _self.primaryColor : primaryColor // ignore: cast_nullable_to_non_nullable
as String,secondaryColor: freezed == secondaryColor ? _self.secondaryColor : secondaryColor // ignore: cast_nullable_to_non_nullable
as String?,pattern: null == pattern ? _self.pattern : pattern // ignore: cast_nullable_to_non_nullable
as String,material: freezed == material ? _self.material : material // ignore: cast_nullable_to_non_nullable
as String?,style: freezed == style ? _self.style : style // ignore: cast_nullable_to_non_nullable
as String?,formality: freezed == formality ? _self.formality : formality // ignore: cast_nullable_to_non_nullable
as int?,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,wearCount: null == wearCount ? _self.wearCount : wearCount // ignore: cast_nullable_to_non_nullable
as int,lastWornAt: freezed == lastWornAt ? _self.lastWornAt : lastWornAt // ignore: cast_nullable_to_non_nullable
as DateTime?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SavedOutfitModel {

 String get id; String? get name; String get signature; double? get score; Map<String, dynamic>? get matchPercentages; String? get explanation; String? get occasion; String? get style; bool get isFavorite; int get wearCount; DateTime? get lastWornAt; DateTime get createdAt; DateTime get updatedAt; List<SavedOutfitItemModel> get items;
/// Create a copy of SavedOutfitModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedOutfitModelCopyWith<SavedOutfitModel> get copyWith => _$SavedOutfitModelCopyWithImpl<SavedOutfitModel>(this as SavedOutfitModel, _$identity);

  /// Serializes this SavedOutfitModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SavedOutfitModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedOutfitModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.signature, _this.signature) || other.signature == _this.signature)&&(identical(other.score, _this.score) || other.score == _this.score)&&const DeepCollectionEquality().equals(other.matchPercentages, _this.matchPercentages)&&(identical(other.explanation, _this.explanation) || other.explanation == _this.explanation)&&(identical(other.occasion, _this.occasion) || other.occasion == _this.occasion)&&(identical(other.style, _this.style) || other.style == _this.style)&&(identical(other.isFavorite, _this.isFavorite) || other.isFavorite == _this.isFavorite)&&(identical(other.wearCount, _this.wearCount) || other.wearCount == _this.wearCount)&&(identical(other.lastWornAt, _this.lastWornAt) || other.lastWornAt == _this.lastWornAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&const DeepCollectionEquality().equals(other.items, _this.items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SavedOutfitModel;
  return Object.hash(runtimeType,_this.id,_this.name,_this.signature,_this.score,const DeepCollectionEquality().hash(_this.matchPercentages),_this.explanation,_this.occasion,_this.style,_this.isFavorite,_this.wearCount,_this.lastWornAt,_this.createdAt,_this.updatedAt,const DeepCollectionEquality().hash(_this.items));
}

@override
String toString() {
  final _this = this as SavedOutfitModel;
  return 'SavedOutfitModel(id: ${_this.id}, name: ${_this.name}, signature: ${_this.signature}, score: ${_this.score}, matchPercentages: ${_this.matchPercentages}, explanation: ${_this.explanation}, occasion: ${_this.occasion}, style: ${_this.style}, isFavorite: ${_this.isFavorite}, wearCount: ${_this.wearCount}, lastWornAt: ${_this.lastWornAt}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $SavedOutfitModelCopyWith<$Res>  {
  factory $SavedOutfitModelCopyWith(SavedOutfitModel value, $Res Function(SavedOutfitModel) _then) = _$SavedOutfitModelCopyWithImpl;
@useResult
$Res call({
 String id, String? name, String signature, double? score, Map<String, dynamic>? matchPercentages, String? explanation, String? occasion, String? style, bool isFavorite, int wearCount, DateTime? lastWornAt, DateTime createdAt, DateTime updatedAt, List<SavedOutfitItemModel> items
});




}
/// @nodoc
class _$SavedOutfitModelCopyWithImpl<$Res>
    implements $SavedOutfitModelCopyWith<$Res> {
  _$SavedOutfitModelCopyWithImpl(this._self, this._then);

  final SavedOutfitModel _self;
  final $Res Function(SavedOutfitModel) _then;

/// Create a copy of SavedOutfitModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = freezed,Object? signature = null,Object? score = freezed,Object? matchPercentages = freezed,Object? explanation = freezed,Object? occasion = freezed,Object? style = freezed,Object? isFavorite = null,Object? wearCount = null,Object? lastWornAt = freezed,Object? createdAt = null,Object? updatedAt = null,Object? items = null,}) {
  return _then(SavedOutfitModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,signature: null == signature ? _self.signature : signature // ignore: cast_nullable_to_non_nullable
as String,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double?,matchPercentages: freezed == matchPercentages ? _self.matchPercentages : matchPercentages // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,explanation: freezed == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as String?,occasion: freezed == occasion ? _self.occasion : occasion // ignore: cast_nullable_to_non_nullable
as String?,style: freezed == style ? _self.style : style // ignore: cast_nullable_to_non_nullable
as String?,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,wearCount: null == wearCount ? _self.wearCount : wearCount // ignore: cast_nullable_to_non_nullable
as int,lastWornAt: freezed == lastWornAt ? _self.lastWornAt : lastWornAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<SavedOutfitItemModel>,
  ));
}

}


/// Adds pattern-matching-related methods to [SavedOutfitModel].
extension SavedOutfitModelPatterns on SavedOutfitModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SavedOutfitModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SavedOutfitModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SavedOutfitModel value)  $default,){
final _that = this;
switch (_that) {
case _SavedOutfitModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SavedOutfitModel value)?  $default,){
final _that = this;
switch (_that) {
case _SavedOutfitModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? name,  String signature,  double? score,  Map<String, dynamic>? matchPercentages,  String? explanation,  String? occasion,  String? style,  bool isFavorite,  int wearCount,  DateTime? lastWornAt,  DateTime createdAt,  DateTime updatedAt,  List<SavedOutfitItemModel> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SavedOutfitModel() when $default != null:
return $default(_that.id,_that.name,_that.signature,_that.score,_that.matchPercentages,_that.explanation,_that.occasion,_that.style,_that.isFavorite,_that.wearCount,_that.lastWornAt,_that.createdAt,_that.updatedAt,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? name,  String signature,  double? score,  Map<String, dynamic>? matchPercentages,  String? explanation,  String? occasion,  String? style,  bool isFavorite,  int wearCount,  DateTime? lastWornAt,  DateTime createdAt,  DateTime updatedAt,  List<SavedOutfitItemModel> items)  $default,) {final _that = this;
switch (_that) {
case _SavedOutfitModel():
return $default(_that.id,_that.name,_that.signature,_that.score,_that.matchPercentages,_that.explanation,_that.occasion,_that.style,_that.isFavorite,_that.wearCount,_that.lastWornAt,_that.createdAt,_that.updatedAt,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? name,  String signature,  double? score,  Map<String, dynamic>? matchPercentages,  String? explanation,  String? occasion,  String? style,  bool isFavorite,  int wearCount,  DateTime? lastWornAt,  DateTime createdAt,  DateTime updatedAt,  List<SavedOutfitItemModel> items)?  $default,) {final _that = this;
switch (_that) {
case _SavedOutfitModel() when $default != null:
return $default(_that.id,_that.name,_that.signature,_that.score,_that.matchPercentages,_that.explanation,_that.occasion,_that.style,_that.isFavorite,_that.wearCount,_that.lastWornAt,_that.createdAt,_that.updatedAt,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SavedOutfitModel implements SavedOutfitModel {
  const _SavedOutfitModel({required this.id, this.name, required this.signature, this.score,  Map<String, dynamic>? matchPercentages, this.explanation, this.occasion, this.style, this.isFavorite = false, this.wearCount = 0, this.lastWornAt, required this.createdAt, required this.updatedAt,  List<SavedOutfitItemModel> items = const <SavedOutfitItemModel>[]}): _matchPercentages = matchPercentages,_items = items;
  factory _SavedOutfitModel.fromJson(Map<String, dynamic> json) => _$SavedOutfitModelFromJson(json);

@override final  String id;
@override final  String? name;
@override final  String signature;
@override final  double? score;
 final  Map<String, dynamic>? _matchPercentages;
@override Map<String, dynamic>? get matchPercentages {
  final value = _matchPercentages;
  if (value == null) return null;
  if (_matchPercentages is EqualUnmodifiableMapView) return _matchPercentages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override final  String? explanation;
@override final  String? occasion;
@override final  String? style;
@override@JsonKey() final  bool isFavorite;
@override@JsonKey() final  int wearCount;
@override final  DateTime? lastWornAt;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
 final  List<SavedOutfitItemModel> _items;
@override@JsonKey() List<SavedOutfitItemModel> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of SavedOutfitModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedOutfitModelCopyWith<_SavedOutfitModel> get copyWith => __$SavedOutfitModelCopyWithImpl<_SavedOutfitModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SavedOutfitModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedOutfitModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.signature, signature) || other.signature == signature)&&(identical(other.score, score) || other.score == score)&&const DeepCollectionEquality().equals(other.matchPercentages, _matchPercentages)&&(identical(other.explanation, explanation) || other.explanation == explanation)&&(identical(other.occasion, occasion) || other.occasion == occasion)&&(identical(other.style, style) || other.style == style)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&(identical(other.wearCount, wearCount) || other.wearCount == wearCount)&&(identical(other.lastWornAt, lastWornAt) || other.lastWornAt == lastWornAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other.items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,signature,score,const DeepCollectionEquality().hash(_matchPercentages),explanation,occasion,style,isFavorite,wearCount,lastWornAt,createdAt,updatedAt,const DeepCollectionEquality().hash(_items));
}

@override
String toString() {
    return 'SavedOutfitModel(id: $id, name: $name, signature: $signature, score: $score, matchPercentages: $matchPercentages, explanation: $explanation, occasion: $occasion, style: $style, isFavorite: $isFavorite, wearCount: $wearCount, lastWornAt: $lastWornAt, createdAt: $createdAt, updatedAt: $updatedAt, items: $items)';
}


}

/// @nodoc
abstract mixin class _$SavedOutfitModelCopyWith<$Res> implements $SavedOutfitModelCopyWith<$Res> {
  factory _$SavedOutfitModelCopyWith(_SavedOutfitModel value, $Res Function(_SavedOutfitModel) _then) = __$SavedOutfitModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String? name, String signature, double? score, Map<String, dynamic>? matchPercentages, String? explanation, String? occasion, String? style, bool isFavorite, int wearCount, DateTime? lastWornAt, DateTime createdAt, DateTime updatedAt, List<SavedOutfitItemModel> items
});




}
/// @nodoc
class __$SavedOutfitModelCopyWithImpl<$Res>
    implements _$SavedOutfitModelCopyWith<$Res> {
  __$SavedOutfitModelCopyWithImpl(this._self, this._then);

  final _SavedOutfitModel _self;
  final $Res Function(_SavedOutfitModel) _then;

/// Create a copy of SavedOutfitModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = freezed,Object? signature = null,Object? score = freezed,Object? matchPercentages = freezed,Object? explanation = freezed,Object? occasion = freezed,Object? style = freezed,Object? isFavorite = null,Object? wearCount = null,Object? lastWornAt = freezed,Object? createdAt = null,Object? updatedAt = null,Object? items = null,}) {
  return _then(_SavedOutfitModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,signature: null == signature ? _self.signature : signature // ignore: cast_nullable_to_non_nullable
as String,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double?,matchPercentages: freezed == matchPercentages ? _self._matchPercentages : matchPercentages // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,explanation: freezed == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as String?,occasion: freezed == occasion ? _self.occasion : occasion // ignore: cast_nullable_to_non_nullable
as String?,style: freezed == style ? _self.style : style // ignore: cast_nullable_to_non_nullable
as String?,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,wearCount: null == wearCount ? _self.wearCount : wearCount // ignore: cast_nullable_to_non_nullable
as int,lastWornAt: freezed == lastWornAt ? _self.lastWornAt : lastWornAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<SavedOutfitItemModel>,
  ));
}


}

// dart format on
