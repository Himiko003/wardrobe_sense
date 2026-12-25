import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../design/design.dart';
import '../providers/payment_sync_controller.dart';

abstract final class PaymentFormatting {
  static final NumberFormat _idrFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy, HH:mm');

  static String formatCurrency(num amount, {String currency = 'IDR'}) {
    if (currency.toUpperCase() == 'IDR') {
      return _idrFormat.format(amount);
    }
    return '${currency.toUpperCase()} ${NumberFormat('#,##0.##').format(amount)}';
  }

  static String formatDateTime(DateTime dateTime) {
    return _dateTimeFormat.format(dateTime.toLocal());
  }

  static String formatExpiryRemaining(DateTime expiresAt, {DateTime? now}) {
    final current = now ?? DateTime.now().toUtc();
    final diff = expiresAt.toUtc().difference(current);
    if (diff.isNegative) {
      return 'Expired ${formatDateTime(expiresAt)}';
    }
    if (diff.inHours >= 1) {
      final mins = diff.inMinutes % 60;
      return '${diff.inHours}h ${mins}m remaining (${formatDateTime(expiresAt)})';
    }
    if (diff.inMinutes >= 1) {
      return '${diff.inMinutes}m remaining (${formatDateTime(expiresAt)})';
    }
    return '< 1m remaining (${formatDateTime(expiresAt)})';
  }
}

class PaymentStatusBadge extends StatelessWidget {
  const PaymentStatusBadge({
    super.key,
    required this.stage,
    this.customLabel,
  });

  factory PaymentStatusBadge.fromRawStatus(
    String rawStatus, {
    bool requiresReconciliation = false,
  }) {
    if (requiresReconciliation) {
      return const PaymentStatusBadge(stage: PaymentUiStage.reconciliation);
    }
    final normalized = rawStatus.trim().toUpperCase();
    final stage = switch (normalized) {
      'PAID' || 'SUCCEEDED' || 'COMPLETED' || 'DELIVERED' =>
        PaymentUiStage.succeeded,
      'PROCESSING' || 'AUTHORIZING' => PaymentUiStage.processing,
      'SHIPPED' => PaymentUiStage.processing,
      'FAILED' => PaymentUiStage.failed,
      'EXPIRED' => PaymentUiStage.expired,
      'CANCELLED' || 'CANCELED' => PaymentUiStage.cancelled,
      'PENDING' || 'PENDING_PAYMENT' || 'ACTIVE' => PaymentUiStage.pending,
      _ => PaymentUiStage.reconciliation,
    };
    return PaymentStatusBadge(
      stage: stage,
      customLabel: normalized.replaceAll('_', ' '),
    );
  }

  final PaymentUiStage stage;
  final String? customLabel;

  @override
  Widget build(BuildContext context) {
    final (
      String label,
      Color bg,
      Color fg,
      Color border,
      IconData icon,
    ) = switch (stage) {
      PaymentUiStage.succeeded => (
        customLabel ?? 'PAID',
        AppColors.deepLuxuryAccent,
        AppColors.primaryCanvas,
        AppColors.deepLuxuryAccent,
        Icons.check_circle_outline_rounded,
      ),
      PaymentUiStage.pending || PaymentUiStage.awaitingInitiation => (
        customLabel ?? 'PENDING PAYMENT',
        AppColors.sageSurfaceTint,
        AppColors.deepLuxuryAccent,
        AppColors.hairlineStrong,
        Icons.schedule_rounded,
      ),
      PaymentUiStage.processing => (
        customLabel ?? 'PROCESSING',
        AppColors.sageSurfaceTint,
        AppColors.deepLuxuryAccent,
        AppColors.primaryBrandAccent,
        Icons.sync_rounded,
      ),
      PaymentUiStage.failed => (
        customLabel ?? 'FAILED',
        AppColors.dangerTint,
        AppColors.danger,
        AppColors.danger.withValues(alpha: 0.55),
        Icons.error_outline_rounded,
      ),
      PaymentUiStage.expired => (
        customLabel ?? 'EXPIRED',
        AppColors.secondarySurface,
        AppColors.secondaryMutedText,
        AppColors.hairlineStrong,
        Icons.hourglass_disabled_rounded,
      ),
      PaymentUiStage.cancelled => (
        customLabel ?? 'CANCELLED',
        AppColors.secondarySurface,
        AppColors.secondaryMutedText,
        AppColors.hairlineStrong,
        Icons.cancel_outlined,
      ),
      PaymentUiStage.reconciliation => (
        'RECONCILIATION NEEDED',
        AppColors.warningTint,
        AppColors.warning,
        AppColors.warningBorder,
        Icons.warning_amber_rounded,
      ),
      PaymentUiStage.loading => (
        'CHECKING',
        AppColors.secondarySurface,
        AppColors.secondaryMutedText,
        AppColors.hairlineDivider,
        Icons.sync_rounded,
      ),
      PaymentUiStage.error => (
        'SYNC ERROR',
        AppColors.dangerTint,
        AppColors.danger,
        AppColors.danger.withValues(alpha: 0.55),
        Icons.wifi_off_rounded,
      ),
    };

    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.xs),
          border: Border.all(color: border, width: 1.0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 5),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppType.label(size: 10.5, color: fg, weight: FontWeight.w700, tracking: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}

class PaymentStageHero extends StatelessWidget {
  const PaymentStageHero({
    super.key,
    required this.stage,
    this.orderNumber,
    this.failureReason,
    this.paidAt,
    this.paymentMethod,
  });

