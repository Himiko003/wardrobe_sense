// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wardrobe_item_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WardrobeItemModel {

 String get id; String get userId; String get name; WardrobeCategory get category; String? get subcategory; String get primaryColor; String? get secondaryColor; WardrobePattern get pattern; String? get material; WardrobeStyle? get style; int? get formality; List<WardrobeSeason> get seasons; List<WardrobeOccasion> get occasions; String? get size; String? get brand; String? get purchasePrice; String get currency; DateTime? get purchaseDate; bool get isFavorite; WardrobeItemStatus get status; int get wearCount; DateTime? get lastWornAt; String? get notes; DateTime? get archivedAt; DateTime get createdAt; DateTime get updatedAt; List<WardrobeImageModel> get images; List<WearHistoryModel> get wearHistory;
/// Create a copy of WardrobeItemModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WardrobeItemModelCopyWith<WardrobeItemModel> get copyWith => _$WardrobeItemModelCopyWithImpl<WardrobeItemModel>(this as WardrobeItemModel, _$identity);

  /// Serializes this WardrobeItemModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WardrobeItemModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WardrobeItemModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.subcategory, _this.subcategory) || other.subcategory == _this.subcategory)&&(identical(other.primaryColor, _this.primaryColor) || other.primaryColor == _this.primaryColor)&&(identical(other.secondaryColor, _this.secondaryColor) || other.secondaryColor == _this.secondaryColor)&&(identical(other.pattern, _this.pattern) || other.pattern == _this.pattern)&&(identical(other.material, _this.material) || other.material == _this.material)&&(identical(other.style, _this.style) || other.style == _this.style)&&(identical(other.formality, _this.formality) || other.formality == _this.formality)&&const DeepCollectionEquality().equals(other.seasons, _this.seasons)&&const DeepCollectionEquality().equals(other.occasions, _this.occasions)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.brand, _this.brand) || other.brand == _this.brand)&&(identical(other.purchasePrice, _this.purchasePrice) || other.purchasePrice == _this.purchasePrice)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.purchaseDate, _this.purchaseDate) || other.purchaseDate == _this.purchaseDate)&&(identical(other.isFavorite, _this.isFavorite) || other.isFavorite == _this.isFavorite)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.wearCount, _this.wearCount) || other.wearCount == _this.wearCount)&&(identical(other.lastWornAt, _this.lastWornAt) || other.lastWornAt == _this.lastWornAt)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.archivedAt, _this.archivedAt) || other.archivedAt == _this.archivedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&const DeepCollectionEquality().equals(other.images, _this.images)&&const DeepCollectionEquality().equals(other.wearHistory, _this.wearHistory));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WardrobeItemModel;
  return Object.hashAll([runtimeType,_this.id,_this.userId,_this.name,_this.category,_this.subcategory,_this.primaryColor,_this.secondaryColor,_this.pattern,_this.material,_this.style,_this.formality,const DeepCollectionEquality().hash(_this.seasons),const DeepCollectionEquality().hash(_this.occasions),_this.size,_this.brand,_this.purchasePrice,_this.currency,_this.purchaseDate,_this.isFavorite,_this.status,_this.wearCount,_this.lastWornAt,_this.notes,_this.archivedAt,_this.createdAt,_this.updatedAt,const DeepCollectionEquality().hash(_this.images),const DeepCollectionEquality().hash(_this.wearHistory)]);
}

@override
String toString() {
  final _this = this as WardrobeItemModel;
  return 'WardrobeItemModel(id: ${_this.id}, userId: ${_this.userId}, name: ${_this.name}, category: ${_this.category}, subcategory: ${_this.subcategory}, primaryColor: ${_this.primaryColor}, secondaryColor: ${_this.secondaryColor}, pattern: ${_this.pattern}, material: ${_this.material}, style: ${_this.style}, formality: ${_this.formality}, seasons: ${_this.seasons}, occasions: ${_this.occasions}, size: ${_this.size}, brand: ${_this.brand}, purchasePrice: ${_this.purchasePrice}, currency: ${_this.currency}, purchaseDate: ${_this.purchaseDate}, isFavorite: ${_this.isFavorite}, status: ${_this.status}, wearCount: ${_this.wearCount}, lastWornAt: ${_this.lastWornAt}, notes: ${_this.notes}, archivedAt: ${_this.archivedAt}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, images: ${_this.images}, wearHistory: ${_this.wearHistory})';
}


}

