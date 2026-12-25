import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/ai/data/datasources/ai_remote_data_source.dart';
import 'package:wardrobe_sense/features/auth/data/models/auth_response.dart';
import 'package:wardrobe_sense/features/auth/data/models/auth_user.dart';
import 'package:wardrobe_sense/features/auth/data/repositories/auth_repository.dart';
import 'package:wardrobe_sense/features/auth/presentation/providers/auth_providers.dart';
import 'package:wardrobe_sense/features/wardrobe/data/datasources/local_wardrobe_data_source.dart';
import 'package:wardrobe_sense/features/wardrobe/data/datasources/remote_wardrobe_data_source.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/create_wardrobe_item_request.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_enums.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_item_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/repositories/wardrobe_repository.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/providers/wardrobe_dependencies.dart';

class _RecordingAdapter implements HttpClientAdapter {
  RequestOptions? lastOptions;
  dynamic lastData;
  late Map<String, dynamic> responsePayload;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastOptions = options;
    lastData = options.data;
    return ResponseBody.fromString(
      jsonEncode(responsePayload),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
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
        id: email == 'user-a@test.com' ? 'user-a' : 'user-b',
        email: email,
        role: 'CUSTOMER',
      ),
    );
  }

  @override
  Future<AuthUser> getCurrentUser() async {
    return const AuthUser(
      id: 'user-b',
      email: 'user-b@test.com',
      role: 'CUSTOMER',
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SpyWardrobeRepository implements WardrobeRepository {
  final List<String> clearedUserIds = <String>[];
  bool throwOnClear = false;

  @override
  Future<void> clearCache({required String userId}) async {
    clearedUserIds.add(userId);
    if (throwOnClear) {
      throw Exception('SQLite clear failed');
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FailingLocalDataSource implements LocalWardrobeDataSource {
  @override
  Future<void> upsertItemMetadata(WardrobeItemModel item) async {
    throw Exception('IndexedDB write error');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeRemoteForCreate implements RemoteWardrobeDataSource {
  @override
  Future<WardrobeItemModel> createItem(CreateWardrobeItemRequest request) async {
    final now = DateTime(2026, 12, 12);
    return WardrobeItemModel(
      id: 'item-1',
      userId: 'user-a',
      name: request.name,
      category: request.category,
      primaryColor: request.primaryColor,
      pattern: request.pattern ?? WardrobePattern.solid,
      currency: request.currency ?? 'IDR',
      status: WardrobeItemStatus.active,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('P3-WEB-01: DioRemoteWardrobeDataSource.uploadImage uses MultipartFile.fromBytes for Web blob paths', () async {
    final adapter = _RecordingAdapter()
      ..responsePayload = {
        'id': 'img-1',
        'wardrobeItemId': 'item-1',
        'objectKey': 'wardrobe/user-a/item-1/img.png',
        'mimeType': 'image/png',
        'byteSize': 4,
        'width': 100,
        'height': 100,
        'isPrimary': true,
        'sortOrder': 0,
        'createdAt': '2026-12-12T00:00:00.000Z',
        'updatedAt': '2026-12-12T00:00:00.000Z',
      };

    final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:3000/api/v1'))
      ..httpClientAdapter = adapter;

    final ds = DioRemoteWardrobeDataSource(
      dio,
      readBytes: (_) async => Uint8List.fromList([0x89, 0x50, 0x4e, 0x47]),
    );

    final img = await ds.uploadImage(
      itemId: 'item-1',
      filePath: 'blob:http://127.0.0.1:54321/fake-uuid',
      filename: 'coat.png',
    );

    expect(img.id, 'img-1');
    expect(adapter.lastData, isA<FormData>());
    final form = adapter.lastData as FormData;
    expect(form.files.first.key, 'file');
    expect(form.files.first.value.filename, 'coat.png');
    expect(form.files.first.value.length, 4);
  });

  test('P3-WEB-02: DioAiRemoteDataSource.analyzeClothing uses MultipartFile.fromBytes for Web blob paths', () async {
    final adapter = _RecordingAdapter()
      ..responsePayload = {
        'category': 'TOPS',
        'subcategory': 'T-Shirt',
        'name': 'Black Tee',
        'primaryColor': 'black',
        'pattern': 'SOLID',
        'material': 'Cotton',
        'style': 'CASUAL',
        'formality': 1,
        'notes': 'Clean basic tee',
        'confidence': 0.9,
      };

    final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:3000/api/v1'))
      ..httpClientAdapter = adapter;

    final ds = DioAiRemoteDataSource(
      dio,
      readBytes: (_) async => Uint8List.fromList([0xff, 0xd8, 0xff, 0xe0]),
    );

    final analysis = await ds.analyzeClothing(
      filePath: 'blob:http://127.0.0.1:54321/fake-uuid',
      filename: 'tee.jpg',
    );

    expect(analysis.name, 'Black Tee');
    expect(adapter.lastData, isA<FormData>());
    final form = adapter.lastData as FormData;
    expect(form.files.first.value.filename, 'tee.jpg');
  });

  test('P3-CACHE-01: DefaultWardrobeRepository.createItem succeeds even if local cache write fails', () async {
    final repo = DefaultWardrobeRepository(
      remote: _FakeRemoteForCreate(),
      local: _FailingLocalDataSource(),
    );

    final created = await repo.createItem(
      const CreateWardrobeItemRequest(
        name: 'Cashmere Scarf',
        category: WardrobeCategory.accessories,
        primaryColor: 'ivory',
      ),
    );

    expect(created.id, 'item-1');
    expect(created.name, 'Cashmere Scarf');
  });

  test('P3-CACHE-02: AuthController clears wardrobe cache on logout and session expiration safely', () async {
    final spyRepo = _SpyWardrobeRepository()..throwOnClear = true;
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(_FakeAuthRepo()),
        wardrobeRepositoryProvider.overrideWithValue(spyRepo),
      ],
    );
    addTearDown(container.dispose);

    final controller = container.read(authControllerProvider.notifier);
    await Future<void>.delayed(const Duration(milliseconds: 10));

    await controller.login(email: 'user-a@test.com', password: 'pw');
    // Even if clearCache throws, logout must still transition to unauthenticated
    await controller.logout();

    expect(spyRepo.clearedUserIds, ['user-a']);
    expect(
      container.read(authControllerProvider),
      isA<AuthStateUnauthenticated>(),
    );

    // Also test onSessionExpired
    spyRepo.throwOnClear = false;
    await controller.login(email: 'user-a@test.com', password: 'pw');
    controller.onSessionExpired();
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(spyRepo.clearedUserIds, ['user-a', 'user-a']);
    expect(
      container.read(authControllerProvider),
      isA<AuthStateUnauthenticated>(),
    );
  });
}
