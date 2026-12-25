import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/payment_remote_data_source.dart';
import '../../data/models/payment_model.dart';
import '../../data/repositories/payment_repository.dart';
import '../../data/services/hosted_checkout_launcher.dart';
import 'payment_sync_controller.dart';

final paymentRemoteDataSourceProvider =
    Provider<PaymentRemoteDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return DioPaymentRemoteDataSource(apiClient.dio);
});

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  final remote = ref.watch(paymentRemoteDataSourceProvider);
  return DefaultPaymentRepository(remote);
});

final hostedCheckoutLauncherProvider = Provider<HostedCheckoutLauncher>((ref) {
  return DefaultHostedCheckoutLauncher();
});

final paymentPollingConfigProvider = Provider<PaymentPollingConfig>((ref) {
  return const PaymentPollingConfig();
});

class SelectedPaymentChannelNotifier extends Notifier<PaymentChannelGroup> {
  @override
  PaymentChannelGroup build() {
    ref.watch(authControllerProvider.select((s) => s.userId));
    return PaymentChannelGroup.all;
  }

  @override
  set state(PaymentChannelGroup value) => super.state = value;
}

final selectedPaymentChannelProvider =
    NotifierProvider<SelectedPaymentChannelNotifier, PaymentChannelGroup>(
  SelectedPaymentChannelNotifier.new,
);

final orderPaymentsProvider =
    FutureProvider.autoDispose.family<List<PaymentModel>, String>(
  (ref, orderId) async {
    final repo = ref.watch(paymentRepositoryProvider);
    return repo.listOrderPayments(orderId);
  },
  retry: (_, _) => null,
);

final orderPaymentControllerProvider = NotifierProvider.autoDispose
    .family<OrderPaymentController, OrderPaymentState, String>(
  OrderPaymentController.new,
);
