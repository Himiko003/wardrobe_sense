import 'package:freezed_annotation/freezed_annotation.dart';

import 'wardrobe_enums.dart';
import 'wardrobe_image_model.dart';
import 'wear_history_model.dart';

part 'wardrobe_item_model.freezed.dart';
part 'wardrobe_item_model.g.dart';

@freezed
abstract class WardrobeItemModel with _$WardrobeItemModel {
  const factory WardrobeItemModel({
    required String id,
    required String userId,
    required String name,
    required WardrobeCategory category,
    String? subcategory,
    required String primaryColor,
    String? secondaryColor,
    required WardrobePattern pattern,
    String? material,
    WardrobeStyle? style,
    int? formality,
    @Default(<WardrobeSeason>[])
    List<WardrobeSeason> seasons,
    @Default(<WardrobeOccasion>[])
    List<WardrobeOccasion> occasions,
    String? size,
    String? brand,
    String? purchasePrice,
    required String currency,
    DateTime? purchaseDate,
    @Default(false) bool isFavorite,
    required WardrobeItemStatus status,
    @Default(0) int wearCount,
    DateTime? lastWornAt,
    String? notes,
    DateTime? archivedAt,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(<WardrobeImageModel>[])
    List<WardrobeImageModel> images,
    @Default(<WearHistoryModel>[])
    List<WearHistoryModel> wearHistory,
  }) = _WardrobeItemModel;

  factory WardrobeItemModel.fromJson(
    Map<String, dynamic> json,
  ) =>
      _$WardrobeItemModelFromJson(json);
}