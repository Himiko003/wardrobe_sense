import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/core/network/api_exceptions.dart';
import 'package:wardrobe_sense/features/auth/data/models/auth_response.dart';
import 'package:wardrobe_sense/features/auth/data/models/auth_user.dart';
import 'package:wardrobe_sense/features/auth/data/repositories/auth_repository.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_controller.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_providers.dart';
import 'package:wardrobe_sense/features/stylist/data/models/outfit_recommendation_model.dart';
import 'package:wardrobe_sense/features/stylist/data/models/saved_outfit_model.dart';
import 'package:wardrobe_sense/features/stylist/data/models/wardrobe_gap_report_model.dart';
import 'package:wardrobe_sense/features/stylist/data/repositories/stylist_repository.dart';
import 'package:wardrobe_sense/features/stylist/presentation/providers/stylist_providers.dart';
import 'package:wardrobe_sense/features/stylist/presentation/screens/saved_outfits_screen.dart';
import 'package:wardrobe_sense/features/stylist/presentation/screens/stylist_screen.dart';
import 'package:wardrobe_sense/features/wardrobe/data/repositories/wardrobe_repository.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/providers/wardrobe_dependencies.dart';

class _FakeStylistRepo implements StylistRepository {
  int gapCalls = 0;
  int savedCalls = 0;
  Completer<List<OutfitRecommendationModel>>? generateCompleter;
  List<SavedOutfitModel> saved = const [];

  @override
  Future<WardrobeGapReportModel> getWardrobeGaps() async {
    gapCalls += 1;
    return WardrobeGapReportModel(
      summary: 'Gap report #$gapCalls',
      totalItems: gapCalls,
      stats: const WardrobeGapStatsModel(),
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
    savedCalls += 1;
    return saved;
  }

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
    if (generateCompleter != null) {
      return generateCompleter!.future;
    }
    return const [];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthRepo implements AuthRepository {
  @override
  Future<bool> hasStoredSession() async => false;

  @override
  Future<void> logout() async {}

  @override
  Future<void> clearSession() async {}

  @override
  Future<AuthResponse> login(String email, String password) async {
    return AuthResponse(
      accessToken: 'acc-$email',
      refreshToken: 'ref-$email',
      accessTokenExpiresIn: 900,
      refreshTokenExpiresAt: '2027-01-12T00:00:00.000Z',
      user: AuthUser(
        id: email,
        email: email,
        role: 'CUSTOMER',
      ),
    );
  }

  @override
  Future<AuthUser> getCurrentUser() async {
    return const AuthUser(
      id: 'user-a@test.com',
      email: 'user-a@test.com',
      role: 'CUSTOMER',
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('P4-FL-01: OutfitGeneratorState.copyWith resets selectedOccasion and selectedStyle to null', () {
    const initial = OutfitGeneratorState(
      selectedOccasion: 'WORK',
      selectedStyle: 'MINIMAL',
    );

    final clearedOccasion = initial.copyWith(clearOccasion: true);
    expect(clearedOccasion.selectedOccasion, isNull);
    expect(clearedOccasion.selectedStyle, 'MINIMAL');

    final clearedStyle = clearedOccasion.copyWith(clearStyle: true);
    expect(clearedStyle.selectedStyle, isNull);
  });

  test('P4-FL-02: wardrobeGapsProvider refreshes when invalidated after mutation', () async {
    final fakeStylist = _FakeStylistRepo();
    final container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith(
          () => _AuthenticatedAuthController(),
        ),
        stylistRepositoryProvider.overrideWithValue(fakeStylist),
      ],
    );
    addTearDown(container.dispose);

    final first = await container.read(wardrobeGapsProvider.future);
    expect(first.summary, 'Gap report #1');

    container.invalidate(wardrobeGapsProvider);
    final second = await container.read(wardrobeGapsProvider.future);
    expect(second.summary, 'Gap report #2');
  });

  test('P4-FL-03: AuthController isolates savedOutfits, wardrobeGaps, and in-flight recommendations across logout/switch', () async {
    final completer = Completer<List<OutfitRecommendationModel>>();
    final fakeStylist = _FakeStylistRepo()..generateCompleter = completer;

    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(_FakeAuthRepo()),
        stylistRepositoryProvider.overrideWithValue(fakeStylist),
        wardrobeRepositoryProvider.overrideWithValue(_FakeWardrobeRepo()),
      ],
    );
    addTearDown(container.dispose);

    final auth = container.read(authControllerProvider.notifier);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await auth.login(email: 'user-a@test.com', password: 'pw');

    // Start in-flight recommendation request as user-a
    final inFlight = container.read(outfitGeneratorProvider.notifier).generate();

    // Logout / switch before in-flight completes
    await auth.logout();
    completer.complete([
      const OutfitRecommendationModel(
        signature: 'stale-sig',
        score: 99,
        matchPercentages: MatchPercentagesDto(),
        explanation: 'Should be discarded',
        items: [],
      ),
    ]);
    await inFlight;

    expect(container.read(outfitGeneratorProvider).recommendations, isEmpty);
    expect(await container.read(savedOutfitsProvider.future), isEmpty);
    final gapsAfterLogout = await container.read(wardrobeGapsProvider.future);
    expect(gapsAfterLogout.totalItems, 0);
  });

