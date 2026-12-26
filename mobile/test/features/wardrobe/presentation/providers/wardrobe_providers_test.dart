
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:wardrobe_sense/core/network/api_client.dart';
import 'package:wardrobe_sense/core/storage/app_database.dart';
import 'package:wardrobe_sense/core/providers/core_providers.dart';
import 'package:wardrobe_sense/features/wardrobe/data/datasources/local_wardrobe_data_source.dart';
import 'package:wardrobe_sense/features/wardrobe/data/datasources/remote_wardrobe_data_source.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/create_wardrobe_item_request.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_image_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_item_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_page_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wear_history_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/repositories/wardrobe_repository.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/providers/wardrobe_providers.dart';

class FakeRemoteWardrobeDataSource
    implements RemoteWardrobeDataSource {
  @override
  Future<WardrobeItemModel> createItem(
    CreateWardrobeItemRequest request,
  ) {
    throw UnimplementedError();
  }

  @override
  Future<WardrobePageModel> getItems({
    String? q,
    String? category,
    String? status,
    bool? isFavorite,
    int page = 1,
    int limit = 20,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
  }) {
    throw UnimplementedError();
  }

  @override
  Future<WardrobeItemModel> getItem(
    String itemId,
  ) {
    throw UnimplementedError();
  }

  @override
  Future<WardrobeItemModel> updateItem({
    required String itemId,
    required Map<String, dynamic> changes,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> archiveItem(
    String itemId,
  ) {
    throw UnimplementedError();
  }

  @override
  Future<void> deleteItemPermanently(
    String itemId,
  ) {
    throw UnimplementedError();
  }

  @override
  Future<WardrobeItemModel> restoreItem(
    String itemId,
  ) {
    throw UnimplementedError();
  }

  @override
  Future<({WardrobeItemModel item, WearHistoryModel wear})>
      recordWear({
    required String itemId,
    DateTime? wornAt,
    String? occasion,
    String? notes,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<List<WearHistoryModel>> getWearHistory(
    String itemId,
  ) {
    throw UnimplementedError();
  }

  @override
  Future<WardrobeImageModel> uploadImage({
    required String itemId,
    required String filePath,
    String? filename,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> deleteImage({
    required String itemId,
    required String imageId,
  }) {
    throw UnimplementedError();
  }
}

class FakeLocalWardrobeDataSource
    implements LocalWardrobeDataSource {
  @override
  Future<void> clearUser(String userId) =>
      Future<void>.value();

  @override
  Future<int> countItems({
    required String userId,
    bool includeArchived = false,
  }) =>
      Future<int>.value(0);

  @override
  Future<void> deleteItem({
    required String userId,
    required String itemId,
  }) =>
      Future<void>.value();

  @override
  Future<WardrobeItemModel?> getItem({
    required String userId,
    required String itemId,
  }) =>
      Future<WardrobeItemModel?>.value();

  @override
  Future<List<WardrobeItemModel>> getItems({
    required String userId,
    int offset = 0,
    int limit = 20,
    bool includeArchived = false,
  }) =>
      Future<List<WardrobeItemModel>>.value(
        const <WardrobeItemModel>[],
      );

  @override
  Future<void> upsertItem(WardrobeItemModel item) =>
      Future<void>.value();

  @override
  Future<void> upsertItemMetadata(
    WardrobeItemModel item,
  ) =>
      Future<void>.value();

  @override
  Future<void> upsertPage(WardrobePageModel page) =>
      Future<void>.value();

  @override
  Future<void> upsertWearHistory(
    WearHistoryModel wearHistory,
  ) =>
      Future<void>.value();
}

void main() {
  test(
    'repository provider resolves from remote and local dependencies',
    () {
      final container = ProviderContainer(
        overrides: [
          remoteWardrobeDataSourceProvider.overrideWithValue(
            FakeRemoteWardrobeDataSource(),
          ),
          localWardrobeDataSourceProvider.overrideWithValue(
            FakeLocalWardrobeDataSource(),
          ),
        ],
      );

      addTearDown(container.dispose);

      final repository = container.read(
        wardrobeRepositoryProvider,
      );

      expect(
        repository,
        isA<DefaultWardrobeRepository>(),
      );
    },
  );

  test(
    'remote datasource provider resolves through the ApiClient provider',
    () {
      final container = ProviderContainer();

      addTearDown(container.dispose);

      final client = container.read(
        apiClientProvider,
      );

      final remote = container.read(
        remoteWardrobeDataSourceProvider,
      );

      expect(client, isA<ApiClient>());
      expect(
        remote,
        isA<DioRemoteWardrobeDataSource>(),
      );
    },
  );

  test(
    'local datasource provider resolves to Drift implementation',
    () {
      final database = AppDatabase(
        NativeDatabase.memory(),
      );

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(
            database,
          ),
        ],
      );

      addTearDown(container.dispose);
      addTearDown(database.close);

      final local = container.read(
        localWardrobeDataSourceProvider,
      );

      expect(
        local,
        isA<DriftLocalWardrobeDataSource>(),
      );
    },
  );
}