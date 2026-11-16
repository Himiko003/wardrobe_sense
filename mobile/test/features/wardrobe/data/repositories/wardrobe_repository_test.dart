import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:wardrobe_sense/features/wardrobe/data/datasources/local_wardrobe_data_source.dart';
import 'package:wardrobe_sense/features/wardrobe/data/datasources/remote_wardrobe_data_source.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/create_wardrobe_item_request.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_enums.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_item_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_page_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wear_history_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/repositories/wardrobe_repository.dart';

class MockRemoteWardrobeDataSource extends Mock
    implements RemoteWardrobeDataSource {}

class MockLocalWardrobeDataSource extends Mock
    implements LocalWardrobeDataSource {}

class WardrobeItemModelFake extends Fake
    implements WardrobeItemModel {}

void main() {
  setUpAll(() {
    registerFallbackValue(WardrobeItemModelFake());
  });
  late MockRemoteWardrobeDataSource remote;
  late MockLocalWardrobeDataSource local;
  late DefaultWardrobeRepository repository;

  final createdAt = DateTime.utc(
    2026,
    9,
    28,
    10,
  );

  final updatedAt = DateTime.utc(
    2026,
    9,
    28,
    11,
  );

  WardrobeItemModel sampleItem({
    String id = 'item-1',
    String name = 'Black T-Shirt',
    WardrobeItemStatus status =
        WardrobeItemStatus.active,
  }) {
    return WardrobeItemModel(
      id: id,
      userId: 'user-1',
      name: name,
      category: WardrobeCategory.tops,
      primaryColor: 'black',
      pattern: WardrobePattern.solid,
      style: WardrobeStyle.casual,
      seasons: const [
        WardrobeSeason.allSeason,
      ],
      occasions: const [
        WardrobeOccasion.casual,
      ],
      currency: 'IDR',
      status: status,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  WearHistoryModel sampleWear() {
    return WearHistoryModel(
      id: 'wear-1',
      wardrobeItemId: 'item-1',
      wornAt: DateTime.utc(
        2026,
        9,
        28,
        12,
      ),
      occasion: WardrobeOccasion.casual,
      notes: 'Campus outfit',
      createdAt: updatedAt,
    );
  }

  setUp(() {
    remote = MockRemoteWardrobeDataSource();
    local = MockLocalWardrobeDataSource();
    repository = DefaultWardrobeRepository(
      remote: remote,
      local: local,
    );
  });

  test(
    'createItem uses remote authority and metadata-caches the result',
    () async {
      final item = sampleItem();

      final request = CreateWardrobeItemRequest(
        name: 'Black T-Shirt',
        category: WardrobeCategory.tops,
        primaryColor: 'black',
      );

      when(
        () => remote.createItem(request),
      ).thenAnswer((_) async => item);

      when(
        () => local.upsertItemMetadata(item),
      ).thenAnswer((_) async {});

      final result = await repository.createItem(
        request,
      );

      expect(result, item);

      verify(
        () => remote.createItem(request),
      ).called(1);

      verify(
        () => local.upsertItemMetadata(item),
      ).called(1);
    },
  );

  test(
    'getItems caches remote page metadata',
    () async {
      final item = sampleItem();

      final page = WardrobePageModel(
        items: [item],
        page: 1,
        limit: 20,
        total: 1,
        totalPages: 1,
      );

      when(
        () => remote.getItems(
          page: 1,
          limit: 20,
          sortBy: 'createdAt',
          sortOrder: 'desc',
        ),
      ).thenAnswer((_) async => page);

      when(
        () => local.upsertPage(page),
      ).thenAnswer((_) async {});

      final result = await repository.getItems(
        userId: 'user-1',
      );

      expect(result, page);

      verify(
        () => local.upsertPage(page),
      ).called(1);
    },
  );

  test(
    'getItem caches full remote snapshot',
    () async {
      final item = sampleItem();

      when(
        () => remote.getItem('item-1'),
      ).thenAnswer((_) async => item);

      when(
        () => local.upsertItem(item),
      ).thenAnswer((_) async {});

      final result = await repository.getItem(
        userId: 'user-1',
        itemId: 'item-1',
      );

      expect(result, item);

      verify(
        () => local.upsertItem(item),
      ).called(1);
    },
  );

  test(
    'getItem falls back to local cache on connectivity failure',
    () async {
      final cached = sampleItem(
        name: 'Cached Shirt',
      );

      when(
        () => remote.getItem('item-1'),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(
            path: '/wardrobe/item-1',
          ),
          type: DioExceptionType.connectionError,
        ),
      );

      when(
        () => local.getItem(
          userId: 'user-1',
          itemId: 'item-1',
        ),
      ).thenAnswer((_) async => cached);

      final result = await repository.getItem(
        userId: 'user-1',
        itemId: 'item-1',
      );

      expect(result.name, 'Cached Shirt');

      verify(
        () => local.getItem(
          userId: 'user-1',
          itemId: 'item-1',
        ),
      ).called(1);
    },
  );

  test(
    'updateItem metadata-caches without replacing child cache',
    () async {
      final updated = sampleItem(
        name: 'Updated Shirt',
      );

      when(
        () => remote.updateItem(
          itemId: 'item-1',
          changes: {
            'name': 'Updated Shirt',
          },
        ),
      ).thenAnswer((_) async => updated);

      when(
        () => local.upsertItemMetadata(updated),
      ).thenAnswer((_) async {});

      final result = await repository.updateItem(
        userId: 'user-1',
        itemId: 'item-1',
        changes: {
          'name': 'Updated Shirt',
        },
      );

      expect(result.name, 'Updated Shirt');

      verify(
        () => local.upsertItemMetadata(updated),
      ).called(1);

      verifyNever(
        () => local.upsertItem(updated),
      );
    },
  );

  test(
    'recordWear updates cached item metadata and wear history',
    () async {
      final item = sampleItem().copyWith(
        wearCount: 1,
        lastWornAt: DateTime.utc(
          2026,
          9,
          28,
          12,
        ),
      );

      final wear = sampleWear();

      when(
        () => remote.recordWear(
          itemId: 'item-1',
          wornAt: wear.wornAt,
          occasion: 'CASUAL',
          notes: 'Campus outfit',
        ),
      ).thenAnswer(
        (_) async => (
          item: item,
          wear: wear,
        ),
      );

      when(
        () => local.upsertItemMetadata(item),
      ).thenAnswer((_) async {});

      when(
        () => local.upsertWearHistory(wear),
      ).thenAnswer((_) async {});

      final result = await repository.recordWear(
        userId: 'user-1',
        itemId: 'item-1',
        wornAt: wear.wornAt,
        occasion: 'CASUAL',
        notes: 'Campus outfit',
      );

      expect(result.item.wearCount, 1);
      expect(result.wear.id, 'wear-1');

      verify(
        () => local.upsertItemMetadata(item),
      ).called(1);

      verify(
        () => local.upsertWearHistory(wear),
      ).called(1);

      verifyNever(
        () => local.upsertItem(item),
      );
    },
  );

  test(
    'archiveItem projects archived state into cache',
    () async {
      final active = sampleItem();

      when(
        () => remote.archiveItem('item-1'),
      ).thenAnswer((_) async {});

      when(
        () => local.getItem(
          userId: 'user-1',
          itemId: 'item-1',
        ),
      ).thenAnswer((_) async => active);

      when(
        () => local.upsertItemMetadata(
          any<WardrobeItemModel>(),
        ),
      ).thenAnswer((_) async {});

      await repository.archiveItem(
        userId: 'user-1',
        itemId: 'item-1',
      );

      final captured = verify(
        () => local.upsertItemMetadata(
          captureAny<WardrobeItemModel>(),
        ),
      ).captured.single as WardrobeItemModel;

      expect(
        captured.status,
        WardrobeItemStatus.archived,
      );
      expect(captured.archivedAt, isNotNull);
    },
  );

  test(
    'restoreItem stores full authoritative snapshot',
    () async {
      final restored = sampleItem();

      when(
        () => remote.restoreItem('item-1'),
      ).thenAnswer((_) async => restored);

      when(
        () => local.upsertItem(restored),
      ).thenAnswer((_) async {});

      final result = await repository.restoreItem(
        userId: 'user-1',
        itemId: 'item-1',
      );

      expect(result, restored);

      verify(
        () => local.upsertItem(restored),
      ).called(1);
    },
  );

  test(
    'getWearHistory caches server history',
    () async {
      final wear = sampleWear();

      when(
        () => remote.getWearHistory('item-1'),
      ).thenAnswer((_) async => [wear]);

      when(
        () => local.upsertWearHistory(wear),
      ).thenAnswer((_) async {});

      final result = await repository.getWearHistory(
        userId: 'user-1',
        itemId: 'item-1',
      );

      expect(result, [wear]);

      verify(
        () => local.upsertWearHistory(wear),
      ).called(1);
    },
  );

  test(
    'getWearHistory falls back to cached history on connectivity failure',
    () async {
      final wear = sampleWear();

      final cached = sampleItem().copyWith(
        wearHistory: [wear],
      );

      when(
        () => remote.getWearHistory('item-1'),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(
            path: '/wardrobe/item-1/wear-history',
          ),
          type: DioExceptionType.connectionError,
        ),
      );

      when(
        () => local.getItem(
          userId: 'user-1',
          itemId: 'item-1',
        ),
      ).thenAnswer((_) async => cached);

      final result = await repository.getWearHistory(
        userId: 'user-1',
        itemId: 'item-1',
      );

      expect(result, [wear]);
    },
  );

  test(
    'getItems falls back to local cache for the default listing',
    () async {
      final item = sampleItem(
        name: 'Offline Shirt',
      );

      final dioError = DioException(
        requestOptions: RequestOptions(
          path: '/wardrobe',
        ),
        type: DioExceptionType.connectionError,
      );

      when(
        () => remote.getItems(
          page: 1,
          limit: 20,
          sortBy: 'createdAt',
          sortOrder: 'desc',
        ),
      ).thenThrow(dioError);

      when(
        () => local.getItems(
          userId: 'user-1',
          offset: 0,
          limit: 20,
          includeArchived: false,
        ),
      ).thenAnswer((_) async => [item]);

      when(
        () => local.countItems(
          userId: 'user-1',
          includeArchived: false,
        ),
      ).thenAnswer((_) async => 1);

      final result = await repository.getItems(
        userId: 'user-1',
      );

      expect(result.items, [item]);
      expect(result.total, 1);
      expect(result.totalPages, 1);
    },
  );

  test(
    'clearCache delegates to the local datasource',
    () async {
      when(
        () => local.clearUser('user-1'),
      ).thenAnswer((_) async {});

      await repository.clearCache(
        userId: 'user-1',
      );

      verify(
        () => local.clearUser('user-1'),
      ).called(1);
    },
  );
}