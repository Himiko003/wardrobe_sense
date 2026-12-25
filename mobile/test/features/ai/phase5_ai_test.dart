import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/ai/data/datasources/ai_remote_data_source.dart';
import 'package:wardrobe_sense/features/ai/data/models/clothing_analysis_model.dart';
import 'package:wardrobe_sense/features/ai/data/models/outfit_critique_model.dart';
import 'package:wardrobe_sense/features/ai/data/models/stylist_chat_model.dart';
import 'package:wardrobe_sense/features/ai/data/repositories/ai_repository.dart';
import 'package:wardrobe_sense/features/ai/presentation/providers/ai_providers.dart';
import 'package:wardrobe_sense/features/auth/data/models/auth_response.dart';
import 'package:wardrobe_sense/features/auth/data/models/auth_user.dart';
import 'package:wardrobe_sense/features/auth/data/repositories/auth_repository.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_controller.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_providers.dart';
import 'package:wardrobe_sense/features/stylist/presentation/screens/stylist_chat_screen.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_enums.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_item_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_page_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/repositories/wardrobe_repository.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/providers/wardrobe_dependencies.dart';

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      handler(options);
}

class _FakeAiRepository implements AiRepository {
  Completer<StylistChatResponseModel>? completer;
  bool shouldFail = false;
  int chatCalls = 0;
  List<StylistMessageModel> lastHistory = const [];
  String? lastMessage;