/// @nodoc
abstract mixin class $WardrobeItemModelCopyWith<$Res>  {
  factory $WardrobeItemModelCopyWith(WardrobeItemModel value, $Res Function(WardrobeItemModel) _then) = _$WardrobeItemModelCopyWithImpl;
@useResult
$Res call({
 String id, String userId, String name, WardrobeCategory category, String? subcategory, String primaryColor, String? secondaryColor, WardrobePattern pattern, String? material, WardrobeStyle? style, int? formality, List<WardrobeSeason> seasons, List<WardrobeOccasion> occasions, String? size, String? brand, String? purchasePrice, String currency, DateTime? purchaseDate, bool isFavorite, WardrobeItemStatus status, int wearCount, DateTime? lastWornAt, String? notes, DateTime? archivedAt, DateTime createdAt, DateTime updatedAt, List<WardrobeImageModel> images, List<WearHistoryModel> wearHistory
});




}
/// @nodoc
class _$WardrobeItemModelCopyWithImpl<$Res>
    implements $WardrobeItemModelCopyWith<$Res> {
  _$WardrobeItemModelCopyWithImpl(this._self, this._then);

  final WardrobeItemModel _self;
  final $Res Function(WardrobeItemModel) _then;

/// Create a copy of WardrobeItemModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? name = null,Object? category = null,Object? subcategory = freezed,Object? primaryColor = null,Object? secondaryColor = freezed,Object? pattern = null,Object? material = freezed,Object? style = freezed,Object? formality = freezed,Object? seasons = null,Object? occasions = null,Object? size = freezed,Object? brand = freezed,Object? purchasePrice = freezed,Object? currency = null,Object? purchaseDate = freezed,Object? isFavorite = null,Object? status = null,Object? wearCount = null,Object? lastWornAt = freezed,Object? notes = freezed,Object? archivedAt = freezed,Object? createdAt = null,Object? updatedAt = null,Object? images = null,Object? wearHistory = null,}) {
  return _then(WardrobeItemModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as WardrobeCategory,subcategory: freezed == subcategory ? _self.subcategory : subcategory // ignore: cast_nullable_to_non_nullable
as String?,primaryColor: null == primaryColor ? _self.primaryColor : primaryColor // ignore: cast_nullable_to_non_nullable
as String,secondaryColor: freezed == secondaryColor ? _self.secondaryColor : secondaryColor // ignore: cast_nullable_to_non_nullable
as String?,pattern: null == pattern ? _self.pattern : pattern // ignore: cast_nullable_to_non_nullable
as WardrobePattern,material: freezed == material ? _self.material : material // ignore: cast_nullable_to_non_nullable
as String?,style: freezed == style ? _self.style : style // ignore: cast_nullable_to_non_nullable
as WardrobeStyle?,formality: freezed == formality ? _self.formality : formality // ignore: cast_nullable_to_non_nullable
as int?,seasons: null == seasons ? _self.seasons : seasons // ignore: cast_nullable_to_non_nullable
as List<WardrobeSeason>,occasions: null == occasions ? _self.occasions : occasions // ignore: cast_nullable_to_non_nullable
as List<WardrobeOccasion>,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as String?,purchasePrice: freezed == purchasePrice ? _self.purchasePrice : purchasePrice // ignore: cast_nullable_to_non_nullable
as String?,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,purchaseDate: freezed == purchaseDate ? _self.purchaseDate : purchaseDate // ignore: cast_nullable_to_non_nullable
as DateTime?,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WardrobeItemStatus,wearCount: null == wearCount ? _self.wearCount : wearCount // ignore: cast_nullable_to_non_nullable
as int,lastWornAt: freezed == lastWornAt ? _self.lastWornAt : lastWornAt // ignore: cast_nullable_to_non_nullable
as DateTime?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,archivedAt: freezed == archivedAt ? _self.archivedAt : archivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,images: null == images ? _self.images : images // ignore: cast_nullable_to_non_nullable
as List<WardrobeImageModel>,wearHistory: null == wearHistory ? _self.wearHistory : wearHistory // ignore: cast_nullable_to_non_nullable
as List<WearHistoryModel>,
  ));
}

}


