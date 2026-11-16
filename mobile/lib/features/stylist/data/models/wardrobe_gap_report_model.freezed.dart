// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wardrobe_gap_report_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WardrobeInsightModel {

 String get code; String get severity; String? get category; String? get band; String get message; Map<String, dynamic>? get evidence;
/// Create a copy of WardrobeInsightModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WardrobeInsightModelCopyWith<WardrobeInsightModel> get copyWith => _$WardrobeInsightModelCopyWithImpl<WardrobeInsightModel>(this as WardrobeInsightModel, _$identity);

  /// Serializes this WardrobeInsightModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WardrobeInsightModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WardrobeInsightModel&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.severity, _this.severity) || other.severity == _this.severity)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.band, _this.band) || other.band == _this.band)&&(identical(other.message, _this.message) || other.message == _this.message)&&const DeepCollectionEquality().equals(other.evidence, _this.evidence));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WardrobeInsightModel;
  return Object.hash(runtimeType,_this.code,_this.severity,_this.category,_this.band,_this.message,const DeepCollectionEquality().hash(_this.evidence));
}

@override
String toString() {
  final _this = this as WardrobeInsightModel;
  return 'WardrobeInsightModel(code: ${_this.code}, severity: ${_this.severity}, category: ${_this.category}, band: ${_this.band}, message: ${_this.message}, evidence: ${_this.evidence})';
}


}

/// @nodoc
abstract mixin class $WardrobeInsightModelCopyWith<$Res>  {
  factory $WardrobeInsightModelCopyWith(WardrobeInsightModel value, $Res Function(WardrobeInsightModel) _then) = _$WardrobeInsightModelCopyWithImpl;
@useResult
$Res call({
 String code, String severity, String? category, String? band, String message, Map<String, dynamic>? evidence
});




}
/// @nodoc
class _$WardrobeInsightModelCopyWithImpl<$Res>
    implements $WardrobeInsightModelCopyWith<$Res> {
  _$WardrobeInsightModelCopyWithImpl(this._self, this._then);

  final WardrobeInsightModel _self;
  final $Res Function(WardrobeInsightModel) _then;

/// Create a copy of WardrobeInsightModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? severity = null,Object? category = freezed,Object? band = freezed,Object? message = null,Object? evidence = freezed,}) {
  return _then(WardrobeInsightModel(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,severity: null == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,band: freezed == band ? _self.band : band // ignore: cast_nullable_to_non_nullable
as String?,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,evidence: freezed == evidence ? _self.evidence : evidence // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}

}


/// Adds pattern-matching-related methods to [WardrobeInsightModel].
extension WardrobeInsightModelPatterns on WardrobeInsightModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WardrobeInsightModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WardrobeInsightModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WardrobeInsightModel value)  $default,){
final _that = this;
switch (_that) {
case _WardrobeInsightModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WardrobeInsightModel value)?  $default,){
final _that = this;
switch (_that) {
case _WardrobeInsightModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String severity,  String? category,  String? band,  String message,  Map<String, dynamic>? evidence)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WardrobeInsightModel() when $default != null:
return $default(_that.code,_that.severity,_that.category,_that.band,_that.message,_that.evidence);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String severity,  String? category,  String? band,  String message,  Map<String, dynamic>? evidence)  $default,) {final _that = this;
switch (_that) {
case _WardrobeInsightModel():
return $default(_that.code,_that.severity,_that.category,_that.band,_that.message,_that.evidence);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String severity,  String? category,  String? band,  String message,  Map<String, dynamic>? evidence)?  $default,) {final _that = this;
switch (_that) {
case _WardrobeInsightModel() when $default != null:
return $default(_that.code,_that.severity,_that.category,_that.band,_that.message,_that.evidence);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WardrobeInsightModel implements WardrobeInsightModel {
  const _WardrobeInsightModel({required this.code, required this.severity, this.category, this.band, required this.message,  Map<String, dynamic>? evidence}): _evidence = evidence;
  factory _WardrobeInsightModel.fromJson(Map<String, dynamic> json) => _$WardrobeInsightModelFromJson(json);

@override final  String code;
@override final  String severity;
@override final  String? category;
@override final  String? band;
@override final  String message;
 final  Map<String, dynamic>? _evidence;
@override Map<String, dynamic>? get evidence {
  final value = _evidence;
  if (value == null) return null;
  if (_evidence is EqualUnmodifiableMapView) return _evidence;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of WardrobeInsightModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WardrobeInsightModelCopyWith<_WardrobeInsightModel> get copyWith => __$WardrobeInsightModelCopyWithImpl<_WardrobeInsightModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WardrobeInsightModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WardrobeInsightModel&&(identical(other.code, code) || other.code == code)&&(identical(other.severity, severity) || other.severity == severity)&&(identical(other.category, category) || other.category == category)&&(identical(other.band, band) || other.band == band)&&(identical(other.message, message) || other.message == message)&&const DeepCollectionEquality().equals(other.evidence, _evidence));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,code,severity,category,band,message,const DeepCollectionEquality().hash(_evidence));
}

@override
String toString() {
    return 'WardrobeInsightModel(code: $code, severity: $severity, category: $category, band: $band, message: $message, evidence: $evidence)';
}


}

