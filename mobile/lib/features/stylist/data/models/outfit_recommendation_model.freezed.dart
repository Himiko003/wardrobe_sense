// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'outfit_recommendation_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OutfitItemDto {

 String get id; String get name; String get category; String? get subcategory; String get primaryColor; String? get secondaryColor; String get pattern; String? get material; String? get style; int? get formality; bool get isFavorite; int get wearCount; String? get imageUrl;
/// Create a copy of OutfitItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutfitItemDtoCopyWith<OutfitItemDto> get copyWith => _$OutfitItemDtoCopyWithImpl<OutfitItemDto>(this as OutfitItemDto, _$identity);

  /// Serializes this OutfitItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OutfitItemDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OutfitItemDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.subcategory, _this.subcategory) || other.subcategory == _this.subcategory)&&(identical(other.primaryColor, _this.primaryColor) || other.primaryColor == _this.primaryColor)&&(identical(other.secondaryColor, _this.secondaryColor) || other.secondaryColor == _this.secondaryColor)&&(identical(other.pattern, _this.pattern) || other.pattern == _this.pattern)&&(identical(other.material, _this.material) || other.material == _this.material)&&(identical(other.style, _this.style) || other.style == _this.style)&&(identical(other.formality, _this.formality) || other.formality == _this.formality)&&(identical(other.isFavorite, _this.isFavorite) || other.isFavorite == _this.isFavorite)&&(identical(other.wearCount, _this.wearCount) || other.wearCount == _this.wearCount)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OutfitItemDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.category,_this.subcategory,_this.primaryColor,_this.secondaryColor,_this.pattern,_this.material,_this.style,_this.formality,_this.isFavorite,_this.wearCount,_this.imageUrl);
}

@override
String toString() {
  final _this = this as OutfitItemDto;
  return 'OutfitItemDto(id: ${_this.id}, name: ${_this.name}, category: ${_this.category}, subcategory: ${_this.subcategory}, primaryColor: ${_this.primaryColor}, secondaryColor: ${_this.secondaryColor}, pattern: ${_this.pattern}, material: ${_this.material}, style: ${_this.style}, formality: ${_this.formality}, isFavorite: ${_this.isFavorite}, wearCount: ${_this.wearCount}, imageUrl: ${_this.imageUrl})';
}


}

