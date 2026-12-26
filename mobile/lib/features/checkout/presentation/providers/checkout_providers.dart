import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../cart/presentation/providers/cart_providers.dart';
import '../../data/datasources/checkout_remote_data_source.dart';
import '../../data/models/checkout_quote_model.dart';
import '../../data/models/order_model.dart';
import '../../data/models/shipping_quote_model.dart';
import '../../data/models/user_address_model.dart';
import '../../data/repositories/checkout_repository.dart';
import '../../data/repositories/region_repository.dart';

final regionRepositoryProvider = Provider<RegionRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return DioRegionRepository(apiClient.dio);
});

final provincesProvider = FutureProvider<List<RegionItem>>((ref) async {
  return ref.watch(regionRepositoryProvider).getProvinces();
});

final regenciesProvider =
    FutureProvider.family<List<RegionItem>, String>((ref, provinceId) async {
  return ref.watch(regionRepositoryProvider).getRegencies(provinceId);
});

final districtsProvider =
    FutureProvider.family<List<RegionItem>, String>((ref, regencyId) async {
  return ref.watch(regionRepositoryProvider).getDistricts(regencyId);
});

final villagesProvider =
    FutureProvider.family<List<RegionItem>, String>((ref, districtId) async {
  return ref.watch(regionRepositoryProvider).getVillages(districtId);
});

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
    final authUserId =
        ref.watch(authControllerProvider.select((s) => s.userId));
    if (authUserId == null) {
      return const [];
    }
    final repo = ref.watch(checkoutRepositoryProvider);
    final addresses = await repo.getAddresses();
    if (!ref.mounted ||
        ref.read(authControllerProvider).userId != authUserId) {
      return const [];
    }
    return addresses;
  }

  Future<void> refresh() async {
    final requestUserId = ref.read(authControllerProvider).userId;
    if (requestUserId == null) {
      if (ref.mounted) {
        state = const AsyncData([]);
      }
      return;
    }
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(checkoutRepositoryProvider);
      final addresses = await repo.getAddresses();
      if (!ref.mounted ||
          ref.read(authControllerProvider).userId != requestUserId) {
        return;
      }
      state = AsyncData(addresses);
    } catch (e, st) {
      if (!ref.mounted ||
          ref.read(authControllerProvider).userId != requestUserId) {
        return;
      }
      state = AsyncError(e, st);
    }
  }

  Future<UserAddressModel> addAddress(Map<String, dynamic> data) async {
    final repo = ref.read(checkoutRepositoryProvider);
    final newAddress = await repo.createAddress(data);
    await refresh();
    return newAddress;
  }

  Future<UserAddressModel> updateAddress(
    String addressId,
    Map<String, dynamic> data,
  ) async {
    final repo = ref.read(checkoutRepositoryProvider);
    final updated = await repo.updateAddress(addressId, data);
    await refresh();
    return updated;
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
  final authUserId =
      ref.watch(authControllerProvider.select((s) => s.userId));
  if (authUserId == null) {
    return const [];
  }
  ref.watch(
    cartNotifierProvider.select(
      (c) =>
          c.value?.items.map((i) => '${i.variantId}:${i.quantity}').join(',') ??
          '',
    ),
  );
  final repo = ref.watch(checkoutRepositoryProvider);
  final options = await repo.getShippingOptions(addressId);
  if (ref.read(authControllerProvider).userId != authUserId) {
    return const [];
  }
  return options;
});

class SelectedShippingOptionNotifier extends Notifier<ShippingQuoteModel?> {
  @override
  ShippingQuoteModel? build() {
    ref.watch(authControllerProvider.select((s) => s.userId));
    ref.watch(selectedAddressIdProvider);
    return null;
  }

  @override
  set state(ShippingQuoteModel? value) => super.state = value;
}

final selectedShippingOptionProvider =
    NotifierProvider<SelectedShippingOptionNotifier, ShippingQuoteModel?>(
  SelectedShippingOptionNotifier.new,
);

class AppliedVoucherCodeNotifier extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(authControllerProvider.select((s) => s.userId));
    return null;
  }

  @override
  set state(String? value) => super.state = value;
}

final appliedVoucherCodeProvider =
    NotifierProvider<AppliedVoucherCodeNotifier, String?>(
  AppliedVoucherCodeNotifier.new,
);

final checkoutQuoteProvider =
    FutureProvider<CheckoutQuoteModel?>((ref) async {
  final authUserId =
      ref.watch(authControllerProvider.select((s) => s.userId));
  final cartSignature = ref.watch(
    cartNotifierProvider.select(
      (c) =>
          c.value?.items.map((i) => '${i.variantId}:${i.quantity}').join(',') ??
          '',
    ),
  );
  final addressId = ref.watch(selectedAddressIdProvider);
  final shipping = ref.watch(selectedShippingOptionProvider);
  final voucherCode = ref.watch(appliedVoucherCodeProvider);

  if (authUserId == null ||
      cartSignature.isEmpty ||
      addressId == null ||
      shipping == null) {
    return null;
  }

  final repo = ref.watch(checkoutRepositoryProvider);
  final quote = await repo.getQuote(
    addressId: addressId,
    courierCode: shipping.courierCode,
    serviceCode: shipping.serviceCode,
    voucherCode: voucherCode,
  );
  if (ref.read(authControllerProvider).userId != authUserId) {
    return null;
  }
  return quote;
});

final ordersListProvider = FutureProvider.autoDispose<List<OrderModel>>(
  (ref) async {
    final authUserId =
        ref.watch(authControllerProvider.select((s) => s.userId));
    if (authUserId == null) {
      return const [];
    }
    final repo = ref.watch(checkoutRepositoryProvider);
    final orders = await repo.getOrders();
    if (ref.read(authControllerProvider).userId != authUserId) {
      return const [];
    }
    return orders;
  },
  retry: (_, _) => null,
);

final orderDetailProvider = FutureProvider.autoDispose.family<OrderModel, String>(
  (ref, orderId) async {
    final authUserId =
        ref.watch(authControllerProvider.select((s) => s.userId));
    if (authUserId == null) {
      throw StateError('Authentication required to view order details.');
    }
    final repo = ref.watch(checkoutRepositoryProvider);
    return repo.getOrderById(orderId);
  },
  retry: (_, _) => null,
);

