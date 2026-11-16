// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wardrobe_list_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WardrobeListState {

 List<WardrobeItemModel> get items; int get page; int get limit; int get total; int get totalPages; String? get q; String? get category; String? get status; bool? get isFavorite; String get sortBy; String get sortOrder; bool get isRefreshing; bool get isLoadingMore; String? get operationError;
/// Create a copy of WardrobeListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WardrobeListStateCopyWith<WardrobeListState> get copyWith => _$WardrobeListStateCopyWithImpl<WardrobeListState>(this as WardrobeListState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WardrobeListState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WardrobeListState&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.totalPages, _this.totalPages) || other.totalPages == _this.totalPages)&&(identical(other.q, _this.q) || other.q == _this.q)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.isFavorite, _this.isFavorite) || other.isFavorite == _this.isFavorite)&&(identical(other.sortBy, _this.sortBy) || other.sortBy == _this.sortBy)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder)&&(identical(other.isRefreshing, _this.isRefreshing) || other.isRefreshing == _this.isRefreshing)&&(identical(other.isLoadingMore, _this.isLoadingMore) || other.isLoadingMore == _this.isLoadingMore)&&(identical(other.operationError, _this.operationError) || other.operationError == _this.operationError));
}


@override
int get hashCode {
  final _this = this as WardrobeListState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.page,_this.limit,_this.total,_this.totalPages,_this.q,_this.category,_this.status,_this.isFavorite,_this.sortBy,_this.sortOrder,_this.isRefreshing,_this.isLoadingMore,_this.operationError);
}

@override
String toString() {
  final _this = this as WardrobeListState;
  return 'WardrobeListState(items: ${_this.items}, page: ${_this.page}, limit: ${_this.limit}, total: ${_this.total}, totalPages: ${_this.totalPages}, q: ${_this.q}, category: ${_this.category}, status: ${_this.status}, isFavorite: ${_this.isFavorite}, sortBy: ${_this.sortBy}, sortOrder: ${_this.sortOrder}, isRefreshing: ${_this.isRefreshing}, isLoadingMore: ${_this.isLoadingMore}, operationError: ${_this.operationError})';
}


}