/// @nodoc
abstract mixin class _$WardrobeInsightModelCopyWith<$Res> implements $WardrobeInsightModelCopyWith<$Res> {
  factory _$WardrobeInsightModelCopyWith(_WardrobeInsightModel value, $Res Function(_WardrobeInsightModel) _then) = __$WardrobeInsightModelCopyWithImpl;
@override @useResult
$Res call({
 String code, String severity, String? category, String? band, String message, Map<String, dynamic>? evidence
});




}
/// @nodoc
class __$WardrobeInsightModelCopyWithImpl<$Res>
    implements _$WardrobeInsightModelCopyWith<$Res> {
  __$WardrobeInsightModelCopyWithImpl(this._self, this._then);

  final _WardrobeInsightModel _self;
  final $Res Function(_WardrobeInsightModel) _then;

/// Create a copy of WardrobeInsightModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? severity = null,Object? category = freezed,Object? band = freezed,Object? message = null,Object? evidence = freezed,}) {
  return _then(_WardrobeInsightModel(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,severity: null == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,band: freezed == band ? _self.band : band // ignore: cast_nullable_to_non_nullable
as String?,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,evidence: freezed == evidence ? _self._evidence : evidence // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}


}


/// @nodoc
mixin _$WardrobeGapStatsModel {

 Map<String, int> get countsByCategory; Map<String, int> get countsByBand; double? get neutralShare; double? get averageFormality;
/// Create a copy of WardrobeGapStatsModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WardrobeGapStatsModelCopyWith<WardrobeGapStatsModel> get copyWith => _$WardrobeGapStatsModelCopyWithImpl<WardrobeGapStatsModel>(this as WardrobeGapStatsModel, _$identity);

  /// Serializes this WardrobeGapStatsModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WardrobeGapStatsModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WardrobeGapStatsModel&&const DeepCollectionEquality().equals(other.countsByCategory, _this.countsByCategory)&&const DeepCollectionEquality().equals(other.countsByBand, _this.countsByBand)&&(identical(other.neutralShare, _this.neutralShare) || other.neutralShare == _this.neutralShare)&&(identical(other.averageFormality, _this.averageFormality) || other.averageFormality == _this.averageFormality));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WardrobeGapStatsModel;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.countsByCategory),const DeepCollectionEquality().hash(_this.countsByBand),_this.neutralShare,_this.averageFormality);
}

@override
String toString() {
  final _this = this as WardrobeGapStatsModel;
  return 'WardrobeGapStatsModel(countsByCategory: ${_this.countsByCategory}, countsByBand: ${_this.countsByBand}, neutralShare: ${_this.neutralShare}, averageFormality: ${_this.averageFormality})';
}


}

/// @nodoc
abstract mixin class $WardrobeGapStatsModelCopyWith<$Res>  {
  factory $WardrobeGapStatsModelCopyWith(WardrobeGapStatsModel value, $Res Function(WardrobeGapStatsModel) _then) = _$WardrobeGapStatsModelCopyWithImpl;
@useResult
$Res call({
 Map<String, int> countsByCategory, Map<String, int> countsByBand, double? neutralShare, double? averageFormality
});




}
/// @nodoc
class _$WardrobeGapStatsModelCopyWithImpl<$Res>
    implements $WardrobeGapStatsModelCopyWith<$Res> {
  _$WardrobeGapStatsModelCopyWithImpl(this._self, this._then);

  final WardrobeGapStatsModel _self;
  final $Res Function(WardrobeGapStatsModel) _then;

/// Create a copy of WardrobeGapStatsModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? countsByCategory = null,Object? countsByBand = null,Object? neutralShare = freezed,Object? averageFormality = freezed,}) {
  return _then(WardrobeGapStatsModel(
countsByCategory: null == countsByCategory ? _self.countsByCategory : countsByCategory // ignore: cast_nullable_to_non_nullable
as Map<String, int>,countsByBand: null == countsByBand ? _self.countsByBand : countsByBand // ignore: cast_nullable_to_non_nullable
as Map<String, int>,neutralShare: freezed == neutralShare ? _self.neutralShare : neutralShare // ignore: cast_nullable_to_non_nullable
as double?,averageFormality: freezed == averageFormality ? _self.averageFormality : averageFormality // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [WardrobeGapStatsModel].
extension WardrobeGapStatsModelPatterns on WardrobeGapStatsModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WardrobeGapStatsModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WardrobeGapStatsModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WardrobeGapStatsModel value)  $default,){
final _that = this;
switch (_that) {
case _WardrobeGapStatsModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WardrobeGapStatsModel value)?  $default,){
final _that = this;
switch (_that) {
case _WardrobeGapStatsModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, int> countsByCategory,  Map<String, int> countsByBand,  double? neutralShare,  double? averageFormality)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WardrobeGapStatsModel() when $default != null:
return $default(_that.countsByCategory,_that.countsByBand,_that.neutralShare,_that.averageFormality);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, int> countsByCategory,  Map<String, int> countsByBand,  double? neutralShare,  double? averageFormality)  $default,) {final _that = this;
switch (_that) {
case _WardrobeGapStatsModel():
return $default(_that.countsByCategory,_that.countsByBand,_that.neutralShare,_that.averageFormality);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, int> countsByCategory,  Map<String, int> countsByBand,  double? neutralShare,  double? averageFormality)?  $default,) {final _that = this;
switch (_that) {
case _WardrobeGapStatsModel() when $default != null:
return $default(_that.countsByCategory,_that.countsByBand,_that.neutralShare,_that.averageFormality);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WardrobeGapStatsModel implements WardrobeGapStatsModel {
  const _WardrobeGapStatsModel({ Map<String, int> countsByCategory = const <String, int>{},  Map<String, int> countsByBand = const <String, int>{}, this.neutralShare, this.averageFormality}): _countsByCategory = countsByCategory,_countsByBand = countsByBand;
  factory _WardrobeGapStatsModel.fromJson(Map<String, dynamic> json) => _$WardrobeGapStatsModelFromJson(json);

 final  Map<String, int> _countsByCategory;
@override@JsonKey() Map<String, int> get countsByCategory {
  if (_countsByCategory is EqualUnmodifiableMapView) return _countsByCategory;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_countsByCategory);
}

 final  Map<String, int> _countsByBand;
@override@JsonKey() Map<String, int> get countsByBand {
  if (_countsByBand is EqualUnmodifiableMapView) return _countsByBand;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_countsByBand);
}

@override final  double? neutralShare;
@override final  double? averageFormality;

/// Create a copy of WardrobeGapStatsModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WardrobeGapStatsModelCopyWith<_WardrobeGapStatsModel> get copyWith => __$WardrobeGapStatsModelCopyWithImpl<_WardrobeGapStatsModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WardrobeGapStatsModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WardrobeGapStatsModel&&const DeepCollectionEquality().equals(other.countsByCategory, _countsByCategory)&&const DeepCollectionEquality().equals(other.countsByBand, _countsByBand)&&(identical(other.neutralShare, neutralShare) || other.neutralShare == neutralShare)&&(identical(other.averageFormality, averageFormality) || other.averageFormality == averageFormality));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_countsByCategory),const DeepCollectionEquality().hash(_countsByBand),neutralShare,averageFormality);
}

@override
String toString() {
    return 'WardrobeGapStatsModel(countsByCategory: $countsByCategory, countsByBand: $countsByBand, neutralShare: $neutralShare, averageFormality: $averageFormality)';
}


}

