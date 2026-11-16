// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProductModel {

 String get id; String get name; String get slug; String get description; dynamic get price; dynamic get compareAtPrice; String get currency; BrandModel? get brand; CategoryModel? get category; String get wardrobeCategory; String? get subcategory; String get primaryColor; String? get secondaryColor; String get pattern; String? get material; String? get style; int? get formality; List<String> get seasons; List<String> get occasions; double get rating; int get reviewCount; String get status; List<ProductImageModel> get images; List<ProductVariantModel> get variants; bool get isWishlisted; int? get compatibilityScore; String? get compatibilityExplanation; String? get gapRecommendation;
/// Create a copy of ProductModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductModelCopyWith<ProductModel> get copyWith => _$ProductModelCopyWithImpl<ProductModel>(this as ProductModel, _$identity);

  /// Serializes this ProductModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProductModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&(identical(other.description, _this.description) || other.description == _this.description)&&const DeepCollectionEquality().equals(other.price, _this.price)&&const DeepCollectionEquality().equals(other.compareAtPrice, _this.compareAtPrice)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.brand, _this.brand) || other.brand == _this.brand)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.wardrobeCategory, _this.wardrobeCategory) || other.wardrobeCategory == _this.wardrobeCategory)&&(identical(other.subcategory, _this.subcategory) || other.subcategory == _this.subcategory)&&(identical(other.primaryColor, _this.primaryColor) || other.primaryColor == _this.primaryColor)&&(identical(other.secondaryColor, _this.secondaryColor) || other.secondaryColor == _this.secondaryColor)&&(identical(other.pattern, _this.pattern) || other.pattern == _this.pattern)&&(identical(other.material, _this.material) || other.material == _this.material)&&(identical(other.style, _this.style) || other.style == _this.style)&&(identical(other.formality, _this.formality) || other.formality == _this.formality)&&const DeepCollectionEquality().equals(other.seasons, _this.seasons)&&const DeepCollectionEquality().equals(other.occasions, _this.occasions)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.reviewCount, _this.reviewCount) || other.reviewCount == _this.reviewCount)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.images, _this.images)&&const DeepCollectionEquality().equals(other.variants, _this.variants)&&(identical(other.isWishlisted, _this.isWishlisted) || other.isWishlisted == _this.isWishlisted)&&(identical(other.compatibilityScore, _this.compatibilityScore) || other.compatibilityScore == _this.compatibilityScore)&&(identical(other.compatibilityExplanation, _this.compatibilityExplanation) || other.compatibilityExplanation == _this.compatibilityExplanation)&&(identical(other.gapRecommendation, _this.gapRecommendation) || other.gapRecommendation == _this.gapRecommendation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProductModel;
  return Object.hashAll([runtimeType,_this.id,_this.name,_this.slug,_this.description,const DeepCollectionEquality().hash(_this.price),const DeepCollectionEquality().hash(_this.compareAtPrice),_this.currency,_this.brand,_this.category,_this.wardrobeCategory,_this.subcategory,_this.primaryColor,_this.secondaryColor,_this.pattern,_this.material,_this.style,_this.formality,const DeepCollectionEquality().hash(_this.seasons),const DeepCollectionEquality().hash(_this.occasions),_this.rating,_this.reviewCount,_this.status,const DeepCollectionEquality().hash(_this.images),const DeepCollectionEquality().hash(_this.variants),_this.isWishlisted,_this.compatibilityScore,_this.compatibilityExplanation,_this.gapRecommendation]);
}

@override
String toString() {
  final _this = this as ProductModel;
  return 'ProductModel(id: ${_this.id}, name: ${_this.name}, slug: ${_this.slug}, description: ${_this.description}, price: ${_this.price}, compareAtPrice: ${_this.compareAtPrice}, currency: ${_this.currency}, brand: ${_this.brand}, category: ${_this.category}, wardrobeCategory: ${_this.wardrobeCategory}, subcategory: ${_this.subcategory}, primaryColor: ${_this.primaryColor}, secondaryColor: ${_this.secondaryColor}, pattern: ${_this.pattern}, material: ${_this.material}, style: ${_this.style}, formality: ${_this.formality}, seasons: ${_this.seasons}, occasions: ${_this.occasions}, rating: ${_this.rating}, reviewCount: ${_this.reviewCount}, status: ${_this.status}, images: ${_this.images}, variants: ${_this.variants}, isWishlisted: ${_this.isWishlisted}, compatibilityScore: ${_this.compatibilityScore}, compatibilityExplanation: ${_this.compatibilityExplanation}, gapRecommendation: ${_this.gapRecommendation})';
}


}

