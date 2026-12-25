import '../datasources/payment_remote_data_source.dart';
import '../models/payment_model.dart';

abstract interface class PaymentRepository {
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

final class DefaultPaymentRepository implements PaymentRepository {
  DefaultPaymentRepository(this._remote);

  final PaymentRemoteDataSource _remote;

  @override
  Future<PaymentModel> createPaymentForOrder(
    String orderId, {
    PaymentChannelGroup? channelGroup,
    String? idempotencyKey,
  }) =>
      _remote.createPaymentForOrder(
        orderId,
        channelGroup: channelGroup,
        idempotencyKey: idempotencyKey,
      );

  @override
  Future<List<PaymentModel>> listOrderPayments(String orderId) =>
      _remote.listOrderPayments(orderId);

  @override
  Future<PaymentModel> getPaymentById(String paymentId) =>
      _remote.getPaymentById(paymentId);

  @override
  Future<PaymentModel> retryPayment(
    String paymentId, {
    PaymentChannelGroup? channelGroup,
    String? idempotencyKey,
  }) =>
      _remote.retryPayment(
        paymentId,
        channelGroup: channelGroup,
        idempotencyKey: idempotencyKey,
      );

  @override
  Future<PaymentModel> syncPaymentStatus(String paymentId) =>
      _remote.syncPaymentStatus(paymentId);
}
