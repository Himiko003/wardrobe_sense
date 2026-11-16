import 'package:freezed_annotation/freezed_annotation.dart';

import 'wardrobe_enums.dart';

part 'create_wardrobe_item_request.freezed.dart';
part 'create_wardrobe_item_request.g.dart';

@freezed
abstract class CreateWardrobeItemRequest
    with _$CreateWardrobeItemRequest {
  const factory CreateWardrobeItemRequest({
    required String name,
    required WardrobeCategory category,
    String? subcategory,
    required String primaryColor,
    String? secondaryColor,
    WardrobePattern? pattern,
    String? material,
    WardrobeStyle? style,
    int? formality,
    List<WardrobeSeason>? seasons,
    List<WardrobeOccasion>? occasions,
    String? size,
    String? brand,
    String? purchasePrice,
    String? currency,
    DateTime? purchaseDate,
    String? notes,
  }) = _CreateWardrobeItemRequest;

  factory CreateWardrobeItemRequest.fromJson(
    Map<String, dynamic> json,
  ) =>
      _$CreateWardrobeItemRequestFromJson(json);
}