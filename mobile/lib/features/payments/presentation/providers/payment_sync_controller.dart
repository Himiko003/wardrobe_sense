import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../../checkout/data/models/order_model.dart';
import '../../../checkout/data/repositories/checkout_repository.dart';
import '../../../checkout/presentation/providers/checkout_providers.dart';
import '../../data/models/payment_model.dart';
import '../../data/repositories/payment_repository.dart';
import '../../data/services/hosted_checkout_launcher.dart';
import 'payment_providers.dart';

enum PaymentUiStage {
  loading,
  error,
  awaitingInitiation,
  pending,
  processing,
  succeeded,
  failed,
  expired,
  cancelled,
  reconciliation,
}

@immutable
class PaymentPollingConfig {
  const PaymentPollingConfig({
    this.backoffDelays = const <Duration>[
      Duration(seconds: 2),
      Duration(seconds: 3),
      Duration(seconds: 5),
      Duration(seconds: 8),
      Duration(seconds: 13),
      Duration(seconds: 15),
      Duration(seconds: 15),
      Duration(seconds: 15),
    ],
  });

  final List<Duration> backoffDelays;

  int get maxPolls => backoffDelays.length;

  Duration delayForPoll(int zeroBasedIndex) {
    if (backoffDelays.isEmpty) return const Duration(seconds: 5);
    if (zeroBasedIndex < backoffDelays.length) {
      return backoffDelays[zeroBasedIndex];
    }
    return backoffDelays.last;
  }
}

@immutable
class OrderPaymentState {
  const OrderPaymentState({
    required this.orderId,
    this.order,
    this.payment,
    this.attempts = const <PaymentModel>[],
    this.selectedChannel = PaymentChannelGroup.all,
    this.isLoading = true,
    this.isSubmitting = false,
    this.isSyncing = false,
    this.isCancelling = false,
    this.isPolling = false,
    this.pollAttempts = 0,
    this.pollingExhausted = false,
    this.awaitingCheckoutReturn = false,
    this.lastLaunchResult,
    this.loadErrorMessage,
    this.actionErrorMessage,
    this.syncErrorMessage,
    this.lastSyncedAt,
  });

  final String orderId;
  final OrderModel? order;
  final PaymentModel? payment;
  final List<PaymentModel> attempts;
  final PaymentChannelGroup selectedChannel;
  final bool isLoading;
  final bool isSubmitting;
  final bool isSyncing;
  final bool isCancelling;
  final bool isPolling;
  final int pollAttempts;
  final bool pollingExhausted;
  final bool awaitingCheckoutReturn;
  final HostedCheckoutLaunchResult? lastLaunchResult;
  final String? loadErrorMessage;
  final String? actionErrorMessage;
  final String? syncErrorMessage;
  final DateTime? lastSyncedAt;

  static const Object _unset = Object();

  PaymentUiStage stageAt(DateTime now) {
    if (isLoading && order == null) return PaymentUiStage.loading;
    if (loadErrorMessage != null && order == null) return PaymentUiStage.error;

    final currentOrder = order;
    final currentPayment = payment;
    final normalizedOrderStatus = currentOrder?.status.trim().toUpperCase() ?? '';

    if (currentPayment != null && currentPayment.requiresReconciliation) {
      return PaymentUiStage.reconciliation;
    }

    if (currentPayment != null && currentPayment.status == PaymentStatus.unknown) {
      return PaymentUiStage.reconciliation;
    }

    if (currentPayment != null) {
      switch (currentPayment.status) {
        case PaymentStatus.paid:
          return PaymentUiStage.succeeded;
        case PaymentStatus.failed:
          return PaymentUiStage.failed;
        case PaymentStatus.expired:
          return PaymentUiStage.expired;
        case PaymentStatus.cancelled:
          return PaymentUiStage.cancelled;
        case PaymentStatus.processing:
          if (normalizedOrderStatus == 'CANCELLED') {
            return PaymentUiStage.cancelled;
          }
          if (currentPayment.isExpiredAt(now)) {
            return PaymentUiStage.expired;
          }
          return PaymentUiStage.processing;
        case PaymentStatus.pending:
          if (normalizedOrderStatus == 'CANCELLED') {
            return PaymentUiStage.cancelled;
          }
          if (currentPayment.isExpiredAt(now)) {
            return PaymentUiStage.expired;
          }
          return PaymentUiStage.pending;
        case PaymentStatus.unknown:
          return PaymentUiStage.reconciliation;
      }
    }

    if (normalizedOrderStatus == 'PAID' ||
        normalizedOrderStatus == 'PROCESSING' ||
        normalizedOrderStatus == 'SHIPPED' ||
        normalizedOrderStatus == 'DELIVERED') {
      return PaymentUiStage.succeeded;
    }
    if (normalizedOrderStatus == 'CANCELLED') {
      return PaymentUiStage.cancelled;
    }
    if (normalizedOrderStatus == 'EXPIRED') {
      return PaymentUiStage.expired;
    }
    if (currentOrder?.paymentExpiresAt != null &&
        now.isAfter(currentOrder!.paymentExpiresAt!)) {
      return PaymentUiStage.expired;
    }

    return PaymentUiStage.awaitingInitiation;
  }

