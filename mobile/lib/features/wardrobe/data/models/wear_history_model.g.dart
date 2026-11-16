// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wear_history_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WearHistoryModel _$WearHistoryModelFromJson(Map<String, dynamic> json) =>
    _WearHistoryModel(
      id: json['id'] as String,
      wardrobeItemId: json['wardrobeItemId'] as String,
      wornAt: DateTime.parse(json['wornAt'] as String),
      occasion: $enumDecodeNullable(
        _$WardrobeOccasionEnumMap,
        json['occasion'],
      ),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$WearHistoryModelToJson(_WearHistoryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'wardrobeItemId': instance.wardrobeItemId,
      'wornAt': instance.wornAt.toIso8601String(),
      'occasion': _$WardrobeOccasionEnumMap[instance.occasion],
      'notes': instance.notes,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$WardrobeOccasionEnumMap = {
  WardrobeOccasion.campus: 'CAMPUS',
  WardrobeOccasion.casual: 'CASUAL',
  WardrobeOccasion.work: 'WORK',
  WardrobeOccasion.dinner: 'DINNER',
  WardrobeOccasion.formalEvent: 'FORMAL_EVENT',
  WardrobeOccasion.party: 'PARTY',
  WardrobeOccasion.sport: 'SPORT',
  WardrobeOccasion.travel: 'TRAVEL',
  WardrobeOccasion.outdoor: 'OUTDOOR',
  WardrobeOccasion.daily: 'DAILY',
  WardrobeOccasion.other: 'OTHER',
};