/// @nodoc
abstract mixin class $OutfitItemDtoCopyWith<$Res>  {
  factory $OutfitItemDtoCopyWith(OutfitItemDto value, $Res Function(OutfitItemDto) _then) = _$OutfitItemDtoCopyWithImpl;
@useResult
$Res call({
 String id, String name, String category, String? subcategory, String primaryColor, String? secondaryColor, String pattern, String? material, String? style, int? formality, bool isFavorite, int wearCount, String? imageUrl
});




}
/// @nodoc
class _$OutfitItemDtoCopyWithImpl<$Res>
    implements $OutfitItemDtoCopyWith<$Res> {
  _$OutfitItemDtoCopyWithImpl(this._self, this._then);

  final OutfitItemDto _self;
  final $Res Function(OutfitItemDto) _then;

/// Create a copy of OutfitItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? category = null,Object? subcategory = freezed,Object? primaryColor = null,Object? secondaryColor = freezed,Object? pattern = null,Object? material = freezed,Object? style = freezed,Object? formality = freezed,Object? isFavorite = null,Object? wearCount = null,Object? imageUrl = freezed,}) {
  return _then(OutfitItemDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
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
as bool,wearCount: null == wearCount ? _self.wearCount : wearCount // ignore: cast_nullable_to_non_nullable
as int,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OutfitItemDto].
extension OutfitItemDtoPatterns on OutfitItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OutfitItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OutfitItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OutfitItemDto value)  $default,){
final _that = this;
switch (_that) {
case _OutfitItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OutfitItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _OutfitItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String category,  String? subcategory,  String primaryColor,  String? secondaryColor,  String pattern,  String? material,  String? style,  int? formality,  bool isFavorite,  int wearCount,  String? imageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OutfitItemDto() when $default != null:
return $default(_that.id,_that.name,_that.category,_that.subcategory,_that.primaryColor,_that.secondaryColor,_that.pattern,_that.material,_that.style,_that.formality,_that.isFavorite,_that.wearCount,_that.imageUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String category,  String? subcategory,  String primaryColor,  String? secondaryColor,  String pattern,  String? material,  String? style,  int? formality,  bool isFavorite,  int wearCount,  String? imageUrl)  $default,) {final _that = this;
switch (_that) {
case _OutfitItemDto():
return $default(_that.id,_that.name,_that.category,_that.subcategory,_that.primaryColor,_that.secondaryColor,_that.pattern,_that.material,_that.style,_that.formality,_that.isFavorite,_that.wearCount,_that.imageUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String category,  String? subcategory,  String primaryColor,  String? secondaryColor,  String pattern,  String? material,  String? style,  int? formality,  bool isFavorite,  int wearCount,  String? imageUrl)?  $default,) {final _that = this;
switch (_that) {
case _OutfitItemDto() when $default != null:
return $default(_that.id,_that.name,_that.category,_that.subcategory,_that.primaryColor,_that.secondaryColor,_that.pattern,_that.material,_that.style,_that.formality,_that.isFavorite,_that.wearCount,_that.imageUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OutfitItemDto implements OutfitItemDto {
  const _OutfitItemDto({required this.id, required this.name, required this.category, this.subcategory, required this.primaryColor, this.secondaryColor, required this.pattern, this.material, this.style, this.formality, this.isFavorite = false, this.wearCount = 0, this.imageUrl});
  factory _OutfitItemDto.fromJson(Map<String, dynamic> json) => _$OutfitItemDtoFromJson(json);

@override final  String id;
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
@override@JsonKey() final  int wearCount;
@override final  String? imageUrl;

/// Create a copy of OutfitItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OutfitItemDtoCopyWith<_OutfitItemDto> get copyWith => __$OutfitItemDtoCopyWithImpl<_OutfitItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OutfitItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OutfitItemDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.subcategory, subcategory) || other.subcategory == subcategory)&&(identical(other.primaryColor, primaryColor) || other.primaryColor == primaryColor)&&(identical(other.secondaryColor, secondaryColor) || other.secondaryColor == secondaryColor)&&(identical(other.pattern, pattern) || other.pattern == pattern)&&(identical(other.material, material) || other.material == material)&&(identical(other.style, style) || other.style == style)&&(identical(other.formality, formality) || other.formality == formality)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&(identical(other.wearCount, wearCount) || other.wearCount == wearCount)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,category,subcategory,primaryColor,secondaryColor,pattern,material,style,formality,isFavorite,wearCount,imageUrl);
}

@override
String toString() {
    return 'OutfitItemDto(id: $id, name: $name, category: $category, subcategory: $subcategory, primaryColor: $primaryColor, secondaryColor: $secondaryColor, pattern: $pattern, material: $material, style: $style, formality: $formality, isFavorite: $isFavorite, wearCount: $wearCount, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class _$OutfitItemDtoCopyWith<$Res> implements $OutfitItemDtoCopyWith<$Res> {
  factory _$OutfitItemDtoCopyWith(_OutfitItemDto value, $Res Function(_OutfitItemDto) _then) = __$OutfitItemDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String category, String? subcategory, String primaryColor, String? secondaryColor, String pattern, String? material, String? style, int? formality, bool isFavorite, int wearCount, String? imageUrl
});




}
/// @nodoc
class __$OutfitItemDtoCopyWithImpl<$Res>
    implements _$OutfitItemDtoCopyWith<$Res> {
  __$OutfitItemDtoCopyWithImpl(this._self, this._then);

  final _OutfitItemDto _self;
  final $Res Function(_OutfitItemDto) _then;

/// Create a copy of OutfitItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? category = null,Object? subcategory = freezed,Object? primaryColor = null,Object? secondaryColor = freezed,Object? pattern = null,Object? material = freezed,Object? style = freezed,Object? formality = freezed,Object? isFavorite = null,Object? wearCount = null,Object? imageUrl = freezed,}) {
  return _then(_OutfitItemDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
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
as bool,wearCount: null == wearCount ? _self.wearCount : wearCount // ignore: cast_nullable_to_non_nullable
as int,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$MatchPercentagesDto {

 int get styleMatch; int get colorHarmony; int get occasionMatch; int get weatherMatch; int get personalPreference;
/// Create a copy of MatchPercentagesDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchPercentagesDtoCopyWith<MatchPercentagesDto> get copyWith => _$MatchPercentagesDtoCopyWithImpl<MatchPercentagesDto>(this as MatchPercentagesDto, _$identity);

  /// Serializes this MatchPercentagesDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MatchPercentagesDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchPercentagesDto&&(identical(other.styleMatch, _this.styleMatch) || other.styleMatch == _this.styleMatch)&&(identical(other.colorHarmony, _this.colorHarmony) || other.colorHarmony == _this.colorHarmony)&&(identical(other.occasionMatch, _this.occasionMatch) || other.occasionMatch == _this.occasionMatch)&&(identical(other.weatherMatch, _this.weatherMatch) || other.weatherMatch == _this.weatherMatch)&&(identical(other.personalPreference, _this.personalPreference) || other.personalPreference == _this.personalPreference));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MatchPercentagesDto;
  return Object.hash(runtimeType,_this.styleMatch,_this.colorHarmony,_this.occasionMatch,_this.weatherMatch,_this.personalPreference);
}

@override
String toString() {
  final _this = this as MatchPercentagesDto;
  return 'MatchPercentagesDto(styleMatch: ${_this.styleMatch}, colorHarmony: ${_this.colorHarmony}, occasionMatch: ${_this.occasionMatch}, weatherMatch: ${_this.weatherMatch}, personalPreference: ${_this.personalPreference})';
}


}

/// @nodoc
abstract mixin class $MatchPercentagesDtoCopyWith<$Res>  {
  factory $MatchPercentagesDtoCopyWith(MatchPercentagesDto value, $Res Function(MatchPercentagesDto) _then) = _$MatchPercentagesDtoCopyWithImpl;
@useResult
$Res call({
 int styleMatch, int colorHarmony, int occasionMatch, int weatherMatch, int personalPreference
});




}
/// @nodoc
class _$MatchPercentagesDtoCopyWithImpl<$Res>
    implements $MatchPercentagesDtoCopyWith<$Res> {
  _$MatchPercentagesDtoCopyWithImpl(this._self, this._then);

  final MatchPercentagesDto _self;
  final $Res Function(MatchPercentagesDto) _then;

/// Create a copy of MatchPercentagesDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? styleMatch = null,Object? colorHarmony = null,Object? occasionMatch = null,Object? weatherMatch = null,Object? personalPreference = null,}) {
  return _then(MatchPercentagesDto(
styleMatch: null == styleMatch ? _self.styleMatch : styleMatch // ignore: cast_nullable_to_non_nullable
as int,colorHarmony: null == colorHarmony ? _self.colorHarmony : colorHarmony // ignore: cast_nullable_to_non_nullable
as int,occasionMatch: null == occasionMatch ? _self.occasionMatch : occasionMatch // ignore: cast_nullable_to_non_nullable
as int,weatherMatch: null == weatherMatch ? _self.weatherMatch : weatherMatch // ignore: cast_nullable_to_non_nullable
as int,personalPreference: null == personalPreference ? _self.personalPreference : personalPreference // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MatchPercentagesDto].
extension MatchPercentagesDtoPatterns on MatchPercentagesDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchPercentagesDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchPercentagesDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchPercentagesDto value)  $default,){
final _that = this;
switch (_that) {
case _MatchPercentagesDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchPercentagesDto value)?  $default,){
final _that = this;
switch (_that) {
case _MatchPercentagesDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int styleMatch,  int colorHarmony,  int occasionMatch,  int weatherMatch,  int personalPreference)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchPercentagesDto() when $default != null:
return $default(_that.styleMatch,_that.colorHarmony,_that.occasionMatch,_that.weatherMatch,_that.personalPreference);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int styleMatch,  int colorHarmony,  int occasionMatch,  int weatherMatch,  int personalPreference)  $default,) {final _that = this;
switch (_that) {
case _MatchPercentagesDto():
return $default(_that.styleMatch,_that.colorHarmony,_that.occasionMatch,_that.weatherMatch,_that.personalPreference);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int styleMatch,  int colorHarmony,  int occasionMatch,  int weatherMatch,  int personalPreference)?  $default,) {final _that = this;
switch (_that) {
case _MatchPercentagesDto() when $default != null:
return $default(_that.styleMatch,_that.colorHarmony,_that.occasionMatch,_that.weatherMatch,_that.personalPreference);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MatchPercentagesDto implements MatchPercentagesDto {
  const _MatchPercentagesDto({this.styleMatch = 0, this.colorHarmony = 0, this.occasionMatch = 0, this.weatherMatch = 0, this.personalPreference = 0});
  factory _MatchPercentagesDto.fromJson(Map<String, dynamic> json) => _$MatchPercentagesDtoFromJson(json);

@override@JsonKey() final  int styleMatch;
@override@JsonKey() final  int colorHarmony;
@override@JsonKey() final  int occasionMatch;
@override@JsonKey() final  int weatherMatch;
@override@JsonKey() final  int personalPreference;

/// Create a copy of MatchPercentagesDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchPercentagesDtoCopyWith<_MatchPercentagesDto> get copyWith => __$MatchPercentagesDtoCopyWithImpl<_MatchPercentagesDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MatchPercentagesDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchPercentagesDto&&(identical(other.styleMatch, styleMatch) || other.styleMatch == styleMatch)&&(identical(other.colorHarmony, colorHarmony) || other.colorHarmony == colorHarmony)&&(identical(other.occasionMatch, occasionMatch) || other.occasionMatch == occasionMatch)&&(identical(other.weatherMatch, weatherMatch) || other.weatherMatch == weatherMatch)&&(identical(other.personalPreference, personalPreference) || other.personalPreference == personalPreference));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,styleMatch,colorHarmony,occasionMatch,weatherMatch,personalPreference);
}

@override
String toString() {
    return 'MatchPercentagesDto(styleMatch: $styleMatch, colorHarmony: $colorHarmony, occasionMatch: $occasionMatch, weatherMatch: $weatherMatch, personalPreference: $personalPreference)';
}


}

/// @nodoc
abstract mixin class _$MatchPercentagesDtoCopyWith<$Res> implements $MatchPercentagesDtoCopyWith<$Res> {
  factory _$MatchPercentagesDtoCopyWith(_MatchPercentagesDto value, $Res Function(_MatchPercentagesDto) _then) = __$MatchPercentagesDtoCopyWithImpl;
@override @useResult
$Res call({
 int styleMatch, int colorHarmony, int occasionMatch, int weatherMatch, int personalPreference
});




}
/// @nodoc
class __$MatchPercentagesDtoCopyWithImpl<$Res>
    implements _$MatchPercentagesDtoCopyWith<$Res> {
  __$MatchPercentagesDtoCopyWithImpl(this._self, this._then);

  final _MatchPercentagesDto _self;
  final $Res Function(_MatchPercentagesDto) _then;

/// Create a copy of MatchPercentagesDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? styleMatch = null,Object? colorHarmony = null,Object? occasionMatch = null,Object? weatherMatch = null,Object? personalPreference = null,}) {
  return _then(_MatchPercentagesDto(
styleMatch: null == styleMatch ? _self.styleMatch : styleMatch // ignore: cast_nullable_to_non_nullable
as int,colorHarmony: null == colorHarmony ? _self.colorHarmony : colorHarmony // ignore: cast_nullable_to_non_nullable
as int,occasionMatch: null == occasionMatch ? _self.occasionMatch : occasionMatch // ignore: cast_nullable_to_non_nullable
as int,weatherMatch: null == weatherMatch ? _self.weatherMatch : weatherMatch // ignore: cast_nullable_to_non_nullable
as int,personalPreference: null == personalPreference ? _self.personalPreference : personalPreference // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$OutfitRecommendationModel {

 String get signature; double get score; MatchPercentagesDto get matchPercentages; String get explanation; List<OutfitItemDto> get items;
/// Create a copy of OutfitRecommendationModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutfitRecommendationModelCopyWith<OutfitRecommendationModel> get copyWith => _$OutfitRecommendationModelCopyWithImpl<OutfitRecommendationModel>(this as OutfitRecommendationModel, _$identity);

  /// Serializes this OutfitRecommendationModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OutfitRecommendationModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OutfitRecommendationModel&&(identical(other.signature, _this.signature) || other.signature == _this.signature)&&(identical(other.score, _this.score) || other.score == _this.score)&&(identical(other.matchPercentages, _this.matchPercentages) || other.matchPercentages == _this.matchPercentages)&&(identical(other.explanation, _this.explanation) || other.explanation == _this.explanation)&&const DeepCollectionEquality().equals(other.items, _this.items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OutfitRecommendationModel;
  return Object.hash(runtimeType,_this.signature,_this.score,_this.matchPercentages,_this.explanation,const DeepCollectionEquality().hash(_this.items));
}

@override
String toString() {
  final _this = this as OutfitRecommendationModel;
  return 'OutfitRecommendationModel(signature: ${_this.signature}, score: ${_this.score}, matchPercentages: ${_this.matchPercentages}, explanation: ${_this.explanation}, items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $OutfitRecommendationModelCopyWith<$Res>  {
  factory $OutfitRecommendationModelCopyWith(OutfitRecommendationModel value, $Res Function(OutfitRecommendationModel) _then) = _$OutfitRecommendationModelCopyWithImpl;
@useResult
$Res call({
 String signature, double score, MatchPercentagesDto matchPercentages, String explanation, List<OutfitItemDto> items
});


$MatchPercentagesDtoCopyWith<$Res> get matchPercentages;

}
/// @nodoc
class _$OutfitRecommendationModelCopyWithImpl<$Res>
    implements $OutfitRecommendationModelCopyWith<$Res> {
  _$OutfitRecommendationModelCopyWithImpl(this._self, this._then);

  final OutfitRecommendationModel _self;
  final $Res Function(OutfitRecommendationModel) _then;

/// Create a copy of OutfitRecommendationModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? signature = null,Object? score = null,Object? matchPercentages = null,Object? explanation = null,Object? items = null,}) {
  return _then(OutfitRecommendationModel(
signature: null == signature ? _self.signature : signature // ignore: cast_nullable_to_non_nullable
as String,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double,matchPercentages: null == matchPercentages ? _self.matchPercentages : matchPercentages // ignore: cast_nullable_to_non_nullable
as MatchPercentagesDto,explanation: null == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<OutfitItemDto>,
  ));
}
/// Create a copy of OutfitRecommendationModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MatchPercentagesDtoCopyWith<$Res> get matchPercentages {
  
  return $MatchPercentagesDtoCopyWith<$Res>(_self.matchPercentages, (value) {
    return _then(_self.copyWith(matchPercentages: value));
  });
}
}


/// Adds pattern-matching-related methods to [OutfitRecommendationModel].
extension OutfitRecommendationModelPatterns on OutfitRecommendationModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OutfitRecommendationModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OutfitRecommendationModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OutfitRecommendationModel value)  $default,){
final _that = this;
switch (_that) {
case _OutfitRecommendationModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OutfitRecommendationModel value)?  $default,){
final _that = this;
switch (_that) {
case _OutfitRecommendationModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String signature,  double score,  MatchPercentagesDto matchPercentages,  String explanation,  List<OutfitItemDto> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OutfitRecommendationModel() when $default != null:
return $default(_that.signature,_that.score,_that.matchPercentages,_that.explanation,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String signature,  double score,  MatchPercentagesDto matchPercentages,  String explanation,  List<OutfitItemDto> items)  $default,) {final _that = this;
switch (_that) {
case _OutfitRecommendationModel():
return $default(_that.signature,_that.score,_that.matchPercentages,_that.explanation,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String signature,  double score,  MatchPercentagesDto matchPercentages,  String explanation,  List<OutfitItemDto> items)?  $default,) {final _that = this;
switch (_that) {
case _OutfitRecommendationModel() when $default != null:
return $default(_that.signature,_that.score,_that.matchPercentages,_that.explanation,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OutfitRecommendationModel implements OutfitRecommendationModel {
  const _OutfitRecommendationModel({required this.signature, required this.score, required this.matchPercentages, required this.explanation,  List<OutfitItemDto> items = const <OutfitItemDto>[]}): _items = items;
  factory _OutfitRecommendationModel.fromJson(Map<String, dynamic> json) => _$OutfitRecommendationModelFromJson(json);

@override final  String signature;
@override final  double score;
@override final  MatchPercentagesDto matchPercentages;
@override final  String explanation;
 final  List<OutfitItemDto> _items;
@override@JsonKey() List<OutfitItemDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of OutfitRecommendationModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OutfitRecommendationModelCopyWith<_OutfitRecommendationModel> get copyWith => __$OutfitRecommendationModelCopyWithImpl<_OutfitRecommendationModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OutfitRecommendationModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OutfitRecommendationModel&&(identical(other.signature, signature) || other.signature == signature)&&(identical(other.score, score) || other.score == score)&&(identical(other.matchPercentages, matchPercentages) || other.matchPercentages == matchPercentages)&&(identical(other.explanation, explanation) || other.explanation == explanation)&&const DeepCollectionEquality().equals(other.items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,signature,score,matchPercentages,explanation,const DeepCollectionEquality().hash(_items));
}

@override
String toString() {
    return 'OutfitRecommendationModel(signature: $signature, score: $score, matchPercentages: $matchPercentages, explanation: $explanation, items: $items)';
}


}

/// @nodoc
abstract mixin class _$OutfitRecommendationModelCopyWith<$Res> implements $OutfitRecommendationModelCopyWith<$Res> {
  factory _$OutfitRecommendationModelCopyWith(_OutfitRecommendationModel value, $Res Function(_OutfitRecommendationModel) _then) = __$OutfitRecommendationModelCopyWithImpl;
@override @useResult
$Res call({
 String signature, double score, MatchPercentagesDto matchPercentages, String explanation, List<OutfitItemDto> items
});


@override $MatchPercentagesDtoCopyWith<$Res> get matchPercentages;

}
/// @nodoc
class __$OutfitRecommendationModelCopyWithImpl<$Res>
    implements _$OutfitRecommendationModelCopyWith<$Res> {
  __$OutfitRecommendationModelCopyWithImpl(this._self, this._then);

  final _OutfitRecommendationModel _self;
  final $Res Function(_OutfitRecommendationModel) _then;

/// Create a copy of OutfitRecommendationModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? signature = null,Object? score = null,Object? matchPercentages = null,Object? explanation = null,Object? items = null,}) {
  return _then(_OutfitRecommendationModel(
signature: null == signature ? _self.signature : signature // ignore: cast_nullable_to_non_nullable
as String,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double,matchPercentages: null == matchPercentages ? _self.matchPercentages : matchPercentages // ignore: cast_nullable_to_non_nullable
as MatchPercentagesDto,explanation: null == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<OutfitItemDto>,
  ));
}

/// Create a copy of OutfitRecommendationModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MatchPercentagesDtoCopyWith<$Res> get matchPercentages {
  
  return $MatchPercentagesDtoCopyWith<$Res>(_self.matchPercentages, (value) {
    return _then(_self.copyWith(matchPercentages: value));
  });
}
}

// dart format on