  PaymentUiStage get stage => stageAt(DateTime.now().toUtc());

  bool get isOrderPayable =>
      (order?.status.trim().toUpperCase() ?? 'PENDING_PAYMENT') ==
      'PENDING_PAYMENT';

  bool canPayOrContinueAt(DateTime now) {
    final currentOrder = order;
    if (currentOrder == null || !isOrderPayable) return false;
    final currentStage = stageAt(now);
    return currentStage == PaymentUiStage.awaitingInitiation ||
        currentStage == PaymentUiStage.pending ||
        currentStage == PaymentUiStage.processing;
  }

  bool get canRetryPayment {
    final currentOrder = order;
    final currentPayment = payment;
    if (currentOrder == null || currentPayment == null) return false;
    return currentPayment.isRetryEligibleForOrder(currentOrder.status);
  }

  bool get canCheckStatus {
    final currentPayment = payment;
    if (currentPayment == null) return false;
    return currentPayment.status.isActive ||
        currentPayment.requiresReconciliation;
  }

  bool get canCancelOrder => isOrderPayable;

  DateTime? get effectiveExpiresAt =>
      payment?.expiresAt ?? order?.paymentExpiresAt;

  OrderPaymentState copyWith({
    OrderModel? order,
    Object? payment = _unset,
    List<PaymentModel>? attempts,
    PaymentChannelGroup? selectedChannel,
    bool? isLoading,
    bool? isSubmitting,
    bool? isSyncing,
    bool? isCancelling,
    bool? isPolling,
    int? pollAttempts,
    bool? pollingExhausted,
    bool? awaitingCheckoutReturn,
    Object? lastLaunchResult = _unset,
    Object? loadErrorMessage = _unset,
    Object? actionErrorMessage = _unset,
    Object? syncErrorMessage = _unset,
    Object? lastSyncedAt = _unset,
  }) {
    return OrderPaymentState(
      orderId: orderId,
      order: order ?? this.order,
      payment: identical(payment, _unset) ? this.payment : payment as PaymentModel?,
      attempts: attempts ?? this.attempts,
      selectedChannel: selectedChannel ?? this.selectedChannel,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isSyncing: isSyncing ?? this.isSyncing,
      isCancelling: isCancelling ?? this.isCancelling,
      isPolling: isPolling ?? this.isPolling,
      pollAttempts: pollAttempts ?? this.pollAttempts,
      pollingExhausted: pollingExhausted ?? this.pollingExhausted,
      awaitingCheckoutReturn:
          awaitingCheckoutReturn ?? this.awaitingCheckoutReturn,
      lastLaunchResult: identical(lastLaunchResult, _unset)
          ? this.lastLaunchResult
          : lastLaunchResult as HostedCheckoutLaunchResult?,
      loadErrorMessage: identical(loadErrorMessage, _unset)
          ? this.loadErrorMessage
          : loadErrorMessage as String?,
      actionErrorMessage: identical(actionErrorMessage, _unset)
          ? this.actionErrorMessage
          : actionErrorMessage as String?,
      syncErrorMessage: identical(syncErrorMessage, _unset)
          ? this.syncErrorMessage
          : syncErrorMessage as String?,
      lastSyncedAt: identical(lastSyncedAt, _unset)
          ? this.lastSyncedAt
          : lastSyncedAt as DateTime?,
    );
  }
}

final class OrderPaymentController extends Notifier<OrderPaymentState> {
  OrderPaymentController(this.orderId);

  final String orderId;
  static const Uuid _uuid = Uuid();

  Timer? _pollTimer;
  Future<void>? _inFlightSync;
  Future<HostedCheckoutLaunchResult?>? _inFlightAction;
  String? _pendingIdempotencyKey;
  bool _isDisposed = false;
  bool _hasStartedInitialLoad = false;

