// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stylist_chat_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StylistMessageModel _$StylistMessageModelFromJson(Map<String, dynamic> json) =>
    _StylistMessageModel(
      role: json['role'] as String,
      text: json['text'] as String,
      timestamp: json['timestamp'] == null
          ? null
          : DateTime.parse(json['timestamp'] as String),
    );

Map<String, dynamic> _$StylistMessageModelToJson(
  _StylistMessageModel instance,
) => <String, dynamic>{
  'role': instance.role,
  'text': instance.text,
  'timestamp': instance.timestamp?.toIso8601String(),
};

_StylistChatResponseModel _$StylistChatResponseModelFromJson(
  Map<String, dynamic> json,
) => _StylistChatResponseModel(
  reply: json['reply'] as String,
  suggestedItemIds:
      (json['suggestedItemIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  referencedGaps:
      (json['referencedGaps'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
);

Map<String, dynamic> _$StylistChatResponseModelToJson(
  _StylistChatResponseModel instance,
) => <String, dynamic>{
  'reply': instance.reply,
  'suggestedItemIds': instance.suggestedItemIds,
  'referencedGaps': instance.referencedGaps,
};
