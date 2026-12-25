import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/core/network/api_exceptions.dart';
import 'package:wardrobe_sense/features/checkout/data/datasources/checkout_remote_data_source.dart';
import 'package:wardrobe_sense/features/payments/data/datasources/payment_remote_data_source.dart';
import 'package:wardrobe_sense/features/payments/data/models/payment_model.dart';
import 'package:wardrobe_sense/features/payments/data/repositories/payment_repository.dart';

class _CapturedRequest {
  _CapturedRequest(this.method, this.path, this.data, this.headers);
  final String method;
  final String path;
  final dynamic data;
  final Map<String, dynamic> headers;
}

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;
  final List<_CapturedRequest> requests = <_CapturedRequest>[];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(
      _CapturedRequest(options.method, options.path, options.data, options.headers),
    );
    return handler(options);
  }
}

Map<String, dynamic> _samplePaymentJson({
  String id = 'pay-1',
  String status = 'PENDING',
  int attempt = 1,
}) {
  return <String, dynamic>{
    'id': id,
    'orderId': 'order-1',
    'orderNumber': 'WS-20261206-TEST',
    'provider': 'MOCK',
    'referenceId': 'WS-PAY-TEST-$attempt',
    'providerSessionId': 'mock_sess_1',
    'providerPaymentRef': null,
    'amount': 250000,
    'currency': 'IDR',
    'status': status,
    'attemptNumber': attempt,
    'hostedUrl': 'https://mock-checkout.wardrobesense.local/sessions/mock_sess_1',
    'channelGroup': 'ALL',
    'paymentMethod': null,
    'expiresAt': '2026-12-07T12:00:00.000Z',
    'paidAt': status == 'PAID' ? '2026-12-06T12:05:00.000Z' : null,
    'failureReason': status == 'FAILED' ? 'Declined' : null,
    'requiresReconciliation': false,
    'createdAt': '2026-12-06T12:00:00.000Z',
    'updatedAt': '2026-12-06T12:00:00.000Z',
  };
}

