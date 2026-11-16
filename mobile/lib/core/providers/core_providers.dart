import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/providers/auth_providers.dart';
import '../config/app_config.dart';
import '../network/api_client.dart';
import '../network/auth_interceptor.dart';
import '../storage/secure_token_storage.dart';

final appConfigProvider = Provider<AppConfig>((ref) {
  return AppConfig.current;
});

final tokenStorageProvider = Provider<SecureTokenStorage>((ref) {
  return SecureTokenStorage();
});

final apiClientProvider = Provider<ApiClient>((ref) {
  final config = ref.watch(appConfigProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);

  final client = ApiClient(config: config);

  final authInterceptor = AuthInterceptor(
    tokenStorage: tokenStorage,
    dio: client.dio,
    onSessionExpired: () {
      ref.read(authControllerProvider.notifier).onSessionExpired();
    },
  );

  client.dio.interceptors.add(authInterceptor);

  return client;
});

final dioProvider = Provider((ref) {
  return ref.watch(apiClientProvider).dio;
});
