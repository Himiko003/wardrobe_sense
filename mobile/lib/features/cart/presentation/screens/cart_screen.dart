import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/image_url_resolver.dart';
import '../../../../design/design.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/feedback/loading_state.dart';
import '../../data/models/cart_item_model.dart';
import '../../data/models/cart_model.dart';
import '../providers/cart_providers.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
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
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/shop');
                }
              },
            ),
          ),
        ),
        title: Text(
          l10n?.shoppingBag.toUpperCase() ?? 'SHOPPING BAG',
          style: GoogleFonts.dmMono(
            fontSize: 11,
            color: AppColors.primaryTypographyInk,
            fontWeight: FontWeight.w700,
            letterSpacing: 2.0,
          ),
        ),
        centerTitle: true,
        actions: [
          cartAsync.maybeWhen(
            data: (cart) => cart.items.isNotEmpty
                ? IconButton(
                    icon: const Icon(
                      Icons.delete_sweep_outlined,
                      color: AppColors.secondaryMutedText,
                      size: 20,
                    ),
                    tooltip: 'Clear Bag',
                    onPressed: () async {
                      HapticFeedback.mediumImpact();
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: AppColors.primaryCanvas,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                            side: const BorderSide(
                              color: AppColors.hairlineDivider,
                            ),
                          ),
                          title: Text(
                            'Clear Bag',
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryTypographyInk,
                            ),
                          ),
                          content: Text(
                            'Are you sure you want to remove all items from your bag?',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              color: AppColors.secondaryMutedText,
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(false),
                              child: Text(
                                'Cancel',
                                style: GoogleFonts.dmMono(
                                  fontSize: 12,
                                  color: AppColors.secondaryMutedText,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(true),
                              child: Text(
                                'Clear',
                                style: GoogleFonts.dmMono(
                                  fontSize: 12,
                                  color: AppColors.deepLuxuryAccent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        ref.read(cartNotifierProvider.notifier).clearCart();
                      }
                    },
                  )
                : const SizedBox.shrink(),
            orElse: () => const SizedBox.shrink(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: cartAsync.when(
        loading: () => const Center(child: LoadingState()),
        error: (err, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AppColors.deepLuxuryAccent,
                size: 38,
              ),
              const SizedBox(height: 12),
              Text(
                'Unable to load shopping bag',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: AppColors.secondaryMutedText,
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () =>
                    ref.read(cartNotifierProvider.notifier).refreshCart(),
                child: Text(
                  'Retry',
                  style: GoogleFonts.dmMono(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepLuxuryAccent,
                  ),
                ),
              ),
            ],
          ),
        ),
        data: (cart) {
          if (cart.items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: EmptyState(
                  icon: Icons.shopping_bag_outlined,
                  title: l10n?.bagEmptyTitle ?? 'Your Bag is Empty',
                  message: l10n?.bagEmptySubtitle ??
                      'Explore curated pieces tailored to complete your existing wardrobe.',
                  actionLabel: l10n?.exploreCatalog ?? 'Explore Catalog',
                  onAction: () => context.go('/shop'),
                ),
              ),
            );
          }

          return Column(
            children: [
              // Items List on Warm Ivory Paper
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
                  itemCount: cart.items.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = cart.items[index];
                    return _CartItemTile(
                      item: item,
                      currencyFormat: currencyFormat,
                      onIncrement: () {
                        HapticFeedback.lightImpact();
                        ref
                            .read(cartNotifierProvider.notifier)
                            .updateQuantity(
                              cartItemId: item.id,
                              quantity: item.quantity + 1,
                            );
                      },
                      onDecrement: () {
                        HapticFeedback.lightImpact();
                        if (item.quantity > 1) {
                          ref
                              .read(cartNotifierProvider.notifier)
                              .updateQuantity(
                                cartItemId: item.id,
                                quantity: item.quantity - 1,
                              );
                        } else {
                          ref
                              .read(cartNotifierProvider.notifier)
                              .removeItem(item.id);
                        }
                      },
                      onDelete: () {
                        HapticFeedback.mediumImpact();
                        ref
                            .read(cartNotifierProvider.notifier)
                            .removeItem(item.id);
                      },
                    );
                  },
                ),
              ),

              // Bottom Checkout Invoice Bar
              _buildBottomBar(context, cart, currencyFormat, l10n),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    CartModel cart,
    NumberFormat currencyFormat,
    AppLocalizations? l10n,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: const BoxDecoration(
        color: AppColors.primaryCanvas,
        border: Border(
          top: BorderSide(
            color: AppColors.hairlineDivider,
            width: 1.0,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'INVOICE PREVIEW // ISSUE 01',
                  style: GoogleFonts.dmMono(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                    color: AppColors.secondaryMutedText,
                  ),
                ),
                Text(
                  '${cart.totalItems} PIECES',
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
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n?.subtotal.toUpperCase() ?? 'SUBTOTAL',
                      style: GoogleFonts.dmMono(
                        fontSize: 9.5,
                        color: AppColors.secondaryMutedText,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${cart.totalItems} pieces',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: AppColors.secondaryMutedText,
                      ),
                    ),
                  ],
                ),
                Text(
                  currencyFormat.format(cart.subtotalDouble),
                  style: GoogleFonts.dmMono(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepLuxuryAccent,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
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
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                ),
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  context.push('/checkout');
                },
                child: Text(
                  l10n?.proceedToCheckout.toUpperCase() ??
                      'PROCEED TO CHECKOUT',
                  style: GoogleFonts.dmMono(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                    color: AppColors.primaryCanvas,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({
    required this.item,
    required this.currencyFormat,
    required this.onIncrement,
    required this.onDecrement,
    required this.onDelete,
  });

  final CartItemModel item;
  final NumberFormat currencyFormat;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: AppColors.hairlineDivider,
          width: 1.0,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Preview on Warm Stone frame
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: Container(
              width: 78,
              height: 98,
              color: AppColors.primaryCanvas,
              child: resolveImageUrl(item.imageUrl) != null
                  ? CachedNetworkImage(
                      imageUrl: resolveImageUrl(item.imageUrl)!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: AppColors.primaryCanvas,
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.deepLuxuryAccent,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: AppColors.primaryCanvas,
                        child: const Icon(
                          Icons.checkroom_outlined,
                          color: AppColors.secondaryMutedText,
                          size: 26,
                        ),
                      ),
                    )
                  : Container(
                      color: AppColors.primaryCanvas,
                      child: const Icon(
                        Icons.checkroom_outlined,
                        color: AppColors.secondaryMutedText,
                        size: 26,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 14),

          // Details & Controls
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.brandName.toUpperCase(),
                        style: GoogleFonts.dmMono(
                          fontSize: 9.0,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          color: AppColors.secondaryMutedText,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    InkWell(
                      onTap: onDelete,
                      borderRadius: BorderRadius.circular(20),
                      child: const Padding(
                        padding: EdgeInsets.all(4.0),
                        child: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: AppColors.secondaryMutedText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  item.productName,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryTypographyInk,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),

                // Size and Color Badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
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
                      fontSize: 9.0,
                      color: AppColors.deepLuxuryAccent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Price & Stepper
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      currencyFormat.format(item.lineTotalDouble),
                      style: GoogleFonts.dmMono(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepLuxuryAccent,
                      ),
                    ),

                    // Stepper
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.primaryCanvas,
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(
                          color: AppColors.hairlineDivider,
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        children: [
                          _buildStepperButton(
                            icon: item.quantity == 1
                                ? Icons.delete_outline_rounded
                                : Icons.remove_rounded,
                            onTap: onDecrement,
                          ),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 9),
                            child: Text(
                              '${item.quantity}',
                              style: GoogleFonts.dmMono(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryTypographyInk,
                              ),
                            ),
                          ),
                          _buildStepperButton(
                            icon: Icons.add_rounded,
                            onTap: onIncrement,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepperButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(3),
      child: Padding(
        padding: const EdgeInsets.all(5.0),
        child: Icon(
          icon,
          size: 14,
          color: AppColors.deepLuxuryAccent,
        ),
      ),
    );
  }
}
