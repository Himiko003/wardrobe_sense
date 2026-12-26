import 'package:dio/dio.dart';

import '../datasources/local_wardrobe_data_source.dart';
import '../datasources/remote_wardrobe_data_source.dart';
import '../models/create_wardrobe_item_request.dart';
import '../models/wardrobe_enums.dart';
import '../models/wardrobe_image_model.dart';
import '../models/wardrobe_item_model.dart';
import '../models/wardrobe_page_model.dart';
import '../models/wear_history_model.dart';

abstract interface class WardrobeRepository {
  Future<WardrobeItemModel> createItem(CreateWardrobeItemRequest request);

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
  });

  Future<WardrobeItemModel> getItem({
    required String userId,
    required String itemId,
  });

  Future<WardrobeItemModel> updateItem({
    required String userId,
    required String itemId,
    required Map<String, dynamic> changes,
  });

  Future<void> archiveItem({required String userId, required String itemId});

  Future<void> deleteItemPermanently({
    required String userId,
    required String itemId,
  });

  Future<WardrobeItemModel> restoreItem({
    required String userId,
    required String itemId,
  });

  Future<({WardrobeItemModel item, WearHistoryModel wear})> recordWear({
    required String userId,
    required String itemId,
    DateTime? wornAt,
    String? occasion,
    String? notes,
  });

  Future<List<WearHistoryModel>> getWearHistory({
    required String userId,
    required String itemId,
  });

  Future<void> clearCache({required String userId});

  Future<WardrobeImageModel> uploadImage({
    required String userId,
    required String itemId,
    required String filePath,
    String? filename,
  });

  Future<void> deleteImage({
    required String userId,
    required String itemId,
    required String imageId,
  });
}

final class DefaultWardrobeRepository implements WardrobeRepository {
  DefaultWardrobeRepository({required this._remote, required this._local});

  final RemoteWardrobeDataSource _remote;
  final LocalWardrobeDataSource _local;

  @override
  Future<WardrobeItemModel> createItem(
    CreateWardrobeItemRequest request,
  ) async {
    final item = await _remote.createItem(request);

    try {
      await _local.upsertItemMetadata(item);
    } catch (_) {
      // Best-effort local cache write; never fail a completed remote creation.
    }

    return item;
  }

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
    try {
      final remotePage = await _remote.getItems(
        q: q,
        category: category,
        status: status,
        isFavorite: isFavorite,
        page: page,
        limit: limit,
        sortBy: sortBy,
        sortOrder: sortOrder,
      );

      try {
        await _local.upsertPage(remotePage);
      } catch (_) {
        // Local offline cache failure (e.g. web platform) should never prevent live backend data from returning
      }

      return remotePage;
    } on DioException catch (error) {
      if (!_isConnectivityFailure(error) ||
          !_supportsLocalListFallback(
            q: q,
            category: category,
            status: status,
            isFavorite: isFavorite,
            sortBy: sortBy,
            sortOrder: sortOrder,
          )) {
        rethrow;
      }

      final offset = (page - 1) * limit;

      final items = await _local.getItems(
        userId: userId,
        offset: offset,
        limit: limit,
        includeArchived: false,
      );

      final total = await _local.countItems(
        userId: userId,
        includeArchived: false,
      );

      return WardrobePageModel(
        items: items,
        page: page,
        limit: limit,
        total: total,
        totalPages: total == 0 ? 0 : (total / limit).ceil(),
      );
    }
  }

  @override
  Future<WardrobeItemModel> getItem({
    required String userId,
    required String itemId,
  }) async {
    try {
      final item = await _remote.getItem(itemId);

      try {
        await _local.upsertItem(item);
      } catch (_) {}

      return item;
    } on DioException catch (error) {
      if (!_isConnectivityFailure(error)) {
        rethrow;
      }

      final cached = await _local.getItem(userId: userId, itemId: itemId);

      if (cached == null) {
        rethrow;
      }

      return cached;
    }
  }

  @override
  Future<WardrobeItemModel> updateItem({
    required String userId,
    required String itemId,
    required Map<String, dynamic> changes,
  }) async {
    final item = await _remote.updateItem(itemId: itemId, changes: changes);

    try {
      await _local.upsertItemMetadata(item);
    } catch (_) {}

    return item;
  }

  @override
  Future<void> archiveItem({
    required String userId,
    required String itemId,
  }) async {
    await _remote.archiveItem(itemId);

    try {
      final cached = await _local.getItem(userId: userId, itemId: itemId);

      if (cached == null) {
        return;
      }

      final now = DateTime.now().toUtc();

      await _local.upsertItemMetadata(
        cached.copyWith(
          status: WardrobeItemStatus.archived,
          archivedAt: now,
          updatedAt: now,
        ),
      );
    } catch (_) {}
  }

  @override
  Future<void> deleteItemPermanently({
    required String userId,
    required String itemId,
  }) async {
    await _remote.deleteItemPermanently(itemId);

    try {
      await _local.deleteItem(userId: userId, itemId: itemId);
    } catch (_) {}
  }

  @override
  Future<WardrobeItemModel> restoreItem({
    required String userId,
    required String itemId,
  }) async {
    final item = await _remote.restoreItem(itemId);

    try {
      await _local.upsertItem(item);
    } catch (_) {}

    return item;
  }

  @override
  Future<({WardrobeItemModel item, WearHistoryModel wear})> recordWear({
    required String userId,
    required String itemId,
    DateTime? wornAt,
    String? occasion,
    String? notes,
  }) async {
    final result = await _remote.recordWear(
      itemId: itemId,
      wornAt: wornAt,
      occasion: occasion,
      notes: notes,
    );

    try {
      await _local.upsertItemMetadata(result.item);
      await _local.upsertWearHistory(result.wear);
    } catch (_) {}

    return result;
  }

  @override
  Future<List<WearHistoryModel>> getWearHistory({
    required String userId,
    required String itemId,
  }) async {
    try {
      final history = await _remote.getWearHistory(itemId);

      try {
        for (final wear in history) {
          await _local.upsertWearHistory(wear);
        }
      } catch (_) {}

      return history;
    } on DioException catch (error) {
      if (!_isConnectivityFailure(error)) {
        rethrow;
      }

      final cached = await _local.getItem(userId: userId, itemId: itemId);

      if (cached == null) {
        rethrow;
      }

      return cached.wearHistory;
    }
  }

  @override
  Future<void> clearCache({required String userId}) {
    return _local.clearUser(userId);
  }

  bool _supportsLocalListFallback({
    required String? q,
    required String? category,
    required String? status,
    required bool? isFavorite,
    required String sortBy,
    required String sortOrder,
  }) {
    return q == null &&
        category == null &&
        status == null &&
        isFavorite == null &&
        sortBy == 'createdAt' &&
        sortOrder == 'desc';
  }

  bool _isConnectivityFailure(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => true,
      _ => false,
    };
  }

  @override
  Future<WardrobeImageModel> uploadImage({
    required String userId,
    required String itemId,
    required String filePath,
    String? filename,
  }) async {
    final image = await _remote.uploadImage(
      itemId: itemId,
      filePath: filePath,
      filename: filename,
    );

    try {
      final updatedItem = await _remote.getItem(itemId);
      await _local.upsertItem(updatedItem);
    } catch (_) {}

    return image;
  }

  @override
  Future<void> deleteImage({
    required String userId,
    required String itemId,
    required String imageId,
  }) async {
    await _remote.deleteImage(
      itemId: itemId,
      imageId: imageId,
    );

    try {
      final updatedItem = await _remote.getItem(itemId);
      await _local.upsertItem(updatedItem);
    } catch (_) {}
  }
}
