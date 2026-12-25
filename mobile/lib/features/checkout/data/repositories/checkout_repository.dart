import '../datasources/checkout_remote_data_source.dart';
import '../models/checkout_quote_model.dart';
import '../models/order_model.dart';
import '../models/shipping_quote_model.dart';
import '../models/user_address_model.dart';

abstract interface class CheckoutRepository {
  Future<List<UserAddressModel>> getAddresses();
  Future<UserAddressModel> createAddress(Map<String, dynamic> data);
  Future<UserAddressModel> updateAddress(
    String addressId,
    Map<String, dynamic> data,
  );
  Future<UserAddressModel> setDefaultAddress(String addressId);
  Future<void> deleteAddress(String addressId);

  Future<List<ShippingQuoteModel>> getShippingOptions(String addressId);
  Future<CheckoutQuoteModel> getQuote({
    required String addressId,
    required String courierCode,
    required String serviceCode,
    String? voucherCode,
  });
  Future<OrderModel> createOrder({
    required String addressId,
    required String courierCode,
    required String serviceCode,
    String? quoteId,
    String? notes,
    String? voucherCode,
  });

  Future<List<OrderModel>> getOrders();
  Future<OrderModel> getOrderById(String orderId);
  Future<OrderModel> cancelOrder(String orderId);
}

final class DefaultCheckoutRepository implements CheckoutRepository {
  DefaultCheckoutRepository(this._remote);

  final CheckoutRemoteDataSource _remote;

  @override
  Future<List<UserAddressModel>> getAddresses() => _remote.getAddresses();

  @override
  Future<UserAddressModel> createAddress(Map<String, dynamic> data) =>
      _remote.createAddress(data);

  @override
  Future<UserAddressModel> updateAddress(
    String addressId,
    Map<String, dynamic> data,
  ) =>
      _remote.updateAddress(addressId, data);

  @override
  Future<UserAddressModel> setDefaultAddress(String addressId) =>
      _remote.setDefaultAddress(addressId);

  @override
  Future<void> deleteAddress(String addressId) =>
      _remote.deleteAddress(addressId);

  @override
  Future<List<ShippingQuoteModel>> getShippingOptions(String addressId) =>
      _remote.getShippingOptions(addressId);

  @override
  Future<CheckoutQuoteModel> getQuote({
    required String addressId,
    required String courierCode,
    required String serviceCode,
    String? voucherCode,
  }) =>
      _remote.getQuote(
        addressId: addressId,
        courierCode: courierCode,
        serviceCode: serviceCode,
        voucherCode: voucherCode,
      );

  @override
  Future<OrderModel> createOrder({
    required String addressId,
    required String courierCode,
    required String serviceCode,
    String? quoteId,
    String? notes,
    String? voucherCode,
  }) =>
      _remote.createOrder(
        addressId: addressId,
        courierCode: courierCode,
        serviceCode: serviceCode,
        quoteId: quoteId,
        notes: notes,
        voucherCode: voucherCode,
      );

  @override
  Future<List<OrderModel>> getOrders() => _remote.getOrders();

  @override
  Future<OrderModel> getOrderById(String orderId) =>
      _remote.getOrderById(orderId);

  @override
  Future<OrderModel> cancelOrder(String orderId) =>
      _remote.cancelOrder(orderId);
}

