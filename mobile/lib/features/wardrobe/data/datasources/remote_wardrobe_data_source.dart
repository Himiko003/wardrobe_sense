import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../models/create_wardrobe_item_request.dart';
import '../models/wardrobe_image_model.dart';
import '../models/wardrobe_item_model.dart';
import '../models/wardrobe_page_model.dart';
import '../models/wear_history_model.dart';

abstract interface class RemoteWardrobeDataSource {
  Future<WardrobeItemModel> createItem(
    CreateWardrobeItemRequest request,
  );

  Future<WardrobePageModel> getItems({
    String? q,
    String? category,
    String? status,
    bool? isFavorite,
    int page = 1,
    int limit = 20,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
  });

  Future<WardrobeItemModel> getItem(
    String itemId,
  );

  Future<WardrobeItemModel> updateItem({
    required String itemId,
    required Map<String, dynamic> changes,
  });

  Future<void> archiveItem(
    String itemId,
  );

  Future<void> deleteItemPermanently(
    String itemId,
  );

  Future<WardrobeItemModel> restoreItem(
    String itemId,
  );

  Future<({WardrobeItemModel item, WearHistoryModel wear})> recordWear({
    required String itemId,
    DateTime? wornAt,
    String? occasion,
    String? notes,
  });

  Future<List<WearHistoryModel>> getWearHistory(
    String itemId,
  );

  Future<WardrobeImageModel> uploadImage({
    required String itemId,
    required String filePath,
    String? filename,
  });

  Future<void> deleteImage({
    required String itemId,
    required String imageId,
  });
}

final class DioRemoteWardrobeDataSource
    implements RemoteWardrobeDataSource {
  DioRemoteWardrobeDataSource(
    this._dio, {
    Future<Uint8List> Function(String path)? readBytes,
  }) : _readBytes = readBytes ?? ((path) => XFile(path).readAsBytes());

  final Dio _dio;
  final Future<Uint8List> Function(String path) _readBytes;

  @override
  Future<WardrobeItemModel> createItem(
    CreateWardrobeItemRequest request,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/wardrobe',
      data: _compactMap(request.toJson()),
    );

    return WardrobeItemModel.fromJson(
      _requireMap(response.data, 'create wardrobe item'),
    );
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
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/wardrobe',
      queryParameters: _compactMap({
        'q': q,
        'category': category,
        'status': status,
        'isFavorite': isFavorite,
        'page': page,
        'limit': limit,
        'sortBy': sortBy,
        'sortOrder': sortOrder,
      }),
    );

    return WardrobePageModel.fromJson(
      _requireMap(response.data, 'list wardrobe items'),
    );
  }

  @override
  Future<WardrobeItemModel> getItem(
    String itemId,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/wardrobe/$itemId',
    );

    return WardrobeItemModel.fromJson(
      _requireMap(response.data, 'get wardrobe item'),
    );
  }

  @override
  Future<WardrobeItemModel> updateItem({
    required String itemId,
    required Map<String, dynamic> changes,
  }) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '/wardrobe/$itemId',
      data: Map<String, dynamic>.of(changes),
    );

    return WardrobeItemModel.fromJson(
      _requireMap(response.data, 'update wardrobe item'),
    );
  }

  @override
  Future<void> archiveItem(
    String itemId,
  ) async {
    await _dio.delete<void>(
      '/wardrobe/$itemId',
    );
  }

  @override
  Future<void> deleteItemPermanently(
    String itemId,
  ) async {
    await _dio.delete<void>(
      '/wardrobe/$itemId/permanent',
    );
  }

  @override
  Future<WardrobeItemModel> restoreItem(
    String itemId,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/wardrobe/$itemId/restore',
    );

    return WardrobeItemModel.fromJson(
      _requireMap(response.data, 'restore wardrobe item'),
    );
  }

  @override
  Future<({WardrobeItemModel item, WearHistoryModel wear})> recordWear({
    required String itemId,
    DateTime? wornAt,
    String? occasion,
    String? notes,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/wardrobe/$itemId/wear',
      data: _compactMap({
        'wornAt': wornAt?.toIso8601String(),
        'occasion': occasion,
        'notes': notes,
      }),
    );

    final body = _requireMap(
      response.data,
      'record wardrobe wear',
    );

    final itemJson = body['item'];
    final wearJson = body['wear'];

    if (itemJson is! Map) {
      throw const FormatException(
        'Wardrobe wear response is missing item.',
      );
    }

    if (wearJson is! Map) {
      throw const FormatException(
        'Wardrobe wear response is missing wear history.',
      );
    }

    return (
      item: WardrobeItemModel.fromJson(
        Map<String, dynamic>.from(itemJson),
      ),
      wear: WearHistoryModel.fromJson(
        Map<String, dynamic>.from(wearJson),
      ),
    );
  }

  @override
  Future<List<WearHistoryModel>> getWearHistory(
    String itemId,
  ) async {
    final response =
        await _dio.get<List<dynamic>>(
      '/wardrobe/$itemId/wear-history',
    );

    final data = response.data;

    if (data == null) {
      throw const FormatException(
        'Wardrobe wear-history response is empty.',
      );
    }

    return data
        .map((entry) {
          if (entry is! Map) {
            throw const FormatException(
              'Wardrobe wear-history entry is invalid.',
            );
          }

          return WearHistoryModel.fromJson(
            Map<String, dynamic>.from(entry),
          );
        })
        .toList(growable: false);
  }

  @override
  Future<WardrobeImageModel> uploadImage({
    required String itemId,
    required String filePath,
    String? filename,
  }) async {
    final effectiveName = (filename ?? filePath).toLowerCase();
    final contentType = effectiveName.endsWith('.png')
        ? DioMediaType('image', 'png')
        : effectiveName.endsWith('.webp')
            ? DioMediaType('image', 'webp')
            : DioMediaType('image', 'jpeg');

    final bytes = await _readBytes(filePath);
    final resolvedFilename = (filename != null && filename.trim().isNotEmpty)
        ? filename.trim()
        : (effectiveName.endsWith('.png')
            ? 'wardrobe_image.png'
            : effectiveName.endsWith('.webp')
                ? 'wardrobe_image.webp'
                : 'wardrobe_image.jpg');

    final multipartFile = MultipartFile.fromBytes(
      bytes,
      filename: resolvedFilename,
      contentType: contentType,
    );

    final formData = FormData.fromMap({
      'file': multipartFile,
    });

    final response = await _dio.post<Map<String, dynamic>>(
      '/wardrobe/$itemId/images',
      data: formData,
    );

    return WardrobeImageModel.fromJson(
      _requireMap(response.data, 'upload wardrobe image'),
    );
  }

  @override
  Future<void> deleteImage({
    required String itemId,
    required String imageId,
  }) async {
    await _dio.delete<void>(
      '/wardrobe/$itemId/images/$imageId',
    );
  }

  Map<String, dynamic> _compactMap(
    Map<String, dynamic> source,
  ) {
    return Map<String, dynamic>.fromEntries(
      source.entries.where(
        (entry) => entry.value != null,
      ),
    );
  }

  Map<String, dynamic> _requireMap(
    Map<String, dynamic>? value,
    String operation,
  ) {
    if (value == null) {
      throw FormatException(
        'Empty response while attempting to $operation.',
      );
    }

    return value;
  }
}