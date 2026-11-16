import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_page_model.dart';
import 'package:wardrobe_sense/features/wardrobe/data/repositories/wardrobe_repository.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/providers/wardrobe_list_controller.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/providers/wardrobe_dependencies.dart';

class MockWardrobeRepository extends Mock
    implements WardrobeRepository {}

void main() {
  const userId = 'user-1';

  late MockWardrobeRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = MockWardrobeRepository();

    container = ProviderContainer(
      overrides: [
        wardrobeRepositoryProvider.overrideWithValue(
          repository,
        ),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  test(
    'initial build loads the first wardrobe page',
    () async {
      when(
        () => repository.getItems(
          userId: userId,
          q: null,
          category: null,
          status: null,
          isFavorite: null,
          page: 1,
          limit: 20,
          sortBy: 'createdAt',
          sortOrder: 'desc',
        ),
      ).thenAnswer(
        (_) async => const WardrobePageModel(
          items: [],
          page: 1,
          limit: 20,
          total: 0,
          totalPages: 0,
        ),
      );

      final result = await container.read(
        wardrobeListControllerProvider(userId).future,
      );

      expect(result.items, isEmpty);
      expect(result.page, 1);
      expect(result.total, 0);

      verify(
        () => repository.getItems(
          userId: userId,
          q: null,
          category: null,
          status: null,
          isFavorite: null,
          page: 1,
          limit: 20,
          sortBy: 'createdAt',
          sortOrder: 'desc',
        ),
      ).called(1);
    },
  );

  test(
    'applyFilters reloads the first page with the requested filters',
    () async {
      when(
        () => repository.getItems(
          userId: userId,
          q: null,
          category: null,
          status: null,
          isFavorite: null,
          page: 1,
          limit: 20,
          sortBy: 'createdAt',
          sortOrder: 'desc',
        ),
      ).thenAnswer(
        (_) async => const WardrobePageModel(
          items: [],
          page: 1,
          limit: 20,
          total: 0,
          totalPages: 0,
        ),
      );

      when(
        () => repository.getItems(
          userId: userId,
          q: 'black',
          category: 'TOPS',
          status: null,
          isFavorite: true,
          page: 1,
          limit: 20,
          sortBy: 'createdAt',
          sortOrder: 'desc',
        ),
      ).thenAnswer(
        (_) async => const WardrobePageModel(
          items: [],
          page: 1,
          limit: 20,
          total: 0,
          totalPages: 0,
        ),
      );

      final notifier = container.read(
        wardrobeListControllerProvider(userId).notifier,
      );

      await container.read(
        wardrobeListControllerProvider(userId).future,
      );

      await notifier.applyFilters(
        q: 'black',
        category: 'TOPS',
        status: null,
        isFavorite: true,
      );

      final result = notifier.state.value;

      expect(result, isNotNull);
      expect(result!.q, 'black');
      expect(result.category, 'TOPS');
      expect(result.isFavorite, isTrue);
      expect(result.page, 1);

      verify(
        () => repository.getItems(
          userId: userId,
          q: 'black',
          category: 'TOPS',
          status: null,
          isFavorite: true,
          page: 1,
          limit: 20,
          sortBy: 'createdAt',
          sortOrder: 'desc',
        ),
      ).called(1);
    },
  );

  test(
    'setSort reloads the first page with the requested sort',
    () async {
      when(
        () => repository.getItems(
          userId: userId,
          q: null,
          category: null,
          status: null,
          isFavorite: null,
          page: 1,
          limit: 20,
          sortBy: 'createdAt',
          sortOrder: 'desc',
        ),
      ).thenAnswer(
        (_) async => const WardrobePageModel(
          items: [],
          page: 1,
          limit: 20,
          total: 0,
          totalPages: 0,
        ),
      );

      when(
        () => repository.getItems(
          userId: userId,
          q: null,
          category: null,
          status: null,
          isFavorite: null,
          page: 1,
          limit: 20,
          sortBy: 'name',
          sortOrder: 'asc',
        ),
      ).thenAnswer(
        (_) async => const WardrobePageModel(
          items: [],
          page: 1,
          limit: 20,
          total: 0,
          totalPages: 0,
        ),
      );

      final notifier = container.read(
        wardrobeListControllerProvider(userId).notifier,
      );

      await container.read(
        wardrobeListControllerProvider(userId).future,
      );

      await notifier.setSort(
        sortBy: 'name',
        sortOrder: 'asc',
      );

      final result = notifier.state.value;

      expect(result, isNotNull);
      expect(result!.sortBy, 'name');
      expect(result.sortOrder, 'asc');
      expect(result.page, 1);
    },
  );

  test(
    'clearFilters removes filters while preserving the current sort',
    () async {
      when(
        () => repository.getItems(
          userId: userId,
          q: null,
          category: null,
          status: null,
          isFavorite: null,
          page: 1,
          limit: 20,
          sortBy: 'createdAt',
          sortOrder: 'desc',
        ),
      ).thenAnswer(
        (_) async => const WardrobePageModel(
          items: [],
          page: 1,
          limit: 20,
          total: 0,
          totalPages: 0,
        ),
      );

      when(
        () => repository.getItems(
          userId: userId,
          q: null,
          category: null,
          status: null,
          isFavorite: null,
          page: 1,
          limit: 20,
          sortBy: 'name',
          sortOrder: 'asc',
        ),
      ).thenAnswer(
        (_) async => const WardrobePageModel(
          items: [],
          page: 1,
          limit: 20,
          total: 0,
          totalPages: 0,
        ),
      );

      final notifier = container.read(
        wardrobeListControllerProvider(userId).notifier,
      );

      await container.read(
        wardrobeListControllerProvider(userId).future,
      );

      await notifier.setSort(
        sortBy: 'name',
        sortOrder: 'asc',
      );

      await notifier.clearFilters();

      final result = notifier.state.value;

      expect(result, isNotNull);
      expect(result!.q, isNull);
      expect(result.category, isNull);
      expect(result.status, isNull);
      expect(result.isFavorite, isNull);
      expect(result.sortBy, 'name');
      expect(result.sortOrder, 'asc');
    },
  );

  test(
    'loadMore requests the next page when more pages exist',
    () async {
      when(
        () => repository.getItems(
          userId: userId,
          q: null,
          category: null,
          status: null,
          isFavorite: null,
          page: 1,
          limit: 20,
          sortBy: 'createdAt',
          sortOrder: 'desc',
        ),
      ).thenAnswer(
        (_) async => const WardrobePageModel(
          items: [],
          page: 1,
          limit: 20,
          total: 40,
          totalPages: 2,
        ),
      );

      when(
        () => repository.getItems(
          userId: userId,
          q: null,
          category: null,
          status: null,
          isFavorite: null,
          page: 2,
          limit: 20,
          sortBy: 'createdAt',
          sortOrder: 'desc',
        ),
      ).thenAnswer(
        (_) async => const WardrobePageModel(
          items: [],
          page: 2,
          limit: 20,
          total: 40,
          totalPages: 2,
        ),
      );

      final notifier = container.read(
        wardrobeListControllerProvider(userId).notifier,
      );

      await container.read(
        wardrobeListControllerProvider(userId).future,
      );

      expect(notifier.state.value!.hasMore, isTrue);

      await notifier.loadMore();

      expect(notifier.state.value!.page, 2);
      expect(notifier.state.value!.hasMore, isFalse);

      verify(
        () => repository.getItems(
          userId: userId,
          q: null,
          category: null,
          status: null,
          isFavorite: null,
          page: 2,
          limit: 20,
          sortBy: 'createdAt',
          sortOrder: 'desc',
        ),
      ).called(1);
    },
  );

  test(
    'refresh reloads page one using the current query state',
    () async {
      when(
        () => repository.getItems(
          userId: userId,
          q: null,
          category: null,
          status: null,
          isFavorite: null,
          page: 1,
          limit: 20,
          sortBy: 'createdAt',
          sortOrder: 'desc',
        ),
      ).thenAnswer(
        (_) async => const WardrobePageModel(
          items: [],
          page: 1,
          limit: 20,
          total: 0,
          totalPages: 0,
        ),
      );

      final notifier = container.read(
        wardrobeListControllerProvider(userId).notifier,
      );

      await container.read(
        wardrobeListControllerProvider(userId).future,
      );

      await notifier.refresh();

      expect(notifier.state.value, isNotNull);

      verify(
        () => repository.getItems(
          userId: userId,
          q: null,
          category: null,
          status: null,
          isFavorite: null,
          page: 1,
          limit: 20,
          sortBy: 'createdAt',
          sortOrder: 'desc',
        ),
      ).called(2);
    },
  );

  test(
    'refresh preserves the previous data when the refresh request fails',
    () async {
      when(
        () => repository.getItems(
          userId: userId,
          q: null,
          category: null,
          status: null,
          isFavorite: null,
          page: 1,
          limit: 20,
          sortBy: 'createdAt',
          sortOrder: 'desc',
        ),
      ).thenAnswer(
        (_) async => const WardrobePageModel(
          items: [],
          page: 1,
          limit: 20,
          total: 0,
          totalPages: 0,
        ),
      );

      final notifier = container.read(
        wardrobeListControllerProvider(userId).notifier,
      );

      await container.read(
        wardrobeListControllerProvider(userId).future,
      );

      reset(repository);

      when(
        () => repository.getItems(
          userId: userId,
          q: null,
          category: null,
          status: null,
          isFavorite: null,
          page: 1,
          limit: 20,
          sortBy: 'createdAt',
          sortOrder: 'desc',
        ),
      ).thenThrow(Exception('network failure'));

      await notifier.refresh();

      final result = notifier.state.value;

      expect(result, isNotNull);
      expect(result!.items, isEmpty);
      expect(result.isRefreshing, isFalse);
      expect(result.operationError, contains('network failure'));
    },
  );
}