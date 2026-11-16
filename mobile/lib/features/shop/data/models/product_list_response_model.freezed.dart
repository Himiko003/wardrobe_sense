// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product_list_response_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProductPaginationModel {

 int get page; int get limit; int get total; int get totalPages;
/// Create a copy of ProductPaginationModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductPaginationModelCopyWith<ProductPaginationModel> get copyWith => _$ProductPaginationModelCopyWithImpl<ProductPaginationModel>(this as ProductPaginationModel, _$identity);

  /// Serializes this ProductPaginationModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProductPaginationModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductPaginationModel&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.totalPages, _this.totalPages) || other.totalPages == _this.totalPages));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProductPaginationModel;
  return Object.hash(runtimeType,_this.page,_this.limit,_this.total,_this.totalPages);
}

@override
String toString() {
  final _this = this as ProductPaginationModel;
  return 'ProductPaginationModel(page: ${_this.page}, limit: ${_this.limit}, total: ${_this.total}, totalPages: ${_this.totalPages})';
}


}

/// @nodoc
abstract mixin class $ProductPaginationModelCopyWith<$Res>  {
  factory $ProductPaginationModelCopyWith(ProductPaginationModel value, $Res Function(ProductPaginationModel) _then) = _$ProductPaginationModelCopyWithImpl;
@useResult
$Res call({
 int page, int limit, int total, int totalPages
});




}
/// @nodoc
class _$ProductPaginationModelCopyWithImpl<$Res>
    implements $ProductPaginationModelCopyWith<$Res> {
  _$ProductPaginationModelCopyWithImpl(this._self, this._then);

  final ProductPaginationModel _self;
  final $Res Function(ProductPaginationModel) _then;

/// Create a copy of ProductPaginationModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? page = null,Object? limit = null,Object? total = null,Object? totalPages = null,}) {
  return _then(ProductPaginationModel(
page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,totalPages: null == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductPaginationModel].
extension ProductPaginationModelPatterns on ProductPaginationModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductPaginationModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductPaginationModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductPaginationModel value)  $default,){
final _that = this;
switch (_that) {
case _ProductPaginationModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductPaginationModel value)?  $default,){
final _that = this;
switch (_that) {
case _ProductPaginationModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int page,  int limit,  int total,  int totalPages)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductPaginationModel() when $default != null:
return $default(_that.page,_that.limit,_that.total,_that.totalPages);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int page,  int limit,  int total,  int totalPages)  $default,) {final _that = this;
switch (_that) {
case _ProductPaginationModel():
return $default(_that.page,_that.limit,_that.total,_that.totalPages);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int page,  int limit,  int total,  int totalPages)?  $default,) {final _that = this;
switch (_that) {
case _ProductPaginationModel() when $default != null:
return $default(_that.page,_that.limit,_that.total,_that.totalPages);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProductPaginationModel implements ProductPaginationModel {
  const _ProductPaginationModel({required this.page, required this.limit, required this.total, required this.totalPages});
  factory _ProductPaginationModel.fromJson(Map<String, dynamic> json) => _$ProductPaginationModelFromJson(json);

@override final  int page;
@override final  int limit;
@override final  int total;
@override final  int totalPages;

/// Create a copy of ProductPaginationModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductPaginationModelCopyWith<_ProductPaginationModel> get copyWith => __$ProductPaginationModelCopyWithImpl<_ProductPaginationModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductPaginationModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductPaginationModel&&(identical(other.page, page) || other.page == page)&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.total, total) || other.total == total)&&(identical(other.totalPages, totalPages) || other.totalPages == totalPages));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,page,limit,total,totalPages);
}

@override
String toString() {
    return 'ProductPaginationModel(page: $page, limit: $limit, total: $total, totalPages: $totalPages)';
}


}

/// @nodoc
abstract mixin class _$ProductPaginationModelCopyWith<$Res> implements $ProductPaginationModelCopyWith<$Res> {
  factory _$ProductPaginationModelCopyWith(_ProductPaginationModel value, $Res Function(_ProductPaginationModel) _then) = __$ProductPaginationModelCopyWithImpl;
@override @useResult
$Res call({
 int page, int limit, int total, int totalPages
});




}
/// @nodoc
class __$ProductPaginationModelCopyWithImpl<$Res>
    implements _$ProductPaginationModelCopyWith<$Res> {
  __$ProductPaginationModelCopyWithImpl(this._self, this._then);

  final _ProductPaginationModel _self;
  final $Res Function(_ProductPaginationModel) _then;

/// Create a copy of ProductPaginationModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? page = null,Object? limit = null,Object? total = null,Object? totalPages = null,}) {
  return _then(_ProductPaginationModel(
page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,totalPages: null == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ProductListResponseModel {

 List<ProductModel> get items; ProductPaginationModel get pagination;
/// Create a copy of ProductListResponseModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductListResponseModelCopyWith<ProductListResponseModel> get copyWith => _$ProductListResponseModelCopyWithImpl<ProductListResponseModel>(this as ProductListResponseModel, _$identity);

  /// Serializes this ProductListResponseModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProductListResponseModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductListResponseModel&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.pagination, _this.pagination) || other.pagination == _this.pagination));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProductListResponseModel;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.pagination);
}

@override
String toString() {
  final _this = this as ProductListResponseModel;
  return 'ProductListResponseModel(items: ${_this.items}, pagination: ${_this.pagination})';
}


}

/// @nodoc
abstract mixin class $ProductListResponseModelCopyWith<$Res>  {
  factory $ProductListResponseModelCopyWith(ProductListResponseModel value, $Res Function(ProductListResponseModel) _then) = _$ProductListResponseModelCopyWithImpl;
@useResult
$Res call({
 List<ProductModel> items, ProductPaginationModel pagination
});


$ProductPaginationModelCopyWith<$Res> get pagination;

}
/// @nodoc
class _$ProductListResponseModelCopyWithImpl<$Res>
    implements $ProductListResponseModelCopyWith<$Res> {
  _$ProductListResponseModelCopyWithImpl(this._self, this._then);

  final ProductListResponseModel _self;
  final $Res Function(ProductListResponseModel) _then;

/// Create a copy of ProductListResponseModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? pagination = null,}) {
  return _then(ProductListResponseModel(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ProductModel>,pagination: null == pagination ? _self.pagination : pagination // ignore: cast_nullable_to_non_nullable
as ProductPaginationModel,
  ));
}
/// Create a copy of ProductListResponseModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductPaginationModelCopyWith<$Res> get pagination {
  
  return $ProductPaginationModelCopyWith<$Res>(_self.pagination, (value) {
    return _then(_self.copyWith(pagination: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProductListResponseModel].
extension ProductListResponseModelPatterns on ProductListResponseModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductListResponseModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductListResponseModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductListResponseModel value)  $default,){
final _that = this;
switch (_that) {
case _ProductListResponseModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductListResponseModel value)?  $default,){
final _that = this;
switch (_that) {
case _ProductListResponseModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ProductModel> items,  ProductPaginationModel pagination)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductListResponseModel() when $default != null:
return $default(_that.items,_that.pagination);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ProductModel> items,  ProductPaginationModel pagination)  $default,) {final _that = this;
switch (_that) {
case _ProductListResponseModel():
return $default(_that.items,_that.pagination);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ProductModel> items,  ProductPaginationModel pagination)?  $default,) {final _that = this;
switch (_that) {
case _ProductListResponseModel() when $default != null:
return $default(_that.items,_that.pagination);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProductListResponseModel implements ProductListResponseModel {
  const _ProductListResponseModel({required  List<ProductModel> items, required this.pagination}): _items = items;
  factory _ProductListResponseModel.fromJson(Map<String, dynamic> json) => _$ProductListResponseModelFromJson(json);

 final  List<ProductModel> _items;
@override List<ProductModel> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  ProductPaginationModel pagination;

/// Create a copy of ProductListResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductListResponseModelCopyWith<_ProductListResponseModel> get copyWith => __$ProductListResponseModelCopyWithImpl<_ProductListResponseModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductListResponseModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductListResponseModel&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.pagination, pagination) || other.pagination == pagination));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),pagination);
}

@override
String toString() {
    return 'ProductListResponseModel(items: $items, pagination: $pagination)';
}


}

/// @nodoc
abstract mixin class _$ProductListResponseModelCopyWith<$Res> implements $ProductListResponseModelCopyWith<$Res> {
  factory _$ProductListResponseModelCopyWith(_ProductListResponseModel value, $Res Function(_ProductListResponseModel) _then) = __$ProductListResponseModelCopyWithImpl;
@override @useResult
$Res call({
 List<ProductModel> items, ProductPaginationModel pagination
});


@override $ProductPaginationModelCopyWith<$Res> get pagination;

}
/// @nodoc
class __$ProductListResponseModelCopyWithImpl<$Res>
    implements _$ProductListResponseModelCopyWith<$Res> {
  __$ProductListResponseModelCopyWithImpl(this._self, this._then);

  final _ProductListResponseModel _self;
  final $Res Function(_ProductListResponseModel) _then;

/// Create a copy of ProductListResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? pagination = null,}) {
  return _then(_ProductListResponseModel(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ProductModel>,pagination: null == pagination ? _self.pagination : pagination // ignore: cast_nullable_to_non_nullable
as ProductPaginationModel,
  ));
}

/// Create a copy of ProductListResponseModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductPaginationModelCopyWith<$Res> get pagination {
  
  return $ProductPaginationModelCopyWith<$Res>(_self.pagination, (value) {
    return _then(_self.copyWith(pagination: value));
  });
}
}

// dart format on
