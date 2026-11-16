// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wardrobe_gap_report_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WardrobeInsightModel _$WardrobeInsightModelFromJson(
  Map<String, dynamic> json,
) => _WardrobeInsightModel(
  code: json['code'] as String,
  severity: json['severity'] as String,
  category: json['category'] as String?,
  band: json['band'] as String?,
  message: json['message'] as String,
  evidence: json['evidence'] as Map<String, dynamic>?,
);

Map<String, dynamic> _$WardrobeInsightModelToJson(
  _WardrobeInsightModel instance,
) => <String, dynamic>{
  'code': instance.code,
  'severity': instance.severity,
  'category': instance.category,
  'band': instance.band,
  'message': instance.message,
  'evidence': instance.evidence,
};

_WardrobeGapStatsModel _$WardrobeGapStatsModelFromJson(
  Map<String, dynamic> json,
) => _WardrobeGapStatsModel(
  countsByCategory:
      (json['countsByCategory'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ) ??
      const <String, int>{},
  countsByBand:
      (json['countsByBand'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ) ??
      const <String, int>{},
  neutralShare: (json['neutralShare'] as num?)?.toDouble(),
  averageFormality: (json['averageFormality'] as num?)?.toDouble(),
);

Map<String, dynamic> _$WardrobeGapStatsModelToJson(
  _WardrobeGapStatsModel instance,
) => <String, dynamic>{
  'countsByCategory': instance.countsByCategory,
  'countsByBand': instance.countsByBand,
  'neutralShare': instance.neutralShare,
  'averageFormality': instance.averageFormality,
};

_WardrobeGapReportModel _$WardrobeGapReportModelFromJson(
  Map<String, dynamic> json,
) => _WardrobeGapReportModel(
  summary: json['summary'] as String,
  totalItems: (json['totalItems'] as num).toInt(),
  strengths:
      (json['strengths'] as List<dynamic>?)
          ?.map((e) => WardrobeInsightModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <WardrobeInsightModel>[],
  gaps:
      (json['gaps'] as List<dynamic>?)
          ?.map((e) => WardrobeInsightModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <WardrobeInsightModel>[],
  saturation:
      (json['saturation'] as List<dynamic>?)
          ?.map((e) => WardrobeInsightModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <WardrobeInsightModel>[],
  stats: WardrobeGapStatsModel.fromJson(json['stats'] as Map<String, dynamic>),
);

Map<String, dynamic> _$WardrobeGapReportModelToJson(
  _WardrobeGapReportModel instance,
) => <String, dynamic>{
  'summary': instance.summary,
  'totalItems': instance.totalItems,
  'strengths': instance.strengths,
  'gaps': instance.gaps,
  'saturation': instance.saturation,
  'stats': instance.stats,
};
