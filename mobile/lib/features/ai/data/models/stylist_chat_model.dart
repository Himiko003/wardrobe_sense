import 'package:freezed_annotation/freezed_annotation.dart';

part 'stylist_chat_model.freezed.dart';
part 'stylist_chat_model.g.dart';

@freezed
abstract class StylistMessageModel with _$StylistMessageModel {
  const factory StylistMessageModel({
    required String role,
    required String text,
    DateTime? timestamp,
  }) = _StylistMessageModel;

  factory StylistMessageModel.fromJson(Map<String, dynamic> json) =>
      _$StylistMessageModelFromJson(json);
}

@freezed
abstract class StylistChatResponseModel with _$StylistChatResponseModel {
  const factory StylistChatResponseModel({
    required String reply,
    @Default(<String>[]) List<String> suggestedItemIds,
    @Default(<String>[]) List<String> referencedGaps,
  }) = _StylistChatResponseModel;

  factory StylistChatResponseModel.fromJson(Map<String, dynamic> json) =>
      _$StylistChatResponseModelFromJson(json);
}

