import 'package:freezed_annotation/freezed_annotation.dart';

import 'wardrobe_enums.dart';

part 'wear_history_model.freezed.dart';
part 'wear_history_model.g.dart';

@freezed
abstract class WearHistoryModel with _$WearHistoryModel {
  const factory WearHistoryModel({
    required String id,
    required String wardrobeItemId,
    required DateTime wornAt,
    WardrobeOccasion? occasion,
    String? notes,
    required DateTime createdAt,
  }) = _WearHistoryModel;

  factory WearHistoryModel.fromJson(
    Map<String, dynamic> json,
  ) =>
      _$WearHistoryModelFromJson(json);
}