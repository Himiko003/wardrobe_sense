import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../shop/presentation/providers/shop_providers.dart';
import '../../../wardrobe/presentation/providers/wardrobe_list_controller.dart';
import '../../data/datasources/stylist_remote_data_source.dart';
import '../../data/models/outfit_recommendation_model.dart';
import '../../data/models/saved_outfit_model.dart';
import '../../data/models/wardrobe_gap_report_model.dart';
import '../../data/repositories/stylist_repository.dart';

final stylistRemoteDataSourceProvider =
    Provider<StylistRemoteDataSource>((ref) {
  return DefaultStylistRemoteDataSource(ref.watch(dioProvider));
});

final stylistRepositoryProvider = Provider<StylistRepository>((ref) {
  return DefaultStylistRepository(
    ref.watch(stylistRemoteDataSourceProvider),
  );
});

/// Live Wardrobe Gap and Intelligence Report provider scoped to active user.
final wardrobeGapsProvider =
    FutureProvider.autoDispose<WardrobeGapReportModel>((ref) async {
  final authState = ref.watch(authControllerProvider);
  if (authState is AuthStateUnauthenticated || authState is AuthStateError) {
    return const WardrobeGapReportModel(
      totalItems: 0,
      summary: '',
      stats: WardrobeGapStatsModel(),
    );
  }
  final repository = ref.watch(stylistRepositoryProvider);
  return repository.getWardrobeGaps();
});

/// Saved Outfits state controller
class SavedOutfitsNotifier extends AsyncNotifier<List<SavedOutfitModel>> {
  @override
  Future<List<SavedOutfitModel>> build() async {
    final authState = ref.watch(authControllerProvider);
    if (authState is AuthStateUnauthenticated || authState is AuthStateError) {
      return const [];
    }
    return ref.watch(stylistRepositoryProvider).getSavedOutfits();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(stylistRepositoryProvider).getSavedOutfits(),
    );
  }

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
    final outfit = await ref.read(stylistRepositoryProvider).saveOutfit(
          name: name,
          signature: signature,
          score: score,
          matchPercentages: matchPercentages,
          explanation: explanation,
          occasion: occasion,
          style: style,
          items: items,
        );

    final current = state.value ?? [];
    state = AsyncData([outfit, ...current]);
    return outfit;
  }

  Future<void> toggleFavorite(String id, bool isFavorite) async {
    final updated = await ref
        .read(stylistRepositoryProvider)
        .updateOutfit(id, isFavorite: isFavorite);

    final current = state.value ?? [];
    state = AsyncData(
      current.map((o) => o.id == id ? updated : o).toList(),
    );
  }

  Future<void> deleteOutfit(String id) async {
    await ref.read(stylistRepositoryProvider).deleteOutfit(id);
    final current = state.value ?? [];
    state = AsyncData(current.where((o) => o.id != id).toList());
  }

  Future<SavedOutfitModel> recordWear(
    String id, {
    String? notes,
    String? occasion,
  }) async {
    final updated = await ref
        .read(stylistRepositoryProvider)
        .recordOutfitWear(id, notes: notes, occasion: occasion);

    final current = state.value ?? [];
    state = AsyncData(
      current.map((o) => o.id == id ? updated : o).toList(),
    );

    final userId = ref.read(authControllerProvider).userId;
    if (userId != null) {
      ref.invalidate(wardrobeListControllerProvider(userId));
    }
    ref.invalidate(wardrobeGapsProvider);
    ref.invalidate(outfitGeneratorProvider);
    ref.invalidate(productCompatibilityProvider);
    ref.invalidate(recommendedProductsProvider);
    return updated;
  }
}

final savedOutfitsProvider =
    AsyncNotifierProvider<SavedOutfitsNotifier, List<SavedOutfitModel>>(
  SavedOutfitsNotifier.new,
);

/// State for the Outfit Generator
class OutfitGeneratorState {
  const OutfitGeneratorState({
    this.isLoading = false,
    this.error,
    this.recommendations = const [],
    this.currentIndex = 0,
    this.selectedOccasion = 'CASUAL',
    this.selectedStyle,
    this.temperatureC = 25.0,
    this.anchorItemId,
    this.seenSignatures = const [],
  });