  testWidgets('P4-FL-04: SavedOutfitsScreen disables Wear Today when outfit contains ARCHIVED garment', (
    tester,
  ) async {
    final fakeStylist = _FakeStylistRepo()
      ..saved = [
        SavedOutfitModel(
          id: 'outfit-1',
          name: 'Archive Test Look',
          signature: 'item-1|item-2',
          score: 88,
          createdAt: DateTime(2026, 12, 12),
          updatedAt: DateTime(2026, 12, 12),
          items: const [
            SavedOutfitItemModel(
              id: 'item-1',
              slot: 'TOPS',
              name: 'Archived Shirt',
              category: 'TOPS',
              primaryColor: 'white',
              pattern: 'SOLID',
              status: 'ARCHIVED',
            ),
          ],
        ),
      ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [stylistRepositoryProvider.overrideWithValue(fakeStylist)],
        child: const MaterialApp(home: SavedOutfitsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Contains archived item'), findsOneWidget);
    expect(find.text('Archived Item'), findsOneWidget);
    expect(find.text('Wear Today'), findsNothing);
  });

  test(
      'P4-FL-05: formatSaveOutfitError returns user-friendly message for HTTP 409 without raw DioException',
      () {
    final dio409 = DioException(
      requestOptions: RequestOptions(path: '/outfits'),
      response: Response<dynamic>(
        requestOptions: RequestOptions(path: '/outfits'),
        statusCode: 409,
        data: <String, dynamic>{
          'statusCode': 409,
          'message': 'This outfit combination has already been saved.',
          'error': 'Conflict',
        },
      ),
      type: DioExceptionType.badResponse,
    );

    final formatted = formatSaveOutfitError(dio409);
    expect(formatted, 'This outfit combination has already been saved.');
    expect(formatted, isNot(contains('DioException')));

    final dio409EmptyBody = DioException(
      requestOptions: RequestOptions(path: '/outfits'),
      response: Response<dynamic>(
        requestOptions: RequestOptions(path: '/outfits'),
        statusCode: 409,
        data: null,
      ),
      type: DioExceptionType.badResponse,
    );
    expect(
      formatSaveOutfitError(dio409EmptyBody),
      'This outfit combination has already been saved.',
    );

    const api409 = ApiException(
      statusCode: 409,
      message: 'This outfit combination has already been saved.',
    );
    expect(
      formatSaveOutfitError(api409),
      'This outfit combination has already been saved.',
    );
  });

  test(
      'P4-FL-06: invalidating savedOutfitsProvider refetches updated outfit item status after archive/restore',
      () async {
    final fakeStylist = _FakeStylistRepo()
      ..saved = [
        SavedOutfitModel(
          id: 'outfit-1',
          name: 'Work Look',
          signature: 'item-1',
          score: 85,
          createdAt: DateTime(2026, 12, 12),
          updatedAt: DateTime(2026, 12, 12),
          items: const [
            SavedOutfitItemModel(
              id: 'item-1',
              name: 'Navy Trousers',
              category: 'BOTTOMS',
              slot: 'BOTTOMS',
              primaryColor: 'navy',
              pattern: 'SOLID',
              status: 'ACTIVE',
            ),
          ],
        ),
      ];

    final container = ProviderContainer(
      overrides: [
        stylistRepositoryProvider.overrideWithValue(fakeStylist),
        authControllerProvider.overrideWith(_AuthenticatedAuthController.new),
      ],
    );
    addTearDown(container.dispose);

    final initial = await container.read(savedOutfitsProvider.future);
    expect(initial.single.items.single.status, 'ACTIVE');
    expect(fakeStylist.savedCalls, 1);

    fakeStylist.saved = [
      SavedOutfitModel(
        id: 'outfit-1',
        name: 'Work Look',
        signature: 'item-1',
        score: 85,
        createdAt: DateTime(2026, 12, 12),
        updatedAt: DateTime(2026, 12, 12),
        items: const [
          SavedOutfitItemModel(
            id: 'item-1',
            name: 'Navy Trousers',
            category: 'BOTTOMS',
            slot: 'BOTTOMS',
            primaryColor: 'navy',
            pattern: 'SOLID',
            status: 'ARCHIVED',
          ),
        ],
      ),
    ];

    container.invalidate(savedOutfitsProvider);
    final refreshed = await container.read(savedOutfitsProvider.future);
    expect(refreshed.single.items.single.status, 'ARCHIVED');
    expect(fakeStylist.savedCalls, 2);
  });
}

class _FakeWardrobeRepo implements WardrobeRepository {
  @override
  Future<void> clearCache({required String userId}) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _AuthenticatedAuthController extends AuthController {
  @override
  AuthState build() => const AuthState.authenticated(
        userId: 'user-a@test.com',
        email: 'user-a@test.com',
        role: 'CUSTOMER',
        onboardingCompleted: true,
      );
}
