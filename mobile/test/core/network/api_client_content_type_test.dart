import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/core/config/app_config.dart';
import 'package:wardrobe_sense/core/network/api_client.dart';

class _CapturingAdapter implements HttpClientAdapter {
  RequestOptions? lastOptions;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastOptions = options;
    return ResponseBody.fromString('{"ok":true}', 200, headers: {
      Headers.contentTypeHeader: ['application/json'],
    });
  }
}

void main() {
  group('ApiClient Content-Type handling', () {
    late ApiClient client;
    late _CapturingAdapter adapter;

    setUp(() {
      adapter = _CapturingAdapter();
      client = ApiClient(config: AppConfig.current);
      client.dio.httpClientAdapter = adapter;
    });

    test('DELETE without body omits Content-Type while keeping Accept and Authorization', () async {
      await client.dio.delete<dynamic>(
        '/cart',
        options: Options(headers: {'Authorization': 'Bearer test-token'}),
      );

      final opts = adapter.lastOptions!;
      final hasContentType = opts.headers.keys.any(
        (k) => k.toLowerCase() == Headers.contentTypeHeader,
      );
      expect(hasContentType, isFalse);
      expect(opts.contentType, isNull);
      expect(opts.headers['Accept'], 'application/json');
      expect(opts.headers['Authorization'], 'Bearer test-token');
    });

    test('GET without body omits Content-Type', () async {
      await client.dio.get<dynamic>('/cart');

      final opts = adapter.lastOptions!;
      final hasContentType = opts.headers.keys.any(
        (k) => k.toLowerCase() == Headers.contentTypeHeader,
      );
      expect(hasContentType, isFalse);
      expect(opts.contentType, isNull);
    });

    test('POST with JSON body sets application/json Content-Type', () async {
      await client.dio.post<dynamic>(
        '/cart/items',
        data: {'productId': 'p-1', 'variantId': 'v-1', 'quantity': 1},
      );

      final opts = adapter.lastOptions!;
      expect(opts.contentType, Headers.jsonContentType);
    });

    test('POST with FormData preserves multipart content type without forcing JSON', () async {
      final formData = FormData.fromMap({'note': 'test'});
      await client.dio.post<dynamic>('/wardrobe/analyze', data: formData);

      final opts = adapter.lastOptions!;
      expect(opts.contentType, isNot(Headers.jsonContentType));
      expect(opts.contentType, startsWith('multipart/form-data'));
    });

    test('DELETE with explicit JSON body keeps application/json Content-Type', () async {
      await client.dio.delete<dynamic>('/items', data: const <String, dynamic>{});

      final opts = adapter.lastOptions!;
      expect(opts.contentType, Headers.jsonContentType);
    });
  });
}