/// @nodoc
abstract mixin class _$WardrobeGapStatsModelCopyWith<$Res> implements $WardrobeGapStatsModelCopyWith<$Res> {
  factory _$WardrobeGapStatsModelCopyWith(_WardrobeGapStatsModel value, $Res Function(_WardrobeGapStatsModel) _then) = __$WardrobeGapStatsModelCopyWithImpl;
@override @useResult
$Res call({
 Map<String, int> countsByCategory, Map<String, int> countsByBand, double? neutralShare, double? averageFormality
});




}
/// @nodoc
class __$WardrobeGapStatsModelCopyWithImpl<$Res>
    implements _$WardrobeGapStatsModelCopyWith<$Res> {
  __$WardrobeGapStatsModelCopyWithImpl(this._self, this._then);

  final _WardrobeGapStatsModel _self;
  final $Res Function(_WardrobeGapStatsModel) _then;

/// Create a copy of WardrobeGapStatsModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? countsByCategory = null,Object? countsByBand = null,Object? neutralShare = freezed,Object? averageFormality = freezed,}) {
  return _then(_WardrobeGapStatsModel(
countsByCategory: null == countsByCategory ? _self._countsByCategory : countsByCategory // ignore: cast_nullable_to_non_nullable
as Map<String, int>,countsByBand: null == countsByBand ? _self._countsByBand : countsByBand // ignore: cast_nullable_to_non_nullable
as Map<String, int>,neutralShare: freezed == neutralShare ? _self.neutralShare : neutralShare // ignore: cast_nullable_to_non_nullable
as double?,averageFormality: freezed == averageFormality ? _self.averageFormality : averageFormality // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$WardrobeGapReportModel {

 String get summary; int get totalItems; List<WardrobeInsightModel> get strengths; List<WardrobeInsightModel> get gaps; List<WardrobeInsightModel> get saturation; WardrobeGapStatsModel get stats;
/// Create a copy of WardrobeGapReportModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WardrobeGapReportModelCopyWith<WardrobeGapReportModel> get copyWith => _$WardrobeGapReportModelCopyWithImpl<WardrobeGapReportModel>(this as WardrobeGapReportModel, _$identity);

  /// Serializes this WardrobeGapReportModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WardrobeGapReportModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WardrobeGapReportModel&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.totalItems, _this.totalItems) || other.totalItems == _this.totalItems)&&const DeepCollectionEquality().equals(other.strengths, _this.strengths)&&const DeepCollectionEquality().equals(other.gaps, _this.gaps)&&const DeepCollectionEquality().equals(other.saturation, _this.saturation)&&(identical(other.stats, _this.stats) || other.stats == _this.stats));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WardrobeGapReportModel;
  return Object.hash(runtimeType,_this.summary,_this.totalItems,const DeepCollectionEquality().hash(_this.strengths),const DeepCollectionEquality().hash(_this.gaps),const DeepCollectionEquality().hash(_this.saturation),_this.stats);
}

@override
String toString() {
  final _this = this as WardrobeGapReportModel;
  return 'WardrobeGapReportModel(summary: ${_this.summary}, totalItems: ${_this.totalItems}, strengths: ${_this.strengths}, gaps: ${_this.gaps}, saturation: ${_this.saturation}, stats: ${_this.stats})';
}


}

/// @nodoc
abstract mixin class $WardrobeGapReportModelCopyWith<$Res>  {
  factory $WardrobeGapReportModelCopyWith(WardrobeGapReportModel value, $Res Function(WardrobeGapReportModel) _then) = _$WardrobeGapReportModelCopyWithImpl;
@useResult
$Res call({
 String summary, int totalItems, List<WardrobeInsightModel> strengths, List<WardrobeInsightModel> gaps, List<WardrobeInsightModel> saturation, WardrobeGapStatsModel stats
});


$WardrobeGapStatsModelCopyWith<$Res> get stats;

}
/// @nodoc
class _$WardrobeGapReportModelCopyWithImpl<$Res>
    implements $WardrobeGapReportModelCopyWith<$Res> {
  _$WardrobeGapReportModelCopyWithImpl(this._self, this._then);

  final WardrobeGapReportModel _self;
  final $Res Function(WardrobeGapReportModel) _then;

/// Create a copy of WardrobeGapReportModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? summary = null,Object? totalItems = null,Object? strengths = null,Object? gaps = null,Object? saturation = null,Object? stats = null,}) {
  return _then(WardrobeGapReportModel(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,totalItems: null == totalItems ? _self.totalItems : totalItems // ignore: cast_nullable_to_non_nullable
as int,strengths: null == strengths ? _self.strengths : strengths // ignore: cast_nullable_to_non_nullable
as List<WardrobeInsightModel>,gaps: null == gaps ? _self.gaps : gaps // ignore: cast_nullable_to_non_nullable
as List<WardrobeInsightModel>,saturation: null == saturation ? _self.saturation : saturation // ignore: cast_nullable_to_non_nullable
as List<WardrobeInsightModel>,stats: null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as WardrobeGapStatsModel,
  ));
}
/// Create a copy of WardrobeGapReportModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WardrobeGapStatsModelCopyWith<$Res> get stats {
  
  return $WardrobeGapStatsModelCopyWith<$Res>(_self.stats, (value) {
    return _then(_self.copyWith(stats: value));
  });
}
}