/// @nodoc
abstract mixin class $WardrobeListStateCopyWith<$Res>  {
  factory $WardrobeListStateCopyWith(WardrobeListState value, $Res Function(WardrobeListState) _then) = _$WardrobeListStateCopyWithImpl;
@useResult
$Res call({
 List<WardrobeItemModel> items, int page, int limit, int total, int totalPages, String? q, String? category, String? status, bool? isFavorite, String sortBy, String sortOrder, bool isRefreshing, bool isLoadingMore, String? operationError
});




}
/// @nodoc
class _$WardrobeListStateCopyWithImpl<$Res>
    implements $WardrobeListStateCopyWith<$Res> {
  _$WardrobeListStateCopyWithImpl(this._self, this._then);

  final WardrobeListState _self;
  final $Res Function(WardrobeListState) _then;

/// Create a copy of WardrobeListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? page = null,Object? limit = null,Object? total = null,Object? totalPages = null,Object? q = freezed,Object? category = freezed,Object? status = freezed,Object? isFavorite = freezed,Object? sortBy = null,Object? sortOrder = null,Object? isRefreshing = null,Object? isLoadingMore = null,Object? operationError = freezed,}) {
  return _then(WardrobeListState(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<WardrobeItemModel>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,totalPages: null == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int,q: freezed == q ? _self.q : q // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,isFavorite: freezed == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool?,sortBy: null == sortBy ? _self.sortBy : sortBy // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as String,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,operationError: freezed == operationError ? _self.operationError : operationError // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WardrobeListState].
extension WardrobeListStatePatterns on WardrobeListState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WardrobeListState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WardrobeListState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WardrobeListState value)  $default,){
final _that = this;
switch (_that) {
case _WardrobeListState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WardrobeListState value)?  $default,){
final _that = this;
switch (_that) {
case _WardrobeListState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<WardrobeItemModel> items,  int page,  int limit,  int total,  int totalPages,  String? q,  String? category,  String? status,  bool? isFavorite,  String sortBy,  String sortOrder,  bool isRefreshing,  bool isLoadingMore,  String? operationError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WardrobeListState() when $default != null:
return $default(_that.items,_that.page,_that.limit,_that.total,_that.totalPages,_that.q,_that.category,_that.status,_that.isFavorite,_that.sortBy,_that.sortOrder,_that.isRefreshing,_that.isLoadingMore,_that.operationError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<WardrobeItemModel> items,  int page,  int limit,  int total,  int totalPages,  String? q,  String? category,  String? status,  bool? isFavorite,  String sortBy,  String sortOrder,  bool isRefreshing,  bool isLoadingMore,  String? operationError)  $default,) {final _that = this;
switch (_that) {
case _WardrobeListState():
return $default(_that.items,_that.page,_that.limit,_that.total,_that.totalPages,_that.q,_that.category,_that.status,_that.isFavorite,_that.sortBy,_that.sortOrder,_that.isRefreshing,_that.isLoadingMore,_that.operationError);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<WardrobeItemModel> items,  int page,  int limit,  int total,  int totalPages,  String? q,  String? category,  String? status,  bool? isFavorite,  String sortBy,  String sortOrder,  bool isRefreshing,  bool isLoadingMore,  String? operationError)?  $default,) {final _that = this;
switch (_that) {
case _WardrobeListState() when $default != null:
return $default(_that.items,_that.page,_that.limit,_that.total,_that.totalPages,_that.q,_that.category,_that.status,_that.isFavorite,_that.sortBy,_that.sortOrder,_that.isRefreshing,_that.isLoadingMore,_that.operationError);case _:
  return null;

}
}

}

/// @nodoc


class _WardrobeListState extends WardrobeListState {
  const _WardrobeListState({ List<WardrobeItemModel> items = const <WardrobeItemModel>[], this.page = 1, this.limit = 20, this.total = 0, this.totalPages = 0, this.q, this.category, this.status, this.isFavorite, this.sortBy = 'createdAt', this.sortOrder = 'desc', this.isRefreshing = false, this.isLoadingMore = false, this.operationError}): _items = items,super._();
  

 final  List<WardrobeItemModel> _items;
@override@JsonKey() List<WardrobeItemModel> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override@JsonKey() final  int page;
@override@JsonKey() final  int limit;
@override@JsonKey() final  int total;
@override@JsonKey() final  int totalPages;
@override final  String? q;
@override final  String? category;
@override final  String? status;
@override final  bool? isFavorite;
@override@JsonKey() final  String sortBy;
@override@JsonKey() final  String sortOrder;
@override@JsonKey() final  bool isRefreshing;
@override@JsonKey() final  bool isLoadingMore;
@override final  String? operationError;

/// Create a copy of WardrobeListState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WardrobeListStateCopyWith<_WardrobeListState> get copyWith => __$WardrobeListStateCopyWithImpl<_WardrobeListState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WardrobeListState&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.page, page) || other.page == page)&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.total, total) || other.total == total)&&(identical(other.totalPages, totalPages) || other.totalPages == totalPages)&&(identical(other.q, q) || other.q == q)&&(identical(other.category, category) || other.category == category)&&(identical(other.status, status) || other.status == status)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&(identical(other.sortBy, sortBy) || other.sortBy == sortBy)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.operationError, operationError) || other.operationError == operationError));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),page,limit,total,totalPages,q,category,status,isFavorite,sortBy,sortOrder,isRefreshing,isLoadingMore,operationError);
}

@override
String toString() {
    return 'WardrobeListState(items: $items, page: $page, limit: $limit, total: $total, totalPages: $totalPages, q: $q, category: $category, status: $status, isFavorite: $isFavorite, sortBy: $sortBy, sortOrder: $sortOrder, isRefreshing: $isRefreshing, isLoadingMore: $isLoadingMore, operationError: $operationError)';
}


}

/// @nodoc
abstract mixin class _$WardrobeListStateCopyWith<$Res> implements $WardrobeListStateCopyWith<$Res> {
  factory _$WardrobeListStateCopyWith(_WardrobeListState value, $Res Function(_WardrobeListState) _then) = __$WardrobeListStateCopyWithImpl;
@override @useResult
$Res call({
 List<WardrobeItemModel> items, int page, int limit, int total, int totalPages, String? q, String? category, String? status, bool? isFavorite, String sortBy, String sortOrder, bool isRefreshing, bool isLoadingMore, String? operationError
});




}
/// @nodoc
class __$WardrobeListStateCopyWithImpl<$Res>
    implements _$WardrobeListStateCopyWith<$Res> {
  __$WardrobeListStateCopyWithImpl(this._self, this._then);

  final _WardrobeListState _self;
  final $Res Function(_WardrobeListState) _then;

/// Create a copy of WardrobeListState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? page = null,Object? limit = null,Object? total = null,Object? totalPages = null,Object? q = freezed,Object? category = freezed,Object? status = freezed,Object? isFavorite = freezed,Object? sortBy = null,Object? sortOrder = null,Object? isRefreshing = null,Object? isLoadingMore = null,Object? operationError = freezed,}) {
  return _then(_WardrobeListState(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<WardrobeItemModel>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,totalPages: null == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int,q: freezed == q ? _self.q : q // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,isFavorite: freezed == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool?,sortBy: null == sortBy ? _self.sortBy : sortBy // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as String,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,operationError: freezed == operationError ? _self.operationError : operationError // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
