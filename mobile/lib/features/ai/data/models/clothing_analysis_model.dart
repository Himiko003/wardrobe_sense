import 'package:freezed_annotation/freezed_annotation.dart';

part 'clothing_analysis_model.freezed.dart';
part 'clothing_analysis_model.g.dart';

@freezed
abstract class ClothingAnalysisModel with _$ClothingAnalysisModel {
  const factory ClothingAnalysisModel({
    @Default('FALLBACK') String analysisSource,
    required String category,
    required String subcategory,
    required String name,
    required String primaryColor,
    String? secondaryColor,
    required String pattern,
    required String material,
    required String style,
    required int formality,
    @Default(<String>[]) List<String> seasons,
    @Default(<String>[]) List<String> occasions,
    @Default(0.0) double confidence,
    required String notes,
  }) = _ClothingAnalysisModel;

  factory ClothingAnalysisModel.fromJson(Map<String, dynamic> json) =>
      _$ClothingAnalysisModelFromJson(json);
}
