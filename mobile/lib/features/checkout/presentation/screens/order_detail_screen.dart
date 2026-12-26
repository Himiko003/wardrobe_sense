import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../design/design.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/feedback/error_state.dart';
import '../../../../shared/widgets/feedback/loading_state.dart';
import '../../../cart/presentation/providers/cart_providers.dart';
import '../../data/models/order_model.dart';
import '../../../payments/data/models/payment_model.dart';
import '../../../payments/presentation/providers/payment_providers.dart';
import '../../../payments/presentation/providers/payment_sync_controller.dart';
import '../../../payments/presentation/widgets/payment_action_panel.dart';
import '../../../payments/presentation/widgets/payment_dossier_cards.dart';
import '../../../payments/presentation/widgets/payment_status_badge.dart';

class OrderDetailScreen extends ConsumerStatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends ConsumerState<OrderDetailScreen>
    with WidgetsBindingObserver {
  bool _isReordering = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.orderId.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref
            .read(orderPaymentControllerProvider(widget.orderId).notifier)
            .initialize();
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        mounted &&
        widget.orderId.isNotEmpty) {
      ref
          .read(orderPaymentControllerProvider(widget.orderId).notifier)
          .onAppResumed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(orderPaymentControllerProvider(widget.orderId));
    final controller =
        ref.read(orderPaymentControllerProvider(widget.orderId).notifier);
    final stage = state.stage;

    return Scaffold(
      backgroundColor: AppColors.primaryCanvas,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leadingWidth: 64,
        leading: EditorialBackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/orders');
            }
          },
        ),
        title: Text(
          state.order?.orderNumber ?? 'ORDER DOSSIER',
          style: AppType.label(size: 11, color: AppColors.primaryTypographyInk, weight: FontWeight.w700, tracking: 1.6),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Sync Payment Status',
            onPressed: state.isSyncing ? null : () => controller.syncNow(),
            icon: state.isSyncing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.deepLuxuryAccent,
                    ),
                  )
                : const Icon(
                    Icons.sync_rounded,
                    color: AppColors.deepLuxuryAccent,
                    size: 20,
                  ),
          ),
        ],
      ),
      body: SafeArea(
        child: _buildContent(context, state, controller, stage),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    OrderPaymentState state,
    OrderPaymentController controller,
    PaymentUiStage stage,
  ) {
    if (stage == PaymentUiStage.loading) {
      return const LoadingState(message: 'Loading order details...');
    }

    if (stage == PaymentUiStage.error) {
      return ErrorState(
        title: 'Order Unavailable',
        message: state.loadErrorMessage ?? 'Unable to load order details.',
        onRetry: () => controller.load(showLoading: true),
      );
    }

    final order = state.order;
    if (order == null) {
      return EmptyState(
        title: 'Order Not Found',
        message: 'We could not find this order in your orders.',
        actionLabel: 'BACK TO ORDERS',
        onAction: () => context.go('/orders'),
      );
    }

    final normalizedOrder = order.status.trim().toUpperCase();
    final hasMatchingTimelineBadge =
        (normalizedOrder == 'PAID' && stage == PaymentUiStage.succeeded) ||
        (normalizedOrder == 'CANCELLED' && stage == PaymentUiStage.cancelled) ||
        (normalizedOrder == 'EXPIRED' && stage == PaymentUiStage.expired);
    final showSummaryBadge =
        stage == PaymentUiStage.reconciliation || !hasMatchingTimelineBadge;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 960;

        final summaryWidget = PaymentSessionSummaryCard(
          state: state,
          onChannelChanged: controller.setChannel,
          showStatusBadge: showSummaryBadge,
        );

        final actionPanel = PaymentActionPanel(
          state: state,
          onPayOrContinue: () => _handlePayOrContinue(controller),
          onRetryPayment: () => _handleRetryPayment(controller),
          onCheckStatus: () => controller.syncNow(),
          onCancelOrder: () async {
            final cancelled = await controller.cancelPendingOrder();
            if (cancelled && mounted) {
              ScaffoldMessenger.of(this.context).showSnackBar(
                const SnackBar(
                  content: Text('Order cancelled and stock released.'),
                  backgroundColor: AppColors.deepLuxuryAccent,
                ),
              );
            }
          },
          showViewOrderDetails: false,
          showContinueShopping: true,
          onContinueShopping: () => context.go('/shop'),
        );

        final showBuyAgain =
            order.items.isNotEmpty && normalizedOrder != 'PENDING_PAYMENT';
        final buyAgainButton = AppButton(
          key: const Key('buy_again_btn'),
          label: 'BUY AGAIN',
          icon: Icons.shopping_bag_outlined,
          isLoading: _isReordering,
          onPressed: _isReordering ? null : () => _handleBuyAgain(order),
        );

        final hasSyncNotice = state.syncErrorMessage != null ||
            state.isPolling ||
            state.pollingExhausted ||
            stage == PaymentUiStage.reconciliation;

        if (isDesktop) {
          return RefreshIndicator(
            color: AppColors.deepLuxuryAccent,
            onRefresh: () => controller.syncNow(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(28, 16, 28, 40),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _OrderTimelineCard(orderStatus: order.status),
                            const SizedBox(height: 16),
                            _ShipmentTrackingCard(order: order),
                            const SizedBox(height: 16),
                            PaymentSyncNoticeBanner(
                              state: state,
                              onRetrySync: () => controller.syncNow(),
                            ),
                            if (hasSyncNotice) const SizedBox(height: 16),
                            summaryWidget,
                            if (state.attempts.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              _PaymentAttemptsCard(attempts: state.attempts),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            OrderItemsSummaryCard(order: order, enableReviewActions: true),
                            if (order.items.isNotEmpty ||
                                order.firstItemName != null)
                              const SizedBox(height: 16),
                            ShippingDestinationCard(
                              shippingAddress: order.shippingAddress,
                            ),
                            if (order.shippingAddress != null)
                              const SizedBox(height: 16),
                            FinancialLedgerCard(order: order),
                            const SizedBox(height: 20),
                            if (showBuyAgain) ...[
                              buyAgainButton,
                              const SizedBox(height: 12),
                            ],
                            actionPanel,
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return RefreshIndicator(
          color: AppColors.deepLuxuryAccent,
          onRefresh: () => controller.syncNow(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _OrderTimelineCard(orderStatus: order.status),
                const SizedBox(height: 16),
                _ShipmentTrackingCard(order: order),
                const SizedBox(height: 16),
                PaymentSyncNoticeBanner(
                  state: state,
                  onRetrySync: () => controller.syncNow(),
                ),
                if (hasSyncNotice) const SizedBox(height: 16),
                summaryWidget,
                const SizedBox(height: 16),
                OrderItemsSummaryCard(order: order, enableReviewActions: true),
                if (order.items.isNotEmpty || order.firstItemName != null)
                  const SizedBox(height: 16),
                ShippingDestinationCard(shippingAddress: order.shippingAddress),
                if (order.shippingAddress != null) const SizedBox(height: 16),
                FinancialLedgerCard(order: order),
                const SizedBox(height: 16),
                if (state.attempts.isNotEmpty) ...[
                  _PaymentAttemptsCard(attempts: state.attempts),
                  const SizedBox(height: 20),
                ],
                if (showBuyAgain) ...[
                  buyAgainButton,
                  const SizedBox(height: 12),
                ],
                actionPanel,
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleBuyAgain(OrderModel order) async {
    final reorderable = order.items
        .where((i) => i.productId.isNotEmpty && i.variantId.isNotEmpty)
        .toList(growable: false);
    if (reorderable.isEmpty || _isReordering) return;

    setState(() => _isReordering = true);
    final cartNotifier = ref.read(cartNotifierProvider.notifier);
    var addedCount = 0;
    final skippedNames = <String>[];

    for (final item in reorderable) {
      try {
        await cartNotifier.addItem(
          productId: item.productId,
          variantId: item.variantId,
          quantity: item.quantity > 0 ? item.quantity : 1,
        );
        addedCount += 1;
      } catch (_) {
        skippedNames.add(item.productName);
      }
    }

    if (!mounted) return;
    setState(() => _isReordering = false);

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    if (addedCount == 0) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Could not add items to cart. Products may be out of stock or unavailable.',
          ),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    final summary = skippedNames.isEmpty
        ? 'Added $addedCount ${addedCount == 1 ? 'item' : 'items'} to cart.'
        : 'Added $addedCount to cart (${skippedNames.length} unavailable).';
    messenger.showSnackBar(
      SnackBar(
        content: Text(summary),
        backgroundColor: AppColors.deepLuxuryAccent,
      ),
    );
    context.push('/cart');
  }

  Future<void> _handlePayOrContinue(
    OrderPaymentController controller, {
    bool openMockUrlInBrowser = false,
  }) async {
    final result = await controller.payOrContinue(
      openMockUrlInBrowser: openMockUrlInBrowser,
    );
    if (!mounted) return;
    await PaymentActionPanel.handleLaunchFeedback(
      context,
      result: result,
      onSyncNow: () => controller.syncNow(),
      onOpenRawMockUrl: () => _handlePayOrContinue(
        controller,
        openMockUrlInBrowser: true,
      ),
    );
  }

  Future<void> _handleRetryPayment(
    OrderPaymentController controller, {
    bool openMockUrlInBrowser = false,
  }) async {
    final result = await controller.retryPayment(
      openMockUrlInBrowser: openMockUrlInBrowser,
    );
    if (!mounted) return;
    await PaymentActionPanel.handleLaunchFeedback(
      context,
      result: result,
      onSyncNow: () => controller.syncNow(),
      onOpenRawMockUrl: () => _handleRetryPayment(
        controller,
        openMockUrlInBrowser: true,
      ),
    );
  }
}

class _OrderTimelineCard extends StatelessWidget {
  const _OrderTimelineCard({required this.orderStatus});

  final String orderStatus;

  @override
  Widget build(BuildContext context) {
    final normalized = orderStatus.trim().toUpperCase();
    final isCancelledOrExpired =
        normalized == 'CANCELLED' || normalized == 'EXPIRED';
    final steps = isCancelledOrExpired
        ? const <String>['PLACED', 'CLOSED']
        : const <String>['PAYMENT', 'PAID', 'PACKED', 'SHIPPED', 'DELIVERED'];

    final activeIndex = switch (normalized) {
      'PENDING_PAYMENT' => 0,
      'PAID' => 1,
      'PROCESSING' => 2,
      'SHIPPED' => 3,
      'DELIVERED' => 4,
      'CANCELLED' || 'EXPIRED' => 1,
      _ => 0,
    };

    return DossierCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'FULFILLMENT LIFECYCLE',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.label(size: 9.0, color: AppColors.secondaryMutedText, weight: FontWeight.w700, tracking: 1.2),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: PaymentStatusBadge.fromRawStatus(normalized),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: List<Widget>.generate(steps.length, (i) {
              final reached = i <= activeIndex;
              final dotColor = isCancelledOrExpired && i == 1
                  ? AppColors.secondaryMutedText
                  : (reached
                      ? AppColors.deepLuxuryAccent
                      : AppColors.hairlineStrong);

              return Expanded(
                child: Column(
                  children: [
                    Row(
                      children: [
                        if (i > 0)
                          Expanded(
                            child: Container(
                              height: 1.5,
                              color: i <= activeIndex
                                  ? dotColor
                                  : AppColors.hairlineDivider,
                            ),
                          ),
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: reached
                                ? dotColor
                                : AppColors.primaryCanvas,
                            shape: BoxShape.circle,
                            border: Border.all(color: dotColor, width: 1.5),
                          ),
                        ),
                        if (i < steps.length - 1)
                          Expanded(
                            child: Container(
                              height: 1.5,
                              color: i < activeIndex
                                  ? dotColor
                                  : AppColors.hairlineDivider,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      steps[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.label(size: 8, color: reached
                            ? AppColors.primaryTypographyInk
                            : AppColors.secondaryMutedText, weight: reached ? FontWeight.w700 : FontWeight.w500),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _PaymentAttemptsCard extends StatelessWidget {
  const _PaymentAttemptsCard({required this.attempts});

  final List<PaymentModel> attempts;

  @override
  Widget build(BuildContext context) {
    return DossierCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PAYMENT ATTEMPTS (${attempts.length})',
            style: AppType.label(size: 9.0, color: AppColors.secondaryMutedText, weight: FontWeight.w700, tracking: 1.4),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.hairlineDivider),
          const SizedBox(height: 12),
          ...attempts.map((attempt) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '#${attempt.attemptNumber} • ${attempt.referenceId}',
                          style: AppType.label(size: 11, color: AppColors.primaryTypographyInk, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${attempt.provider.apiValue} • ${PaymentFormatting.formatDateTime(attempt.createdAt)}',
                          style: AppType.body(11.5, color: AppColors.secondaryMutedText),
                        ),
                        if (attempt.failureReason != null &&
                            attempt.failureReason!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            attempt.failureReason!,
                            style: AppType.body(11, color: AppColors.danger),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  PaymentStatusBadge.fromRawStatus(
                    attempt.status.apiValue,
                    requiresReconciliation: attempt.requiresReconciliation,
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ShipmentTrackingCard extends StatelessWidget {
  const _ShipmentTrackingCard({required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final shipment = order.shipment;
    final trackingNumber = shipment?.trackingNumber;
    final events = shipment?.trackingEvents ?? const <Map<String, dynamic>>[];

    return DossierCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'SHIPMENT & TRACKING',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.label(size: 9.0, color: AppColors.secondaryMutedText, weight: FontWeight.w700, tracking: 1.4),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.secondarySurface,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                  border: Border.all(color: AppColors.hairlineDivider),
                ),
                child: Text(
                  (shipment?.isSimulated ?? true)
                      ? 'SIMULATED LOGISTICS'
                      : 'CARRIER TRACKING',
                  style: AppType.label(size: 8.5, color: AppColors.secondaryMutedText, weight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${order.shippingProvider} • ${order.shippingService}'
            '${order.shippingEtd != null ? ' • ETD ${order.shippingEtd}' : ''}'
            '${order.shippingWeightGrams != null ? ' • ${order.shippingWeightGrams}g' : ''}',
            style: AppType.body(13, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
          ),
          if (trackingNumber != null && trackingNumber.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'Resi: ',
                  style: AppType.body(12, color: AppColors.secondaryMutedText),
                ),
                Expanded(
                  child: Text(
                    trackingNumber,
                    style: AppType.label(size: 12, color: AppColors.primaryTypographyInk, weight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 6),
            Text(
              shipment == null
                  ? 'Shipment tracking will appear once the order is processed for dispatch.'
                  : 'Shipment status: ${shipment.status} (awaiting dispatch)',
              style: AppType.body(12, color: AppColors.secondaryMutedText),
            ),
          ],
          if (events.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: AppColors.hairlineDivider),
            const SizedBox(height: 10),
            ...events.reversed.map((event) {
              final title = (event['title'] ?? event['status'] ?? '').toString();
              final desc = (event['description'] ?? '').toString();
              final location = (event['location'] ?? '').toString();
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppType.body(12, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
                    ),
                    if (location.isNotEmpty)
                      Text(
                        location,
                        style: AppType.label(size: 10.5, color: AppColors.secondaryMutedText),
                      ),
                    if (desc.isNotEmpty)
                      Text(
                        desc,
                        style: AppType.body(11.5, color: AppColors.secondaryMutedText),
                      ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
