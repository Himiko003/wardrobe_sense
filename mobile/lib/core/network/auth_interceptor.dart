import 'dart:async';

import 'package:dio/dio.dart';

import '../storage/secure_token_storage.dart';

/// Intercepts outgoing requests to inject the access token and handles
/// 401 responses by attempting a token refresh before retrying.
final class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required this._tokenStorage,
    required Dio dio,
    this._refreshPath = '/auth/refresh',
    required this._onSessionExpired,
  }) : _dio = dio,
       _refreshDio = Dio(
         BaseOptions(
           baseUrl: dio.options.baseUrl,
           connectTimeout: const Duration(seconds: 10),
           receiveTimeout: const Duration(seconds: 15),
           headers: const {
             'Accept': 'application/json',
             'Content-Type': 'application/json',
           },
         ),
       );

  final SecureTokenStorage _tokenStorage;
  final Dio _dio;
  final Dio _refreshDio;
  final String _refreshPath;
  final void Function() _onSessionExpired;

  /// Paths that should NOT have the Authorization header injected.
  static const _publicPaths = <String>[
    '/auth/register',
    '/auth/login',
    '/auth/refresh',
    '/auth/forgot-password',
    '/auth/reset-password',
    '/auth/verify-email',
  ];

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final isPublic = _publicPaths.any((path) => options.path.endsWith(path));

    if (!isPublic) {
      final accessToken = await _tokenStorage.getAccessToken();

      if (accessToken != null) {
        options.headers['Authorization'] = 'Bearer $accessToken';
      }
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    // Don't try to refresh if the failing request was already a refresh/auth endpoint.
    final requestPath = err.requestOptions.path;

    if (requestPath.endsWith('/auth/refresh') ||
        requestPath.endsWith('/auth/login') ||
        requestPath.endsWith('/auth/register') ||
        requestPath.endsWith('/auth/forgot-password') ||
        requestPath.endsWith('/auth/reset-password') ||
        requestPath.endsWith('/auth/verify-email')) {
      return handler.next(err);
    }

    // Attempt token refresh.
    final refreshToken = await _tokenStorage.getRefreshToken();

    if (refreshToken == null) {
      await _tokenStorage.clearSession();
      _onSessionExpired();
      return handler.next(err);
    }

    try {
      final response = await _refreshDio.post<Map<String, dynamic>>(
        _refreshPath,
        data: {'refreshToken': refreshToken},
      );

      final data = response.data;
      if (data == null) {
        throw const FormatException('Empty refresh token response');
      }

      final newAccessToken = data['accessToken'] as String;
      final newRefreshToken = data['refreshToken'] as String;

      await _tokenStorage.storeSession(
        accessToken: newAccessToken,
        refreshToken: newRefreshToken,
        userId: (data['user'] as Map<String, dynamic>)['id'] as String,
      );

      // Retry the original request with the new token.
      final retryOptions = err.requestOptions;
      retryOptions.headers['Authorization'] = 'Bearer $newAccessToken';

      final retryResponse = await _dio.fetch(retryOptions);
      return handler.resolve(retryResponse);
    } on DioException {
      // Refresh failed — session is dead.
      await _tokenStorage.clearSession();
      _onSessionExpired();
      return handler.next(err);
    } catch (_) {
      await _tokenStorage.clearSession();
      _onSessionExpired();
      return handler.next(err);
    }
  }
}
