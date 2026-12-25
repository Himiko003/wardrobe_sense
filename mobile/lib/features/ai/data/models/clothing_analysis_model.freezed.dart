// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'clothing_analysis_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClothingAnalysisModel {

 String get analysisSource; String get category; String get subcategory; String get name; String get primaryColor; String? get secondaryColor; String get pattern; String get material; String get style; int get formality; List<String> get seasons; List<String> get occasions; double get confidence; String get notes;
/// Create a copy of ClothingAnalysisModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClothingAnalysisModelCopyWith<ClothingAnalysisModel> get copyWith => _$ClothingAnalysisModelCopyWithImpl<ClothingAnalysisModel>(this as ClothingAnalysisModel, _$identity);

  /// Serializes this ClothingAnalysisModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClothingAnalysisModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClothingAnalysisModel&&(identical(other.analysisSource, _this.analysisSource) || other.analysisSource == _this.analysisSource)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.subcategory, _this.subcategory) || other.subcategory == _this.subcategory)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.primaryColor, _this.primaryColor) || other.primaryColor == _this.primaryColor)&&(identical(other.secondaryColor, _this.secondaryColor) || other.secondaryColor == _this.secondaryColor)&&(identical(other.pattern, _this.pattern) || other.pattern == _this.pattern)&&(identical(other.material, _this.material) || other.material == _this.material)&&(identical(other.style, _this.style) || other.style == _this.style)&&(identical(other.formality, _this.formality) || other.formality == _this.formality)&&const DeepCollectionEquality().equals(other.seasons, _this.seasons)&&const DeepCollectionEquality().equals(other.occasions, _this.occasions)&&(identical(other.confidence, _this.confidence) || other.confidence == _this.confidence)&&(identical(other.notes, _this.notes) || other.notes == _this.notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClothingAnalysisModel;
  return Object.hash(runtimeType,_this.analysisSource,_this.category,_this.subcategory,_this.name,_this.primaryColor,_this.secondaryColor,_this.pattern,_this.material,_this.style,_this.formality,const DeepCollectionEquality().hash(_this.seasons),const DeepCollectionEquality().hash(_this.occasions),_this.confidence,_this.notes);
}

@override
String toString() {
  final _this = this as ClothingAnalysisModel;
  return 'ClothingAnalysisModel(analysisSource: ${_this.analysisSource}, category: ${_this.category}, subcategory: ${_this.subcategory}, name: ${_this.name}, primaryColor: ${_this.primaryColor}, secondaryColor: ${_this.secondaryColor}, pattern: ${_this.pattern}, material: ${_this.material}, style: ${_this.style}, formality: ${_this.formality}, seasons: ${_this.seasons}, occasions: ${_this.occasions}, confidence: ${_this.confidence}, notes: ${_this.notes})';
}


}

