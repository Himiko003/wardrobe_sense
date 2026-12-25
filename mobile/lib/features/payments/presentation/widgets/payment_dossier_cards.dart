import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/design.dart';
import '../../../checkout/data/models/order_model.dart';
import '../../../shop/presentation/providers/shop_providers.dart';
import '../../../shop/presentation/widgets/product_reviews_section.dart';
import '../../data/models/payment_model.dart';
import '../providers/payment_sync_controller.dart';
import 'payment_channel_selector.dart';
import 'payment_status_badge.dart';

class DossierCard extends StatelessWidget {
  const DossierCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.hairlineDivider, width: 1.0),
      ),
      child: child,
    );
  }
}

class DossierKeyValueRow extends StatelessWidget {
  const DossierKeyValueRow({
    super.key,
    required this.label,
    this.value,
    this.badge,
    this.isHighlight = false,
    this.isMono = false,
    this.valueColor,
  });

  final String label;
  final String? value;
  final Widget? badge;
  final bool isHighlight;
  final bool isMono;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          flex: 2,
          child: Text(
            label,
            style: AppType.body(12.5, color: AppColors.secondaryMutedText),
          ),
        ),
        const SizedBox(width: 12),
        if (badge != null)
          Flexible(flex: 3, child: Align(alignment: Alignment.centerRight, child: badge!))
        else
          Flexible(
            flex: 3,
            child: Text(
              value ?? '',
              textAlign: TextAlign.right,
              style: (isHighlight || isMono)
                  ? AppType.label(size: 12.5, color: valueColor ?? AppColors.primaryTypographyInk, weight: isHighlight ? FontWeight.w700 : FontWeight.w600, tracking: isHighlight ? 0.5 : 0.0)
                  : AppType.body(12.5, weight: FontWeight.w600, color: valueColor ?? AppColors.primaryTypographyInk),
            ),
          ),
      ],
    );
  }
}

class OrderItemsSummaryCard extends StatelessWidget {
  const OrderItemsSummaryCard({
    super.key,
    required this.order,
    this.enableReviewActions = false,
  });

  final OrderModel order;
  final bool enableReviewActions;

  @override
  Widget build(BuildContext context) {
    final isDelivered = order.status.toUpperCase() == 'DELIVERED';
    if (order.items.isNotEmpty) {
      return DossierCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ORDER ITEMS (${order.items.length})',
              style: AppType.label(size: 9.5, color: AppColors.secondaryMutedText, weight: FontWeight.w700, tracking: 1.4),
            ),
            const SizedBox(height: 14),
            const Divider(height: 1, color: AppColors.hairlineDivider),
            const SizedBox(height: 14),
            ...order.items.map(
              (item) => _OrderItemRow(
                item: item,
                orderId: order.id,
                currency: order.currency,
                showReviewAction: enableReviewActions && isDelivered,
              ),
            ),
          ],
        ),
      );
    }

    if (order.firstItemName != null) {
      return DossierCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.sageSurfaceTint,
                borderRadius: BorderRadius.circular(3),
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 20,
                color: AppColors.deepLuxuryAccent,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.firstItemName!,
                    style: AppType.body(13, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
                  ),
                  if ((order.itemsCount ?? 1) > 1)
                    Text(
                      '+ ${(order.itemsCount! - 1)} more curated items',
                      style: AppType.body(11.5, color: AppColors.secondaryMutedText),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class _OrderItemRow extends StatelessWidget {
  const _OrderItemRow({
    required this.item,
    required this.orderId,
    required this.currency,
    this.showReviewAction = false,
  });

  final OrderItemModel item;
  final String orderId;
  final String currency;
  final bool showReviewAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: Container(
              width: 52,
              height: 68,
              color: AppColors.sageSurfaceTint,
              child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: item.imageUrl!,
                      fit: BoxFit.cover,
                      errorWidget: (_, _, _) => const Center(
                        child: Icon(
                          Icons.checkroom_outlined,
                          size: 20,
                          color: AppColors.secondaryMutedText,
                        ),
                      ),
                    )
                  : const Center(
                      child: Icon(
                        Icons.checkroom_outlined,
                        size: 20,
                        color: AppColors.secondaryMutedText,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  style: AppType.body(13, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.sageSurfaceTint,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(
                        'SIZE ${item.size.toUpperCase()}',
                        style: AppType.label(size: 9, color: AppColors.deepLuxuryAccent, weight: FontWeight.w700),
                      ),
                    ),
                    if (item.color != null && item.color!.isNotEmpty)
                      Text(
                        '• ${item.color}',
                        style: AppType.body(11, color: AppColors.secondaryMutedText),
                      ),
                    Text(
                      'Qty: ${item.quantity}',
                      style: AppType.label(size: 11, color: AppColors.secondaryMutedText),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  PaymentFormatting.formatCurrency(
                    item.subtotal,
                    currency: currency,
                  ),
                  style: AppType.label(size: 12.5, color: AppColors.primaryTypographyInk, weight: FontWeight.w700),
                ),
                if (showReviewAction && item.productId.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _OrderItemReviewAction(
                    orderId: orderId,
                    productId: item.productId,
                    productName: item.productName,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderItemReviewAction extends ConsumerWidget {
  const _OrderItemReviewAction({
    required this.orderId,
    required this.productId,
    required this.productName,
  });

  final String orderId;
  final String productId;
  final String productName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(
      orderItemReviewProvider((productId: productId, orderId: orderId)),
    );

    return reviewsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (summary) {
        if (summary.hasReviewed) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.sageSurfaceTint,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  size: 14,
                  color: AppColors.deepLuxuryAccent,
                ),
                const SizedBox(width: 5),
                Text(
                  'Reviewed (${summary.myReview?.rating ?? 5}★)',
                  style: AppType.label(
                    size: 11,
                    weight: FontWeight.w600,
                    color: AppColors.deepLuxuryAccent,
                  ),
                ),
              ],
            ),
          );
        }

        if (!summary.canReview) {
          return const SizedBox.shrink();
        }

        return OutlinedButton.icon(
          onPressed: () => showWriteProductReviewSheet(
            context,
            ref,
            productId: productId,
            productName: productName,
            orderId: orderId,
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.deepLuxuryAccent,
            side: const BorderSide(color: AppColors.deepLuxuryAccent),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            minimumSize: const Size(0, 34),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
          ),
          icon: const Icon(Icons.star_outline_rounded, size: 16),
          label: Text(
            'Write Review',
            style: AppType.label(
              size: 11.5,
              weight: FontWeight.w600,
              color: AppColors.deepLuxuryAccent,
            ),
          ),
        );
      },
    );
  }
}

