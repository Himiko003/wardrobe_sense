import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/storage/app_database.dart';
import '../../data/datasources/local_wardrobe_data_source.dart';
import '../../data/datasources/remote_wardrobe_data_source.dart';
import '../../data/repositories/wardrobe_repository.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();

  ref.onDispose(() {
    database.close();
  });

  return database;
});

final localWardrobeDataSourceProvider =
    Provider<LocalWardrobeDataSource>((ref) {
  return DriftLocalWardrobeDataSource(
    ref.watch(appDatabaseProvider),
  );
});

final remoteWardrobeDataSourceProvider =
    Provider<RemoteWardrobeDataSource>((ref) {
  final ApiClient apiClient = ref.watch(apiClientProvider);

  return DioRemoteWardrobeDataSource(
    apiClient.dio,
  );
});

final wardrobeRepositoryProvider =
    Provider<WardrobeRepository>((ref) {
  return DefaultWardrobeRepository(
    remote: ref.watch(
      remoteWardrobeDataSourceProvider,
    ),
    local: ref.watch(
      localWardrobeDataSourceProvider,
    ),
  );
});