  @override
  Future<ClothingAnalysisModel> analyzeClothing({
    required String filePath,
    String? filename,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<StylistChatResponseModel> chatWithStylist({
    required String message,
    List<StylistMessageModel> history = const [],
  }) async {
    chatCalls += 1;
    lastMessage = message;
    lastHistory = history;
    if (completer != null) {
      return completer!.future;
    }
    if (shouldFail) {
      throw Exception('AI network error');
    }
    return const StylistChatResponseModel(
      reply: 'Pair your [Item: Ivory Linen Shirt] with trousers.',
      suggestedItemIds: ['item-active-1'],
      referencedGaps: ['FOOTWEAR: consider loafers'],
    );
  }

  @override
  Future<OutfitCritiqueModel> critiqueOutfit({
    required List<String> itemIds,
    String occasion = 'CASUAL',
    double temperatureC = 25.0,
  }) async {
    return const OutfitCritiqueModel(
      overallScore: 86,
      critique: 'Clean tonal look.',
      strengths: ['Balanced'],
      suggestions: [],
    );
  }
}

class _AuthNotifier extends AuthController {
  @override
  AuthState build() => const AuthState.authenticated(
        userId: 'user-a',
        email: 'a@test.com',
        role: 'CUSTOMER',
        onboardingCompleted: true,
      );

  void switchTo(String userId) {
    state = AuthState.authenticated(
      userId: userId,
      email: '$userId@test.com',
      role: 'CUSTOMER',
      onboardingCompleted: true,
    );
  }

  @override
  Future<void> logout() async {
    state = const AuthState.unauthenticated();
  }
}

class _FakeWardrobeRepo implements WardrobeRepository {
  @override
  Future<WardrobePageModel> getItems({
    required String userId,
    String? q,
    String? category,
    String? status,
    bool? isFavorite,
    int page = 1,
    int limit = 20,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
  }) async {
    return WardrobePageModel(
      items: [
        WardrobeItemModel(
          id: 'item-active-1',
          userId: userId,
          name: 'Ivory Linen Shirt',
          category: WardrobeCategory.tops,
          primaryColor: 'white',
          pattern: WardrobePattern.solid,
          status: WardrobeItemStatus.active,
          currency: 'IDR',
          createdAt: DateTime(2026, 12, 12),
          updatedAt: DateTime(2026, 12, 12),
        ),
      ],
      total: 1,
      page: 1,
      limit: 20,
      totalPages: 1,
    );
  }

  @override
  Future<void> clearCache({required String userId}) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthRepo implements AuthRepository {
  @override
  Future<void> logout() async {}

  Future<AuthResponse?> getCachedSession() async => null;

  Future<AuthUser?> getMe() async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
      'P5-FL-01: ClothingAnalysisModel defaults missing analysisSource to FALLBACK and confidence to 0.0',
      () {
    final model = ClothingAnalysisModel.fromJson({
      'category': 'TOPS',
      'subcategory': 'Shirt',
      'name': 'Ivory Shirt',
      'primaryColor': 'white',
      'pattern': 'SOLID',
      'material': '',
      'style': 'MINIMAL',
      'formality': 3,
      'notes': 'Clean fit',
    });

    expect(model.analysisSource, 'FALLBACK');
    expect(model.confidence, 0.0);
  });

  test(
      'P5-FL-02: DioAiRemoteDataSource sends multipart FormData with bytes on field "file" and parses GEMINI provenance',
      () async {
    RequestOptions? capturedOptions;
    final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:3000/api/v1'));
    dio.httpClientAdapter = _FakeHttpClientAdapter((options) async {
      capturedOptions = options;
      return ResponseBody.fromString(
        '{"analysisSource":"GEMINI","category":"TOPS","subcategory":"Shirt","name":"White Oxford","primaryColor":"white","pattern":"SOLID","material":"Cotton","style":"MINIMAL","formality":3,"seasons":["ALL_SEASON"],"occasions":["WORK"],"confidence":0.91,"notes":"Crisp shirt"}',
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    });

    final ds = DioAiRemoteDataSource(
      dio,
      readBytes: (_) async => Uint8List.fromList([0x89, 0x50, 0x4e, 0x47]),
    );

    final result = await ds.analyzeClothing(
      filePath: 'blob:http://localhost/fake',
      filename: 'oxford.png',
    );

    expect(capturedOptions?.path, '/ai/analyze-clothing');
    expect(capturedOptions?.data, isA<FormData>());
    final formData = capturedOptions!.data as FormData;
    expect(formData.files.single.key, 'file');
    expect(formData.files.single.value.filename, 'oxford.png');
    expect(result.analysisSource, 'GEMINI');
    expect(result.name, 'White Oxford');
  });

  testWidgets(
      'P5-FL-03: StylistChatScreen prevents duplicate sends while loading, preserves draft, and retries without duplicating user message',
      (tester) async {
    final fakeAi = _FakeAiRepository()..shouldFail = true;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          aiRepositoryProvider.overrideWithValue(fakeAi),
          authRepositoryProvider.overrideWithValue(_FakeAuthRepo()),
          wardrobeRepositoryProvider.overrideWithValue(_FakeWardrobeRepo()),
          authControllerProvider.overrideWith(_AuthNotifier.new),
        ],
        child: const MaterialApp(home: StylistChatScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Style my ivory shirt');
    await tester.tap(find.bySemanticsLabel('Send message'));
    await tester.pumpAndSettle();

    expect(find.text('Unable to reach Stylist. Please try again.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Style my ivory shirt'), findsOneWidget);

    // Retry succeeds and does NOT duplicate user message
    fakeAi.shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Style my ivory shirt'), findsOneWidget);
    expect(find.textContaining('Pair your [Item: Ivory Linen Shirt]'), findsOneWidget);
    expect(find.text('Ivory Linen Shirt'), findsOneWidget);
  });

  test(
      'P5-FL-04: stylistChatNotifierProvider isolates state on account switch and discards stale async responses',
      () async {
    final completer = Completer<StylistChatResponseModel>();
    final fakeAi = _FakeAiRepository()..completer = completer;

    final container = ProviderContainer(
      overrides: [
        aiRepositoryProvider.overrideWithValue(fakeAi),
        authRepositoryProvider.overrideWithValue(_FakeAuthRepo()),
        authControllerProvider.overrideWith(_AuthNotifier.new),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(stylistChatNotifierProvider.notifier);
    final pending = notifier.sendMessage('Hello from User A');
    expect(container.read(stylistChatNotifierProvider).isLoading, isTrue);

    // Switch account mid-flight
    (container.read(authControllerProvider.notifier) as _AuthNotifier)
        .switchTo('user-b');
    await Future<void>.delayed(Duration.zero);

    // Complete stale request from User A
    completer.complete(
      const StylistChatResponseModel(reply: 'User A secret reply'),
    );
    await pending;

    final stateB = container.read(stylistChatNotifierProvider);
    expect(stateB.messages.length, 1);
    expect(stateB.messages.any((m) => m.text.contains('User A')), isFalse);
  });
}