/// Adds pattern-matching-related methods to [WardrobeItemModel].
extension WardrobeItemModelPatterns on WardrobeItemModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WardrobeItemModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WardrobeItemModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WardrobeItemModel value)  $default,){
final _that = this;
switch (_that) {
case _WardrobeItemModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WardrobeItemModel value)?  $default,){
final _that = this;
switch (_that) {
case _WardrobeItemModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String userId,  String name,  WardrobeCategory category,  String? subcategory,  String primaryColor,  String? secondaryColor,  WardrobePattern pattern,  String? material,  WardrobeStyle? style,  int? formality,  List<WardrobeSeason> seasons,  List<WardrobeOccasion> occasions,  String? size,  String? brand,  String? purchasePrice,  String currency,  DateTime? purchaseDate,  bool isFavorite,  WardrobeItemStatus status,  int wearCount,  DateTime? lastWornAt,  String? notes,  DateTime? archivedAt,  DateTime createdAt,  DateTime updatedAt,  List<WardrobeImageModel> images,  List<WearHistoryModel> wearHistory)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WardrobeItemModel() when $default != null:
return $default(_that.id,_that.userId,_that.name,_that.category,_that.subcategory,_that.primaryColor,_that.secondaryColor,_that.pattern,_that.material,_that.style,_that.formality,_that.seasons,_that.occasions,_that.size,_that.brand,_that.purchasePrice,_that.currency,_that.purchaseDate,_that.isFavorite,_that.status,_that.wearCount,_that.lastWornAt,_that.notes,_that.archivedAt,_that.createdAt,_that.updatedAt,_that.images,_that.wearHistory);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String userId,  String name,  WardrobeCategory category,  String? subcategory,  String primaryColor,  String? secondaryColor,  WardrobePattern pattern,  String? material,  WardrobeStyle? style,  int? formality,  List<WardrobeSeason> seasons,  List<WardrobeOccasion> occasions,  String? size,  String? brand,  String? purchasePrice,  String currency,  DateTime? purchaseDate,  bool isFavorite,  WardrobeItemStatus status,  int wearCount,  DateTime? lastWornAt,  String? notes,  DateTime? archivedAt,  DateTime createdAt,  DateTime updatedAt,  List<WardrobeImageModel> images,  List<WearHistoryModel> wearHistory)  $default,) {final _that = this;
switch (_that) {
case _WardrobeItemModel():
return $default(_that.id,_that.userId,_that.name,_that.category,_that.subcategory,_that.primaryColor,_that.secondaryColor,_that.pattern,_that.material,_that.style,_that.formality,_that.seasons,_that.occasions,_that.size,_that.brand,_that.purchasePrice,_that.currency,_that.purchaseDate,_that.isFavorite,_that.status,_that.wearCount,_that.lastWornAt,_that.notes,_that.archivedAt,_that.createdAt,_that.updatedAt,_that.images,_that.wearHistory);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String userId,  String name,  WardrobeCategory category,  String? subcategory,  String primaryColor,  String? secondaryColor,  WardrobePattern pattern,  String? material,  WardrobeStyle? style,  int? formality,  List<WardrobeSeason> seasons,  List<WardrobeOccasion> occasions,  String? size,  String? brand,  String? purchasePrice,  String currency,  DateTime? purchaseDate,  bool isFavorite,  WardrobeItemStatus status,  int wearCount,  DateTime? lastWornAt,  String? notes,  DateTime? archivedAt,  DateTime createdAt,  DateTime updatedAt,  List<WardrobeImageModel> images,  List<WearHistoryModel> wearHistory)?  $default,) {final _that = this;
switch (_that) {
case _WardrobeItemModel() when $default != null:
return $default(_that.id,_that.userId,_that.name,_that.category,_that.subcategory,_that.primaryColor,_that.secondaryColor,_that.pattern,_that.material,_that.style,_that.formality,_that.seasons,_that.occasions,_that.size,_that.brand,_that.purchasePrice,_that.currency,_that.purchaseDate,_that.isFavorite,_that.status,_that.wearCount,_that.lastWornAt,_that.notes,_that.archivedAt,_that.createdAt,_that.updatedAt,_that.images,_that.wearHistory);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WardrobeItemModel implements WardrobeItemModel {
  const _WardrobeItemModel({required this.id, required this.userId, required this.name, required this.category, this.subcategory, required this.primaryColor, this.secondaryColor, required this.pattern, this.material, this.style, this.formality,  List<WardrobeSeason> seasons = const <WardrobeSeason>[],  List<WardrobeOccasion> occasions = const <WardrobeOccasion>[], this.size, this.brand, this.purchasePrice, required this.currency, this.purchaseDate, this.isFavorite = false, required this.status, this.wearCount = 0, this.lastWornAt, this.notes, this.archivedAt, required this.createdAt, required this.updatedAt,  List<WardrobeImageModel> images = const <WardrobeImageModel>[],  List<WearHistoryModel> wearHistory = const <WearHistoryModel>[]}): _seasons = seasons,_occasions = occasions,_images = images,_wearHistory = wearHistory;
  factory _WardrobeItemModel.fromJson(Map<String, dynamic> json) => _$WardrobeItemModelFromJson(json);

@override final  String id;
@override final  String userId;
@override final  String name;
@override final  WardrobeCategory category;
@override final  String? subcategory;
@override final  String primaryColor;
@override final  String? secondaryColor;
@override final  WardrobePattern pattern;
@override final  String? material;
@override final  WardrobeStyle? style;
@override final  int? formality;
 final  List<WardrobeSeason> _seasons;
@override@JsonKey() List<WardrobeSeason> get seasons {
  if (_seasons is EqualUnmodifiableListView) return _seasons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_seasons);
}

 final  List<WardrobeOccasion> _occasions;
@override@JsonKey() List<WardrobeOccasion> get occasions {
  if (_occasions is EqualUnmodifiableListView) return _occasions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_occasions);
}

@override final  String? size;
@override final  String? brand;
@override final  String? purchasePrice;
@override final  String currency;
@override final  DateTime? purchaseDate;
@override@JsonKey() final  bool isFavorite;
@override final  WardrobeItemStatus status;
@override@JsonKey() final  int wearCount;
@override final  DateTime? lastWornAt;
@override final  String? notes;
@override final  DateTime? archivedAt;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
 final  List<WardrobeImageModel> _images;
@override@JsonKey() List<WardrobeImageModel> get images {
  if (_images is EqualUnmodifiableListView) return _images;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_images);
}

 final  List<WearHistoryModel> _wearHistory;
