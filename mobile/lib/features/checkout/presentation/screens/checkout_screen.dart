import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/image_url_resolver.dart';
import '../../../../design/design.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/feedback/loading_state.dart';
import '../../../cart/data/models/cart_item_model.dart';
import '../../../cart/presentation/providers/cart_providers.dart';
import '../../data/models/shipping_quote_model.dart';
import '../../data/models/user_address_model.dart';
import '../providers/checkout_providers.dart';
import '../widgets/add_address_sheet.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _notesController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    final addressId = ref.read(selectedAddressIdProvider);
    final shipping = ref.read(selectedShippingOptionProvider);

    if (addressId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a shipping address'),
          backgroundColor: AppColors.deepLuxuryAccent,
        ),
      );
      return;
    }

    if (shipping == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a courier service'),
          backgroundColor: AppColors.deepLuxuryAccent,
        ),
      );
      return;
    }

    HapticFeedback.heavyImpact();
    setState(() => _isSubmitting = true);

    try {
      final repo = ref.read(checkoutRepositoryProvider);
      final order = await repo.createOrder(
        addressId: addressId,
        courierCode: shipping.courierCode,
        serviceCode: shipping.serviceCode,
        notes: _notesController.text.trim(),
      );

      // Refresh cart to show empty state
      ref.read(cartNotifierProvider.notifier).refreshCart();

      if (mounted) {
        context.pushReplacement('/order-confirmation', extra: order);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to place order: $e'),
            backgroundColor: AppColors.deepLuxuryAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final addressesAsync = ref.watch(addressesProvider);
    final selectedAddressId = ref.watch(selectedAddressIdProvider);
    final selectedShipping = ref.watch(selectedShippingOptionProvider);
    final quoteAsync = ref.watch(checkoutQuoteProvider);
    final cartAsync = ref.watch(cartNotifierProvider);

    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: AppColors.primaryCanvas,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.primaryCanvas,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.hairlineDivider, width: 0.8),
            ),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back,
                color: AppColors.deepLuxuryAccent,
                size: 19,
              ),
              tooltip: 'Back',
              onPressed: () => context.pop(),
            ),
          ),
        ),
        title: Text(
          'CHECKOUT',
          style: GoogleFonts.dmMono(
            fontSize: 11,
            color: AppColors.primaryTypographyInk,
            fontWeight: FontWeight.w700,
            letterSpacing: 2.0,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section 1: Order Items Preview (PRD 2.A)
                    cartAsync.maybeWhen(
                      data: (cart) => cart.items.isNotEmpty
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildStepHeader(
                                  stepNumber: '01',
                                  title: 'Order Items',
                                  icon: Icons.checkroom_outlined,
                                  trailingText: '${cart.totalItems} PIECES',
                                ),
                                const SizedBox(height: 12),
                                _buildOrderItemsList(
                                  cart.items,
                                  currencyFormat,
                                ),
                                const SizedBox(height: 24),
                                const Divider(
                                  height: 1,
                                  color: AppColors.hairlineDivider,
                                ),
                                const SizedBox(height: 24),
                              ],
                            )
                          : const SizedBox.shrink(),
                      orElse: () => const SizedBox.shrink(),
                    ),

                    // Section 2: Delivery Destination (PRD 2.B)
                    _buildStepHeader(
                      stepNumber: '02',
                      title: 'Delivery Destination',
                      icon: Icons.location_on_outlined,
                    ),
                    const SizedBox(height: 12),
                    addressesAsync.when(
                      loading: () => const LoadingState(),
                      error: (err, stack) => _buildAddAddressPrompt(),
                      data: (addresses) {
                        if (addresses.isEmpty) {
                          return _buildAddAddressPrompt();
                        }
                        final selected = addresses.firstWhere(
                          (a) => a.id == selectedAddressId,
                          orElse: () => addresses.first,
                        );
                        return _buildSelectedAddressCard(
                          selected,
                          addresses,
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    const Divider(height: 1, color: AppColors.hairlineDivider),
                    const SizedBox(height: 24),

                    // Section 3: Courier Service (PRD 2.C)
                    _buildStepHeader(
                      stepNumber: '03',
                      title: 'Courier Service',
                      icon: Icons.local_shipping_outlined,
                    ),
                    const SizedBox(height: 12),
                    if (selectedAddressId != null)
                      Consumer(
                        builder: (context, ref, _) {
                          final optionsAsync = ref.watch(
                            shippingOptionsProvider(selectedAddressId),
                          );
                          return optionsAsync.when(
                            loading: () => const LoadingState(),
                            error: (e, _) => Text(
                              'Unable to load shipping rates: $e',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: AppColors.deepLuxuryAccent,
                              ),
                            ),
                            data: (options) {
                              if (options.isEmpty) {
                                return Text(
                                  'No couriers available for this address.',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    color: AppColors.secondaryMutedText,
                                  ),
                                );
                              }

                              if (selectedShipping == null &&
                                  options.isNotEmpty) {
                                WidgetsBinding.instance
                                    .addPostFrameCallback((_) {
                                  ref
                                      .read(selectedShippingOptionProvider
                                          .notifier)
                                      .state = options.first;
                                });
                              }

                              return Column(
                                children: options.map((option) {
                                  final isSelected = selectedShipping
                                          ?.serviceCode ==
                                      option.serviceCode;
                                  return _CourierOptionTile(
                                    option: option,
                                    isSelected: isSelected,
                                    currencyFormat: currencyFormat,
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      ref
                                          .read(selectedShippingOptionProvider
                                              .notifier)
                                          .state = option;
                                    },
                                  );
                                }).toList(),
                              );
                            },
                          );
                        },
                      )
                    else
                      Text(
                        'Please select a shipping address first.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: AppColors.secondaryMutedText,
                        ),
                      ),
                    const SizedBox(height: 24),
                    const Divider(height: 1, color: AppColors.hairlineDivider),
                    const SizedBox(height: 24),

                    // Section 4: Voucher & Privilege Status (PRD 2.D)
                    _buildStepHeader(
                      stepNumber: '04',
                      title: 'Voucher & Privilege',
                      icon: Icons.confirmation_number_outlined,
                    ),
                    const SizedBox(height: 12),
                    _buildVoucherCard(quoteAsync),
                    const SizedBox(height: 24),
                    const Divider(height: 1, color: AppColors.hairlineDivider),
                    const SizedBox(height: 24),

                    // Section 5: Payment Method & Trust (PRD 2.E / PRD 3.B)
                    _buildStepHeader(
                      stepNumber: '05',
                      title: 'Payment Method',
                      icon: Icons.payment_outlined,
                    ),
                    const SizedBox(height: 12),
                    _buildPaymentMethodSection(),
                    const SizedBox(height: 24),
                    const Divider(height: 1, color: AppColors.hairlineDivider),
                    const SizedBox(height: 24),

                    // Section 6: Order Notes (Optional)
                    _buildStepHeader(
                      stepNumber: '06',
                      title: 'Order Notes (Optional)',
                      icon: Icons.sticky_note_2_outlined,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _notesController,
                      maxLines: 2,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        color: AppColors.primaryTypographyInk,
                      ),
                      decoration: InputDecoration(
                        hintText:
                            'Drop-off instructions, gate code, or landmark...',
                        hintStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: AppColors.secondaryMutedText,
                        ),
                        filled: true,
                        fillColor: AppColors.secondarySurface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(4),
                          borderSide: const BorderSide(
                            color: AppColors.hairlineDivider,
                            width: 1.0,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(4),
                          borderSide: const BorderSide(
                            color: AppColors.hairlineDivider,
                            width: 1.0,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(4),
                          borderSide: const BorderSide(
                            color: AppColors.deepLuxuryAccent,
                            width: 1.2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Divider(height: 1, color: AppColors.hairlineDivider),
                    const SizedBox(height: 24),

                    // Section 7: Invoice Summary Breakdown (PRD 2.E)
                    _buildStepHeader(
                      stepNumber: '07',
                      title: 'Order Summary',
                      icon: Icons.receipt_long_outlined,
                    ),
                    const SizedBox(height: 12),
                    _buildSummaryCard(
                      cartAsync: cartAsync,
                      quoteAsync: quoteAsync,
                      selectedShipping: selectedShipping,
                      currencyFormat: currencyFormat,
                      l10n: l10n,
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Place Order Bar (PRD 2.F)
            _buildBottomPlaceOrderBar(
              quoteAsync: quoteAsync,
              currencyFormat: currencyFormat,
              l10n: l10n,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepHeader({
    required String stepNumber,
    required String title,
    required IconData icon,
    String? trailingText,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.sageSurfaceTint,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: AppColors.hairlineDivider, width: 0.8),
          ),
          child: Text(
            stepNumber,
            style: GoogleFonts.dmMono(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: AppColors.deepLuxuryAccent,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: GoogleFonts.cormorantGaramond(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryTypographyInk,
            letterSpacing: -0.2,
          ),
        ),
        const Spacer(),
        if (trailingText != null) ...[
          Text(
            trailingText,
            style: GoogleFonts.dmMono(
              fontSize: 9.0,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: AppColors.secondaryMutedText,
            ),
          ),
          const SizedBox(width: 8),
        ],
        Icon(icon, size: 16, color: AppColors.secondaryMutedText),
      ],
    );
  }

  Widget _buildOrderItemsList(
    List<CartItemModel> items,
    NumberFormat currencyFormat,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.hairlineDivider, width: 1.0),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (context, index) => const Divider(
          height: 1,
          color: AppColors.hairlineDivider,
        ),
        itemBuilder: (context, index) {
          final item = items[index];
          final resolvedImage = resolveImageUrl(item.imageUrl);

          return Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Product Thumbnail
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: Container(
                    width: 54,
                    height: 68,
                    color: AppColors.primaryCanvas,
                    child: resolvedImage != null
                        ? AppNetworkImage(
                            rawUrl: resolvedImage,
                            fit: BoxFit.cover,
                            placeholder: Container(
                              color: AppColors.primaryCanvas,
                              child: const Icon(
                                Icons.checkroom_outlined,
                                size: 20,
                                color: AppColors.secondaryMutedText,
                              ),
                            ),
                          )
                        : const Icon(
                            Icons.checkroom_outlined,
                            size: 20,
                            color: AppColors.secondaryMutedText,
                          ),
                  ),
                ),
                const SizedBox(width: 12),

                // Details: Name, Brand, Size, Color, Qty
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.brandName.toUpperCase(),
                        style: GoogleFonts.dmMono(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          color: AppColors.secondaryMutedText,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.productName,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryTypographyInk,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.sageSurfaceTint,
                              borderRadius: BorderRadius.circular(3),
                              border: Border.all(
                                color: AppColors.hairlineDivider,
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              'Size: ${item.size}${item.color != null ? ' • ${item.color}' : ''}',
                              style: GoogleFonts.dmMono(
                                fontSize: 8.5,
                                color: AppColors.deepLuxuryAccent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Qty: ${item.quantity}',
                            style: GoogleFonts.dmMono(
                              fontSize: 10,
                              color: AppColors.secondaryMutedText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Line Total
                Text(
                  currencyFormat.format(item.lineTotalDouble),
                  style: GoogleFonts.dmMono(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepLuxuryAccent,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildVoucherCard(AsyncValue<dynamic> quoteAsync) {
    final discount = quoteAsync.maybeWhen(
      data: (quote) => quote != null ? quote.discountAmount : 0,
      orElse: () => 0,
    );

    final hasDiscount = discount > 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.hairlineDivider, width: 1.0),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primaryCanvas,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.hairlineDivider, width: 0.8),
            ),
            child: Icon(
              hasDiscount
                  ? Icons.discount_rounded
                  : Icons.confirmation_number_outlined,
              size: 16,
              color: AppColors.deepLuxuryAccent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasDiscount ? 'DISCOUNT APPLIED' : 'MEMBER PRIVILEGE STATUS',
                  style: GoogleFonts.dmMono(
                    fontSize: 9.0,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: AppColors.secondaryMutedText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hasDiscount
                      ? 'Exclusive atelier voucher active on this checkout'
                      : 'Automatic atelier pricing and verified rates applied',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    color: AppColors.primaryTypographyInk,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: hasDiscount
                  ? AppColors.deepLuxuryAccent
                  : AppColors.sageSurfaceTint,
              borderRadius: BorderRadius.circular(3),
              border: Border.all(color: AppColors.hairlineDivider, width: 0.8),
            ),
            child: Text(
              hasDiscount ? 'ACTIVE' : 'STANDARD',
              style: GoogleFonts.dmMono(
                fontSize: 8.5,
                fontWeight: FontWeight.w700,
                color: hasDiscount
                    ? AppColors.primaryCanvas
                    : AppColors.deepLuxuryAccent,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.hairlineDivider, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.radio_button_checked_rounded,
                size: 18,
                color: AppColors.deepLuxuryAccent,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Xendit Payment Gateway',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryTypographyInk,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.sageSurfaceTint,
                            borderRadius: BorderRadius.circular(3),
                            border: Border.all(
                              color: AppColors.hairlineDivider,
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            'INSTANT',
                            style: GoogleFonts.dmMono(
                              fontSize: 8.5,
                              color: AppColors.deepLuxuryAccent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Virtual Account, QRIS, E-Wallet & Credit Card',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: AppColors.secondaryMutedText,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.lock_outline_rounded,
                size: 16,
                color: AppColors.secondaryMutedText,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.hairlineDivider),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.shield_outlined,
                size: 14,
                color: AppColors.secondaryMutedText,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '256-Bit SSL Encrypted & Official Bank Certified Integration',
                  style: GoogleFonts.dmMono(
                    fontSize: 8.5,
                    color: AppColors.secondaryMutedText,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAddAddressPrompt() {
    return InkWell(
      onTap: () => AddAddressSheet.show(context),
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.secondarySurface,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.hairlineDivider, width: 1.0),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.add_location_alt_outlined,
              color: AppColors.deepLuxuryAccent,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              '+ ADD SHIPPING ADDRESS',
              style: GoogleFonts.dmMono(
                fontSize: 11,
                color: AppColors.deepLuxuryAccent,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedAddressCard(
    UserAddressModel address,
    List<UserAddressModel> allAddresses,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.hairlineDivider, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    address.recipientName,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryTypographyInk,
                    ),
                  ),
                  if (address.isDefault) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.sageSurfaceTint,
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(
                          color: AppColors.hairlineDivider,
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        'DEFAULT',
                        style: GoogleFonts.dmMono(
                          fontSize: 8.5,
                          color: AppColors.deepLuxuryAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              InkWell(
                onTap: () => _showAddressSelectionModal(allAddresses),
                child: Text(
                  'CHANGE',
                  style: GoogleFonts.dmMono(
                    fontSize: 10.5,
                    color: AppColors.deepLuxuryAccent,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            address.phoneNumber,
            style: GoogleFonts.dmMono(
              fontSize: 11.5,
              color: AppColors.secondaryMutedText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            address.fullAddress,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: AppColors.primaryTypographyInk,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddressSelectionModal(List<UserAddressModel> addresses) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.primaryCanvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SELECT SHIPPING ADDRESS',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryTypographyInk,
                ),
              ),
              const SizedBox(height: 14),
              ...addresses.map((a) {
                final isSelected = ref.watch(selectedAddressIdProvider) == a.id;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: AppColors.secondarySurface,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.deepLuxuryAccent
                          : AppColors.hairlineDivider,
                      width: 1.0,
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 2,
                    ),
                    title: Text(
                      a.recipientName,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryTypographyInk,
                      ),
                    ),
                    subtitle: Text(
                      a.fullAddress,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: AppColors.secondaryMutedText,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.deepLuxuryAccent,
                            size: 19,
                          )
                        : null,
                    onTap: () {
                      ref.read(selectedAddressIdProvider.notifier).state = a.id;
                      Navigator.of(ctx).pop();
                    },
                  ),
                );
              }),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.deepLuxuryAccent,
                    side: const BorderSide(color: AppColors.hairlineDivider),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    AddAddressSheet.show(context);
                  },
                  child: Text(
                    '+ ADD NEW ADDRESS',
                    style: GoogleFonts.dmMono(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard({
    required AsyncValue<dynamic> cartAsync,
    required AsyncValue<dynamic> quoteAsync,
    required ShippingQuoteModel? selectedShipping,
    required NumberFormat currencyFormat,
    required AppLocalizations? l10n,
  }) {
    return Container(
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'INVOICE BREAKDOWN // ISSUE 01',
                style: GoogleFonts.dmMono(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: AppColors.secondaryMutedText,
                ),
              ),
              Text(
                'ESTIMATED',
                style: GoogleFonts.dmMono(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                  color: AppColors.secondaryMutedText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.hairlineDivider),
          const SizedBox(height: 12),

          // Subtotal
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n?.subtotal ?? 'Subtotal',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  color: AppColors.secondaryMutedText,
                ),
              ),
              cartAsync.maybeWhen(
                data: (cart) => Text(
                  currencyFormat.format(cart.subtotalDouble),
                  style: GoogleFonts.dmMono(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryTypographyInk,
                  ),
                ),
                orElse: () => Text(
                  '-',
                  style: GoogleFonts.dmMono(
                    fontSize: 13.5,
                    color: AppColors.primaryTypographyInk,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Shipping Fee
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n?.shippingFee ?? 'Shipping Fee',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  color: AppColors.secondaryMutedText,
                ),
              ),
              Text(
                selectedShipping != null
                    ? currencyFormat.format(selectedShipping.cost)
                    : '-',
                style: GoogleFonts.dmMono(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryTypographyInk,
                ),
              ),
            ],
          ),

          // Discount Row (if supported / quote provides)
          quoteAsync.maybeWhen(
            data: (quote) {
              if (quote != null && quote.discountAmount > 0) {
                return Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Voucher Discount',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          color: AppColors.primaryBrandAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '- ${currencyFormat.format(quote.discountAmount)}',
                        style: GoogleFonts.dmMono(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryBrandAccent,
                        ),
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            },
            orElse: () => const SizedBox.shrink(),
          ),

          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.hairlineDivider),
          const SizedBox(height: 12),

          // Total Final
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n?.estimatedTotal ?? 'Total Amount',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryTypographyInk,
                ),
              ),
              quoteAsync.maybeWhen(
                data: (quote) => Text(
                  quote != null
                      ? currencyFormat.format(quote.totalAmountDouble)
                      : '-',
                  style: GoogleFonts.dmMono(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepLuxuryAccent,
                  ),
                ),
                orElse: () => Text(
                  '-',
                  style: GoogleFonts.dmMono(
                    fontSize: 18,
                    color: AppColors.deepLuxuryAccent,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomPlaceOrderBar({
    required AsyncValue<dynamic> quoteAsync,
    required NumberFormat currencyFormat,
    required AppLocalizations? l10n,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      decoration: const BoxDecoration(
        color: AppColors.primaryCanvas,
        border: Border(
          top: BorderSide(color: AppColors.hairlineDivider, width: 1.0),
        ),
      ),
      child: SizedBox(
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
          onPressed: _isSubmitting ? null : _placeOrder,
          child: _isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primaryCanvas,
                  ),
                )
              : Text(
                  l10n?.placeOrder.toUpperCase() ?? 'PLACE ORDER',
                  style: GoogleFonts.dmMono(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                    color: AppColors.primaryCanvas,
                  ),
                ),
        ),
      ),
    );
  }
}

class _CourierOptionTile extends StatelessWidget {
  const _CourierOptionTile({
    required this.option,
    required this.isSelected,
    required this.currencyFormat,
    required this.onTap,
  });

  final ShippingQuoteModel option;
  final bool isSelected;
  final NumberFormat currencyFormat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.sageSurfaceTint
                : AppColors.secondarySurface,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: isSelected
                  ? AppColors.deepLuxuryAccent
                  : AppColors.hairlineDivider,
              width: 1.0,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isSelected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                size: 18,
                color: isSelected
                    ? AppColors.deepLuxuryAccent
                    : AppColors.secondaryMutedText,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${option.courierCode} - ${option.serviceName}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryTypographyInk,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryCanvas,
                            borderRadius: BorderRadius.circular(3),
                            border: Border.all(
                              color: AppColors.hairlineDivider,
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            option.etd,
                            style: GoogleFonts.dmMono(
                              fontSize: 9.0,
                              color: AppColors.deepLuxuryAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      option.description,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: AppColors.secondaryMutedText,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                currencyFormat.format(option.cost),
                style: GoogleFonts.dmMono(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepLuxuryAccent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
