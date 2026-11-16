// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wardrobe_image_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WardrobeImageModel {

 String get id; String get wardrobeItemId; String get objectKey; String get mimeType; int get byteSize; int get width; int get height; String? get checksumSha256; bool get isPrimary; int get sortOrder; String? get url; DateTime get createdAt; DateTime get updatedAt;
/// Create a copy of WardrobeImageModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WardrobeImageModelCopyWith<WardrobeImageModel> get copyWith => _$WardrobeImageModelCopyWithImpl<WardrobeImageModel>(this as WardrobeImageModel, _$identity);

  /// Serializes this WardrobeImageModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WardrobeImageModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WardrobeImageModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.wardrobeItemId, _this.wardrobeItemId) || other.wardrobeItemId == _this.wardrobeItemId)&&(identical(other.objectKey, _this.objectKey) || other.objectKey == _this.objectKey)&&(identical(other.mimeType, _this.mimeType) || other.mimeType == _this.mimeType)&&(identical(other.byteSize, _this.byteSize) || other.byteSize == _this.byteSize)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.checksumSha256, _this.checksumSha256) || other.checksumSha256 == _this.checksumSha256)&&(identical(other.isPrimary, _this.isPrimary) || other.isPrimary == _this.isPrimary)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WardrobeImageModel;
  return Object.hash(runtimeType,_this.id,_this.wardrobeItemId,_this.objectKey,_this.mimeType,_this.byteSize,_this.width,_this.height,_this.checksumSha256,_this.isPrimary,_this.sortOrder,_this.url,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as WardrobeImageModel;
  return 'WardrobeImageModel(id: ${_this.id}, wardrobeItemId: ${_this.wardrobeItemId}, objectKey: ${_this.objectKey}, mimeType: ${_this.mimeType}, byteSize: ${_this.byteSize}, width: ${_this.width}, height: ${_this.height}, checksumSha256: ${_this.checksumSha256}, isPrimary: ${_this.isPrimary}, sortOrder: ${_this.sortOrder}, url: ${_this.url}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $WardrobeImageModelCopyWith<$Res>  {
  factory $WardrobeImageModelCopyWith(WardrobeImageModel value, $Res Function(WardrobeImageModel) _then) = _$WardrobeImageModelCopyWithImpl;
@useResult
$Res call({
 String id, String wardrobeItemId, String objectKey, String mimeType, int byteSize, int width, int height, String? checksumSha256, bool isPrimary, int sortOrder, String? url, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class _$WardrobeImageModelCopyWithImpl<$Res>
    implements $WardrobeImageModelCopyWith<$Res> {
  _$WardrobeImageModelCopyWithImpl(this._self, this._then);

  final WardrobeImageModel _self;
  final $Res Function(WardrobeImageModel) _then;

/// Create a copy of WardrobeImageModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? wardrobeItemId = null,Object? objectKey = null,Object? mimeType = null,Object? byteSize = null,Object? width = null,Object? height = null,Object? checksumSha256 = freezed,Object? isPrimary = null,Object? sortOrder = null,Object? url = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(WardrobeImageModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,wardrobeItemId: null == wardrobeItemId ? _self.wardrobeItemId : wardrobeItemId // ignore: cast_nullable_to_non_nullable
as String,objectKey: null == objectKey ? _self.objectKey : objectKey // ignore: cast_nullable_to_non_nullable
as String,mimeType: null == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String,byteSize: null == byteSize ? _self.byteSize : byteSize // ignore: cast_nullable_to_non_nullable
as int,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,checksumSha256: freezed == checksumSha256 ? _self.checksumSha256 : checksumSha256 // ignore: cast_nullable_to_non_nullable
as String?,isPrimary: null == isPrimary ? _self.isPrimary : isPrimary // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [WardrobeImageModel].
extension WardrobeImageModelPatterns on WardrobeImageModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WardrobeImageModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WardrobeImageModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WardrobeImageModel value)  $default,){
final _that = this;
switch (_that) {
case _WardrobeImageModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WardrobeImageModel value)?  $default,){
final _that = this;
switch (_that) {
case _WardrobeImageModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String wardrobeItemId,  String objectKey,  String mimeType,  int byteSize,  int width,  int height,  String? checksumSha256,  bool isPrimary,  int sortOrder,  String? url,  DateTime createdAt,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WardrobeImageModel() when $default != null:
return $default(_that.id,_that.wardrobeItemId,_that.objectKey,_that.mimeType,_that.byteSize,_that.width,_that.height,_that.checksumSha256,_that.isPrimary,_that.sortOrder,_that.url,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String wardrobeItemId,  String objectKey,  String mimeType,  int byteSize,  int width,  int height,  String? checksumSha256,  bool isPrimary,  int sortOrder,  String? url,  DateTime createdAt,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _WardrobeImageModel():
return $default(_that.id,_that.wardrobeItemId,_that.objectKey,_that.mimeType,_that.byteSize,_that.width,_that.height,_that.checksumSha256,_that.isPrimary,_that.sortOrder,_that.url,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String wardrobeItemId,  String objectKey,  String mimeType,  int byteSize,  int width,  int height,  String? checksumSha256,  bool isPrimary,  int sortOrder,  String? url,  DateTime createdAt,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _WardrobeImageModel() when $default != null:
return $default(_that.id,_that.wardrobeItemId,_that.objectKey,_that.mimeType,_that.byteSize,_that.width,_that.height,_that.checksumSha256,_that.isPrimary,_that.sortOrder,_that.url,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WardrobeImageModel implements WardrobeImageModel {
  const _WardrobeImageModel({required this.id, required this.wardrobeItemId, required this.objectKey, required this.mimeType, required this.byteSize, required this.width, required this.height, this.checksumSha256, this.isPrimary = false, this.sortOrder = 0, this.url, required this.createdAt, required this.updatedAt});
  factory _WardrobeImageModel.fromJson(Map<String, dynamic> json) => _$WardrobeImageModelFromJson(json);

@override final  String id;
@override final  String wardrobeItemId;
@override final  String objectKey;
@override final  String mimeType;
@override final  int byteSize;
@override final  int width;
@override final  int height;
@override final  String? checksumSha256;
@override@JsonKey() final  bool isPrimary;
@override@JsonKey() final  int sortOrder;
@override final  String? url;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;

/// Create a copy of WardrobeImageModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WardrobeImageModelCopyWith<_WardrobeImageModel> get copyWith => __$WardrobeImageModelCopyWithImpl<_WardrobeImageModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WardrobeImageModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WardrobeImageModel&&(identical(other.id, id) || other.id == id)&&(identical(other.wardrobeItemId, wardrobeItemId) || other.wardrobeItemId == wardrobeItemId)&&(identical(other.objectKey, objectKey) || other.objectKey == objectKey)&&(identical(other.mimeType, mimeType) || other.mimeType == mimeType)&&(identical(other.byteSize, byteSize) || other.byteSize == byteSize)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.checksumSha256, checksumSha256) || other.checksumSha256 == checksumSha256)&&(identical(other.isPrimary, isPrimary) || other.isPrimary == isPrimary)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.url, url) || other.url == url)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,wardrobeItemId,objectKey,mimeType,byteSize,width,height,checksumSha256,isPrimary,sortOrder,url,createdAt,updatedAt);
}

@override
String toString() {
    return 'WardrobeImageModel(id: $id, wardrobeItemId: $wardrobeItemId, objectKey: $objectKey, mimeType: $mimeType, byteSize: $byteSize, width: $width, height: $height, checksumSha256: $checksumSha256, isPrimary: $isPrimary, sortOrder: $sortOrder, url: $url, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$WardrobeImageModelCopyWith<$Res> implements $WardrobeImageModelCopyWith<$Res> {
  factory _$WardrobeImageModelCopyWith(_WardrobeImageModel value, $Res Function(_WardrobeImageModel) _then) = __$WardrobeImageModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String wardrobeItemId, String objectKey, String mimeType, int byteSize, int width, int height, String? checksumSha256, bool isPrimary, int sortOrder, String? url, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class __$WardrobeImageModelCopyWithImpl<$Res>
    implements _$WardrobeImageModelCopyWith<$Res> {
  __$WardrobeImageModelCopyWithImpl(this._self, this._then);

  final _WardrobeImageModel _self;
  final $Res Function(_WardrobeImageModel) _then;

/// Create a copy of WardrobeImageModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? wardrobeItemId = null,Object? objectKey = null,Object? mimeType = null,Object? byteSize = null,Object? width = null,Object? height = null,Object? checksumSha256 = freezed,Object? isPrimary = null,Object? sortOrder = null,Object? url = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_WardrobeImageModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,wardrobeItemId: null == wardrobeItemId ? _self.wardrobeItemId : wardrobeItemId // ignore: cast_nullable_to_non_nullable
as String,objectKey: null == objectKey ? _self.objectKey : objectKey // ignore: cast_nullable_to_non_nullable
as String,mimeType: null == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String,byteSize: null == byteSize ? _self.byteSize : byteSize // ignore: cast_nullable_to_non_nullable
as int,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,checksumSha256: freezed == checksumSha256 ? _self.checksumSha256 : checksumSha256 // ignore: cast_nullable_to_non_nullable
as String?,isPrimary: null == isPrimary ? _self.isPrimary : isPrimary // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
