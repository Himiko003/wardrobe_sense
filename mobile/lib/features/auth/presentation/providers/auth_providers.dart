import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/storage/secure_token_storage.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/models/user_preferences.dart';
import '../../data/models/user_profile.dart';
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

/// Persisted user profile (including avatar) isolated by authenticated userId.
final userProfileProvider = FutureProvider.autoDispose<UserProfile?>(
  (ref) async {
    final authUserId =
        ref.watch(authControllerProvider.select((s) => s.userId));
    if (authUserId == null) {
      return null;
    }
    final repo = ref.watch(authRepositoryProvider);
    final profile = await repo.getProfile();
    if (ref.read(authControllerProvider).userId != authUserId) {
      return null;
    }
    return profile;
  },
  retry: (_, _) => null,
);

/// Persisted style preferences isolated by authenticated userId.
final userPreferencesProvider =
    FutureProvider.autoDispose<UserPreferences?>(
  (ref) async {
    final authUserId =
        ref.watch(authControllerProvider.select((s) => s.userId));
    if (authUserId == null) {
      return null;
    }
    final repo = ref.watch(authRepositoryProvider);
    final prefs = await repo.getPreferences();
    if (ref.read(authControllerProvider).userId != authUserId) {
      return null;
    }
    return prefs;
  },
  retry: (_, _) => null,
);
