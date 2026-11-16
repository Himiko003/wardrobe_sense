// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wear_history_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WearHistoryModel {

 String get id; String get wardrobeItemId; DateTime get wornAt; WardrobeOccasion? get occasion; String? get notes; DateTime get createdAt;
/// Create a copy of WearHistoryModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WearHistoryModelCopyWith<WearHistoryModel> get copyWith => _$WearHistoryModelCopyWithImpl<WearHistoryModel>(this as WearHistoryModel, _$identity);

  /// Serializes this WearHistoryModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WearHistoryModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WearHistoryModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.wardrobeItemId, _this.wardrobeItemId) || other.wardrobeItemId == _this.wardrobeItemId)&&(identical(other.wornAt, _this.wornAt) || other.wornAt == _this.wornAt)&&(identical(other.occasion, _this.occasion) || other.occasion == _this.occasion)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WearHistoryModel;
  return Object.hash(runtimeType,_this.id,_this.wardrobeItemId,_this.wornAt,_this.occasion,_this.notes,_this.createdAt);
}

@override
String toString() {
  final _this = this as WearHistoryModel;
  return 'WearHistoryModel(id: ${_this.id}, wardrobeItemId: ${_this.wardrobeItemId}, wornAt: ${_this.wornAt}, occasion: ${_this.occasion}, notes: ${_this.notes}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $WearHistoryModelCopyWith<$Res>  {
  factory $WearHistoryModelCopyWith(WearHistoryModel value, $Res Function(WearHistoryModel) _then) = _$WearHistoryModelCopyWithImpl;
@useResult
$Res call({
 String id, String wardrobeItemId, DateTime wornAt, WardrobeOccasion? occasion, String? notes, DateTime createdAt
});




}
/// @nodoc
class _$WearHistoryModelCopyWithImpl<$Res>
    implements $WearHistoryModelCopyWith<$Res> {
  _$WearHistoryModelCopyWithImpl(this._self, this._then);

  final WearHistoryModel _self;
  final $Res Function(WearHistoryModel) _then;

/// Create a copy of WearHistoryModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? wardrobeItemId = null,Object? wornAt = null,Object? occasion = freezed,Object? notes = freezed,Object? createdAt = null,}) {
  return _then(WearHistoryModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,wardrobeItemId: null == wardrobeItemId ? _self.wardrobeItemId : wardrobeItemId // ignore: cast_nullable_to_non_nullable
as String,wornAt: null == wornAt ? _self.wornAt : wornAt // ignore: cast_nullable_to_non_nullable
as DateTime,occasion: freezed == occasion ? _self.occasion : occasion // ignore: cast_nullable_to_non_nullable
as WardrobeOccasion?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [WearHistoryModel].
extension WearHistoryModelPatterns on WearHistoryModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WearHistoryModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WearHistoryModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WearHistoryModel value)  $default,){
final _that = this;
switch (_that) {
case _WearHistoryModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WearHistoryModel value)?  $default,){
final _that = this;
switch (_that) {
case _WearHistoryModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String wardrobeItemId,  DateTime wornAt,  WardrobeOccasion? occasion,  String? notes,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WearHistoryModel() when $default != null:
return $default(_that.id,_that.wardrobeItemId,_that.wornAt,_that.occasion,_that.notes,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String wardrobeItemId,  DateTime wornAt,  WardrobeOccasion? occasion,  String? notes,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _WearHistoryModel():
return $default(_that.id,_that.wardrobeItemId,_that.wornAt,_that.occasion,_that.notes,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String wardrobeItemId,  DateTime wornAt,  WardrobeOccasion? occasion,  String? notes,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _WearHistoryModel() when $default != null:
return $default(_that.id,_that.wardrobeItemId,_that.wornAt,_that.occasion,_that.notes,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WearHistoryModel implements WearHistoryModel {
  const _WearHistoryModel({required this.id, required this.wardrobeItemId, required this.wornAt, this.occasion, this.notes, required this.createdAt});
  factory _WearHistoryModel.fromJson(Map<String, dynamic> json) => _$WearHistoryModelFromJson(json);

@override final  String id;
@override final  String wardrobeItemId;
@override final  DateTime wornAt;
@override final  WardrobeOccasion? occasion;
@override final  String? notes;
@override final  DateTime createdAt;

/// Create a copy of WearHistoryModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WearHistoryModelCopyWith<_WearHistoryModel> get copyWith => __$WearHistoryModelCopyWithImpl<_WearHistoryModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WearHistoryModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WearHistoryModel&&(identical(other.id, id) || other.id == id)&&(identical(other.wardrobeItemId, wardrobeItemId) || other.wardrobeItemId == wardrobeItemId)&&(identical(other.wornAt, wornAt) || other.wornAt == wornAt)&&(identical(other.occasion, occasion) || other.occasion == occasion)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,wardrobeItemId,wornAt,occasion,notes,createdAt);
}

@override
String toString() {
    return 'WearHistoryModel(id: $id, wardrobeItemId: $wardrobeItemId, wornAt: $wornAt, occasion: $occasion, notes: $notes, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$WearHistoryModelCopyWith<$Res> implements $WearHistoryModelCopyWith<$Res> {
  factory _$WearHistoryModelCopyWith(_WearHistoryModel value, $Res Function(_WearHistoryModel) _then) = __$WearHistoryModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String wardrobeItemId, DateTime wornAt, WardrobeOccasion? occasion, String? notes, DateTime createdAt
});




}
/// @nodoc
class __$WearHistoryModelCopyWithImpl<$Res>
    implements _$WearHistoryModelCopyWith<$Res> {
  __$WearHistoryModelCopyWithImpl(this._self, this._then);

  final _WearHistoryModel _self;
  final $Res Function(_WearHistoryModel) _then;

/// Create a copy of WearHistoryModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? wardrobeItemId = null,Object? wornAt = null,Object? occasion = freezed,Object? notes = freezed,Object? createdAt = null,}) {
  return _then(_WearHistoryModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,wardrobeItemId: null == wardrobeItemId ? _self.wardrobeItemId : wardrobeItemId // ignore: cast_nullable_to_non_nullable
as String,wornAt: null == wornAt ? _self.wornAt : wornAt // ignore: cast_nullable_to_non_nullable
as DateTime,occasion: freezed == occasion ? _self.occasion : occasion // ignore: cast_nullable_to_non_nullable
as WardrobeOccasion?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
