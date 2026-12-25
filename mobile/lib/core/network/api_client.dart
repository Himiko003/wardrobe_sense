import 'package:dio/dio.dart';

import '../config/app_config.dart';

final class ApiClient {
  ApiClient({
    required AppConfig config,
    List<Interceptor>? interceptors,
  }) : dio = Dio(
          BaseOptions(
            baseUrl: config.effectiveApiBaseUrl,
            connectTimeout: const Duration(seconds: 4),
            receiveTimeout: const Duration(seconds: 30),
            sendTimeout: const Duration(seconds: 30),
            headers: const <String, String>{
              'Accept': 'application/json',
            },
          ),
        ) {
    dio.interceptors.add(_RequestContentTypeInterceptor());
    if (!config.isProduction) {
      AppConfig.runtimeBaseUrlNotifier.addListener(() {
        final updated = AppConfig.runtimeBaseUrlNotifier.value;
        if (updated != null && updated.isNotEmpty) {
          dio.options.baseUrl = updated;
        }
      });
      dio.interceptors.add(_DevHostFailoverInterceptor(dio));
    }
    if (interceptors != null) {
      dio.interceptors.addAll(interceptors);
    }
  }

  final Dio dio;
}

/// Ensures body-less requests (such as `DELETE /cart` or `GET`) do not carry
/// `Content-Type: application/json`, which Fastify rejects with HTTP 400 when
/// the payload is empty, while preserving JSON and multipart content types.
final class _RequestContentTypeInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.data == null) {
      options.headers.removeWhere(
        (key, _) => key.toLowerCase() == Headers.contentTypeHeader,
      );
      options.contentType = null;
    } else if (options.data is! FormData) {
      final hasContentType = options.headers.keys.any(
        (key) => key.toLowerCase() == Headers.contentTypeHeader,
      );
      if (!hasContentType && options.contentType == null) {
        options.contentType = Headers.jsonContentType;
      }
    }
    handler.next(options);
  }
}

/// Automatically re-discovers the active development host in parallel
/// (Wireless LAN UDP broadcast, USB adb reverse 127.0.0.1, Emulator 10.0.2.2)
/// whenever a connection error occurs (e.g., unplugging USB and switching to Wi-Fi).
final class _DevHostFailoverInterceptor extends Interceptor {
  _DevHostFailoverInterceptor(this._dio);

  final Dio _dio;

  static const String _retriedKey = '_dev_host_failover_attempted';

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final isConnectionFailure =
        err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout;

    final alreadyRetried = err.requestOptions.extra[_retriedKey] == true;

    if (!isConnectionFailure || alreadyRetried) {
      return handler.next(err);
    }

    final currentBase = _dio.options.baseUrl;

    // 1. Race all routes (Emulator, USB, Wireless UDP + LAN) in parallel first
    final fastestBase = await AppConfig.discoverBestHost(forceRefresh: true);

    final orderedCandidates = <String>[
      fastestBase,
      ...AppConfig.devFallbackBaseUrls,
    ];
    final seen = <String>{};
    final candidates = orderedCandidates
        .where((url) => seen.add(url) && url != currentBase)
        .toList();

    for (final candidateBase in candidates) {
      final probeDio = Dio(
        BaseOptions(
          baseUrl: candidateBase,
          connectTimeout: const Duration(milliseconds: 1800),
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 30),
          headers: err.requestOptions.headers,
        ),
      );

      try {
        final opts = err.requestOptions;
        final response = await probeDio.request<dynamic>(
          opts.path,
          data: opts.data,
          queryParameters: opts.queryParameters,
          options: Options(
            method: opts.method,
            headers: opts.headers,
            contentType: opts.contentType,
            responseType: opts.responseType,
            extra: <String, dynamic>{
              ...opts.extra,
              _retriedKey: true,
            },
          ),
        );

        // Lock onto the reachable host for all future requests and images
        _dio.options.baseUrl = candidateBase;
        AppConfig.setRuntimeBaseUrl(candidateBase);
        return handler.resolve(response);
      } on DioException catch (probeErr) {
        // If we got an HTTP response from the server (e.g. 400/401/404),
        // the host IS reachable! Lock onto it and forward that response/error.
        if (probeErr.response != null) {
          _dio.options.baseUrl = candidateBase;
          AppConfig.setRuntimeBaseUrl(candidateBase);
          return handler.next(probeErr);
        }
      } catch (_) {
        // Try next candidate
      } finally {
        probeDio.close();
      }
    }

    return handler.next(err);
  }
}