class FinancialLedgerCard extends StatelessWidget {
  const FinancialLedgerCard({
    super.key,
    required this.order,
  });

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    return DossierCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'FINANCIAL LEDGER',
            style: AppType.label(size: 9.0, color: AppColors.secondaryMutedText, weight: FontWeight.w700, tracking: 1.4),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.hairlineDivider),
          const SizedBox(height: 12),
          DossierKeyValueRow(
            label: 'Garments Subtotal',
            value: PaymentFormatting.formatCurrency(
              order.subtotal,
              currency: order.currency,
            ),
            isMono: true,
          ),
          const Divider(height: 16, color: AppColors.hairlineDivider),
          DossierKeyValueRow(
            label: 'Archival Delivery',
            value: PaymentFormatting.formatCurrency(
              order.shippingFee,
              currency: order.currency,
            ),
            isMono: true,
          ),
          if (order.discountAmount > 0) ...[
            const Divider(height: 16, color: AppColors.hairlineDivider),
            DossierKeyValueRow(
              label: 'Privilege Voucher',
              value:
                  '- ${PaymentFormatting.formatCurrency(order.discountAmount, currency: order.currency)}',
              isMono: true,
              valueColor: AppColors.primaryBrandAccent,
            ),
          ],
          const Divider(height: 20, color: AppColors.hairlineDivider),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Total Payment',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.body(14, weight: FontWeight.w700, color: AppColors.deepLuxuryAccent),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    PaymentFormatting.formatCurrency(
                      order.totalAmountDouble,
                      currency: order.currency,
                    ),
                    style: AppType.label(size: 16, color: AppColors.deepLuxuryAccent, weight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ShippingDestinationCard extends StatelessWidget {
  const ShippingDestinationCard({super.key, required this.shippingAddress});

  final Map<String, dynamic>? shippingAddress;

  @override
  Widget build(BuildContext context) {
    if (shippingAddress == null) return const SizedBox.shrink();

    final recipientName = shippingAddress!['recipientName'] as String? ??
        shippingAddress!['recipient_name'] as String? ??
        '';
    final phoneNumber = shippingAddress!['phoneNumber'] as String? ??
        shippingAddress!['phone_number'] as String? ??
        '';
    final streetAddress = shippingAddress!['streetAddress'] as String? ??
        shippingAddress!['street_address'] as String? ??
        '';
    final city = shippingAddress!['city'] as String? ?? '';
    final province = shippingAddress!['province'] as String? ?? '';
    final postalCode = shippingAddress!['postalCode'] as String? ??
        shippingAddress!['postal_code'] as String? ??
        '';

    if (recipientName.isEmpty && streetAddress.isEmpty && city.isEmpty) {
      return const SizedBox.shrink();
    }

    return DossierCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 14,
                color: AppColors.primaryBrandAccent,
              ),
              const SizedBox(width: 6),
              Text(
                'SHIPPING ADDRESS',
                style: AppType.label(size: 9.5, color: AppColors.secondaryMutedText, weight: FontWeight.w700, tracking: 1.4),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.hairlineDivider),
          const SizedBox(height: 12),
          if (recipientName.isNotEmpty) ...[
            Text(
              phoneNumber.isNotEmpty
                  ? '$recipientName • $phoneNumber'
                  : recipientName,
              style: AppType.body(13, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
            ),
            const SizedBox(height: 4),
          ],
          if (streetAddress.isNotEmpty)
            Text(
              streetAddress,
              style: AppType.body(12.5, color: AppColors.secondaryMutedText, height: 1.4),
            ),
          if (city.isNotEmpty || province.isNotEmpty || postalCode.isNotEmpty)
            Text(
              [city, province, postalCode]
                  .where((s) => s.isNotEmpty)
                  .join(', '),
              style: AppType.body(12, color: AppColors.secondaryMutedText),
            ),
        ],
      ),
    );
  }
}