  final bool isLoading;
  final String? error;
  final List<OutfitRecommendationModel> recommendations;
  final int currentIndex;
  final String? selectedOccasion;
  final String? selectedStyle;
  final double temperatureC;
  final String? anchorItemId;
  final List<String> seenSignatures;

  OutfitRecommendationModel? get currentOutfit {
    if (recommendations.isEmpty ||
        currentIndex < 0 ||
        currentIndex >= recommendations.length) {
      return null;
    }
    return recommendations[currentIndex];
  }

  bool get hasOutfits => recommendations.isNotEmpty;

  OutfitGeneratorState copyWith({
    bool? isLoading,
    String? error,
    bool clearError = false,
    List<OutfitRecommendationModel>? recommendations,
    int? currentIndex,
    String? selectedOccasion,
    bool clearOccasion = false,
    String? selectedStyle,
    bool clearStyle = false,
    double? temperatureC,
    String? anchorItemId,
    bool clearAnchorItem = false,
    List<String>? seenSignatures,
  }) {
    return OutfitGeneratorState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      recommendations: recommendations ?? this.recommendations,
      currentIndex: currentIndex ?? this.currentIndex,
      selectedOccasion: clearOccasion
          ? null
          : (selectedOccasion ?? this.selectedOccasion),
      selectedStyle: clearStyle ? null : (selectedStyle ?? this.selectedStyle),
      temperatureC: temperatureC ?? this.temperatureC,
      anchorItemId:
          clearAnchorItem ? null : (anchorItemId ?? this.anchorItemId),
      seenSignatures: seenSignatures ?? this.seenSignatures,
    );
  }
}

class OutfitGeneratorNotifier extends Notifier<OutfitGeneratorState> {
  @override
  OutfitGeneratorState build() {
    ref.watch(authControllerProvider.select((s) => s.userId));
    return const OutfitGeneratorState();
  }

  void setOccasion(String? occasion) {
    state = state.copyWith(
      selectedOccasion: occasion,
      clearOccasion: occasion == null,
    );
  }

  void setStyle(String? style) {
    state = state.copyWith(
      selectedStyle: style,
      clearStyle: style == null,
    );
  }

  void setTemperature(double temp) {
    state = state.copyWith(temperatureC: temp);
  }

  void setAnchorItem(String? itemId) {
    if (itemId == null) {
      state = state.copyWith(clearAnchorItem: true);
    } else {
      state = state.copyWith(anchorItemId: itemId);
    }
  }

  void selectOutfit(int index) {
    if (index >= 0 && index < state.recommendations.length) {
      state = state.copyWith(currentIndex: index);
    }
  }

  Future<void> generate({bool isRegenerate = false}) async {
    final requestUserId = ref.read(authControllerProvider).userId;
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final repository = ref.read(stylistRepositoryProvider);

      final exclude = isRegenerate ? state.seenSignatures : <String>[];

      final recs = await repository.generateOutfits(
        occasion: state.selectedOccasion,
        style: state.selectedStyle,
        temperatureC: state.temperatureC,
        anchorItemId: state.anchorItemId,
        excludeSignatures: exclude,
        limit: 3,
      );

      // Guard against stale in-flight response after account switch or logout.
      if (!ref.mounted ||
          ref.read(authControllerProvider).userId != requestUserId) {
        return;
      }

      final newSignatures = [
        ...state.seenSignatures,
        ...recs.map((r) => r.signature),
      ];

      state = state.copyWith(
        isLoading: false,
        recommendations: recs,
        currentIndex: 0,
        seenSignatures: newSignatures,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceFirst(RegExp(r'^Exception:\s*'), ''),
      );
    }
  }
}

final outfitGeneratorProvider =
    NotifierProvider<OutfitGeneratorNotifier, OutfitGeneratorState>(
  OutfitGeneratorNotifier.new,
);