/// @nodoc
abstract mixin class $ClothingAnalysisModelCopyWith<$Res>  {
  factory $ClothingAnalysisModelCopyWith(ClothingAnalysisModel value, $Res Function(ClothingAnalysisModel) _then) = _$ClothingAnalysisModelCopyWithImpl;
@useResult
$Res call({
 String analysisSource, String category, String subcategory, String name, String primaryColor, String? secondaryColor, String pattern, String material, String style, int formality, List<String> seasons, List<String> occasions, double confidence, String notes
});




}
/// @nodoc
class _$ClothingAnalysisModelCopyWithImpl<$Res>
    implements $ClothingAnalysisModelCopyWith<$Res> {
  _$ClothingAnalysisModelCopyWithImpl(this._self, this._then);

  final ClothingAnalysisModel _self;
  final $Res Function(ClothingAnalysisModel) _then;

/// Create a copy of ClothingAnalysisModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? analysisSource = null,Object? category = null,Object? subcategory = null,Object? name = null,Object? primaryColor = null,Object? secondaryColor = freezed,Object? pattern = null,Object? material = null,Object? style = null,Object? formality = null,Object? seasons = null,Object? occasions = null,Object? confidence = null,Object? notes = null,}) {
  return _then(ClothingAnalysisModel(
analysisSource: null == analysisSource ? _self.analysisSource : analysisSource // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,subcategory: null == subcategory ? _self.subcategory : subcategory // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,primaryColor: null == primaryColor ? _self.primaryColor : primaryColor // ignore: cast_nullable_to_non_nullable
as String,secondaryColor: freezed == secondaryColor ? _self.secondaryColor : secondaryColor // ignore: cast_nullable_to_non_nullable
as String?,pattern: null == pattern ? _self.pattern : pattern // ignore: cast_nullable_to_non_nullable
as String,material: null == material ? _self.material : material // ignore: cast_nullable_to_non_nullable
as String,style: null == style ? _self.style : style // ignore: cast_nullable_to_non_nullable
as String,formality: null == formality ? _self.formality : formality // ignore: cast_nullable_to_non_nullable
as int,seasons: null == seasons ? _self.seasons : seasons // ignore: cast_nullable_to_non_nullable
as List<String>,occasions: null == occasions ? _self.occasions : occasions // ignore: cast_nullable_to_non_nullable
as List<String>,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ClothingAnalysisModel].
extension ClothingAnalysisModelPatterns on ClothingAnalysisModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClothingAnalysisModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClothingAnalysisModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClothingAnalysisModel value)  $default,){
final _that = this;
switch (_that) {
case _ClothingAnalysisModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClothingAnalysisModel value)?  $default,){
final _that = this;
switch (_that) {
case _ClothingAnalysisModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String analysisSource,  String category,  String subcategory,  String name,  String primaryColor,  String? secondaryColor,  String pattern,  String material,  String style,  int formality,  List<String> seasons,  List<String> occasions,  double confidence,  String notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClothingAnalysisModel() when $default != null:
return $default(_that.analysisSource,_that.category,_that.subcategory,_that.name,_that.primaryColor,_that.secondaryColor,_that.pattern,_that.material,_that.style,_that.formality,_that.seasons,_that.occasions,_that.confidence,_that.notes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String analysisSource,  String category,  String subcategory,  String name,  String primaryColor,  String? secondaryColor,  String pattern,  String material,  String style,  int formality,  List<String> seasons,  List<String> occasions,  double confidence,  String notes)  $default,) {final _that = this;
switch (_that) {
case _ClothingAnalysisModel():
return $default(_that.analysisSource,_that.category,_that.subcategory,_that.name,_that.primaryColor,_that.secondaryColor,_that.pattern,_that.material,_that.style,_that.formality,_that.seasons,_that.occasions,_that.confidence,_that.notes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String analysisSource,  String category,  String subcategory,  String name,  String primaryColor,  String? secondaryColor,  String pattern,  String material,  String style,  int formality,  List<String> seasons,  List<String> occasions,  double confidence,  String notes)?  $default,) {final _that = this;
switch (_that) {
case _ClothingAnalysisModel() when $default != null:
return $default(_that.analysisSource,_that.category,_that.subcategory,_that.name,_that.primaryColor,_that.secondaryColor,_that.pattern,_that.material,_that.style,_that.formality,_that.seasons,_that.occasions,_that.confidence,_that.notes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClothingAnalysisModel implements ClothingAnalysisModel {
  const _ClothingAnalysisModel({this.analysisSource = 'FALLBACK', required this.category, required this.subcategory, required this.name, required this.primaryColor, this.secondaryColor, required this.pattern, required this.material, required this.style, required this.formality,  List<String> seasons = const <String>[],  List<String> occasions = const <String>[], this.confidence = 0.0, required this.notes}): _seasons = seasons,_occasions = occasions;
  factory _ClothingAnalysisModel.fromJson(Map<String, dynamic> json) => _$ClothingAnalysisModelFromJson(json);

@override@JsonKey() final  String analysisSource;
@override final  String category;
@override final  String subcategory;
@override final  String name;
@override final  String primaryColor;
@override final  String? secondaryColor;
@override final  String pattern;
@override final  String material;
@override final  String style;
@override final  int formality;
 final  List<String> _seasons;
@override@JsonKey() List<String> get seasons {
  if (_seasons is EqualUnmodifiableListView) return _seasons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_seasons);
}

 final  List<String> _occasions;
@override@JsonKey() List<String> get occasions {
  if (_occasions is EqualUnmodifiableListView) return _occasions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_occasions);
}

@override@JsonKey() final  double confidence;
@override final  String notes;

/// Create a copy of ClothingAnalysisModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClothingAnalysisModelCopyWith<_ClothingAnalysisModel> get copyWith => __$ClothingAnalysisModelCopyWithImpl<_ClothingAnalysisModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClothingAnalysisModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClothingAnalysisModel&&(identical(other.analysisSource, analysisSource) || other.analysisSource == analysisSource)&&(identical(other.category, category) || other.category == category)&&(identical(other.subcategory, subcategory) || other.subcategory == subcategory)&&(identical(other.name, name) || other.name == name)&&(identical(other.primaryColor, primaryColor) || other.primaryColor == primaryColor)&&(identical(other.secondaryColor, secondaryColor) || other.secondaryColor == secondaryColor)&&(identical(other.pattern, pattern) || other.pattern == pattern)&&(identical(other.material, material) || other.material == material)&&(identical(other.style, style) || other.style == style)&&(identical(other.formality, formality) || other.formality == formality)&&const DeepCollectionEquality().equals(other.seasons, _seasons)&&const DeepCollectionEquality().equals(other.occasions, _occasions)&&(identical(other.confidence, confidence) || other.confidence == confidence)&&(identical(other.notes, notes) || other.notes == notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,analysisSource,category,subcategory,name,primaryColor,secondaryColor,pattern,material,style,formality,const DeepCollectionEquality().hash(_seasons),const DeepCollectionEquality().hash(_occasions),confidence,notes);
}

@override
String toString() {
    return 'ClothingAnalysisModel(analysisSource: $analysisSource, category: $category, subcategory: $subcategory, name: $name, primaryColor: $primaryColor, secondaryColor: $secondaryColor, pattern: $pattern, material: $material, style: $style, formality: $formality, seasons: $seasons, occasions: $occasions, confidence: $confidence, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$ClothingAnalysisModelCopyWith<$Res> implements $ClothingAnalysisModelCopyWith<$Res> {
  factory _$ClothingAnalysisModelCopyWith(_ClothingAnalysisModel value, $Res Function(_ClothingAnalysisModel) _then) = __$ClothingAnalysisModelCopyWithImpl;
@override @useResult
$Res call({
 String analysisSource, String category, String subcategory, String name, String primaryColor, String? secondaryColor, String pattern, String material, String style, int formality, List<String> seasons, List<String> occasions, double confidence, String notes
});




}
/// @nodoc
class __$ClothingAnalysisModelCopyWithImpl<$Res>
    implements _$ClothingAnalysisModelCopyWith<$Res> {
  __$ClothingAnalysisModelCopyWithImpl(this._self, this._then);

  final _ClothingAnalysisModel _self;
  final $Res Function(_ClothingAnalysisModel) _then;

/// Create a copy of ClothingAnalysisModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? analysisSource = null,Object? category = null,Object? subcategory = null,Object? name = null,Object? primaryColor = null,Object? secondaryColor = freezed,Object? pattern = null,Object? material = null,Object? style = null,Object? formality = null,Object? seasons = null,Object? occasions = null,Object? confidence = null,Object? notes = null,}) {
  return _then(_ClothingAnalysisModel(
analysisSource: null == analysisSource ? _self.analysisSource : analysisSource // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,subcategory: null == subcategory ? _self.subcategory : subcategory // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,primaryColor: null == primaryColor ? _self.primaryColor : primaryColor // ignore: cast_nullable_to_non_nullable
as String,secondaryColor: freezed == secondaryColor ? _self.secondaryColor : secondaryColor // ignore: cast_nullable_to_non_nullable
as String?,pattern: null == pattern ? _self.pattern : pattern // ignore: cast_nullable_to_non_nullable
as String,material: null == material ? _self.material : material // ignore: cast_nullable_to_non_nullable
as String,style: null == style ? _self.style : style // ignore: cast_nullable_to_non_nullable
as String,formality: null == formality ? _self.formality : formality // ignore: cast_nullable_to_non_nullable
as int,seasons: null == seasons ? _self._seasons : seasons // ignore: cast_nullable_to_non_nullable
as List<String>,occasions: null == occasions ? _self._occasions : occasions // ignore: cast_nullable_to_non_nullable
as List<String>,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
