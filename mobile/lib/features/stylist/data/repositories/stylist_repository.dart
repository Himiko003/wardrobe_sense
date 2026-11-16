import '../datasources/stylist_remote_data_source.dart';
import '../models/outfit_recommendation_model.dart';
import '../models/saved_outfit_model.dart';
import '../models/wardrobe_gap_report_model.dart';

abstract interface class StylistRepository {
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

class DefaultStylistRepository implements StylistRepository {
  DefaultStylistRepository(this._remoteDataSource);

  final StylistRemoteDataSource _remoteDataSource;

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
  }) {
    return _remoteDataSource.generateOutfits(
      occasion: occasion,
      style: style,
      temperatureC: temperatureC,
      condition: condition,
      timeOfDay: timeOfDay,
      targetFormality: targetFormality,
      anchorItemId: anchorItemId,
      excludeSignatures: excludeSignatures,
      limit: limit,
    );
  }

  @override
  Future<WardrobeGapReportModel> getWardrobeGaps() {
    return _remoteDataSource.getWardrobeGaps();
  }

  @override
  Future<List<SavedOutfitModel>> getSavedOutfits({
    bool? isFavorite,
    String? occasion,
    String? style,
    int page = 1,
    int limit = 20,
  }) {
    return _remoteDataSource.getSavedOutfits(
      isFavorite: isFavorite,
      occasion: occasion,
      style: style,
      page: page,
      limit: limit,
    );
  }

  @override
  Future<SavedOutfitModel> getOutfit(String id) {
    return _remoteDataSource.getOutfit(id);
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
  }) {
    return _remoteDataSource.saveOutfit(
      name: name,
      signature: signature,
      score: score,
      matchPercentages: matchPercentages,
      explanation: explanation,
      occasion: occasion,
      style: style,
      items: items,
    );
  }

  @override
  Future<SavedOutfitModel> updateOutfit(
    String id, {
    String? name,
    bool? isFavorite,
  }) {
    return _remoteDataSource.updateOutfit(id, name: name, isFavorite: isFavorite);
  }

  @override
  Future<void> deleteOutfit(String id) {
    return _remoteDataSource.deleteOutfit(id);
  }

  @override
  Future<SavedOutfitModel> recordOutfitWear(
    String id, {
    String? notes,
    String? occasion,
  }) {
    return _remoteDataSource.recordOutfitWear(id, notes: notes, occasion: occasion);
  }
}
