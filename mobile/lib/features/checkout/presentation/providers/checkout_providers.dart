import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/checkout_remote_data_source.dart';
import '../../data/models/checkout_quote_model.dart';
import '../../data/models/order_model.dart';
import '../../data/models/shipping_quote_model.dart';
import '../../data/models/user_address_model.dart';
import '../../data/repositories/checkout_repository.dart';

final checkoutRemoteDataSourceProvider =
    Provider<CheckoutRemoteDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return DioCheckoutRemoteDataSource(apiClient.dio);
});

final checkoutRepositoryProvider = Provider<CheckoutRepository>((ref) {
  final remote = ref.watch(checkoutRemoteDataSourceProvider);
  return DefaultCheckoutRepository(remote);
});

// Addresses Notifier
class AddressListNotifier extends AsyncNotifier<List<UserAddressModel>> {
  @override
  Future<List<UserAddressModel>> build() async {
    final repo = ref.watch(checkoutRepositoryProvider);
    return repo.getAddresses();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(checkoutRepositoryProvider);
      return repo.getAddresses();
    });
  }

  Future<UserAddressModel> addAddress(Map<String, dynamic> data) async {
    final repo = ref.read(checkoutRepositoryProvider);
    final newAddress = await repo.createAddress(data);
    await refresh();
    return newAddress;
  }

  Future<void> setDefault(String addressId) async {
    final repo = ref.read(checkoutRepositoryProvider);
    await repo.setDefaultAddress(addressId);
    await refresh();
  }

  Future<void> deleteAddress(String addressId) async {
    final repo = ref.read(checkoutRepositoryProvider);
    await repo.deleteAddress(addressId);
    await refresh();
  }
}

final addressesProvider =
    AsyncNotifierProvider<AddressListNotifier, List<UserAddressModel>>(
  AddressListNotifier.new,
);

class SelectedAddressIdNotifier extends Notifier<String?> {
  @override
  String? build() {
    final addressesAsync = ref.watch(addressesProvider);
    return addressesAsync.maybeWhen(
      data: (addresses) {
        if (addresses.isEmpty) return null;
        final defaultAddr = addresses.firstWhere(
          (a) => a.isDefault,
          orElse: () => addresses.first,
        );
        return defaultAddr.id;
      },
      orElse: () => null,
    );
  }

  @override
  set state(String? value) => super.state = value;
}

final selectedAddressIdProvider =
    NotifierProvider<SelectedAddressIdNotifier, String?>(
  SelectedAddressIdNotifier.new,
);

final shippingOptionsProvider =
    FutureProvider.family<List<ShippingQuoteModel>, String>(
        (ref, addressId) async {
  final repo = ref.watch(checkoutRepositoryProvider);
  return repo.getShippingOptions(addressId);
});

class SelectedShippingOptionNotifier extends Notifier<ShippingQuoteModel?> {
  @override
  ShippingQuoteModel? build() => null;

  @override
  set state(ShippingQuoteModel? value) => super.state = value;
}

final selectedShippingOptionProvider =
    NotifierProvider<SelectedShippingOptionNotifier, ShippingQuoteModel?>(
  SelectedShippingOptionNotifier.new,
);

final checkoutQuoteProvider =
    FutureProvider<CheckoutQuoteModel?>((ref) async {
  final addressId = ref.watch(selectedAddressIdProvider);
  final shipping = ref.watch(selectedShippingOptionProvider);

  if (addressId == null || shipping == null) {
    return null;
  }

  final repo = ref.watch(checkoutRepositoryProvider);
  return repo.getQuote(
    addressId: addressId,
    courierCode: shipping.courierCode,
    serviceCode: shipping.serviceCode,
  );
});

final ordersListProvider = FutureProvider<List<OrderModel>>((ref) async {
  final repo = ref.watch(checkoutRepositoryProvider);
  return repo.getOrders();
});