/// Adds pattern-matching-related methods to [WardrobeGapReportModel].
extension WardrobeGapReportModelPatterns on WardrobeGapReportModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WardrobeGapReportModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WardrobeGapReportModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WardrobeGapReportModel value)  $default,){
final _that = this;
switch (_that) {
case _WardrobeGapReportModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WardrobeGapReportModel value)?  $default,){
final _that = this;
switch (_that) {
case _WardrobeGapReportModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String summary,  int totalItems,  List<WardrobeInsightModel> strengths,  List<WardrobeInsightModel> gaps,  List<WardrobeInsightModel> saturation,  WardrobeGapStatsModel stats)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WardrobeGapReportModel() when $default != null:
return $default(_that.summary,_that.totalItems,_that.strengths,_that.gaps,_that.saturation,_that.stats);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String summary,  int totalItems,  List<WardrobeInsightModel> strengths,  List<WardrobeInsightModel> gaps,  List<WardrobeInsightModel> saturation,  WardrobeGapStatsModel stats)  $default,) {final _that = this;
switch (_that) {
case _WardrobeGapReportModel():
return $default(_that.summary,_that.totalItems,_that.strengths,_that.gaps,_that.saturation,_that.stats);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String summary,  int totalItems,  List<WardrobeInsightModel> strengths,  List<WardrobeInsightModel> gaps,  List<WardrobeInsightModel> saturation,  WardrobeGapStatsModel stats)?  $default,) {final _that = this;
switch (_that) {
case _WardrobeGapReportModel() when $default != null:
return $default(_that.summary,_that.totalItems,_that.strengths,_that.gaps,_that.saturation,_that.stats);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WardrobeGapReportModel implements WardrobeGapReportModel {
  const _WardrobeGapReportModel({required this.summary, required this.totalItems,  List<WardrobeInsightModel> strengths = const <WardrobeInsightModel>[],  List<WardrobeInsightModel> gaps = const <WardrobeInsightModel>[],  List<WardrobeInsightModel> saturation = const <WardrobeInsightModel>[], required this.stats}): _strengths = strengths,_gaps = gaps,_saturation = saturation;
  factory _WardrobeGapReportModel.fromJson(Map<String, dynamic> json) => _$WardrobeGapReportModelFromJson(json);

@override final  String summary;
@override final  int totalItems;
 final  List<WardrobeInsightModel> _strengths;
@override@JsonKey() List<WardrobeInsightModel> get strengths {
  if (_strengths is EqualUnmodifiableListView) return _strengths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_strengths);
}

 final  List<WardrobeInsightModel> _gaps;
@override@JsonKey() List<WardrobeInsightModel> get gaps {
  if (_gaps is EqualUnmodifiableListView) return _gaps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_gaps);
}

 final  List<WardrobeInsightModel> _saturation;
@override@JsonKey() List<WardrobeInsightModel> get saturation {
  if (_saturation is EqualUnmodifiableListView) return _saturation;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_saturation);
}

