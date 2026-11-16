import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/stylist/data/datasources/stylist_remote_data_source.dart';
import 'package:wardrobe_sense/features/stylist/data/models/outfit_recommendation_model.dart';
import 'package:wardrobe_sense/features/stylist/data/models/saved_outfit_model.dart';
import 'package:wardrobe_sense/features/stylist/data/models/wardrobe_gap_report_model.dart';
import 'package:wardrobe_sense/features/stylist/presentation/providers/stylist_providers.dart';
import 'package:wardrobe_sense/features/stylist/presentation/screens/stylist_screen.dart';

class FakeStylistRemoteDataSource implements StylistRemoteDataSource {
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
    return [
      const OutfitRecommendationModel(
        signature: 'tee-1|chinos-1',
        score: 94.0,
        matchPercentages: MatchPercentagesDto(
          styleMatch: 95,
          colorHarmony: 92,
          occasionMatch: 98,
          weatherMatch: 90,
          personalPreference: 85,
        ),
        explanation: 'A balanced daily campus outfit with high harmony.',
        items: [
          OutfitItemDto(
            id: 'tee-1',
            name: 'Black Tee',
            category: 'TOPS',
            primaryColor: 'black',
            pattern: 'SOLID',
          ),
          OutfitItemDto(
            id: 'chinos-1',
            name: 'Beige Chinos',
            category: 'BOTTOMS',
            primaryColor: 'beige',
            pattern: 'SOLID',
          ),
        ],
      ),
    ];
  }

  @override
  Future<WardrobeGapReportModel> getWardrobeGaps() async {
    return const WardrobeGapReportModel(
      summary: 'Solid wardrobe essentials.',
      totalItems: 4,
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
  }) async => [];

  @override
  Future<SavedOutfitModel> getOutfit(String id) async => throw UnimplementedError();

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
    return SavedOutfitModel(
      id: 'saved-101',
      name: name,
      signature: signature,
      score: score,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<SavedOutfitModel> updateOutfit(String id, {String? name, bool? isFavorite}) async =>
      throw UnimplementedError();

  @override
  Future<void> deleteOutfit(String id) async {}

  @override
  Future<SavedOutfitModel> recordOutfitWear(String id, {String? notes, String? occasion}) async =>
      throw UnimplementedError();
}

void main() {
  testWidgets('StylistScreen renders context filters and displays generated outfit', (tester) async {
    final fakeDataSource = FakeStylistRemoteDataSource();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          stylistRemoteDataSourceProvider.overrideWithValue(fakeDataSource),
        ],
        child: const MaterialApp(
          home: StylistScreen(),
        ),
      ),
    );

    // Initial render triggers postFrameCallback generate
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Stylist & Outfits'), findsOneWidget);
    expect(find.text('OCCASION'), findsOneWidget);
    expect(find.text('STYLE TARGET'), findsOneWidget);

    // Verify generated look card
    expect(find.text('Black Tee'), findsOneWidget);
    expect(find.text('Beige Chinos'), findsOneWidget);
    expect(find.text('94% MATCH'), findsOneWidget);
    expect(find.text('STYLIST RATIONALE'), findsOneWidget);
    expect(find.textContaining('balanced daily campus outfit'), findsOneWidget);

    // Verify action buttons
    expect(find.text('Save This Look'), findsOneWidget);
    expect(find.text('Regenerate'), findsOneWidget);
  });
}