  final PaymentUiStage stage;
  final String? orderNumber;
  final String? failureReason;
  final DateTime? paidAt;
  final String? paymentMethod;

  @override
  Widget build(BuildContext context) {
    final (
      IconData icon,
      Color circleBg,
      Color borderColor,
      Color iconColor,
      String title,
      String subtitle,
    ) = switch (stage) {
      PaymentUiStage.awaitingInitiation => (
        Icons.payments_outlined,
        AppColors.sageSurfaceTint,
        AppColors.hairlineStrong,
        AppColors.deepLuxuryAccent,
        'READY FOR PAYMENT',
        'Order ${orderNumber ?? ''} is reserved. Review your summary below and continue to Xendit hosted checkout to pay.',
      ),
      PaymentUiStage.pending => (
        Icons.schedule_rounded,
        AppColors.sageSurfaceTint,
        AppColors.hairlineStrong,
        AppColors.deepLuxuryAccent,
        'AWAITING PAYMENT',
        'Complete your payment via Xendit hosted checkout. We will verify confirmation with the backend automatically.',
      ),
      PaymentUiStage.processing => (
        Icons.sync_rounded,
        AppColors.sageSurfaceTint,
        AppColors.primaryBrandAccent,
        AppColors.deepLuxuryAccent,
        'PAYMENT PROCESSING',
        'Your payment attempt is being verified by the provider. Refresh status if confirmation takes a few moments.',
      ),
      PaymentUiStage.succeeded => (
        Icons.check_rounded,
        AppColors.deepLuxuryAccent,
        AppColors.deepLuxuryAccent,
        AppColors.primaryCanvas,
        'PAYMENT CONFIRMED',
        _buildPaidSubtitle(),
      ),
      PaymentUiStage.failed => (
        Icons.error_outline_rounded,
        AppColors.danger.withValues(alpha: 0.10),
        AppColors.danger.withValues(alpha: 0.45),
        AppColors.danger,
        'PAYMENT UNSUCCESSFUL',
        failureReason?.isNotEmpty == true
            ? failureReason!
            : 'The payment attempt did not succeed. If this order is still active, you may start a fresh payment attempt.',
      ),
      PaymentUiStage.expired => (
        Icons.hourglass_disabled_rounded,
        AppColors.secondarySurface,
        AppColors.hairlineStrong,
        AppColors.secondaryMutedText,
        'PAYMENT EXPIRED',
        'The payment session window has closed. Retry payment if the order window remains open, or place a new order from Shop.',
      ),
      PaymentUiStage.cancelled => (
        Icons.cancel_outlined,
        AppColors.secondarySurface,
        AppColors.hairlineStrong,
        AppColors.secondaryMutedText,
        'ORDER CANCELLED',
        'This order and its payment session have been cancelled. Reserved garments have been released back to inventory.',
      ),
      PaymentUiStage.reconciliation => (
        Icons.warning_amber_rounded,
        AppColors.danger.withValues(alpha: 0.10),
        AppColors.danger.withValues(alpha: 0.45),
        AppColors.danger,
        'RECONCILIATION REQUIRED',
        'We detected an unresolved payment state on this transaction. Please check status or contact Wardrobe Sense support with your reference ID.',
      ),
      PaymentUiStage.loading => (
        Icons.sync_rounded,
        AppColors.sageSurfaceTint,
        AppColors.hairlineDivider,
        AppColors.deepLuxuryAccent,
        'VERIFYING PAYMENT',
        'Loading authoritative order and payment records from Wardrobe Sense...',
      ),
      PaymentUiStage.error => (
        Icons.wifi_off_rounded,
        AppColors.danger.withValues(alpha: 0.10),
        AppColors.danger.withValues(alpha: 0.45),
        AppColors.danger,
        'UNABLE TO LOAD PAYMENT',
        'Check your connection and retry loading your payment status.',
      ),
    };

    return Column(
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            color: circleBg,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 1.0),
          ),
          child: Center(
            child: Icon(icon, size: 36, color: iconColor),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          title,
          style: AppType.heading(28, weight: FontWeight.w700, color: AppColors.primaryTypographyInk, letterSpacing: 0.8),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: AppType.body(13.5, color: AppColors.secondaryMutedText, height: 1.45),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  String _buildPaidSubtitle() {
    final parts = <String>[
      'Payment verified by Wardrobe Sense backend.',
      if (paymentMethod != null && paymentMethod!.isNotEmpty)
        'Method: $paymentMethod.',
      if (paidAt != null) 'Paid: ${PaymentFormatting.formatDateTime(paidAt!)}.',
    ];
    return parts.join(' ');
  }
}
