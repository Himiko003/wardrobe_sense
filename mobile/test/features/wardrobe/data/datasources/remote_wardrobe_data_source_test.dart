import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:wardrobe_sense/features/wardrobe/data/datasources/remote_wardrobe_data_source.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/create_wardrobe_item_request.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_enums.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_item_model.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio dio;
  late DioRemoteWardrobeDataSource dataSource;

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
      isFavorite: false,
      status: WardrobeItemStatus.active,
      wearCount: 0,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> responseFor(
    WardrobeItemModel item,
  ) {
    return item.toJson();
  }

  setUp(() {
    dio = MockDio();
    dataSource = DioRemoteWardrobeDataSource(dio);
  });

  test(
    'createItem posts the typed request and decodes the item',
    () async {
      final item = sampleItem();

      final request = CreateWardrobeItemRequest(
        name: 'Black T-Shirt',
        category: WardrobeCategory.tops,
        primaryColor: 'black',
      );

      when(
        () => dio.post<Map<String, dynamic>>(
          '/wardrobe',
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(
            path: '/wardrobe',
          ),
          data: responseFor(item),
          statusCode: 201,
        ),
      );

      final result = await dataSource.createItem(
        request,
      );

      expect(result.id, 'item-1');
      expect(result.name, 'Black T-Shirt');

      verify(
        () => dio.post<Map<String, dynamic>>(
          '/wardrobe',
          data: {
            'name': 'Black T-Shirt',
            'category': 'TOPS',
            'primaryColor': 'black',
          },
        ),
      ).called(1);
    },
  );

  test(
    'getItems sends exact pagination and filtering parameters',
    () async {
      final item = sampleItem();

      when(
        () => dio.get<Map<String, dynamic>>(
          '/wardrobe',
          queryParameters: any(
            named: 'queryParameters',
          ),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(
            path: '/wardrobe',
          ),
          data: {
            'items': [
              responseFor(item),
            ],
            'page': 2,
            'limit': 10,
            'total': 21,
            'totalPages': 3,
          },
          statusCode: 200,
        ),
      );

      final result = await dataSource.getItems(
        category: 'TOPS',
        isFavorite: true,
        page: 2,
        limit: 10,
        sortBy: 'name',
        sortOrder: 'asc',
      );

      expect(result.items, hasLength(1));
      expect(result.page, 2);
      expect(result.limit, 10);
      expect(result.total, 21);
      expect(result.totalPages, 3);

      verify(
        () => dio.get<Map<String, dynamic>>(
          '/wardrobe',
          queryParameters: {
            'category': 'TOPS',
            'isFavorite': true,
            'page': 2,
            'limit': 10,
            'sortBy': 'name',
            'sortOrder': 'asc',
          },
        ),
      ).called(1);
    },
  );

  test(
    'getItem decodes the item response',
    () async {
      final item = sampleItem();

      when(
        () => dio.get<Map<String, dynamic>>(
          '/wardrobe/item-1',
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(
            path: '/wardrobe/item-1',
          ),
          data: responseFor(item),
          statusCode: 200,
        ),
      );

      final result = await dataSource.getItem(
        'item-1',
      );

      expect(result.id, 'item-1');
      expect(result.primaryColor, 'black');

      verify(
        () => dio.get<Map<String, dynamic>>(
          '/wardrobe/item-1',
        ),
      ).called(1);
    },
  );

  test(
    'updateItem preserves omitted versus explicit null semantics',
    () async {
      final item = sampleItem(
        name: 'Updated Shirt',
      );

      final changes = <String, dynamic>{
        'name': 'Updated Shirt',
        'secondaryColor': null,
      };

      when(
        () => dio.patch<Map<String, dynamic>>(
          '/wardrobe/item-1',
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(
            path: '/wardrobe/item-1',
          ),
          data: responseFor(item),
          statusCode: 200,
        ),
      );

      final result = await dataSource.updateItem(
        itemId: 'item-1',
        changes: changes,
      );

      expect(result.name, 'Updated Shirt');

      verify(
        () => dio.patch<Map<String, dynamic>>(
          '/wardrobe/item-1',
          data: changes,
        ),
      ).called(1);
    },
  );

  test(
    'archiveItem uses DELETE and accepts 204',
    () async {
      when(
        () => dio.delete<void>(
          '/wardrobe/item-1',
        ),
      ).thenAnswer(
        (_) async => Response<void>(
          requestOptions: RequestOptions(
            path: '/wardrobe/item-1',
          ),
          statusCode: 204,
        ),
      );

      await dataSource.archiveItem('item-1');

      verify(
        () => dio.delete<void>(
          '/wardrobe/item-1',
        ),
      ).called(1);
    },
  );

  test(
    'restoreItem decodes the restored item',
    () async {
      final item = sampleItem();

      when(
        () => dio.post<Map<String, dynamic>>(
          '/wardrobe/item-1/restore',
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(
            path: '/wardrobe/item-1/restore',
          ),
          data: responseFor(item),
          statusCode: 200,
        ),
      );

      final result = await dataSource.restoreItem(
        'item-1',
      );

      expect(result.status, WardrobeItemStatus.active);

      verify(
        () => dio.post<Map<String, dynamic>>(
          '/wardrobe/item-1/restore',
          data: any(named: 'data'),
        ),
      ).called(1);
    },
  );

  test(
    'recordWear sends optional fields and decodes the updated item',
    () async {
      final item = sampleItem().copyWith(
        wearCount: 1,
      );

      final wornAt = DateTime.utc(
        2026,
        9,
        28,
        12,
      );

      when(
        () => dio.post<Map<String, dynamic>>(
          '/wardrobe/item-1/wear',
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(
            path: '/wardrobe/item-1/wear',
          ),
          data: {
            'wear': {
              'id': 'wear-1',
              'wardrobeItemId': 'item-1',
              'wornAt': wornAt.toIso8601String(),
              'occasion': 'CASUAL',
              'notes': 'Campus outfit',
              'createdAt': updatedAt.toIso8601String(),
            },
            'item': responseFor(item),
          },
          statusCode: 201,
        ),
      );

      final result = await dataSource.recordWear(
        itemId: 'item-1',
        wornAt: wornAt,
        occasion: 'CASUAL',
        notes: 'Campus outfit',
      );

      expect(result.item.wearCount, 1);
      expect(result.wear.id, 'wear-1');
      expect(result.wear.wardrobeItemId, 'item-1');

      verify(
        () => dio.post<Map<String, dynamic>>(
          '/wardrobe/item-1/wear',
          data: {
            'wornAt': wornAt.toIso8601String(),
            'occasion': 'CASUAL',
            'notes': 'Campus outfit',
          },
        ),
      ).called(1);
    },
  );

  test(
    'getWearHistory decodes the descending history payload',
    () async {
      final wornAt = DateTime.utc(
        2026,
        9,
        28,
        12,
      );

      when(
        () => dio.get<List<dynamic>>(
          '/wardrobe/item-1/wear-history',
        ),
      ).thenAnswer(
        (_) async => Response<List<dynamic>>(
          requestOptions: RequestOptions(
            path: '/wardrobe/item-1/wear-history',
          ),
          data: [
            {
              'id': 'wear-1',
              'wardrobeItemId': 'item-1',
              'wornAt': wornAt.toIso8601String(),
              'occasion': 'CASUAL',
              'notes': 'Campus outfit',
              'createdAt': updatedAt.toIso8601String(),
            },
          ],
          statusCode: 200,
        ),
      );

      final result = await dataSource.getWearHistory(
        'item-1',
      );

      expect(result, hasLength(1));
      expect(result.single.id, 'wear-1');

      verify(
        () => dio.get<List<dynamic>>(
          '/wardrobe/item-1/wear-history',
        ),
      ).called(1);
    },
  );
}