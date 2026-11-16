// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stylist_chat_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StylistMessageModel {

 String get role; String get text; DateTime? get timestamp;
/// Create a copy of StylistMessageModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StylistMessageModelCopyWith<StylistMessageModel> get copyWith => _$StylistMessageModelCopyWithImpl<StylistMessageModel>(this as StylistMessageModel, _$identity);

  /// Serializes this StylistMessageModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StylistMessageModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StylistMessageModel&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.timestamp, _this.timestamp) || other.timestamp == _this.timestamp));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StylistMessageModel;
  return Object.hash(runtimeType,_this.role,_this.text,_this.timestamp);
}

@override
String toString() {
  final _this = this as StylistMessageModel;
  return 'StylistMessageModel(role: ${_this.role}, text: ${_this.text}, timestamp: ${_this.timestamp})';
}


}

/// @nodoc
abstract mixin class $StylistMessageModelCopyWith<$Res>  {
  factory $StylistMessageModelCopyWith(StylistMessageModel value, $Res Function(StylistMessageModel) _then) = _$StylistMessageModelCopyWithImpl;
@useResult
$Res call({
 String role, String text, DateTime? timestamp
});




}
/// @nodoc
class _$StylistMessageModelCopyWithImpl<$Res>
    implements $StylistMessageModelCopyWith<$Res> {
  _$StylistMessageModelCopyWithImpl(this._self, this._then);

  final StylistMessageModel _self;
  final $Res Function(StylistMessageModel) _then;

/// Create a copy of StylistMessageModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? role = null,Object? text = null,Object? timestamp = freezed,}) {
  return _then(StylistMessageModel(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,timestamp: freezed == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [StylistMessageModel].
extension StylistMessageModelPatterns on StylistMessageModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StylistMessageModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StylistMessageModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StylistMessageModel value)  $default,){
final _that = this;
switch (_that) {
case _StylistMessageModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StylistMessageModel value)?  $default,){
final _that = this;
switch (_that) {
case _StylistMessageModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String role,  String text,  DateTime? timestamp)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StylistMessageModel() when $default != null:
return $default(_that.role,_that.text,_that.timestamp);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String role,  String text,  DateTime? timestamp)  $default,) {final _that = this;
switch (_that) {
case _StylistMessageModel():
return $default(_that.role,_that.text,_that.timestamp);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String role,  String text,  DateTime? timestamp)?  $default,) {final _that = this;
switch (_that) {
case _StylistMessageModel() when $default != null:
return $default(_that.role,_that.text,_that.timestamp);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StylistMessageModel implements StylistMessageModel {
  const _StylistMessageModel({required this.role, required this.text, this.timestamp});
  factory _StylistMessageModel.fromJson(Map<String, dynamic> json) => _$StylistMessageModelFromJson(json);

@override final  String role;
@override final  String text;
@override final  DateTime? timestamp;

/// Create a copy of StylistMessageModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StylistMessageModelCopyWith<_StylistMessageModel> get copyWith => __$StylistMessageModelCopyWithImpl<_StylistMessageModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StylistMessageModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StylistMessageModel&&(identical(other.role, role) || other.role == role)&&(identical(other.text, text) || other.text == text)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,role,text,timestamp);
}

@override
String toString() {
    return 'StylistMessageModel(role: $role, text: $text, timestamp: $timestamp)';
}


}

/// @nodoc
abstract mixin class _$StylistMessageModelCopyWith<$Res> implements $StylistMessageModelCopyWith<$Res> {
  factory _$StylistMessageModelCopyWith(_StylistMessageModel value, $Res Function(_StylistMessageModel) _then) = __$StylistMessageModelCopyWithImpl;
@override @useResult
$Res call({
 String role, String text, DateTime? timestamp
});




}
/// @nodoc
class __$StylistMessageModelCopyWithImpl<$Res>
    implements _$StylistMessageModelCopyWith<$Res> {
  __$StylistMessageModelCopyWithImpl(this._self, this._then);

  final _StylistMessageModel _self;
  final $Res Function(_StylistMessageModel) _then;

/// Create a copy of StylistMessageModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? role = null,Object? text = null,Object? timestamp = freezed,}) {
  return _then(_StylistMessageModel(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,timestamp: freezed == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$StylistChatResponseModel {

 String get reply; List<String> get suggestedItemIds; List<String> get referencedGaps;
/// Create a copy of StylistChatResponseModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StylistChatResponseModelCopyWith<StylistChatResponseModel> get copyWith => _$StylistChatResponseModelCopyWithImpl<StylistChatResponseModel>(this as StylistChatResponseModel, _$identity);

  /// Serializes this StylistChatResponseModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StylistChatResponseModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StylistChatResponseModel&&(identical(other.reply, _this.reply) || other.reply == _this.reply)&&const DeepCollectionEquality().equals(other.suggestedItemIds, _this.suggestedItemIds)&&const DeepCollectionEquality().equals(other.referencedGaps, _this.referencedGaps));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StylistChatResponseModel;
  return Object.hash(runtimeType,_this.reply,const DeepCollectionEquality().hash(_this.suggestedItemIds),const DeepCollectionEquality().hash(_this.referencedGaps));
}

@override
String toString() {
  final _this = this as StylistChatResponseModel;
  return 'StylistChatResponseModel(reply: ${_this.reply}, suggestedItemIds: ${_this.suggestedItemIds}, referencedGaps: ${_this.referencedGaps})';
}


}

/// @nodoc
abstract mixin class $StylistChatResponseModelCopyWith<$Res>  {
  factory $StylistChatResponseModelCopyWith(StylistChatResponseModel value, $Res Function(StylistChatResponseModel) _then) = _$StylistChatResponseModelCopyWithImpl;
@useResult
$Res call({
 String reply, List<String> suggestedItemIds, List<String> referencedGaps
});




}
/// @nodoc
class _$StylistChatResponseModelCopyWithImpl<$Res>
    implements $StylistChatResponseModelCopyWith<$Res> {
  _$StylistChatResponseModelCopyWithImpl(this._self, this._then);

  final StylistChatResponseModel _self;
  final $Res Function(StylistChatResponseModel) _then;

/// Create a copy of StylistChatResponseModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reply = null,Object? suggestedItemIds = null,Object? referencedGaps = null,}) {
  return _then(StylistChatResponseModel(
reply: null == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as String,suggestedItemIds: null == suggestedItemIds ? _self.suggestedItemIds : suggestedItemIds // ignore: cast_nullable_to_non_nullable
as List<String>,referencedGaps: null == referencedGaps ? _self.referencedGaps : referencedGaps // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [StylistChatResponseModel].
extension StylistChatResponseModelPatterns on StylistChatResponseModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StylistChatResponseModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StylistChatResponseModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StylistChatResponseModel value)  $default,){
final _that = this;
switch (_that) {
case _StylistChatResponseModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StylistChatResponseModel value)?  $default,){
final _that = this;
switch (_that) {
case _StylistChatResponseModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String reply,  List<String> suggestedItemIds,  List<String> referencedGaps)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StylistChatResponseModel() when $default != null:
return $default(_that.reply,_that.suggestedItemIds,_that.referencedGaps);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String reply,  List<String> suggestedItemIds,  List<String> referencedGaps)  $default,) {final _that = this;
switch (_that) {
case _StylistChatResponseModel():
return $default(_that.reply,_that.suggestedItemIds,_that.referencedGaps);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String reply,  List<String> suggestedItemIds,  List<String> referencedGaps)?  $default,) {final _that = this;
switch (_that) {
case _StylistChatResponseModel() when $default != null:
return $default(_that.reply,_that.suggestedItemIds,_that.referencedGaps);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StylistChatResponseModel implements StylistChatResponseModel {
  const _StylistChatResponseModel({required this.reply,  List<String> suggestedItemIds = const <String>[],  List<String> referencedGaps = const <String>[]}): _suggestedItemIds = suggestedItemIds,_referencedGaps = referencedGaps;
  factory _StylistChatResponseModel.fromJson(Map<String, dynamic> json) => _$StylistChatResponseModelFromJson(json);

@override final  String reply;
 final  List<String> _suggestedItemIds;
@override@JsonKey() List<String> get suggestedItemIds {
  if (_suggestedItemIds is EqualUnmodifiableListView) return _suggestedItemIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_suggestedItemIds);
}

 final  List<String> _referencedGaps;
@override@JsonKey() List<String> get referencedGaps {
  if (_referencedGaps is EqualUnmodifiableListView) return _referencedGaps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_referencedGaps);
}


/// Create a copy of StylistChatResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StylistChatResponseModelCopyWith<_StylistChatResponseModel> get copyWith => __$StylistChatResponseModelCopyWithImpl<_StylistChatResponseModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StylistChatResponseModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StylistChatResponseModel&&(identical(other.reply, reply) || other.reply == reply)&&const DeepCollectionEquality().equals(other.suggestedItemIds, _suggestedItemIds)&&const DeepCollectionEquality().equals(other.referencedGaps, _referencedGaps));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,reply,const DeepCollectionEquality().hash(_suggestedItemIds),const DeepCollectionEquality().hash(_referencedGaps));
}

@override
String toString() {
    return 'StylistChatResponseModel(reply: $reply, suggestedItemIds: $suggestedItemIds, referencedGaps: $referencedGaps)';
}


}

/// @nodoc
abstract mixin class _$StylistChatResponseModelCopyWith<$Res> implements $StylistChatResponseModelCopyWith<$Res> {
  factory _$StylistChatResponseModelCopyWith(_StylistChatResponseModel value, $Res Function(_StylistChatResponseModel) _then) = __$StylistChatResponseModelCopyWithImpl;
@override @useResult
$Res call({
 String reply, List<String> suggestedItemIds, List<String> referencedGaps
});




}
/// @nodoc
class __$StylistChatResponseModelCopyWithImpl<$Res>
    implements _$StylistChatResponseModelCopyWith<$Res> {
  __$StylistChatResponseModelCopyWithImpl(this._self, this._then);

  final _StylistChatResponseModel _self;
  final $Res Function(_StylistChatResponseModel) _then;

/// Create a copy of StylistChatResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reply = null,Object? suggestedItemIds = null,Object? referencedGaps = null,}) {
  return _then(_StylistChatResponseModel(
reply: null == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as String,suggestedItemIds: null == suggestedItemIds ? _self._suggestedItemIds : suggestedItemIds // ignore: cast_nullable_to_non_nullable
as List<String>,referencedGaps: null == referencedGaps ? _self._referencedGaps : referencedGaps // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