ResponseBody _jsonResponse(Object body, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

void main() {
  group('DioPaymentRemoteDataSource & DefaultPaymentRepository', () {
    test('calls all 5 backend payment endpoints cleanly without client amount or secrets', () async {
      final adapter = _FakeHttpClientAdapter((options) async {
        if (options.method == 'POST' && options.path == '/orders/order-1/payments') {
          return _jsonResponse(_samplePaymentJson(), statusCode: 201);
        }
        if (options.method == 'GET' && options.path == '/orders/order-1/payments') {
          return _jsonResponse(<dynamic>[_samplePaymentJson()]);
        }
        if (options.method == 'GET' && options.path == '/payments/pay-1') {
          return _jsonResponse(_samplePaymentJson());
        }
        if (options.method == 'POST' && options.path == '/payments/pay-1/retry') {
          return _jsonResponse(_samplePaymentJson(id: 'pay-2', attempt: 2), statusCode: 201);
        }
        if (options.method == 'POST' && options.path == '/payments/pay-1/sync') {
          return _jsonResponse(_samplePaymentJson(status: 'PAID'));
        }
        return _jsonResponse(<String, dynamic>{'message': 'Not found'}, statusCode: 404);
      });

      final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:3000/api/v1'))
        ..httpClientAdapter = adapter;
      final repo = DefaultPaymentRepository(DioPaymentRemoteDataSource(dio));

      final created = await repo.createPaymentForOrder(
        'order-1',
        channelGroup: PaymentChannelGroup.qris,
        idempotencyKey: 'idem-1',
      );
      expect(created.id, 'pay-1');
      expect(adapter.requests.first.data, <String, dynamic>{
        'channelGroup': 'QRIS',
        'idempotencyKey': 'idem-1',
      });
      expect(
        (adapter.requests.first.data as Map<String, dynamic>).containsKey('amount'),
        isFalse,
      );

      final list = await repo.listOrderPayments('order-1');
      expect(list, hasLength(1));

      final fetched = await repo.getPaymentById('pay-1');
      expect(fetched.referenceId, 'WS-PAY-TEST-1');

      final retried = await repo.retryPayment(
        'pay-1',
        channelGroup: PaymentChannelGroup.va,
        idempotencyKey: 'idem-retry',
      );
      expect(retried.id, 'pay-2');
      expect(retried.attemptNumber, 2);

      final synced = await repo.syncPaymentStatus('pay-1');
      expect(synced.status, PaymentStatus.paid);
      expect(adapter.requests.last.data, const <String, dynamic>{});
    });

    test('DioCheckoutRemoteDataSource normalizes Decimal strings & Snapshot keys on createOrder', () async {
      final adapter = _FakeHttpClientAdapter((options) async {
        if (options.method == 'POST' && options.path == '/checkout/orders') {
          return _jsonResponse(<String, dynamic>{
            'id': 'ord-prisma-1',
            'orderNumber': 'WS-20261206-PR01',
            'status': 'PENDING_PAYMENT',
            'currency': 'IDR',
            'subtotal': '529000',
            'shippingFee': '12000',
            'discountAmount': '0',
            'totalAmount': '541000',
            'shippingProvider': 'JNE',
            'shippingService': 'REG',
            'shippingAddressSnapshot': <String, dynamic>{
              'recipientName': 'Alex Morgan',
            },
            'items': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 'oi-1',
                'productId': 'p-1',
                'variantId': 'v-1',
                'productNameSnapshot': 'Beige Relaxed Wide Chinos',
                'productSlugSnapshot': 'beige-relaxed-wide-chinos',
                'variantSkuSnapshot': 'SKU-CHINO-28',
                'variantSizeSnapshot': '28',
                'variantColorSnapshot': 'Warm Beige',
                'unitPrice': '529000',
                'quantity': 1,
                'subtotal': '529000',
                'imageUrlSnapshot': null,
              },
            ],
          }, statusCode: 201);
        }
        if (options.method == 'POST' && options.path == '/orders/ord-prisma-1/cancel') {
          expect(options.data, const <String, dynamic>{});
          return _jsonResponse(<String, dynamic>{
            'id': 'ord-prisma-1',
            'orderNumber': 'WS-20261206-PR01',
            'status': 'CANCELLED',
          });
        }
        return _jsonResponse(<String, dynamic>{'message': 'Not found'}, statusCode: 404);
      });

      final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:3000/api/v1'))
        ..httpClientAdapter = adapter;
      final checkoutRemote = DioCheckoutRemoteDataSource(dio);

      final created = await checkoutRemote.createOrder(
        addressId: 'addr-1',
        courierCode: 'JNE',
        serviceCode: 'REG',
      );
      expect(created.subtotal, 529000);
      expect(created.totalAmountDouble, 541000.0);
      expect(created.items.single.productName, 'Beige Relaxed Wide Chinos');
      expect(created.items.single.size, '28');
      expect(created.shippingAddress?['recipientName'], 'Alex Morgan');

      final cancelled = await checkoutRemote.cancelOrder('ord-prisma-1');
      expect(cancelled.status, 'CANCELLED');
    });

    test('maps HTTP error responses to structured ApiException', () async {
      final adapter = _FakeHttpClientAdapter((options) async {
        return _jsonResponse(
          <String, dynamic>{
            'statusCode': 409,
            'error': 'Conflict',
            'message': 'Order has already been paid.',
          },
          statusCode: 409,
        );
      });

      final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:3000/api/v1'))
        ..httpClientAdapter = adapter;
      final repo = DefaultPaymentRepository(DioPaymentRemoteDataSource(dio));

      await expectLater(
        () => repo.createPaymentForOrder('order-1'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.isConflict, 'isConflict', isTrue)
              .having((e) => e.message, 'message', 'Order has already been paid.'),
        ),
      );
    });
  });
}
