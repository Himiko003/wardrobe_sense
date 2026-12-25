import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../design/design.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/feedback/error_state.dart';
import '../../../checkout/data/models/order_model.dart';
import '../../data/models/payment_model.dart';
import '../providers/payment_providers.dart';
import '../providers/payment_sync_controller.dart';
import '../widgets/payment_action_panel.dart';
import '../widgets/payment_dossier_cards.dart';
import '../widgets/payment_status_badge.dart';

class PaymentStatusScreen extends ConsumerStatefulWidget {
  const PaymentStatusScreen({
    super.key,
    required this.orderId,
    this.initialOrder,
    this.initialChannel,
  });

  final String orderId;
  final OrderModel? initialOrder;
  final PaymentChannelGroup? initialChannel;

  @override
  ConsumerState<PaymentStatusScreen> createState() =>
      _PaymentStatusScreenState();
}

class _PaymentStatusScreenState extends ConsumerState<PaymentStatusScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.orderId.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(orderPaymentControllerProvider(widget.orderId).notifier).initialize(
              initialOrder: widget.initialOrder,
              initialChannel: widget.initialChannel,
            );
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
    if (widget.orderId.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.primaryCanvas,
        body: SafeArea(
          child: EmptyState(
            title: 'Order Missing',
            message: 'No order reference was supplied for payment.',
            icon: Icons.receipt_long_outlined,
            actionLabel: 'CONTINUE SHOPPING',
            onAction: () => context.go('/shop'),
          ),
        ),
      );
    }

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
          'PAYMENT & CONFIRMATION',
          style: AppType.label(size: 10.5, color: AppColors.primaryTypographyInk, weight: FontWeight.w700, tracking: 1.8),
        ),
        centerTitle: true,
        actions: [
          if (state.order != null)
            IconButton(
              tooltip: 'Refresh Status',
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
                      Icons.refresh_rounded,
                      color: AppColors.deepLuxuryAccent,
                      size: 20,
                    ),
            ),
        ],
      ),
      body: SafeArea(
        child: _buildBody(context, state, controller, stage),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    OrderPaymentState state,
    OrderPaymentController controller,
    PaymentUiStage stage,
  ) {
    if (stage == PaymentUiStage.loading) {
      return const _PaymentSkeletonView();
    }

    if (stage == PaymentUiStage.error) {
      return ErrorState(
        title: 'Payment Unavailable',
        message: state.loadErrorMessage ?? 'Unable to load payment details.',
        onRetry: () => controller.load(showLoading: true),
      );
    }

    final order = state.order;
    if (order == null) {
      return EmptyState(
        title: 'Order Not Found',
        message: 'We could not locate this order.',
        actionLabel: 'VIEW ORDERS',
        onAction: () => context.go('/orders'),
      );
    }

    return RefreshIndicator(
      color: AppColors.deepLuxuryAccent,
      onRefresh: () => controller.syncNow(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 8),
                PaymentStageHero(
                  stage: stage,
                  orderNumber: order.orderNumber,
                  failureReason: state.payment?.failureReason,
                  paidAt: state.payment?.paidAt ?? order.paidAt,
                  paymentMethod: state.payment?.paymentMethod,
                ),
                const SizedBox(height: 24),

                // Sync / polling / reconciliation notice banner
                PaymentSyncNoticeBanner(
                  state: state,
                  onRetrySync: () => controller.syncNow(),
                ),
                if (state.syncErrorMessage != null ||
                    state.isPolling ||
                    state.pollingExhausted ||
                    stage == PaymentUiStage.reconciliation)
                  const SizedBox(height: 16),

                // Payment & order summary
                PaymentSessionSummaryCard(
                  state: state,
                  onChannelChanged: controller.setChannel,
                ),
                const SizedBox(height: 16),

                // Items snapshot
                OrderItemsSummaryCard(order: order),
                if (order.items.isNotEmpty || order.firstItemName != null)
                  const SizedBox(height: 16),

                // Financial Ledger
                FinancialLedgerCard(order: order),
                const SizedBox(height: 16),

                // Hosted checkout trust note (never collects card credentials)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.sageSurfaceTint.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    border: Border.all(
                      color: AppColors.hairlineDivider,
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.shield_outlined,
                        size: 16,
                        color: AppColors.sageInk,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'All card, QRIS, VA & e-wallet credentials are entered exclusively on Xendit hosted checkout. Wardrobe Sense updates order status from backend verification only.',
                          style: AppType.body(11.5, color: AppColors.secondaryMutedText, height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Action Buttons
                PaymentActionPanel(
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
                  onViewOrderDetails: () =>
                      context.push('/orders/${order.id}'),
                  onContinueShopping: () => context.go('/shop'),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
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

class _PaymentSkeletonView extends StatelessWidget {
  const _PaymentSkeletonView();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: AppColors.sageSurfaceTint,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.deepLuxuryAccent,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'VERIFYING PAYMENT',
            style: AppType.label(size: 10.5, color: AppColors.secondaryMutedText, weight: FontWeight.w700, tracking: 1.5),
          ),
          const SizedBox(height: 14),
          Container(
            width: 210,
            height: 24,
            decoration: BoxDecoration(
              color: AppColors.secondarySurface,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: 260,
            height: 14,
            decoration: BoxDecoration(
              color: AppColors.secondarySurface,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            height: 180,
            decoration: BoxDecoration(
              color: AppColors.secondarySurface,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppColors.hairlineDivider),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.secondarySurface,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppColors.hairlineDivider),
            ),
          ),
        ],
      ),
    );
  }
}
