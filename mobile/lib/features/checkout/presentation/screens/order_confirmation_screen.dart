import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../design/design.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/order_model.dart';

class OrderConfirmationScreen extends ConsumerWidget {
  const OrderConfirmationScreen({super.key, this.order});

  final OrderModel? order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final rawStatus = order?.status.toUpperCase() ?? 'PENDING_PAYMENT';
    final displayStatus = rawStatus.replaceAll('_', ' ');

    final shippingAddr = order?.shippingAddress;
    final recipientName = shippingAddr?['recipientName'] as String? ??
        shippingAddr?['recipient_name'] as String? ??
        '';
    final phoneNumber = shippingAddr?['phoneNumber'] as String? ??
        shippingAddr?['phone_number'] as String? ??
        '';
    final streetAddress = shippingAddr?['streetAddress'] as String? ??
        shippingAddr?['street_address'] as String? ??
        '';
    final city = shippingAddr?['city'] as String? ?? '';
    final province = shippingAddr?['province'] as String? ?? '';
    final postalCode = shippingAddr?['postalCode'] as String? ??
        shippingAddr?['postal_code'] as String? ??
        '';

    final hasShippingAddress = recipientName.isNotEmpty ||
        streetAddress.isNotEmpty ||
        city.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.primaryCanvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 16),

              // Success Monogram in Soft Mist Sage
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: AppColors.sageSurfaceTint,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.hairlineDivider,
                    width: 1.0,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.check_rounded,
                    size: 40,
                    color: AppColors.deepLuxuryAccent,
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // Editorial Headline
              Text(
                l10n?.orderConfirmed.toUpperCase() ?? 'ORDER CONFIRMED',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: AppColors.primaryTypographyInk,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n?.orderConfirmedSubtitle ??
                    'Your archival order has been registered. Review transaction records below.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  color: AppColors.secondaryMutedText,
                  height: 1.45,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // Order Dossier Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.secondarySurface,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: AppColors.hairlineDivider,
                    width: 1.0,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'TRANSACTION DOSSIER // ISSUE 01',
                          style: GoogleFonts.dmMono(
                            fontSize: 9.0,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                            color: AppColors.secondaryMutedText,
                          ),
                        ),
                        _buildStatusBadge(rawStatus, displayStatus),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Divider(height: 1, color: AppColors.hairlineDivider),
                    const SizedBox(height: 14),

                    _buildDossierRow(
                      label: l10n?.orderNumber ?? 'Order Reference',
                      value: order?.orderNumber ?? 'WS-PENDING',
                      isMono: true,
                      isHighlight: true,
                    ),

                    if (order?.createdAt != null) ...[
                      const Divider(height: 20, color: AppColors.hairlineDivider),
                      _buildDossierRow(
                        label: 'Placed Date',
                        value: DateFormat('dd MMM yyyy, HH:mm')
                            .format(order!.createdAt!),
                        isMono: true,
                      ),
                    ],

                    const Divider(height: 20, color: AppColors.hairlineDivider),
                    _buildDossierRow(
                      label: l10n?.orderStatus ?? 'Payment Status',
                      badge: _buildStatusBadge(rawStatus, displayStatus),
                    ),

                    if (order != null) ...[
                      const Divider(height: 20, color: AppColors.hairlineDivider),
                      _buildDossierRow(
                        label: 'Logistics Courier',
                        value:
                            '${order!.shippingProvider} • ${order!.shippingService}',
                        isMono: true,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Order Items Snapshot
              if (order?.items != null && order!.items.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.secondarySurface,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: AppColors.hairlineDivider,
                      width: 1.0,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PURCHASED ARCHIVES (${order!.items.length})',
                        style: GoogleFonts.dmMono(
                          fontSize: 9.0,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          color: AppColors.secondaryMutedText,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1, color: AppColors.hairlineDivider),
                      const SizedBox(height: 14),
                      ...order!.items.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Garment Thumbnail
                              ClipRRect(
                                borderRadius: BorderRadius.circular(3),
                                child: Container(
                                  width: 52,
                                  height: 68,
                                  color: AppColors.sageSurfaceTint,
                                  child: item.imageUrl != null &&
                                          item.imageUrl!.isNotEmpty
                                      ? CachedNetworkImage(
                                          imageUrl: item.imageUrl!,
                                          fit: BoxFit.cover,
                                          errorWidget: (_, __, ___) =>
                                              const Center(
                                            child: Icon(
                                              Icons.checkroom_outlined,
                                              size: 20,
                                              color:
                                                  AppColors.secondaryMutedText,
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
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primaryTypographyInk,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.sageSurfaceTint,
                                            borderRadius:
                                                BorderRadius.circular(2),
                                          ),
                                          child: Text(
                                            'SIZE ${item.size.toUpperCase()}',
                                            style: GoogleFonts.dmMono(
                                              fontSize: 9,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.deepLuxuryAccent,
                                            ),
                                          ),
                                        ),
                                        if (item.color != null &&
                                            item.color!.isNotEmpty) ...[
                                          const SizedBox(width: 6),
                                          Text(
                                            '• ${item.color}',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              color:
                                                  AppColors.secondaryMutedText,
                                            ),
                                          ),
                                        ],
                                        const Spacer(),
                                        Text(
                                          'Qty: ${item.quantity}',
                                          style: GoogleFonts.dmMono(
                                            fontSize: 11,
                                            color: AppColors.secondaryMutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      currencyFormat.format(item.subtotal),
                                      style: GoogleFonts.dmMono(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primaryTypographyInk,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ] else if (order?.firstItemName != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.secondarySurface,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: AppColors.hairlineDivider,
                      width: 1.0,
                    ),
                  ),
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
                              order!.firstItemName!,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryTypographyInk,
                              ),
                            ),
                            if ((order!.itemsCount ?? 1) > 1)
                              Text(
                                '+ ${(order!.itemsCount! - 1)} more curated items',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  color: AppColors.secondaryMutedText,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Shipping Destination Snapshot
              if (hasShippingAddress) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.secondarySurface,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: AppColors.hairlineDivider,
                      width: 1.0,
                    ),
                  ),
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
                            'DESTINATION DISPATCH',
                            style: GoogleFonts.dmMono(
                              fontSize: 9.0,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.4,
                              color: AppColors.secondaryMutedText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1, color: AppColors.hairlineDivider),
                      const SizedBox(height: 12),
                      if (recipientName.isNotEmpty) ...[
                        Row(
                          children: [
                            Text(
                              recipientName,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryTypographyInk,
                              ),
                            ),
                            if (phoneNumber.isNotEmpty) ...[
                              Text(
                                ' • $phoneNumber',
                                style: GoogleFonts.dmMono(
                                  fontSize: 11.5,
                                  color: AppColors.secondaryMutedText,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                      ],
                      if (streetAddress.isNotEmpty)
                        Text(
                          streetAddress,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            color: AppColors.secondaryMutedText,
                            height: 1.4,
                          ),
                        ),
                      if (city.isNotEmpty || province.isNotEmpty || postalCode.isNotEmpty)
                        Text(
                          [city, province, postalCode]
                              .where((s) => s.isNotEmpty)
                              .join(', '),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: AppColors.secondaryMutedText,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Financial Ledger / Payment Summary
              if (order != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.secondarySurface,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: AppColors.hairlineDivider,
                      width: 1.0,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FINANCIAL LEDGER',
                        style: GoogleFonts.dmMono(
                          fontSize: 9.0,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          color: AppColors.secondaryMutedText,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1, color: AppColors.hairlineDivider),
                      const SizedBox(height: 12),
                      _buildDossierRow(
                        label: 'Garments Subtotal',
                        value: currencyFormat.format(order!.subtotal),
                        isMono: true,
                      ),
                      const Divider(height: 16, color: AppColors.hairlineDivider),
                      _buildDossierRow(
                        label: 'Archival Delivery',
                        value: currencyFormat.format(order!.shippingFee),
                        isMono: true,
                      ),
                      if (order!.discountAmount > 0) ...[
                        const Divider(
                            height: 16, color: AppColors.hairlineDivider),
                        _buildDossierRow(
                          label: 'Privilege Voucher',
                          value:
                              '- ${currencyFormat.format(order!.discountAmount)}',
                          isMono: true,
                          valueColor: AppColors.primaryBrandAccent,
                        ),
                      ],
                      const Divider(
                          height: 20, color: AppColors.hairlineDivider),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Grand Total',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.deepLuxuryAccent,
                            ),
                          ),
                          Text(
                            currencyFormat.format(order!.totalAmountDouble),
                            style: GoogleFonts.dmMono(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.deepLuxuryAccent,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Reassurance / Escrow Note
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.sageSurfaceTint.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(4),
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
                      color: AppColors.primaryBrandAccent,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Verified transaction secured under Wardrobe Sense authenticated checkout.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: AppColors.secondaryMutedText,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Action Buttons
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepLuxuryAccent,
                    foregroundColor: AppColors.primaryCanvas,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  onPressed: () => context.go('/shop'),
                  child: Text(
                    l10n?.continueShopping.toUpperCase() ?? 'CONTINUE SHOPPING',
                    style: GoogleFonts.dmMono(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.deepLuxuryAccent,
                    side: const BorderSide(color: AppColors.hairlineDivider),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  onPressed: () => context.go('/home'),
                  child: Text(
                    'RETURN TO HOME',
                    style: GoogleFonts.dmMono(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String rawStatus, String displayStatus) {
    Color badgeColor;
    Color textColor;

    switch (rawStatus) {
      case 'PAID':
      case 'DELIVERED':
        badgeColor = AppColors.sageSurfaceTint;
        textColor = AppColors.deepLuxuryAccent;
        break;
      case 'CANCELLED':
        badgeColor = AppColors.secondarySurface;
        textColor = AppColors.secondaryMutedText;
        break;
      case 'PENDING_PAYMENT':
      default:
        badgeColor = AppColors.sageSurfaceTint;
        textColor = AppColors.deepLuxuryAccent;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(
          color: AppColors.hairlineDivider,
          width: 0.8,
        ),
      ),
      child: Text(
        displayStatus,
        style: GoogleFonts.dmMono(
          fontSize: 8.5,
          fontWeight: FontWeight.w700,
          color: textColor,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildDossierRow({
    required String label,
    String? value,
    Widget? badge,
    bool isHighlight = false,
    bool isMono = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            color: AppColors.secondaryMutedText,
          ),
        ),
        if (badge != null)
          badge
        else
          Text(
            value ?? '',
            style: (isHighlight || isMono)
                ? GoogleFonts.dmMono(
                    fontSize: isHighlight ? 13 : 13,
                    fontWeight:
                        isHighlight ? FontWeight.w700 : FontWeight.w600,
                    color: valueColor ?? AppColors.primaryTypographyInk,
                    letterSpacing: isHighlight ? 0.6 : 0.0,
                  )
                : GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? AppColors.primaryTypographyInk,
                  ),
          ),
      ],
    );
  }
}
