import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../../core/storage/app_database.dart';
import '../models/wardrobe_item_model.dart';
import '../models/wear_history_model.dart';
import '../models/wardrobe_page_model.dart';

abstract interface class LocalWardrobeDataSource {
  /// Stores a complete wardrobe snapshot, including images and wear history.
  Future<void> upsertItem(WardrobeItemModel item);

  /// Stores only the wardrobe item metadata and preserves child cache.
  Future<void> upsertItemMetadata(WardrobeItemModel item);

  /// Stores a remote page without destroying cached child records.
  Future<void> upsertPage(WardrobePageModel page);

  /// Stores or updates one wear-history record.
  Future<void> upsertWearHistory(WearHistoryModel wearHistory);

  Future<WardrobeItemModel?> getItem({
    required String userId,
    required String itemId,
  });

  Future<List<WardrobeItemModel>> getItems({
    required String userId,
    int offset = 0,
    int limit = 20,
    bool includeArchived = false,
  });

  Future<int> countItems({
    required String userId,
    bool includeArchived = false,
  });

  Future<void> deleteItem({
    required String userId,
    required String itemId,
  });

  Future<void> clearUser(String userId);
}

final class DriftLocalWardrobeDataSource
    implements LocalWardrobeDataSource {
  DriftLocalWardrobeDataSource(this._database);

  final AppDatabase _database;

  @override
  Future<void> upsertItem(WardrobeItemModel item) async {
    await _database.transaction(() async {
      await _upsertItemWithoutTransaction(item);
    });
  }

  @override
  Future<void> upsertItemMetadata(
    WardrobeItemModel item,
  ) async {
    await _database.transaction(() async {
      await _upsertItemMetadataWithoutTransaction(item);
    });
  }

  @override
  Future<void> upsertPage(WardrobePageModel page) async {
    await _database.transaction(() async {
      for (final item in page.items) {
        await _upsertItemMetadataWithoutTransaction(item);
        if (item.images.isNotEmpty) {
          await (_database.delete(
            _database.wardrobeItemImages,
          )..where(
              (table) =>
                  table.wardrobeItemId.equals(item.id),
            ))
              .go();

          await _database.batch((batch) {
            batch.insertAll(
              _database.wardrobeItemImages,
              item.images
                  .map(
                    (image) =>
                        WardrobeItemImagesCompanion.insert(
                      id: image.id,
                      wardrobeItemId:
                          image.wardrobeItemId,
                      objectKey: image.objectKey,
                      mimeType: image.mimeType,
                      byteSize: image.byteSize,
                      width: image.width,
                      height: image.height,
                      checksumSha256: Value(
                        image.checksumSha256,
                      ),
                      isPrimary: Value(
                        image.isPrimary,
                      ),
                      sortOrder: Value(
                        image.sortOrder,
                      ),
                      createdAt: image.createdAt,
                      updatedAt: image.updatedAt,
                    ),
                  )
                  .toList(growable: false),
            );
          });
        }
      }
    });
  }

  @override
  Future<void> upsertWearHistory(
    WearHistoryModel wearHistory,
  ) async {
    await _database
        .into(_database.wearHistories)
        .insertOnConflictUpdate(
          WearHistoriesCompanion.insert(
            id: wearHistory.id,
            wardrobeItemId:
                wearHistory.wardrobeItemId,
            wornAt: wearHistory.wornAt,
            occasion: Value(
              wearHistory.toJson()['occasion']
                  as String?,
            ),
            notes: Value(wearHistory.notes),
            createdAt: wearHistory.createdAt,
          ),
        );
  }

  @override
  Future<WardrobeItemModel?> getItem({
    required String userId,
    required String itemId,
  }) async {
    final query = _database.select(_database.wardrobeItems)
      ..where(
        (table) =>
            table.userId.equals(userId) &
            table.id.equals(itemId),
      )
      ..limit(1);

    final row = await query.getSingleOrNull();

    if (row == null) {
      return null;
    }

    final images = await (_database.select(
      _database.wardrobeItemImages,
    )
          ..where(
            (table) =>
                table.wardrobeItemId.equals(row.id),
          )
          ..orderBy([
            (table) =>
                OrderingTerm.desc(table.isPrimary),
            (table) =>
                OrderingTerm.asc(table.sortOrder),
          ]))
        .get();

    final wearHistory = await (_database.select(
      _database.wearHistories,
    )
          ..where(
            (table) =>
                table.wardrobeItemId.equals(row.id),
          )
          ..orderBy([
            (table) =>
                OrderingTerm.desc(table.wornAt),
          ])
          ..limit(20))
        .get();

    return _toModel(
      row,
      images,
      wearHistory,
    );
  }

  @override
  Future<List<WardrobeItemModel>> getItems({
    required String userId,
    int offset = 0,
    int limit = 20,
    bool includeArchived = false,
  }) async {
    final query = _database.select(
      _database.wardrobeItems,
    )..where(
        (table) {
          final conditions = <Expression<bool>>[
            table.userId.equals(userId),
          ];

          if (!includeArchived) {
            conditions.add(
              table.status.equals('ACTIVE'),
            );
          }

          return conditions
              .reduce((a, b) => a & b);
        },
      )
      ..orderBy([
        (table) =>
            OrderingTerm.desc(table.createdAt),
      ])
      ..limit(limit, offset: offset);

    final rows = await query.get();

    if (rows.isEmpty) {
      return const <WardrobeItemModel>[];
    }

    final itemIds = rows.map((row) => row.id).toList();

    final images = await (_database.select(
      _database.wardrobeItemImages,
    )..where(
        (table) =>
            table.wardrobeItemId.isIn(itemIds),
      ))
        .get();

    final wearHistory = await (_database.select(
      _database.wearHistories,
    )..where(
        (table) =>
            table.wardrobeItemId.isIn(itemIds),
      )..orderBy([
        (table) =>
            OrderingTerm.desc(table.wornAt),
      ]))
        .get();

    final imagesByItem = <String, List<WardrobeItemImage>>{};
    for (final image in images) {
      imagesByItem
          .putIfAbsent(
            image.wardrobeItemId,
            () => <WardrobeItemImage>[],
          )
          .add(image);
    }

    final wearByItem = <String, List<WearHistory>>{};
    for (final wear in wearHistory) {
      wearByItem
          .putIfAbsent(
            wear.wardrobeItemId,
            () => <WearHistory>[],
          )
          .add(wear);
    }

    return rows
        .map(
          (row) => _toModel(
            row,
            imagesByItem[row.id] ??
                const <WardrobeItemImage>[],
            wearByItem[row.id] ??
                const <WearHistory>[],
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<int> countItems({
    required String userId,
    bool includeArchived = false,
  }) async {
    final countExpression = _database.wardrobeItems.id.count();

    final conditions = <Expression<bool>>[
      _database.wardrobeItems.userId.equals(userId),
    ];

    if (!includeArchived) {
      conditions.add(
        _database.wardrobeItems.status.equals('ACTIVE'),
      );
    }

    final query = _database.selectOnly(
      _database.wardrobeItems,
    )
      ..addColumns([countExpression])
      ..where(
        conditions.reduce((a, b) => a & b),
      );

    final row = await query.getSingle();

    return row.read(countExpression) ?? 0;
  }

  @override
  Future<void> deleteItem({
    required String userId,
    required String itemId,
  }) async {
    await (_database.delete(
      _database.wardrobeItems,
    )..where(
        (table) =>
            table.userId.equals(userId) &
            table.id.equals(itemId),
      ))
        .go();
  }

  @override
  Future<void> clearUser(String userId) async {
    await (_database.delete(
      _database.wardrobeItems,
    )..where(
        (table) => table.userId.equals(userId),
      ))
        .go();
  }

  Future<void> _upsertItemMetadataWithoutTransaction(
    WardrobeItemModel item,
  ) async {
    final json = item.toJson();

    await _database
        .into(_database.wardrobeItems)
        .insertOnConflictUpdate(
          WardrobeItemsCompanion.insert(
            id: item.id,
            userId: item.userId,
            name: item.name,
            category: json['category'] as String,
            subcategory: Value(item.subcategory),
            primaryColor: item.primaryColor,
            secondaryColor: Value(
              item.secondaryColor,
            ),
            pattern: json['pattern'] as String,
            material: Value(item.material),
            style: Value(
              json['style'] as String?,
            ),
            formality: Value(item.formality),
            seasonsJson: jsonEncode(
              json['seasons'] ?? const <String>[],
            ),
            occasionsJson: jsonEncode(
              json['occasions'] ?? const <String>[],
            ),
            size: Value(item.size),
            brand: Value(item.brand),
            purchasePrice: Value(item.purchasePrice),
            currency: item.currency,
            purchaseDate: Value(item.purchaseDate),
            isFavorite: Value(item.isFavorite),
            status: json['status'] as String,
            wearCount: Value(item.wearCount),
            lastWornAt: Value(item.lastWornAt),
            notes: Value(item.notes),
            archivedAt: Value(item.archivedAt),
            createdAt: item.createdAt,
            updatedAt: item.updatedAt,
          ),
        );
  }
  Future<void> _upsertItemWithoutTransaction(
    WardrobeItemModel item,
  ) async {
    final json = item.toJson();

    await _database
        .into(_database.wardrobeItems)
        .insertOnConflictUpdate(
          WardrobeItemsCompanion.insert(
            id: item.id,
            userId: item.userId,
            name: item.name,
            category: json['category'] as String,
            subcategory: Value(item.subcategory),
            primaryColor: item.primaryColor,
            secondaryColor: Value(
              item.secondaryColor,
            ),
            pattern: json['pattern'] as String,
            material: Value(item.material),
            style: Value(
              json['style'] as String?,
            ),
            formality: Value(item.formality),
            seasonsJson: jsonEncode(
              json['seasons'] ?? const <String>[],
            ),
            occasionsJson: jsonEncode(
              json['occasions'] ?? const <String>[],
            ),
            size: Value(item.size),
            brand: Value(item.brand),
            purchasePrice: Value(item.purchasePrice),
            currency: item.currency,
            purchaseDate: Value(item.purchaseDate),
            isFavorite: Value(item.isFavorite),
            status: json['status'] as String,
            wearCount: Value(item.wearCount),
            lastWornAt: Value(item.lastWornAt),
            notes: Value(item.notes),
            archivedAt: Value(item.archivedAt),
            createdAt: item.createdAt,
            updatedAt: item.updatedAt,
          ),
        );

    await (_database.delete(
      _database.wardrobeItemImages,
    )..where(
        (table) =>
            table.wardrobeItemId.equals(item.id),
      ))
        .go();

    await (_database.delete(
      _database.wearHistories,
    )..where(
        (table) =>
            table.wardrobeItemId.equals(item.id),
      ))
        .go();

    if (item.images.isNotEmpty) {
      await _database.batch((batch) {
        batch.insertAll(
          _database.wardrobeItemImages,
          item.images
              .map(
                (image) => WardrobeItemImagesCompanion.insert(
                  id: image.id,
                  wardrobeItemId:
                      image.wardrobeItemId,
                  objectKey: image.objectKey,
                  mimeType: image.mimeType,
                  byteSize: image.byteSize,
                  width: image.width,
                  height: image.height,
                  checksumSha256: Value(
                    image.checksumSha256,
                  ),
                  isPrimary: Value(
                    image.isPrimary,
                  ),
                  sortOrder: Value(
                    image.sortOrder,
                  ),
                  createdAt: image.createdAt,
                  updatedAt: image.updatedAt,
                ),
              )
              .toList(growable: false),
        );
      });
    }

    if (item.wearHistory.isNotEmpty) {
      await _database.batch((batch) {
        batch.insertAll(
          _database.wearHistories,
          item.wearHistory
              .map(
                (wear) => WearHistoriesCompanion.insert(
                  id: wear.id,
                  wardrobeItemId:
                      wear.wardrobeItemId,
                  wornAt: wear.wornAt,
                  occasion: Value(
                    wear.toJson()['occasion']
                        as String?,
                  ),
                  notes: Value(wear.notes),
                  createdAt: wear.createdAt,
                ),
              )
              .toList(growable: false),
        );
      });
    }
  }

  WardrobeItemModel _toModel(
    WardrobeItem row,
    List<WardrobeItemImage> images,
    List<WearHistory> wearHistory,
  ) {
    final json = <String, dynamic>{
      'id': row.id,
      'userId': row.userId,
      'name': row.name,
      'category': row.category,
      'subcategory': row.subcategory,
      'primaryColor': row.primaryColor,
      'secondaryColor': row.secondaryColor,
      'pattern': row.pattern,
      'material': row.material,
      'style': row.style,
      'formality': row.formality,
      'seasons': _decodeJsonList(
        row.seasonsJson,
      ),
      'occasions': _decodeJsonList(
        row.occasionsJson,
      ),
      'size': row.size,
      'brand': row.brand,
      'purchasePrice': row.purchasePrice,
      'currency': row.currency,
      'purchaseDate':
          row.purchaseDate?.toIso8601String(),
      'isFavorite': row.isFavorite,
      'status': row.status,
      'wearCount': row.wearCount,
      'lastWornAt':
          row.lastWornAt?.toIso8601String(),
      'notes': row.notes,
      'archivedAt':
          row.archivedAt?.toIso8601String(),
      'createdAt': row.createdAt.toIso8601String(),
      'updatedAt': row.updatedAt.toIso8601String(),
      'images': images
          .map(
            (image) => {
              'id': image.id,
              'wardrobeItemId':
                  image.wardrobeItemId,
              'objectKey': image.objectKey,
              'mimeType': image.mimeType,
              'byteSize': image.byteSize,
              'width': image.width,
              'height': image.height,
              'checksumSha256':
                  image.checksumSha256,
              'isPrimary': image.isPrimary,
              'sortOrder': image.sortOrder,
              'createdAt':
                  image.createdAt.toIso8601String(),
              'updatedAt':
                  image.updatedAt.toIso8601String(),
            },
          )
          .toList(growable: false),
      'wearHistory': wearHistory
          .map(
            (wear) => {
              'id': wear.id,
              'wardrobeItemId':
                  wear.wardrobeItemId,
              'wornAt':
                  wear.wornAt.toIso8601String(),
              'occasion': wear.occasion,
              'notes': wear.notes,
              'createdAt':
                  wear.createdAt.toIso8601String(),
            },
          )
          .toList(growable: false),
    };

    return WardrobeItemModel.fromJson(json);
  }

  List<String> _decodeJsonList(String value) {
    final decoded = jsonDecode(value);

    if (decoded is! List) {
      throw FormatException(
        'Expected cached JSON array.',
      );
    }

    return decoded
        .whereType<String>()
        .toList(growable: false);
  }
}