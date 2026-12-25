import 'package:dio/dio.dart';

import '../../../../core/network/api_exceptions.dart';
import '../models/payment_model.dart';

abstract interface class PaymentRemoteDataSource {
  Future<PaymentModel> createPaymentForOrder(
    String orderId, {
    PaymentChannelGroup? channelGroup,
    String? idempotencyKey,
  });

  Future<List<PaymentModel>> listOrderPayments(String orderId);

  Future<PaymentModel> getPaymentById(String paymentId);

  Future<PaymentModel> retryPayment(
    String paymentId, {
    PaymentChannelGroup? channelGroup,
    String? idempotencyKey,
  });

  Future<PaymentModel> syncPaymentStatus(String paymentId);
}

final class DioPaymentRemoteDataSource implements PaymentRemoteDataSource {
  DioPaymentRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<PaymentModel> createPaymentForOrder(
    String orderId, {
    PaymentChannelGroup? channelGroup,
    String? idempotencyKey,
  }) async {
    return _guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/orders/$orderId/payments',
        data: <String, dynamic>{
          if (channelGroup != null) 'channelGroup': channelGroup.apiValue,
          if (idempotencyKey != null && idempotencyKey.isNotEmpty)
            'idempotencyKey': idempotencyKey,
        },
      );
      return PaymentModel.fromJson(response.data!);
    });
  }

  @override
  Future<List<PaymentModel>> listOrderPayments(String orderId) async {
    return _guard(() async {
      final response = await _dio.get<List<dynamic>>(
        '/orders/$orderId/payments',
      );
      final list = response.data ?? const <dynamic>[];
      return list
          .map((e) => PaymentModel.fromJson(e as Map<String, dynamic>))
          .toList(growable: false);
    });
  }

  @override
  Future<PaymentModel> getPaymentById(String paymentId) async {
    return _guard(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/payments/$paymentId',
      );
      return PaymentModel.fromJson(response.data!);
    });
  }

  @override
  Future<PaymentModel> retryPayment(
    String paymentId, {
    PaymentChannelGroup? channelGroup,
    String? idempotencyKey,
  }) async {
    return _guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/payments/$paymentId/retry',
        data: <String, dynamic>{
          if (channelGroup != null) 'channelGroup': channelGroup.apiValue,
          if (idempotencyKey != null && idempotencyKey.isNotEmpty)
            'idempotencyKey': idempotencyKey,
        },
      );
      return PaymentModel.fromJson(response.data!);
    });
  }

  @override
  Future<PaymentModel> syncPaymentStatus(String paymentId) async {
    return _guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/payments/$paymentId/sync',
        data: const <String, dynamic>{},
      );
      return PaymentModel.fromJson(response.data!);
    });
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      final response = error.response;
      if (response != null) {
        throw ApiException.fromResponseData(
          response.statusCode ?? 500,
          response.data,
        );
      }
      throw ApiException(
        statusCode: 0,
        message: error.message ?? 'Network request failed. Check your connection.',
        error: error.type.name,
      );
    }
  }
}