class PaymentSessionSummaryCard extends StatelessWidget {
  const PaymentSessionSummaryCard({
    super.key,
    required this.state,
    this.onChannelChanged,
    this.showChannelSelector = true,
    this.showStatusBadge = true,
  });

  final OrderPaymentState state;
  final ValueChanged<PaymentChannelGroup>? onChannelChanged;
  final bool showChannelSelector;
  final bool showStatusBadge;

  @override
  Widget build(BuildContext context) {
    final order = state.order;
    final payment = state.payment;
    final stage = state.stage;
    final expiresAt = state.effectiveExpiresAt;

    return DossierCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'PAYMENT SUMMARY',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.label(size: 9.5, color: AppColors.secondaryMutedText, weight: FontWeight.w700, tracking: 1.2),
                ),
              ),
              if (showStatusBadge) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: PaymentStatusBadge(stage: stage),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.hairlineDivider),
          const SizedBox(height: 14),
          DossierKeyValueRow(
            label: 'Order Reference',
            value: order?.orderNumber ?? 'WS-PENDING',
            isMono: true,
            isHighlight: true,
          ),
          if (order?.createdAt != null) ...[
            const Divider(height: 18, color: AppColors.hairlineDivider),
            DossierKeyValueRow(
              label: 'Placed Date',
              value: PaymentFormatting.formatDateTime(order!.createdAt!),
              isMono: true,
            ),
          ],
          if (order != null) ...[
            const Divider(height: 18, color: AppColors.hairlineDivider),
            DossierKeyValueRow(
              label: 'Logistics Courier',
              value: '${order.shippingProvider} • ${order.shippingService}',
              isMono: true,
            ),
          ],
          if (payment != null) ...[
            const Divider(height: 18, color: AppColors.hairlineDivider),
            DossierKeyValueRow(
              label: 'Payment Reference',
              value: payment.referenceId,
              isMono: true,
            ),
            const Divider(height: 18, color: AppColors.hairlineDivider),
            DossierKeyValueRow(
              label: 'Gateway / Attempt',
              value: '${payment.provider.apiValue} • #${payment.attemptNumber}',
              isMono: true,
            ),
            if (payment.paymentMethod != null &&
                payment.paymentMethod!.isNotEmpty) ...[
              const Divider(height: 18, color: AppColors.hairlineDivider),
              DossierKeyValueRow(
                label: 'Payment Method',
                value: payment.paymentMethod!,
                isMono: true,
              ),
            ],
            if (payment.paidAt != null) ...[
              const Divider(height: 18, color: AppColors.hairlineDivider),
              DossierKeyValueRow(
                label: 'Verified Paid At',
                value: PaymentFormatting.formatDateTime(payment.paidAt!),
                isMono: true,
              ),
            ],
          ],
          if (expiresAt != null &&
              stage != PaymentUiStage.succeeded &&
              stage != PaymentUiStage.cancelled) ...[
            const Divider(height: 18, color: AppColors.hairlineDivider),
            DossierKeyValueRow(
              label: 'Payment Window',
              value: PaymentFormatting.formatExpiryRemaining(expiresAt),
              isMono: true,
              valueColor: stage == PaymentUiStage.expired
                  ? AppColors.secondaryMutedText
                  : AppColors.deepLuxuryAccent,
            ),
          ],
          if (showChannelSelector &&
              onChannelChanged != null &&
              (state.canPayOrContinueAt(DateTime.now().toUtc()) ||
                  state.canRetryPayment) &&
              payment?.status.isActive != true) ...[
            const Divider(height: 22, color: AppColors.hairlineDivider),
            Text(
              'PREFERRED PAYMENT CHANNEL',
              style: AppType.label(size: 9.0, color: AppColors.secondaryMutedText, weight: FontWeight.w700, tracking: 1.2),
            ),
            const SizedBox(height: 10),
            PaymentChannelSelector(
              selected: state.selectedChannel,
              onSelected: onChannelChanged!,
              compact: true,
            ),
          ],
        ],
      ),
    );
  }
}

