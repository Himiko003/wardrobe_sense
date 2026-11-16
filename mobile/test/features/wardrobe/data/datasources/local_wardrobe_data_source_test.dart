import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wardrobe_sense/core/storage/app_database.dart';
import 'package:wardrobe_sense/features/wardrobe/data/datasources/local_wardrobe_data_source.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_enums.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_page_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_image_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wear_history_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_item_model.dart';

void main() {
  late AppDatabase database;
  late DriftLocalWardrobeDataSource dataSource;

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

  WardrobeItemModel createItem({
    required String id,
    required String userId,
    String name = 'Black T-Shirt',
    bool favorite = false,
    WardrobeItemStatus status =
        WardrobeItemStatus.active,
  }) {
    return WardrobeItemModel(
      id: id,
      userId: userId,
      name: name,
      category: WardrobeCategory.tops,
      subcategory: 'tshirt',
      primaryColor: 'black',
      pattern: WardrobePattern.solid,
      style: WardrobeStyle.casual,
      formality: 2,
      seasons: const [
        WardrobeSeason.allSeason,
      ],
      occasions: const [
        WardrobeOccasion.campus,
        WardrobeOccasion.casual,
      ],
      size: 'L',
      brand: 'Test Brand',
      purchasePrice: '249000.00',
      currency: 'IDR',
      isFavorite: favorite,
      status: status,
      wearCount: 2,
      lastWornAt: DateTime.utc(
        2026,
        9,
        27,
        9,
      ),
      notes: 'Cached wardrobe item',
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  setUp(() {
    database = AppDatabase(
      NativeDatabase.memory(),
    );

    dataSource = DriftLocalWardrobeDataSource(
      database,
    );
  });

  tearDown(() async {
    await database.close();
  });

  test(
    'upserts an item and retrieves it with ownership filtering',
    () async {
      final item = createItem(
        id: 'item-1',
        userId: 'user-a',
      );

      await dataSource.upsertItem(item);

      final result = await dataSource.getItem(
        userId: 'user-a',
        itemId: 'item-1',
      );

      expect(result, isNotNull);
      expect(result!.id, 'item-1');
      expect(result.userId, 'user-a');
      expect(result.name, 'Black T-Shirt');
      expect(result.primaryColor, 'black');
      expect(result.purchasePrice, '249000.00');
      expect(result.seasons, const [
        WardrobeSeason.allSeason,
      ]);
    },
  );

  test(
    'does not expose another users cached item',
    () async {
      await dataSource.upsertItem(
        createItem(
          id: 'item-1',
          userId: 'user-a',
        ),
      );

      final result = await dataSource.getItem(
        userId: 'user-b',
        itemId: 'item-1',
      );

      expect(result, isNull);
    },
  );

  test(
    'upsert replaces child image and wear-history records atomically',
    () async {
      final first = createItem(
        id: 'item-1',
        userId: 'user-a',
      ).copyWith(
        images: [
          WardrobeImageModel(
            id: 'image-1',
            wardrobeItemId: 'item-1',
            objectKey: 'wardrobe/user-a/image-1.jpg',
            mimeType: 'image/jpeg',
            byteSize: 123,
            width: 400,
            height: 500,
            isPrimary: true,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
        ],
        wearHistory: [
          WearHistoryModel(
            id: 'wear-1',
            wardrobeItemId: 'item-1',
            wornAt: DateTime.utc(
              2026,
              9,
              20,
              9,
            ),
            occasion: WardrobeOccasion.campus,
            notes: 'First wear',
            createdAt: createdAt,
          ),
        ],
      );

      await dataSource.upsertItem(first);

      final second = first.copyWith(
        name: 'Updated Black T-Shirt',
        images: [
          WardrobeImageModel(
            id: 'image-2',
            wardrobeItemId: 'item-1',
            objectKey: 'wardrobe/user-a/image-2.jpg',
            mimeType: 'image/jpeg',
            byteSize: 456,
            width: 600,
            height: 700,
            isPrimary: true,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
        ],
        wearHistory: [
          WearHistoryModel(
            id: 'wear-2',
            wardrobeItemId: 'item-1',
            wornAt: DateTime.utc(
              2026,
              9,
              27,
              9,
            ),
            occasion: WardrobeOccasion.casual,
            createdAt: updatedAt,
          ),
        ],
      );

      await dataSource.upsertItem(second);

      final result = await dataSource.getItem(
        userId: 'user-a',
        itemId: 'item-1',
      );

      expect(result!.name, 'Updated Black T-Shirt');
      expect(result.images, hasLength(1));
      expect(result.images.single.id, 'image-2');
      expect(result.wearHistory, hasLength(1));
      expect(result.wearHistory.single.id, 'wear-2');
    },
  );

  test(
    'lists active items by default and can include archived items',
    () async {
      await dataSource.upsertItem(
        createItem(
          id: 'active-item',
          userId: 'user-a',
        ),
      );

      await dataSource.upsertItem(
        createItem(
          id: 'archived-item',
          userId: 'user-a',
          name: 'Archived Jacket',
          status: WardrobeItemStatus.archived,
        ),
      );

      final active = await dataSource.getItems(
        userId: 'user-a',
      );

      expect(active, hasLength(1));
      expect(active.single.id, 'active-item');

      final all = await dataSource.getItems(
        userId: 'user-a',
        includeArchived: true,
      );

      expect(all, hasLength(2));
    },
  );

  test(
    'count and clear are scoped to one user',
    () async {
      await dataSource.upsertItem(
        createItem(
          id: 'a-item',
          userId: 'user-a',
        ),
      );

      await dataSource.upsertItem(
        createItem(
          id: 'b-item',
          userId: 'user-b',
        ),
      );

      expect(
        await dataSource.countItems(
          userId: 'user-a',
        ),
        1,
      );

      await dataSource.clearUser('user-a');

      expect(
        await dataSource.countItems(
          userId: 'user-a',
        ),
        0,
      );

      expect(
        await dataSource.countItems(
          userId: 'user-b',
        ),
        1,
      );
    },
  );

  test(
    'metadata upsert preserves existing image and wear-history cache',
    () async {
      final fullItem = createItem(
        id: 'item-metadata',
        userId: 'user-a',
      ).copyWith(
        images: [
          WardrobeImageModel(
            id: 'image-1',
            wardrobeItemId: 'item-metadata',
            objectKey: 'wardrobe/user-a/image-1.jpg',
            mimeType: 'image/jpeg',
            byteSize: 123,
            width: 400,
            height: 500,
            isPrimary: true,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
        ],
        wearHistory: [
          WearHistoryModel(
            id: 'wear-1',
            wardrobeItemId: 'item-metadata',
            wornAt: DateTime.utc(
              2026,
              9,
              27,
              9,
            ),
            occasion: WardrobeOccasion.casual,
            notes: 'Cached wear',
            createdAt: createdAt,
          ),
        ],
      );

      await dataSource.upsertItem(fullItem);

      final metadataOnly = fullItem.copyWith(
        name: 'Updated Metadata',
        images: const [],
        wearHistory: const [],
      );

      await dataSource.upsertItemMetadata(
        metadataOnly,
      );

      final result = await dataSource.getItem(
        userId: 'user-a',
        itemId: 'item-metadata',
      );

      expect(result, isNotNull);
      expect(result!.name, 'Updated Metadata');
      expect(result.images, hasLength(1));
      expect(result.images.single.id, 'image-1');
      expect(result.wearHistory, hasLength(1));
      expect(result.wearHistory.single.id, 'wear-1');
    },
  );

  test(
    'page upsert preserves child cache for existing items',
    () async {
      final fullItem = createItem(
        id: 'item-page',
        userId: 'user-a',
      ).copyWith(
        images: [
          WardrobeImageModel(
            id: 'image-page',
            wardrobeItemId: 'item-page',
            objectKey: 'wardrobe/user-a/image-page.jpg',
            mimeType: 'image/jpeg',
            byteSize: 321,
            width: 500,
            height: 600,
            isPrimary: true,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
        ],
        wearHistory: [
          WearHistoryModel(
            id: 'wear-page',
            wardrobeItemId: 'item-page',
            wornAt: DateTime.utc(
              2026,
              9,
              26,
              9,
            ),
            occasion: WardrobeOccasion.campus,
            createdAt: createdAt,
          ),
        ],
      );

      await dataSource.upsertItem(fullItem);

      await dataSource.upsertPage(
        WardrobePageModel(
          items: [
            fullItem.copyWith(
              name: 'Page Refreshed',
              images: const [],
              wearHistory: const [],
            ),
          ],
          page: 1,
          limit: 20,
          total: 1,
          totalPages: 1,
        ),
      );

      final result = await dataSource.getItem(
        userId: 'user-a',
        itemId: 'item-page',
      );

      expect(result, isNotNull);
      expect(result!.name, 'Page Refreshed');
      expect(result.images, hasLength(1));
      expect(result.wearHistory, hasLength(1));
    },
  );
  test(
    'deleteItem cannot delete another users item',
    () async {
      await dataSource.upsertItem(
        createItem(
          id: 'item-1',
          userId: 'user-a',
        ),
      );

      await dataSource.deleteItem(
        userId: 'user-b',
        itemId: 'item-1',
      );

      expect(
        await dataSource.getItem(
          userId: 'user-a',
          itemId: 'item-1',
        ),
        isNotNull,
      );
    },
  );
}