  CheckoutRepository get _checkoutRepo => ref.read(checkoutRepositoryProvider);
  PaymentRepository get _paymentRepo => ref.read(paymentRepositoryProvider);
  HostedCheckoutLauncher get _launcher =>
      ref.read(hostedCheckoutLauncherProvider);
  PaymentPollingConfig get _pollingConfig =>
      ref.read(paymentPollingConfigProvider);

  @override
  OrderPaymentState build() {
    _isDisposed = false;
    ref.onDispose(() {
      _isDisposed = true;
      stopPolling();
    });
    final defaultChannel = ref.read(selectedPaymentChannelProvider);
    return OrderPaymentState(
      orderId: orderId,
      selectedChannel: defaultChannel,
    );
  }

  void setChannel(PaymentChannelGroup channel) {
    if (_isDisposed) return;
    _pendingIdempotencyKey = null;
    state = state.copyWith(selectedChannel: channel, actionErrorMessage: null);
  }

  Future<void> initialize({
    OrderModel? initialOrder,
    PaymentChannelGroup? initialChannel,
    bool forceRefresh = false,
  }) async {
    if (_isDisposed) return;
    if (!forceRefresh && _hasStartedInitialLoad) return;
    _hasStartedInitialLoad = true;

    if (initialOrder != null || initialChannel != null) {
      state = state.copyWith(
        order: initialOrder ?? state.order,
        selectedChannel: initialChannel ?? state.selectedChannel,
        isLoading: initialOrder == null,
        loadErrorMessage: null,
      );
    }

    await load(showLoading: state.order == null || forceRefresh);
  }

  Future<void> load({bool showLoading = true}) async {
    if (_isDisposed) return;
    if (showLoading) {
      state = state.copyWith(isLoading: true, loadErrorMessage: null);
    }

    try {
      final results = await Future.wait<dynamic>(<Future<dynamic>>[
        _checkoutRepo.getOrderById(orderId),
        _paymentRepo.listOrderPayments(orderId),
      ]);
      if (_isDisposed) return;

      final fetchedOrder = results[0] as OrderModel;
      final fetchedPayments = results[1] as List<PaymentModel>;
      final latestPayment =
          fetchedPayments.isNotEmpty ? fetchedPayments.first : null;

      state = state.copyWith(
        order: fetchedOrder,
        payment: latestPayment,
        attempts: fetchedPayments,
        isLoading: false,
        loadErrorMessage: null,
        syncErrorMessage: null,
      );

      if (_shouldAutoPoll(state)) {
        startPolling();
      } else {
        stopPolling();
      }
    } catch (error) {
      if (_isDisposed) return;
      state = state.copyWith(
        isLoading: false,
        loadErrorMessage: _readableError(error),
      );
    }
  }

  Future<HostedCheckoutLaunchResult?> payOrContinue({
    bool openMockUrlInBrowser = false,
  }) {
    if (_inFlightAction != null) {
      return _inFlightAction!;
    }
    final future = _runPayOrContinue(
      openMockUrlInBrowser: openMockUrlInBrowser,
    );
    _inFlightAction = future;
    future.whenComplete(() {
      if (identical(_inFlightAction, future)) {
        _inFlightAction = null;
      }
    });
    return future;
  }

  Future<HostedCheckoutLaunchResult?> _runPayOrContinue({
    required bool openMockUrlInBrowser,
  }) async {
    if (_isDisposed) return null;
    if (!state.canPayOrContinueAt(DateTime.now().toUtc())) {
      state = state.copyWith(
        actionErrorMessage: 'This order is no longer eligible for payment.',
      );
      return null;
    }

    state = state.copyWith(
      isSubmitting: true,
      actionErrorMessage: null,
      syncErrorMessage: null,
    );

    try {
      final existing = state.payment;
      final PaymentModel session;
      if (existing != null &&
          existing.canContinueAt(DateTime.now().toUtc())) {
        session = existing;
      } else {
        _pendingIdempotencyKey ??= 'ws-pay-$orderId-${_uuid.v4()}';
        session = await _paymentRepo.createPaymentForOrder(
          orderId,
          channelGroup: state.selectedChannel,
          idempotencyKey: _pendingIdempotencyKey,
        );
        _pendingIdempotencyKey = null;
      }

      if (_isDisposed) return null;
      final updatedAttempts = _mergeAttempt(state.attempts, session);
      state = state.copyWith(
        payment: session,
        attempts: updatedAttempts,
      );

      final launchResult = await _launchForSession(
        session,
        openMockUrlInBrowser: openMockUrlInBrowser,
      );
      if (_isDisposed) return launchResult;

      state = state.copyWith(
        isSubmitting: false,
        lastLaunchResult: launchResult,
        awaitingCheckoutReturn:
            launchResult.outcome == HostedCheckoutLaunchOutcome.launched,
        actionErrorMessage:
            launchResult.outcome == HostedCheckoutLaunchOutcome.failed ||
                    launchResult.outcome ==
                        HostedCheckoutLaunchOutcome.invalidUrl
                ? launchResult.message
                : null,
      );

      if (_shouldAutoPoll(state)) {
        startPolling();
      }
      _invalidateOrderSummaries();
      return launchResult;
    } catch (error) {
      if (_isDisposed) return null;
      state = state.copyWith(
        isSubmitting: false,
        actionErrorMessage: _readableError(error),
      );
      return null;
    }
  }

