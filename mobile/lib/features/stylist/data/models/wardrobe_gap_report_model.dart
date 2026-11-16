import 'package:freezed_annotation/freezed_annotation.dart';

part 'wardrobe_gap_report_model.freezed.dart';
part 'wardrobe_gap_report_model.g.dart';

@freezed
abstract class WardrobeInsightModel with _$WardrobeInsightModel {
  const factory WardrobeInsightModel({
    required String code,
    required String severity,
    String? category,
    String? band,
    required String message,
    Map<String, dynamic>? evidence,
  }) = _WardrobeInsightModel;

  factory WardrobeInsightModel.fromJson(Map<String, dynamic> json) =>
      _$WardrobeInsightModelFromJson(json);
}

@freezed
abstract class WardrobeGapStatsModel with _$WardrobeGapStatsModel {
  const factory WardrobeGapStatsModel({
    @Default(<String, int>{}) Map<String, int> countsByCategory,
    @Default(<String, int>{}) Map<String, int> countsByBand,
    double? neutralShare,
    double? averageFormality,
  }) = _WardrobeGapStatsModel;

  factory WardrobeGapStatsModel.fromJson(Map<String, dynamic> json) =>
      _$WardrobeGapStatsModelFromJson(json);
}

@freezed
abstract class WardrobeGapReportModel with _$WardrobeGapReportModel {
  const factory WardrobeGapReportModel({
    required String summary,
    required int totalItems,
    @Default(<WardrobeInsightModel>[]) List<WardrobeInsightModel> strengths,
    @Default(<WardrobeInsightModel>[]) List<WardrobeInsightModel> gaps,
    @Default(<WardrobeInsightModel>[]) List<WardrobeInsightModel> saturation,
    required WardrobeGapStatsModel stats,
  }) = _WardrobeGapReportModel;

  factory WardrobeGapReportModel.fromJson(Map<String, dynamic> json) =>
      _$WardrobeGapReportModelFromJson(json);
}
