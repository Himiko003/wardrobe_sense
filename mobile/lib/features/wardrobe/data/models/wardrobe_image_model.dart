import 'package:freezed_annotation/freezed_annotation.dart';

part 'wardrobe_image_model.freezed.dart';
part 'wardrobe_image_model.g.dart';

@freezed
abstract class WardrobeImageModel with _$WardrobeImageModel {
  const factory WardrobeImageModel({
    required String id,
    required String wardrobeItemId,
    required String objectKey,
    required String mimeType,
    required int byteSize,
    required int width,
    required int height,
    String? checksumSha256,
    @Default(false) bool isPrimary,
    @Default(0) int sortOrder,
    String? url,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _WardrobeImageModel;

  factory WardrobeImageModel.fromJson(
    Map<String, dynamic> json,
  ) =>
      _$WardrobeImageModelFromJson(json);
}