import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../design/design.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/feedback/error_state.dart';
import '../../../payments/presentation/widgets/payment_status_badge.dart';
import '../../data/models/order_model.dart';
import '../providers/checkout_providers.dart';

enum OrderStatusFilter {
  all('All'),
  unpaid('Unpaid'),
  processing('Paid & Packing'),
  shipped('Shipped'),
  closed('Completed & Closed');

  const OrderStatusFilter(this.label);
  final String label;

  bool matches(String rawStatus) {
    final normalized = rawStatus.trim().toUpperCase();
    return switch (this) {
      OrderStatusFilter.all => true,
      OrderStatusFilter.unpaid => normalized == 'PENDING_PAYMENT',
      OrderStatusFilter.processing =>
        normalized == 'PAID' || normalized == 'PROCESSING',
      OrderStatusFilter.shipped => normalized == 'SHIPPED',
      OrderStatusFilter.closed =>
        normalized == 'DELIVERED' ||
            normalized == 'CANCELLED' ||
            normalized == 'EXPIRED',
    };
  }
}

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  OrderStatusFilter _selectedFilter = OrderStatusFilter.all;

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(ordersListProvider);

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
              context.go('/profile');
            }
          },
        ),
        title: Text(
          'MY ORDERS',
          style: AppType.label(size: 11.5, color: AppColors.primaryTypographyInk, weight: FontWeight.w700, tracking: 1.8),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Refresh Orders',
            onPressed: () => ref.invalidate(ordersListProvider),
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.deepLuxuryAccent,
              size: 20,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ordersAsync.when(
          loading: () => const _OrdersSkeletonList(),
          error: (error, _) => ErrorState(
            title: 'Orders Unavailable',
            message: error.toString(),
            onRetry: () => ref.invalidate(ordersListProvider),
          ),
          data: (orders) {
            if (orders.isEmpty) {
              return EmptyState(
                title: 'No Orders Yet',
                message:
                    'Your archival purchases, pending payments, and courier tracking will appear here.',
                icon: Icons.receipt_long_outlined,
                actionLabel: 'EXPLORE SHOP',
                onAction: () => context.go('/shop'),
              );
            }

            final filteredOrders = orders
                .where((o) => _selectedFilter.matches(o.status))
                .toList(growable: false);

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: Column(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                      child: Row(
                        children: OrderStatusFilter.values.map((filter) {
                          final count = filter == OrderStatusFilter.all
                              ? orders.length
                              : orders
                                  .where((o) => filter.matches(o.status))
                                  .length;
                          final selected = _selectedFilter == filter;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: AppChip(
                              label: count > 0
                                  ? '${filter.label} ($count)'
                                  : filter.label,
                              selected: selected,
                              onTap: () =>
                                  setState(() => _selectedFilter = filter),
                            ),
                          );
                        }).toList(growable: false),
                      ),
                    ),
                    Expanded(
                      child: filteredOrders.isEmpty
                          ? EmptyState(
                              title: 'No ${_selectedFilter.label} Orders',
                              message:
                                  'There are no orders matching the ${_selectedFilter.label.toLowerCase()} filter.',
                              icon: Icons.filter_list_off_outlined,
                              actionLabel: 'SHOW ALL ORDERS',
                              onAction: () => setState(
                                () => _selectedFilter = OrderStatusFilter.all,
                              ),
                            )
                          : RefreshIndicator(
                              color: AppColors.deepLuxuryAccent,
                              onRefresh: () async {
                                ref.invalidate(ordersListProvider);
                                await ref.read(ordersListProvider.future);
                              },
                              child: ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(
                                  parent: BouncingScrollPhysics(),
                                ),
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  8,
                                  20,
                                  32,
                                ),
                                itemCount: filteredOrders.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 14),
                                itemBuilder: (context, index) {
                                  final order = filteredOrders[index];
                                  return _OrderListCard(
                                    order: order,
                                    onTap: () =>
                                        context.push('/orders/${order.id}'),
                                    onPayTap: () => context.push(
                                      '/orders/${order.id}/payment',
                                      extra: order,
                                    ),
                                  );
                                },
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _OrderListCard extends StatelessWidget {
  const _OrderListCard({
    required this.order,
    required this.onTap,
    required this.onPayTap,
  });

  final OrderModel order;
  final VoidCallback onTap;
  final VoidCallback onPayTap;

  @override
  Widget build(BuildContext context) {
    final isPendingPayment =
        order.status.trim().toUpperCase() == 'PENDING_PAYMENT';
    final latestPayment = order.latestPayment;
    final expiresAt = latestPayment?.expiresAt ?? order.paymentExpiresAt;
    final itemCount = order.itemsCount ?? order.items.length;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.secondarySurface,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.hairlineDivider, width: 1.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.orderNumber,
                        style: AppType.label(size: 12.5, color: AppColors.primaryTypographyInk, weight: FontWeight.w700, tracking: 0.5),
                      ),
                      if (order.createdAt != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          PaymentFormatting.formatDateTime(order.createdAt!),
                          style: AppType.body(11.5, color: AppColors.secondaryMutedText),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                PaymentStatusBadge.fromRawStatus(order.status),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: AppColors.hairlineDivider),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.firstItemName ??
                            (order.items.isNotEmpty
                                ? order.items.first.productName
                                : 'Curated Wardrobe Order'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.body(13.5, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '$itemCount ${itemCount == 1 ? 'item' : 'items'} • ${order.shippingProvider} ${order.shippingService}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.body(11.5, color: AppColors.secondaryMutedText),
                      ),
                      if (order.shipment?.trackingNumber != null &&
                          order.shipment!.trackingNumber!.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          'Resi: ${order.shipment!.trackingNumber}${order.shipment!.isSimulated ? ' (Simulated)' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.label(
                            size: 10,
                            color: AppColors.deepLuxuryAccent,
                            weight: FontWeight.w600,
                            tracking: 0.4,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  PaymentFormatting.formatCurrency(
                    order.totalAmountDouble,
                    currency: order.currency,
                  ),
                  style: AppType.label(size: 13.5, color: AppColors.deepLuxuryAccent, weight: FontWeight.w700),
                ),
              ],
            ),
            if (isPendingPayment) ...[
              const SizedBox(height: 12),
              const Divider(height: 1, color: AppColors.hairlineDivider),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      expiresAt != null
                          ? PaymentFormatting.formatExpiryRemaining(expiresAt)
                          : 'Awaiting payment completion',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.label(size: 10, color: AppColors.secondaryMutedText),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AppButton(
                    label: latestPayment?.status.toUpperCase() == 'FAILED' ||
                            latestPayment?.status.toUpperCase() == 'EXPIRED'
                        ? 'RETRY PAYMENT'
                        : 'PAY NOW',
                    variant: AppButtonVariant.outline,
                    expand: false,
                    height: 44,
                    onPressed: onPayTap,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OrdersSkeletonList extends StatelessWidget {
  const _OrdersSkeletonList();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      itemCount: 3,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (_, _) => Container(
        height: 132,
        decoration: BoxDecoration(
          color: AppColors.secondarySurface,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.hairlineDivider),
        ),
      ),
    );
  }
}