/// @nodoc
abstract mixin class $ProductModelCopyWith<$Res>  {
  factory $ProductModelCopyWith(ProductModel value, $Res Function(ProductModel) _then) = _$ProductModelCopyWithImpl;
@useResult
$Res call({
 String id, String name, String slug, String description, dynamic price, dynamic compareAtPrice, String currency, BrandModel? brand, CategoryModel? category, String wardrobeCategory, String? subcategory, String primaryColor, String? secondaryColor, String pattern, String? material, String? style, int? formality, List<String> seasons, List<String> occasions, double rating, int reviewCount, String status, List<ProductImageModel> images, List<ProductVariantModel> variants, bool isWishlisted, int? compatibilityScore, String? compatibilityExplanation, String? gapRecommendation
});


$BrandModelCopyWith<$Res>? get brand;$CategoryModelCopyWith<$Res>? get category;

}
/// @nodoc
class _$ProductModelCopyWithImpl<$Res>
    implements $ProductModelCopyWith<$Res> {
  _$ProductModelCopyWithImpl(this._self, this._then);

  final ProductModel _self;
  final $Res Function(ProductModel) _then;

/// Create a copy of ProductModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? description = null,Object? price = freezed,Object? compareAtPrice = freezed,Object? currency = null,Object? brand = freezed,Object? category = freezed,Object? wardrobeCategory = null,Object? subcategory = freezed,Object? primaryColor = null,Object? secondaryColor = freezed,Object? pattern = null,Object? material = freezed,Object? style = freezed,Object? formality = freezed,Object? seasons = null,Object? occasions = null,Object? rating = null,Object? reviewCount = null,Object? status = null,Object? images = null,Object? variants = null,Object? isWishlisted = null,Object? compatibilityScore = freezed,Object? compatibilityExplanation = freezed,Object? gapRecommendation = freezed,}) {
  return _then(ProductModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as dynamic,compareAtPrice: freezed == compareAtPrice ? _self.compareAtPrice : compareAtPrice // ignore: cast_nullable_to_non_nullable
as dynamic,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as BrandModel?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as CategoryModel?,wardrobeCategory: null == wardrobeCategory ? _self.wardrobeCategory : wardrobeCategory // ignore: cast_nullable_to_non_nullable
as String,subcategory: freezed == subcategory ? _self.subcategory : subcategory // ignore: cast_nullable_to_non_nullable
as String?,primaryColor: null == primaryColor ? _self.primaryColor : primaryColor // ignore: cast_nullable_to_non_nullable
as String,secondaryColor: freezed == secondaryColor ? _self.secondaryColor : secondaryColor // ignore: cast_nullable_to_non_nullable
as String?,pattern: null == pattern ? _self.pattern : pattern // ignore: cast_nullable_to_non_nullable
as String,material: freezed == material ? _self.material : material // ignore: cast_nullable_to_non_nullable
as String?,style: freezed == style ? _self.style : style // ignore: cast_nullable_to_non_nullable
as String?,formality: freezed == formality ? _self.formality : formality // ignore: cast_nullable_to_non_nullable
as int?,seasons: null == seasons ? _self.seasons : seasons // ignore: cast_nullable_to_non_nullable
as List<String>,occasions: null == occasions ? _self.occasions : occasions // ignore: cast_nullable_to_non_nullable
as List<String>,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double,reviewCount: null == reviewCount ? _self.reviewCount : reviewCount // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,images: null == images ? _self.images : images // ignore: cast_nullable_to_non_nullable
as List<ProductImageModel>,variants: null == variants ? _self.variants : variants // ignore: cast_nullable_to_non_nullable
as List<ProductVariantModel>,isWishlisted: null == isWishlisted ? _self.isWishlisted : isWishlisted // ignore: cast_nullable_to_non_nullable
as bool,compatibilityScore: freezed == compatibilityScore ? _self.compatibilityScore : compatibilityScore // ignore: cast_nullable_to_non_nullable
as int?,compatibilityExplanation: freezed == compatibilityExplanation ? _self.compatibilityExplanation : compatibilityExplanation // ignore: cast_nullable_to_non_nullable
as String?,gapRecommendation: freezed == gapRecommendation ? _self.gapRecommendation : gapRecommendation // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of ProductModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BrandModelCopyWith<$Res>? get brand {
    if (_self.brand == null) {
    return null;
  }

  return $BrandModelCopyWith<$Res>(_self.brand!, (value) {
    return _then(_self.copyWith(brand: value));
  });
}/// Create a copy of ProductModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategoryModelCopyWith<$Res>? get category {
    if (_self.category == null) {
    return null;
  }

  return $CategoryModelCopyWith<$Res>(_self.category!, (value) {
    return _then(_self.copyWith(category: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProductModel].
extension ProductModelPatterns on ProductModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductModel value)  $default,){
final _that = this;
switch (_that) {
case _ProductModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductModel value)?  $default,){
final _that = this;
switch (_that) {
case _ProductModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String slug,  String description,  dynamic price,  dynamic compareAtPrice,  String currency,  BrandModel? brand,  CategoryModel? category,  String wardrobeCategory,  String? subcategory,  String primaryColor,  String? secondaryColor,  String pattern,  String? material,  String? style,  int? formality,  List<String> seasons,  List<String> occasions,  double rating,  int reviewCount,  String status,  List<ProductImageModel> images,  List<ProductVariantModel> variants,  bool isWishlisted,  int? compatibilityScore,  String? compatibilityExplanation,  String? gapRecommendation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductModel() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.description,_that.price,_that.compareAtPrice,_that.currency,_that.brand,_that.category,_that.wardrobeCategory,_that.subcategory,_that.primaryColor,_that.secondaryColor,_that.pattern,_that.material,_that.style,_that.formality,_that.seasons,_that.occasions,_that.rating,_that.reviewCount,_that.status,_that.images,_that.variants,_that.isWishlisted,_that.compatibilityScore,_that.compatibilityExplanation,_that.gapRecommendation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String slug,  String description,  dynamic price,  dynamic compareAtPrice,  String currency,  BrandModel? brand,  CategoryModel? category,  String wardrobeCategory,  String? subcategory,  String primaryColor,  String? secondaryColor,  String pattern,  String? material,  String? style,  int? formality,  List<String> seasons,  List<String> occasions,  double rating,  int reviewCount,  String status,  List<ProductImageModel> images,  List<ProductVariantModel> variants,  bool isWishlisted,  int? compatibilityScore,  String? compatibilityExplanation,  String? gapRecommendation)  $default,) {final _that = this;
switch (_that) {
case _ProductModel():
return $default(_that.id,_that.name,_that.slug,_that.description,_that.price,_that.compareAtPrice,_that.currency,_that.brand,_that.category,_that.wardrobeCategory,_that.subcategory,_that.primaryColor,_that.secondaryColor,_that.pattern,_that.material,_that.style,_that.formality,_that.seasons,_that.occasions,_that.rating,_that.reviewCount,_that.status,_that.images,_that.variants,_that.isWishlisted,_that.compatibilityScore,_that.compatibilityExplanation,_that.gapRecommendation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String slug,  String description,  dynamic price,  dynamic compareAtPrice,  String currency,  BrandModel? brand,  CategoryModel? category,  String wardrobeCategory,  String? subcategory,  String primaryColor,  String? secondaryColor,  String pattern,  String? material,  String? style,  int? formality,  List<String> seasons,  List<String> occasions,  double rating,  int reviewCount,  String status,  List<ProductImageModel> images,  List<ProductVariantModel> variants,  bool isWishlisted,  int? compatibilityScore,  String? compatibilityExplanation,  String? gapRecommendation)?  $default,) {final _that = this;
switch (_that) {
case _ProductModel() when $default != null:
return $default(_that.id,_that.name,_that.slug,_that.description,_that.price,_that.compareAtPrice,_that.currency,_that.brand,_that.category,_that.wardrobeCategory,_that.subcategory,_that.primaryColor,_that.secondaryColor,_that.pattern,_that.material,_that.style,_that.formality,_that.seasons,_that.occasions,_that.rating,_that.reviewCount,_that.status,_that.images,_that.variants,_that.isWishlisted,_that.compatibilityScore,_that.compatibilityExplanation,_that.gapRecommendation);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProductModel extends ProductModel {
  const _ProductModel({required this.id, required this.name, required this.slug, required this.description, required this.price, this.compareAtPrice, this.currency = 'IDR', this.brand, this.category, required this.wardrobeCategory, this.subcategory, required this.primaryColor, this.secondaryColor, this.pattern = 'SOLID', this.material, this.style, this.formality,  List<String> seasons = const <String>[],  List<String> occasions = const <String>[], this.rating = 0.0, this.reviewCount = 0, this.status = 'PUBLISHED',  List<ProductImageModel> images = const <ProductImageModel>[],  List<ProductVariantModel> variants = const <ProductVariantModel>[], this.isWishlisted = false, this.compatibilityScore, this.compatibilityExplanation, this.gapRecommendation}): _seasons = seasons,_occasions = occasions,_images = images,_variants = variants,super._();
  factory _ProductModel.fromJson(Map<String, dynamic> json) => _$ProductModelFromJson(json);

@override final  String id;
@override final  String name;
@override final  String slug;
@override final  String description;
@override final  dynamic price;
@override final  dynamic compareAtPrice;
@override@JsonKey() final  String currency;
@override final  BrandModel? brand;
@override final  CategoryModel? category;
@override final  String wardrobeCategory;
@override final  String? subcategory;
@override final  String primaryColor;
@override final  String? secondaryColor;
@override@JsonKey() final  String pattern;
@override final  String? material;
@override final  String? style;
@override final  int? formality;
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

@override@JsonKey() final  double rating;
@override@JsonKey() final  int reviewCount;
@override@JsonKey() final  String status;
 final  List<ProductImageModel> _images;
@override@JsonKey() List<ProductImageModel> get images {
  if (_images is EqualUnmodifiableListView) return _images;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_images);
}

 final  List<ProductVariantModel> _variants;
@override@JsonKey() List<ProductVariantModel> get variants {
  if (_variants is EqualUnmodifiableListView) return _variants;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_variants);
}

@override@JsonKey() final  bool isWishlisted;
@override final  int? compatibilityScore;
@override final  String? compatibilityExplanation;
@override final  String? gapRecommendation;

/// Create a copy of ProductModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductModelCopyWith<_ProductModel> get copyWith => __$ProductModelCopyWithImpl<_ProductModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.price, price)&&const DeepCollectionEquality().equals(other.compareAtPrice, compareAtPrice)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.brand, brand) || other.brand == brand)&&(identical(other.category, category) || other.category == category)&&(identical(other.wardrobeCategory, wardrobeCategory) || other.wardrobeCategory == wardrobeCategory)&&(identical(other.subcategory, subcategory) || other.subcategory == subcategory)&&(identical(other.primaryColor, primaryColor) || other.primaryColor == primaryColor)&&(identical(other.secondaryColor, secondaryColor) || other.secondaryColor == secondaryColor)&&(identical(other.pattern, pattern) || other.pattern == pattern)&&(identical(other.material, material) || other.material == material)&&(identical(other.style, style) || other.style == style)&&(identical(other.formality, formality) || other.formality == formality)&&const DeepCollectionEquality().equals(other.seasons, _seasons)&&const DeepCollectionEquality().equals(other.occasions, _occasions)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.reviewCount, reviewCount) || other.reviewCount == reviewCount)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.images, _images)&&const DeepCollectionEquality().equals(other.variants, _variants)&&(identical(other.isWishlisted, isWishlisted) || other.isWishlisted == isWishlisted)&&(identical(other.compatibilityScore, compatibilityScore) || other.compatibilityScore == compatibilityScore)&&(identical(other.compatibilityExplanation, compatibilityExplanation) || other.compatibilityExplanation == compatibilityExplanation)&&(identical(other.gapRecommendation, gapRecommendation) || other.gapRecommendation == gapRecommendation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,name,slug,description,const DeepCollectionEquality().hash(price),const DeepCollectionEquality().hash(compareAtPrice),currency,brand,category,wardrobeCategory,subcategory,primaryColor,secondaryColor,pattern,material,style,formality,const DeepCollectionEquality().hash(_seasons),const DeepCollectionEquality().hash(_occasions),rating,reviewCount,status,const DeepCollectionEquality().hash(_images),const DeepCollectionEquality().hash(_variants),isWishlisted,compatibilityScore,compatibilityExplanation,gapRecommendation]);
}

@override
String toString() {
    return 'ProductModel(id: $id, name: $name, slug: $slug, description: $description, price: $price, compareAtPrice: $compareAtPrice, currency: $currency, brand: $brand, category: $category, wardrobeCategory: $wardrobeCategory, subcategory: $subcategory, primaryColor: $primaryColor, secondaryColor: $secondaryColor, pattern: $pattern, material: $material, style: $style, formality: $formality, seasons: $seasons, occasions: $occasions, rating: $rating, reviewCount: $reviewCount, status: $status, images: $images, variants: $variants, isWishlisted: $isWishlisted, compatibilityScore: $compatibilityScore, compatibilityExplanation: $compatibilityExplanation, gapRecommendation: $gapRecommendation)';
}


}

/// @nodoc
abstract mixin class _$ProductModelCopyWith<$Res> implements $ProductModelCopyWith<$Res> {
  factory _$ProductModelCopyWith(_ProductModel value, $Res Function(_ProductModel) _then) = __$ProductModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String slug, String description, dynamic price, dynamic compareAtPrice, String currency, BrandModel? brand, CategoryModel? category, String wardrobeCategory, String? subcategory, String primaryColor, String? secondaryColor, String pattern, String? material, String? style, int? formality, List<String> seasons, List<String> occasions, double rating, int reviewCount, String status, List<ProductImageModel> images, List<ProductVariantModel> variants, bool isWishlisted, int? compatibilityScore, String? compatibilityExplanation, String? gapRecommendation
});


@override $BrandModelCopyWith<$Res>? get brand;@override $CategoryModelCopyWith<$Res>? get category;

}
/// @nodoc
class __$ProductModelCopyWithImpl<$Res>
    implements _$ProductModelCopyWith<$Res> {
  __$ProductModelCopyWithImpl(this._self, this._then);

  final _ProductModel _self;
  final $Res Function(_ProductModel) _then;

/// Create a copy of ProductModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? description = null,Object? price = freezed,Object? compareAtPrice = freezed,Object? currency = null,Object? brand = freezed,Object? category = freezed,Object? wardrobeCategory = null,Object? subcategory = freezed,Object? primaryColor = null,Object? secondaryColor = freezed,Object? pattern = null,Object? material = freezed,Object? style = freezed,Object? formality = freezed,Object? seasons = null,Object? occasions = null,Object? rating = null,Object? reviewCount = null,Object? status = null,Object? images = null,Object? variants = null,Object? isWishlisted = null,Object? compatibilityScore = freezed,Object? compatibilityExplanation = freezed,Object? gapRecommendation = freezed,}) {
  return _then(_ProductModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as dynamic,compareAtPrice: freezed == compareAtPrice ? _self.compareAtPrice : compareAtPrice // ignore: cast_nullable_to_non_nullable
as dynamic,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,brand: freezed == brand ? _self.brand : brand // ignore: cast_nullable_to_non_nullable
as BrandModel?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as CategoryModel?,wardrobeCategory: null == wardrobeCategory ? _self.wardrobeCategory : wardrobeCategory // ignore: cast_nullable_to_non_nullable
as String,subcategory: freezed == subcategory ? _self.subcategory : subcategory // ignore: cast_nullable_to_non_nullable
as String?,primaryColor: null == primaryColor ? _self.primaryColor : primaryColor // ignore: cast_nullable_to_non_nullable
as String,secondaryColor: freezed == secondaryColor ? _self.secondaryColor : secondaryColor // ignore: cast_nullable_to_non_nullable
as String?,pattern: null == pattern ? _self.pattern : pattern // ignore: cast_nullable_to_non_nullable
as String,material: freezed == material ? _self.material : material // ignore: cast_nullable_to_non_nullable
as String?,style: freezed == style ? _self.style : style // ignore: cast_nullable_to_non_nullable
as String?,formality: freezed == formality ? _self.formality : formality // ignore: cast_nullable_to_non_nullable
as int?,seasons: null == seasons ? _self._seasons : seasons // ignore: cast_nullable_to_non_nullable
as List<String>,occasions: null == occasions ? _self._occasions : occasions // ignore: cast_nullable_to_non_nullable
as List<String>,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double,reviewCount: null == reviewCount ? _self.reviewCount : reviewCount // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,images: null == images ? _self._images : images // ignore: cast_nullable_to_non_nullable
as List<ProductImageModel>,variants: null == variants ? _self._variants : variants // ignore: cast_nullable_to_non_nullable
as List<ProductVariantModel>,isWishlisted: null == isWishlisted ? _self.isWishlisted : isWishlisted // ignore: cast_nullable_to_non_nullable
as bool,compatibilityScore: freezed == compatibilityScore ? _self.compatibilityScore : compatibilityScore // ignore: cast_nullable_to_non_nullable
as int?,compatibilityExplanation: freezed == compatibilityExplanation ? _self.compatibilityExplanation : compatibilityExplanation // ignore: cast_nullable_to_non_nullable
as String?,gapRecommendation: freezed == gapRecommendation ? _self.gapRecommendation : gapRecommendation // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of ProductModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BrandModelCopyWith<$Res>? get brand {
    if (_self.brand == null) {
    return null;
  }

  return $BrandModelCopyWith<$Res>(_self.brand!, (value) {
    return _then(_self.copyWith(brand: value));
  });
}/// Create a copy of ProductModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CategoryModelCopyWith<$Res>? get category {
    if (_self.category == null) {
    return null;
  }

  return $CategoryModelCopyWith<$Res>(_self.category!, (value) {
    return _then(_self.copyWith(category: value));
  });
}
}

// dart format on
