import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_image_model.freezed.dart';
part 'product_image_model.g.dart';

@freezed
abstract class ProductImageModel with _$ProductImageModel {
  const factory ProductImageModel({
    required String id,
    required String productId,
    required String imageUrl,
    String? altText,
    @Default(false) bool isPrimary,
    @Default(0) int sortOrder,
  }) = _ProductImageModel;

  factory ProductImageModel.fromJson(Map<String, dynamic> json) =>
      _$ProductImageModelFromJson(json);
}