class PaymentSyncNoticeBanner extends StatelessWidget {
  const PaymentSyncNoticeBanner({
    super.key,
    required this.state,
    this.onRetrySync,
  });

  final OrderPaymentState state;
  final VoidCallback? onRetrySync;

  @override
  Widget build(BuildContext context) {
    final stage = state.stage;

    if (state.syncErrorMessage != null) {
      return _NoticeBox(
        icon: Icons.wifi_off_rounded,
        bg: AppColors.danger.withValues(alpha: 0.08),
        border: AppColors.danger.withValues(alpha: 0.35),
        fg: AppColors.danger,
        title: 'Status synchronization issue',
        message: state.syncErrorMessage!,
        trailingAction: onRetrySync != null
            ? TextButton(
                onPressed: state.isSyncing ? null : onRetrySync,
                child: Text(
                  'RETRY',
                  style: AppType.label(size: 10.5, color: AppColors.danger, weight: FontWeight.w700),
                ),
              )
            : null,
      );
    }

    if (stage == PaymentUiStage.reconciliation) {
      return _NoticeBox(
        icon: Icons.warning_amber_rounded,
        bg: AppColors.danger.withValues(alpha: 0.08),
        border: AppColors.danger.withValues(alpha: 0.35),
        fg: AppColors.danger,
        title: 'Reconciliation required',
        message:
            'A payment event arrived after the order state changed. Support reference: ${state.payment?.referenceId ?? state.order?.orderNumber ?? state.orderId}.',
      );
    }

    if (state.isPolling) {
      return _NoticeBox(
        icon: Icons.sync_rounded,
        bg: AppColors.sageSurfaceTint.withValues(alpha: 0.7),
        border: AppColors.hairlineDivider,
        fg: AppColors.deepLuxuryAccent,
        title: 'Synchronizing with Wardrobe Sense',
        message:
            'Checking authoritative payment status (${state.pollAttempts}/8). Never relies on redirect URLs.',
      );
    }

    if (state.pollingExhausted &&
        (stage == PaymentUiStage.pending ||
            stage == PaymentUiStage.processing)) {
      return _NoticeBox(
        icon: Icons.info_outline_rounded,
        bg: AppColors.sageSurfaceTint.withValues(alpha: 0.6),
        border: AppColors.hairlineDivider,
        fg: AppColors.deepLuxuryAccent,
        title: 'Awaiting provider confirmation',
        message:
            'Automatic background check paused. Tap Check Payment Status below after finishing checkout.',
      );
    }

    return const SizedBox.shrink();
  }
}

class _NoticeBox extends StatelessWidget {
  const _NoticeBox({
    required this.icon,
    required this.bg,
    required this.border,
    required this.fg,
    required this.title,
    required this.message,
    this.trailingAction,
  });

  final IconData icon;
  final Color bg;
  final Color border;
  final Color fg;
  final String title;
  final String message;
  final Widget? trailingAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: border, width: 0.9),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppType.body(12.5, weight: FontWeight.w700, color: fg),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: AppType.body(11.5, color: AppColors.primaryTypographyInk, height: 1.35),
                ),
              ],
            ),
          ),
          ?trailingAction,
        ],
      ),
    );
  }
}
