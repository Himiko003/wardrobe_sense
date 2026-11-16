import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/stylist/data/datasources/stylist_remote_data_source.dart';
import 'package:wardrobe_sense/features/stylist/data/models/outfit_recommendation_model.dart';
import 'package:wardrobe_sense/features/stylist/data/models/saved_outfit_model.dart';
import 'package:wardrobe_sense/features/stylist/data/models/wardrobe_gap_report_model.dart';
import 'package:wardrobe_sense/features/stylist/data/repositories/stylist_repository.dart';

class MockStylistRemoteDataSource implements StylistRemoteDataSource {
  int generateCount = 0;
  int gapsCount = 0;
  int saveCount = 0;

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
    generateCount++;
    return [
      const OutfitRecommendationModel(
        signature: 'item-1|item-2',
        score: 95.0,
        matchPercentages: MatchPercentagesDto(
          styleMatch: 95,
          colorHarmony: 90,
          occasionMatch: 100,
          weatherMatch: 90,
          personalPreference: 80,
        ),
        explanation: 'Tailored casual look for warm weather.',
        items: [
          OutfitItemDto(
            id: 'item-1',
            name: 'White Tee',
            category: 'TOPS',
            primaryColor: 'white',
            pattern: 'SOLID',
          ),
          OutfitItemDto(
            id: 'item-2',
            name: 'Denim Jeans',
            category: 'BOTTOMS',
            primaryColor: 'blue',
            pattern: 'SOLID',
          ),
        ],
      ),
    ];
  }

  @override
  Future<WardrobeGapReportModel> getWardrobeGaps() async {
    gapsCount++;
    return const WardrobeGapReportModel(
      summary: 'Strong casual coverage. Gap in footwear.',
      totalItems: 5,
      stats: WardrobeGapStatsModel(),
    );
  }

  @override
  Future<List<SavedOutfitModel>> getSavedOutfits({
    bool? isFavorite,
    String? occasion,
    String? style,
    int page = 1,
    int limit = 20,
  }) async {
    return [];
  }

  @override
  Future<SavedOutfitModel> getOutfit(String id) async {
    throw UnimplementedError();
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
    saveCount++;
    return SavedOutfitModel(
      id: 'saved-1',
      name: name,
      signature: signature,
      score: score,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<SavedOutfitModel> updateOutfit(
    String id, {
    String? name,
    bool? isFavorite,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> deleteOutfit(String id) async {}

  @override
  Future<SavedOutfitModel> recordOutfitWear(
    String id, {
    String? notes,
    String? occasion,
  }) async {
    throw UnimplementedError();
  }
}

void main() {
  group('StylistRepository', () {
    late MockStylistRemoteDataSource remote;
    late DefaultStylistRepository repo;

    setUp(() {
      remote = MockStylistRemoteDataSource();
      repo = DefaultStylistRepository(remote);
    });

    test('generateOutfits delegates to remote datasource', () async {
      final recs = await repo.generateOutfits(occasion: 'CASUAL');
      expect(remote.generateCount, 1);
      expect(recs.length, 1);
      expect(recs.first.score, 95.0);
      expect(recs.first.items.length, 2);
    });

    test('getWardrobeGaps delegates to remote datasource', () async {
      final gaps = await repo.getWardrobeGaps();
      expect(remote.gapsCount, 1);
      expect(gaps.summary, contains('casual coverage'));
    });

    test('saveOutfit delegates to remote datasource', () async {
      final saved = await repo.saveOutfit(
        signature: 'a|b',
        items: [],
      );
      expect(remote.saveCount, 1);
      expect(saved.id, 'saved-1');
    });
  });
}
