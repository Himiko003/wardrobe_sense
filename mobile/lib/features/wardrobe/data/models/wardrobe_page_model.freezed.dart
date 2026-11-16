// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wardrobe_page_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WardrobePageModel {

 List<WardrobeItemModel> get items; int get page; int get limit; int get total; int get totalPages;
/// Create a copy of WardrobePageModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WardrobePageModelCopyWith<WardrobePageModel> get copyWith => _$WardrobePageModelCopyWithImpl<WardrobePageModel>(this as WardrobePageModel, _$identity);

  /// Serializes this WardrobePageModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WardrobePageModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WardrobePageModel&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.totalPages, _this.totalPages) || other.totalPages == _this.totalPages));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WardrobePageModel;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.page,_this.limit,_this.total,_this.totalPages);
}

@override
String toString() {
  final _this = this as WardrobePageModel;
  return 'WardrobePageModel(items: ${_this.items}, page: ${_this.page}, limit: ${_this.limit}, total: ${_this.total}, totalPages: ${_this.totalPages})';
}


}

/// @nodoc
abstract mixin class $WardrobePageModelCopyWith<$Res>  {
  factory $WardrobePageModelCopyWith(WardrobePageModel value, $Res Function(WardrobePageModel) _then) = _$WardrobePageModelCopyWithImpl;
@useResult
$Res call({
 List<WardrobeItemModel> items, int page, int limit, int total, int totalPages
});




}
/// @nodoc
class _$WardrobePageModelCopyWithImpl<$Res>
    implements $WardrobePageModelCopyWith<$Res> {
  _$WardrobePageModelCopyWithImpl(this._self, this._then);

  final WardrobePageModel _self;
  final $Res Function(WardrobePageModel) _then;

/// Create a copy of WardrobePageModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? page = null,Object? limit = null,Object? total = null,Object? totalPages = null,}) {
  return _then(WardrobePageModel(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<WardrobeItemModel>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,totalPages: null == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [WardrobePageModel].
extension WardrobePageModelPatterns on WardrobePageModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WardrobePageModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WardrobePageModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WardrobePageModel value)  $default,){
final _that = this;
switch (_that) {
case _WardrobePageModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WardrobePageModel value)?  $default,){
final _that = this;
switch (_that) {
case _WardrobePageModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<WardrobeItemModel> items,  int page,  int limit,  int total,  int totalPages)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WardrobePageModel() when $default != null:
return $default(_that.items,_that.page,_that.limit,_that.total,_that.totalPages);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<WardrobeItemModel> items,  int page,  int limit,  int total,  int totalPages)  $default,) {final _that = this;
switch (_that) {
case _WardrobePageModel():
return $default(_that.items,_that.page,_that.limit,_that.total,_that.totalPages);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<WardrobeItemModel> items,  int page,  int limit,  int total,  int totalPages)?  $default,) {final _that = this;
switch (_that) {
case _WardrobePageModel() when $default != null:
return $default(_that.items,_that.page,_that.limit,_that.total,_that.totalPages);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WardrobePageModel implements WardrobePageModel {
  const _WardrobePageModel({ List<WardrobeItemModel> items = const <WardrobeItemModel>[], required this.page, required this.limit, required this.total, required this.totalPages}): _items = items;
  factory _WardrobePageModel.fromJson(Map<String, dynamic> json) => _$WardrobePageModelFromJson(json);

 final  List<WardrobeItemModel> _items;
@override@JsonKey() List<WardrobeItemModel> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int page;
@override final  int limit;
@override final  int total;
@override final  int totalPages;

/// Create a copy of WardrobePageModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WardrobePageModelCopyWith<_WardrobePageModel> get copyWith => __$WardrobePageModelCopyWithImpl<_WardrobePageModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WardrobePageModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WardrobePageModel&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.page, page) || other.page == page)&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.total, total) || other.total == total)&&(identical(other.totalPages, totalPages) || other.totalPages == totalPages));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),page,limit,total,totalPages);
}

@override
String toString() {
    return 'WardrobePageModel(items: $items, page: $page, limit: $limit, total: $total, totalPages: $totalPages)';
}


}

/// @nodoc
abstract mixin class _$WardrobePageModelCopyWith<$Res> implements $WardrobePageModelCopyWith<$Res> {
  factory _$WardrobePageModelCopyWith(_WardrobePageModel value, $Res Function(_WardrobePageModel) _then) = __$WardrobePageModelCopyWithImpl;
@override @useResult
$Res call({
 List<WardrobeItemModel> items, int page, int limit, int total, int totalPages
});




}
/// @nodoc
class __$WardrobePageModelCopyWithImpl<$Res>
    implements _$WardrobePageModelCopyWith<$Res> {
  __$WardrobePageModelCopyWithImpl(this._self, this._then);

  final _WardrobePageModel _self;
  final $Res Function(_WardrobePageModel) _then;

/// Create a copy of WardrobePageModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? page = null,Object? limit = null,Object? total = null,Object? totalPages = null,}) {
  return _then(_WardrobePageModel(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<WardrobeItemModel>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,totalPages: null == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
