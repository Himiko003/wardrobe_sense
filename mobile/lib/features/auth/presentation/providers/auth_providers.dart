import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/storage/secure_token_storage.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository.dart';
import 'auth_controller.dart';
import 'auth_state.dart';

export 'auth_state.dart';

/// Provides the [SecureTokenStorage] singleton.
final secureTokenStorageProvider = Provider<SecureTokenStorage>((ref) {
  return ref.watch(tokenStorageProvider);
});

/// Provides the remote data source for auth API calls.
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  final ApiClient apiClient = ref.watch(apiClientProvider);
  return DioAuthRemoteDataSource(apiClient.dio);
});

/// Provides the auth repository.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return DefaultAuthRepository(
    remote: ref.watch(authRemoteDataSourceProvider),
    tokenStorage: ref.watch(secureTokenStorageProvider),
  );
});

/// The central auth state provider.
final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
