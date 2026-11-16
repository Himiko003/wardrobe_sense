import 'package:freezed_annotation/freezed_annotation.dart';

import 'wardrobe_item_model.dart';

part 'wardrobe_page_model.freezed.dart';
part 'wardrobe_page_model.g.dart';

@freezed
abstract class WardrobePageModel with _$WardrobePageModel {
  const factory WardrobePageModel({
    @Default(<WardrobeItemModel>[])
    List<WardrobeItemModel> items,
    required int page,
    required int limit,
    required int total,
    required int totalPages,
  }) = _WardrobePageModel;

  factory WardrobePageModel.fromJson(
    Map<String, dynamic> json,
  ) =>
      _$WardrobePageModelFromJson(json);
}