import 'package:freezed_annotation/freezed_annotation.dart';

part 'saved_outfit_model.freezed.dart';
part 'saved_outfit_model.g.dart';

@freezed
abstract class SavedOutfitItemModel with _$SavedOutfitItemModel {
  const factory SavedOutfitItemModel({
    required String id,
    required String slot,
    required String name,
    required String category,
    String? subcategory,
    required String primaryColor,
    String? secondaryColor,
    required String pattern,
    String? material,
    String? style,
    int? formality,
    @Default(false) bool isFavorite,
    @Default('ACTIVE') String status,
    @Default(0) int wearCount,
    DateTime? lastWornAt,
    String? imageUrl,
  }) = _SavedOutfitItemModel;

  factory SavedOutfitItemModel.fromJson(Map<String, dynamic> json) =>
      _$SavedOutfitItemModelFromJson(json);
}

@freezed
abstract class SavedOutfitModel with _$SavedOutfitModel {
  const factory SavedOutfitModel({
    required String id,
    String? name,
    required String signature,
    double? score,
    Map<String, dynamic>? matchPercentages,
    String? explanation,
    String? occasion,
    String? style,
    @Default(false) bool isFavorite,
    @Default(0) int wearCount,
    DateTime? lastWornAt,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(<SavedOutfitItemModel>[]) List<SavedOutfitItemModel> items,
  }) = _SavedOutfitModel;

  factory SavedOutfitModel.fromJson(Map<String, dynamic> json) =>
      _$SavedOutfitModelFromJson(json);
}