@override@JsonKey() List<WearHistoryModel> get wearHistory {
  if (_wearHistory is EqualUnmodifiableListView) return _wearHistory;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_wearHistory);
}


/// Create a copy of WardrobeItemModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WardrobeItemModelCopyWith<_WardrobeItemModel> get copyWith => __$WardrobeItemModelCopyWithImpl<_WardrobeItemModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WardrobeItemModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WardrobeItemModel&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.subcategory, subcategory) || other.subcategory == subcategory)&&(identical(other.primaryColor, primaryColor) || other.primaryColor == primaryColor)&&(identical(other.secondaryColor, secondaryColor) || other.secondaryColor == secondaryColor)&&(identical(other.pattern, pattern) || other.pattern == pattern)&&(identical(other.material, material) || other.material == material)&&(identical(other.style, style) || other.style == style)&&(identical(other.formality, formality) || other.formality == formality)&&const DeepCollectionEquality().equals(other.seasons, _seasons)&&const DeepCollectionEquality().equals(other.occasions, _occasions)&&(identical(other.size, size) || other.size == size)&&(identical(other.brand, brand) || other.brand == brand)&&(identical(other.purchasePrice, purchasePrice) || other.purchasePrice == purchasePrice)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.purchaseDate, purchaseDate) || other.purchaseDate == purchaseDate)&&(identical(other.isFavorite, isFavorite) || other.isFavorite == isFavorite)&&(identical(other.status, status) || other.status == status)&&(identical(other.wearCount, wearCount) || other.wearCount == wearCount)&&(identical(other.lastWornAt, lastWornAt) || other.lastWornAt == lastWornAt)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.archivedAt, archivedAt) || other.archivedAt == archivedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other.images, _images)&&const DeepCollectionEquality().equals(other.wearHistory, _wearHistory));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,userId,name,category,subcategory,primaryColor,secondaryColor,pattern,material,style,formality,const DeepCollectionEquality().hash(_seasons),const DeepCollectionEquality().hash(_occasions),size,brand,purchasePrice,currency,purchaseDate,isFavorite,status,wearCount,lastWornAt,notes,archivedAt,createdAt,updatedAt,const DeepCollectionEquality().hash(_images),const DeepCollectionEquality().hash(_wearHistory)]);
}

@override
String toString() {
    return 'WardrobeItemModel(id: $id, userId: $userId, name: $name, category: $category, subcategory: $subcategory, primaryColor: $primaryColor, secondaryColor: $secondaryColor, pattern: $pattern, material: $material, style: $style, formality: $formality, seasons: $seasons, occasions: $occasions, size: $size, brand: $brand, purchasePrice: $purchasePrice, currency: $currency, purchaseDate: $purchaseDate, isFavorite: $isFavorite, status: $status, wearCount: $wearCount, lastWornAt: $lastWornAt, notes: $notes, archivedAt: $archivedAt, createdAt: $createdAt, updatedAt: $updatedAt, images: $images, wearHistory: $wearHistory)';
}


}

