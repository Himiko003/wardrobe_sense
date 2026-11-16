import 'package:dio/dio.dart';

import '../models/outfit_recommendation_model.dart';
import '../models/saved_outfit_model.dart';
import '../models/wardrobe_gap_report_model.dart';

abstract interface class StylistRemoteDataSource {
  Future<List<OutfitRecommendationModel>> generateOutfits({
    String? occasion,
    String? style,
    double? temperatureC,
    String? condition,
    String? timeOfDay,
    int? targetFormality,
    String? anchorItemId,
    List<String>? excludeSignatures,
    int limit = 3,
  });

  Future<WardrobeGapReportModel> getWardrobeGaps();

  Future<List<SavedOutfitModel>> getSavedOutfits({
    bool? isFavorite,
    String? occasion,
    String? style,
    int page = 1,
    int limit = 20,
  });

  Future<SavedOutfitModel> getOutfit(String id);

  Future<SavedOutfitModel> saveOutfit({
    String? name,
    required String signature,
    double? score,
    Map<String, dynamic>? matchPercentages,
    String? explanation,
    String? occasion,
    String? style,
    required List<Map<String, dynamic>> items,
  });

  Future<SavedOutfitModel> updateOutfit(
    String id, {
    String? name,
    bool? isFavorite,
  });

  Future<void> deleteOutfit(String id);

  Future<SavedOutfitModel> recordOutfitWear(
    String id, {
    String? notes,
    String? occasion,
  });
}

class DefaultStylistRemoteDataSource implements StylistRemoteDataSource {
  DefaultStylistRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<List<OutfitRecommendationModel>> generateOutfits({
    String? occasion,
    String? style,
    double? temperatureC,
    String? condition,
    String? timeOfDay,
    int? targetFormality,
    String? anchorItemId,
    List<String>? excludeSignatures,
    int limit = 3,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/recommendations/outfits',
      data: _compactMap({
        'occasion': occasion,
        'style': style,
        'temperatureC': temperatureC,
        'condition': condition,
        'timeOfDay': timeOfDay,
        'targetFormality': targetFormality,
        'anchorItemId': anchorItemId,
        'excludeSignatures': excludeSignatures,
        'limit': limit,
      }),
    );

    final data = _requireMap(response.data, 'generate outfits');
    final recList = data['recommendations'] as List<dynamic>? ?? const [];

    return recList
        .map(
          (e) => OutfitRecommendationModel.fromJson(e as Map<String, dynamic>),
        )
        .toList();
  }

  @override
  Future<WardrobeGapReportModel> getWardrobeGaps() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/recommendations/wardrobe-gaps',
    );

    final data = _requireMap(response.data, 'get wardrobe gaps');
    return WardrobeGapReportModel.fromJson(data);
  }

  @override
  Future<List<SavedOutfitModel>> getSavedOutfits({
    bool? isFavorite,
    String? occasion,
    String? style,
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/outfits',
      queryParameters: _compactMap({
        'isFavorite': isFavorite,
        'occasion': occasion,
        'style': style,
        'page': page,
        'limit': limit,
      }),
    );

    final data = _requireMap(response.data, 'list saved outfits');
    final items = data['items'] as List<dynamic>? ?? const [];

    return items
        .map((e) => SavedOutfitModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<SavedOutfitModel> getOutfit(String id) async {
    final response = await _dio.get<Map<String, dynamic>>('/outfits/$id');
    final data = _requireMap(response.data, 'get outfit');
    return SavedOutfitModel.fromJson(data);
  }

  @override
  Future<SavedOutfitModel> saveOutfit({
    String? name,
    required String signature,
    double? score,
    Map<String, dynamic>? matchPercentages,
    String? explanation,
    String? occasion,
    String? style,
    required List<Map<String, dynamic>> items,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/outfits',
      data: _compactMap({
        'name': name,
        'signature': signature,
        'score': score,
        'matchPercentages': matchPercentages,
        'explanation': explanation,
        'occasion': occasion,
        'style': style,
        'items': items,
      }),
    );

    final data = _requireMap(response.data, 'save outfit');
    return SavedOutfitModel.fromJson(data);
  }

  @override
  Future<SavedOutfitModel> updateOutfit(
    String id, {
    String? name,
    bool? isFavorite,
  }) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '/outfits/$id',
      data: _compactMap({'name': name, 'isFavorite': isFavorite}),
    );

    final data = _requireMap(response.data, 'update outfit');
    return SavedOutfitModel.fromJson(data);
  }

  @override
  Future<void> deleteOutfit(String id) async {
    await _dio.delete<void>('/outfits/$id');
  }

  @override
  Future<SavedOutfitModel> recordOutfitWear(
    String id, {
    String? notes,
    String? occasion,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/outfits/$id/wear',
      data: _compactMap({'notes': notes, 'occasion': occasion}),
    );

    final data = _requireMap(response.data, 'record outfit wear');
    return SavedOutfitModel.fromJson(data);
  }

  Map<String, dynamic> _compactMap(Map<String, dynamic> source) {
    return Map<String, dynamic>.fromEntries(
      source.entries.where((entry) => entry.value != null),
    );
  }

  Map<String, dynamic> _requireMap(
    Map<String, dynamic>? value,
    String operation,
  ) {
    if (value == null) {
      throw FormatException('Empty response while attempting to $operation.');
    }
    return value;
  }
}