@override final  WardrobeGapStatsModel stats;

/// Create a copy of WardrobeGapReportModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WardrobeGapReportModelCopyWith<_WardrobeGapReportModel> get copyWith => __$WardrobeGapReportModelCopyWithImpl<_WardrobeGapReportModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WardrobeGapReportModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WardrobeGapReportModel&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.totalItems, totalItems) || other.totalItems == totalItems)&&const DeepCollectionEquality().equals(other.strengths, _strengths)&&const DeepCollectionEquality().equals(other.gaps, _gaps)&&const DeepCollectionEquality().equals(other.saturation, _saturation)&&(identical(other.stats, stats) || other.stats == stats));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,summary,totalItems,const DeepCollectionEquality().hash(_strengths),const DeepCollectionEquality().hash(_gaps),const DeepCollectionEquality().hash(_saturation),stats);
}

@override
String toString() {
    return 'WardrobeGapReportModel(summary: $summary, totalItems: $totalItems, strengths: $strengths, gaps: $gaps, saturation: $saturation, stats: $stats)';
}


}

/// @nodoc
abstract mixin class _$WardrobeGapReportModelCopyWith<$Res> implements $WardrobeGapReportModelCopyWith<$Res> {
  factory _$WardrobeGapReportModelCopyWith(_WardrobeGapReportModel value, $Res Function(_WardrobeGapReportModel) _then) = __$WardrobeGapReportModelCopyWithImpl;
@override @useResult
$Res call({
 String summary, int totalItems, List<WardrobeInsightModel> strengths, List<WardrobeInsightModel> gaps, List<WardrobeInsightModel> saturation, WardrobeGapStatsModel stats
});


@override $WardrobeGapStatsModelCopyWith<$Res> get stats;

}
/// @nodoc
class __$WardrobeGapReportModelCopyWithImpl<$Res>
    implements _$WardrobeGapReportModelCopyWith<$Res> {
  __$WardrobeGapReportModelCopyWithImpl(this._self, this._then);

  final _WardrobeGapReportModel _self;
  final $Res Function(_WardrobeGapReportModel) _then;

/// Create a copy of WardrobeGapReportModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? summary = null,Object? totalItems = null,Object? strengths = null,Object? gaps = null,Object? saturation = null,Object? stats = null,}) {
  return _then(_WardrobeGapReportModel(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,totalItems: null == totalItems ? _self.totalItems : totalItems // ignore: cast_nullable_to_non_nullable
as int,strengths: null == strengths ? _self._strengths : strengths // ignore: cast_nullable_to_non_nullable
as List<WardrobeInsightModel>,gaps: null == gaps ? _self._gaps : gaps // ignore: cast_nullable_to_non_nullable
as List<WardrobeInsightModel>,saturation: null == saturation ? _self._saturation : saturation // ignore: cast_nullable_to_non_nullable
as List<WardrobeInsightModel>,stats: null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as WardrobeGapStatsModel,
  ));
}

/// Create a copy of WardrobeGapReportModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WardrobeGapStatsModelCopyWith<$Res> get stats {
  
  return $WardrobeGapStatsModelCopyWith<$Res>(_self.stats, (value) {
    return _then(_self.copyWith(stats: value));
  });
}
}

// dart format on