  Future<HostedCheckoutLaunchResult?> retryPayment({
    bool openMockUrlInBrowser = false,
  }) {
    if (_inFlightAction != null) {
      return _inFlightAction!;
    }
    final future = _runRetryPayment(
      openMockUrlInBrowser: openMockUrlInBrowser,
    );
    _inFlightAction = future;
    future.whenComplete(() {
      if (identical(_inFlightAction, future)) {
        _inFlightAction = null;
      }
    });
    return future;
  }

  Future<HostedCheckoutLaunchResult?> _runRetryPayment({
    required bool openMockUrlInBrowser,
  }) async {
    if (_isDisposed) return null;
    final currentPayment = state.payment;
    if (!state.canRetryPayment || currentPayment == null) {
      state = state.copyWith(
        actionErrorMessage: 'Retry is not allowed for the current payment state.',
      );
      return null;
    }

    state = state.copyWith(
      isSubmitting: true,
      actionErrorMessage: null,
      syncErrorMessage: null,
    );

    try {
      _pendingIdempotencyKey ??= 'ws-retry-${currentPayment.id}-${_uuid.v4()}';
      final retried = await _paymentRepo.retryPayment(
        currentPayment.id,
        channelGroup: state.selectedChannel,
        idempotencyKey: _pendingIdempotencyKey,
      );
      _pendingIdempotencyKey = null;

      if (_isDisposed) return null;

      state = state.copyWith(
        payment: retried,
        attempts: _mergeAttempt(state.attempts, retried),
        pollingExhausted: false,
        pollAttempts: 0,
      );

      final launchResult = await _launchForSession(
        retried,
        openMockUrlInBrowser: openMockUrlInBrowser,
      );
      if (_isDisposed) return launchResult;

      state = state.copyWith(
        isSubmitting: false,
        lastLaunchResult: launchResult,
        awaitingCheckoutReturn:
            launchResult.outcome == HostedCheckoutLaunchOutcome.launched,
        actionErrorMessage:
            launchResult.outcome == HostedCheckoutLaunchOutcome.failed ||
                    launchResult.outcome ==
                        HostedCheckoutLaunchOutcome.invalidUrl
                ? launchResult.message
                : null,
      );

      if (_shouldAutoPoll(state)) {
        startPolling();
      }
      _invalidateOrderSummaries();
      return launchResult;
    } catch (error) {
      if (_isDisposed) return null;
      state = state.copyWith(
        isSubmitting: false,
        actionErrorMessage: _readableError(error),
      );
      return null;
    }
  }

  Future<void> onAppResumed() async {
    if (_isDisposed) return;
    final activePayment = state.payment;
    final shouldSync = state.awaitingCheckoutReturn ||
        (activePayment != null && activePayment.status.isActive);
    if (!shouldSync) return;

    state = state.copyWith(awaitingCheckoutReturn: false);
    await syncNow(fromLifecycleResume: true);
  }

  Future<void> syncNow({bool fromLifecycleResume = false}) {
    if (_inFlightSync != null) {
      return _inFlightSync!;
    }
    final future = _runSync(fromLifecycleResume: fromLifecycleResume);
    _inFlightSync = future;
    future.whenComplete(() {
      if (identical(_inFlightSync, future)) {
        _inFlightSync = null;
      }
    });
    return future;
  }