/// @nodoc
abstract mixin class _$WardrobeItemModelCopyWith<$Res> implements $WardrobeItemModelCopyWith<$Res> {
  factory _$WardrobeItemModelCopyWith(_WardrobeItemModel value, $Res Function(_WardrobeItemModel) _then) = __$WardrobeItemModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String userId, String name, WardrobeCategory category, String? subcategory, String primaryColor, String? secondaryColor, WardrobePattern pattern, String? material, WardrobeStyle? style, int? formality, List<WardrobeSeason> seasons, List<WardrobeOccasion> occasions, String? size, String? brand, String? purchasePrice, String currency, DateTime? purchaseDate, bool isFavorite, WardrobeItemStatus status, int wearCount, DateTime? lastWornAt, String? notes, DateTime? archivedAt, DateTime createdAt, DateTime updatedAt, List<WardrobeImageModel> images, List<WearHistoryModel> wearHistory
});




}
/// @nodoc
class __$WardrobeItemModelCopyWithImpl<$Res>
    implements _$WardrobeItemModelCopyWith<$Res> {
  __$WardrobeItemModelCopyWithImpl(this._self, this._then);

  final _WardrobeItemModel _self;
  final $Res Function(_WardrobeItemModel) _then;

/// Create a copy of WardrobeItemModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? name = null,Object? category = null,Object? subcategory = freezed,Object? primaryColor = null,Object? secondaryColor = freezed,Object? pattern = null,Object? material = freezed,Object? style = freezed,Object? formality = freezed,Object? seasons = null,Object? occasions = null,Object? size = freezed,Object? brand = freezed,Object? purchasePrice = freezed,Object? currency = null,Object? purchaseDate = freezed,Object? isFavorite = null,Object? status = null,Object? wearCount = null,Object? lastWornAt = freezed,Object? notes = freezed,Object? archivedAt = freezed,Object? createdAt = null,Object? updatedAt = null,Object? images = null,Object? wearHistory = null,}) {
  return _then(_WardrobeItemModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as WardrobeCategory,subcategory: freezed == subcategory ? _self.subcategory : subcategory // ignore: cast_nullable_to_non_nullable
as String?,primaryColor: null == primaryColor ? _self.primaryColor : primaryColor // ignore: cast_nullable_to_non_nullable
as String,secondaryColor: freezed == secondaryColor ? _self.secondaryColor : secondaryColor // ignore: cast_nullable_to_non_nullable
as String?,pattern: null == pattern ? _self.pattern : pattern // ignore: cast_nullable_to_non_nullable
as WardrobePattern,material: freezed == material ? _self.material : material // ignore: cast_nullable_to_non_nullable
as String?,style: freezed == style ? _self.style : style // ignore: cast_nullable_to_non_nullable
as WardrobeStyle?,formality: freezed == formality ? _self.formality : formality // ignore: cast_nullable_to_non_nullable
as int?,seasons: null == seasons ? _self._seasons : seasons // ignore: cast_nullable_to_non_nullable
as List<WardrobeSeason>,occasions: null == occasions ? _self._occasions : occasions // ignore: cast_nullable_to_non_nullable
as List<WardrobeOccasion>,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as String?,purchasePrice: freezed == purchasePrice ? _self.purchasePrice : purchasePrice // ignore: cast_nullable_to_non_nullable
as String?,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,purchaseDate: freezed == purchaseDate ? _self.purchaseDate : purchaseDate // ignore: cast_nullable_to_non_nullable
as DateTime?,isFavorite: null == isFavorite ? _self.isFavorite : isFavorite // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WardrobeItemStatus,wearCount: null == wearCount ? _self.wearCount : wearCount // ignore: cast_nullable_to_non_nullable
as int,lastWornAt: freezed == lastWornAt ? _self.lastWornAt : lastWornAt // ignore: cast_nullable_to_non_nullable
as DateTime?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,archivedAt: freezed == archivedAt ? _self.archivedAt : archivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,images: null == images ? _self._images : images // ignore: cast_nullable_to_non_nullable
as List<WardrobeImageModel>,wearHistory: null == wearHistory ? _self._wearHistory : wearHistory // ignore: cast_nullable_to_non_nullable
as List<WearHistoryModel>,
  ));
}


}

// dart format on