  Future<void> _runSync({required bool fromLifecycleResume}) async {
    if (_isDisposed) return;
    state = state.copyWith(
      isSyncing: true,
      syncErrorMessage: null,
    );

    try {
      final currentPayment = state.payment;
      PaymentModel? syncedPayment = currentPayment;
      if (currentPayment != null) {
        syncedPayment = await _paymentRepo.syncPaymentStatus(currentPayment.id);
      }

      final results = await Future.wait<dynamic>(<Future<dynamic>>[
        _checkoutRepo.getOrderById(orderId),
        _paymentRepo.listOrderPayments(orderId),
      ]);
      if (_isDisposed) return;

      final refreshedOrder = results[0] as OrderModel;
      final refreshedAttempts = results[1] as List<PaymentModel>;
      final latestPayment =
          refreshedAttempts.isNotEmpty ? refreshedAttempts.first : syncedPayment;

      state = state.copyWith(
        order: refreshedOrder,
        payment: latestPayment,
        attempts: refreshedAttempts,
        isSyncing: false,
        syncErrorMessage: null,
        lastSyncedAt: DateTime.now(),
        awaitingCheckoutReturn: false,
      );

      if (!_shouldAutoPoll(state)) {
        stopPolling();
        _invalidateOrderSummaries();
      } else if (fromLifecycleResume && !state.isPolling && !state.pollingExhausted) {
        startPolling();
      }
    } catch (error) {
      if (_isDisposed) return;
      state = state.copyWith(
        isSyncing: false,
        syncErrorMessage: _readableError(error),
        awaitingCheckoutReturn: false,
      );
    }
  }

  Future<bool> cancelPendingOrder() async {
    if (_isDisposed || !state.canCancelOrder || state.isCancelling) {
      return false;
    }

    stopPolling();
    state = state.copyWith(isCancelling: true, actionErrorMessage: null);

    try {
      await _checkoutRepo.cancelOrder(orderId);
      if (_isDisposed) return true;
      await load(showLoading: false);
      if (_isDisposed) return true;
      state = state.copyWith(isCancelling: false);
      _invalidateOrderSummaries();
      return true;
    } catch (error) {
      if (_isDisposed) return false;
      state = state.copyWith(
        isCancelling: false,
        actionErrorMessage: _readableError(error),
      );
      return false;
    }
  }

  void startPolling() {
    if (_isDisposed) return;
    if (!_shouldAutoPoll(state)) {
      stopPolling();
      return;
    }
    if (_pollTimer != null) return;

    state = state.copyWith(
      isPolling: true,
      pollingExhausted: false,
      pollAttempts: 0,
    );
    _scheduleNextPoll(0);
  }

  void stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
    if (!_isDisposed && state.isPolling) {
      state = state.copyWith(isPolling: false);
    }
  }

  void _scheduleNextPoll(int index) {
    if (_isDisposed || !_shouldAutoPoll(state)) {
      stopPolling();
      return;
    }
    if (index >= _pollingConfig.maxPolls) {
      _pollTimer?.cancel();
      _pollTimer = null;
      state = state.copyWith(
        isPolling: false,
        pollingExhausted: true,
      );
      return;
    }

    final delay = _pollingConfig.delayForPoll(index);
    _pollTimer?.cancel();
    _pollTimer = Timer(delay, () async {
      _pollTimer = null;
      if (_isDisposed || !_shouldAutoPoll(state)) {
        stopPolling();
        return;
      }

      state = state.copyWith(pollAttempts: index + 1);
      await syncNow();
      if (_isDisposed || !_shouldAutoPoll(state)) {
        stopPolling();
        return;
      }
      _scheduleNextPoll(index + 1);
    });
  }

  bool _shouldAutoPoll(OrderPaymentState current) {
    final active = current.payment;
    if (active == null) return false;
    if (active.requiresReconciliation) return false;
    if (!active.status.isActive) return false;
    if (!current.isOrderPayable) return false;
    if (active.isExpiredAt(DateTime.now().toUtc())) return false;
    return true;
  }

  Future<HostedCheckoutLaunchResult> _launchForSession(
    PaymentModel session, {
    required bool openMockUrlInBrowser,
  }) async {
    final hostedUrl = session.hostedUrl;
    if (hostedUrl == null || hostedUrl.trim().isEmpty) {
      return const HostedCheckoutLaunchResult(
        outcome: HostedCheckoutLaunchOutcome.failed,
        message: 'Backend did not return a hosted checkout URL.',
      );
    }
    return _launcher.launch(
      hostedUrl,
      openMockUrlInBrowser: openMockUrlInBrowser,
    );
  }

  List<PaymentModel> _mergeAttempt(
    List<PaymentModel> existing,
    PaymentModel latest,
  ) {
    final filtered = existing.where((item) => item.id != latest.id);
    final merged = <PaymentModel>[latest, ...filtered];
    merged.sort((a, b) => b.attemptNumber.compareTo(a.attemptNumber));
    return merged;
  }

  void _invalidateOrderSummaries() {
    ref.invalidate(ordersListProvider);
    ref.invalidate(orderDetailProvider(orderId));
    ref.invalidate(orderPaymentsProvider(orderId));
  }

  String _readableError(Object error) {
    if (error is ApiException) return error.message;
    return error.toString();
  }
}
