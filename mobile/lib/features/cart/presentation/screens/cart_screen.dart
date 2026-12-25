import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/image_url_resolver.dart';
import '../../../../design/design.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/feedback/loading_state.dart';
import '../../data/models/cart_item_model.dart';
import '../../data/models/cart_model.dart';
import '../providers/cart_providers.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final Set<String> _pendingItemIds = <String>{};
  bool _isClearing = false;

  Future<void> _runCartAction(
    String? itemId,
    Future<void> Function() action,
  ) async {
    if (_isClearing) return;
    if (itemId != null && _pendingItemIds.contains(itemId)) return;

    setState(() {
      if (itemId != null) {
        _pendingItemIds.add(itemId);
      } else {
        _isClearing = true;
      }
    });

    try {
      await action();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to update bag: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          if (itemId != null) {
            _pendingItemIds.remove(itemId);
          } else {
            _isClearing = false;
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
        leadingWidth: 64,
        leading: EditorialBackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/shop');
            }
          },
        ),
        title: Text(
          l10n?.shoppingBag.toUpperCase() ?? 'SHOPPING BAG',
          style: AppType.label(size: 11, color: AppColors.primaryTypographyInk, weight: FontWeight.w700, tracking: 2.0),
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
                            style: AppType.heading(22, weight: FontWeight.w700, color: AppColors.primaryTypographyInk),
                          ),
                          content: Text(
                            'Are you sure you want to remove all items from your bag?',
                            style: AppType.body(13.5, color: AppColors.secondaryMutedText),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(false),
                              child: Text(
                                'Cancel',
                                style: AppType.label(size: 12, color: AppColors.secondaryMutedText),
                              ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(true),
                              child: Text(
                                'Clear',
                                style: AppType.label(size: 12, color: AppColors.deepLuxuryAccent, weight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        _runCartAction(
                          null,
                          () => ref.read(cartNotifierProvider.notifier).clearCart(),
                        );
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
                style: AppType.body(14, color: AppColors.secondaryMutedText),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () =>
                    ref.read(cartNotifierProvider.notifier).refreshCart(),
                child: Text(
                  'Retry',
                  style: AppType.label(size: 12, color: AppColors.deepLuxuryAccent, weight: FontWeight.w700),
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

          return LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= 900;

              Widget buildItemList({EdgeInsetsGeometry? padding}) {
                return ListView.separated(
                  padding: padding ?? const EdgeInsets.fromLTRB(20, 12, 20, 120),
                  itemCount: cart.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = cart.items[index];
                    final isBusy =
                        _isClearing || _pendingItemIds.contains(item.id);
                    return _CartItemTile(
                      item: item,
                      isBusy: isBusy,
                      currencyFormat: currencyFormat,
                      onIncrement: () {
                        HapticFeedback.lightImpact();
                        _runCartAction(
                          item.id,
                          () => ref
                              .read(cartNotifierProvider.notifier)
                              .updateQuantity(
                                cartItemId: item.id,
                                quantity: item.quantity + 1,
                              ),
                        );
                      },
                      onDecrement: () {
                        HapticFeedback.lightImpact();
                        _runCartAction(
                          item.id,
                          () => item.quantity > 1
                              ? ref
                                  .read(cartNotifierProvider.notifier)
                                  .updateQuantity(
                                    cartItemId: item.id,
                                    quantity: item.quantity - 1,
                                  )
                              : ref
                                  .read(cartNotifierProvider.notifier)
                                  .removeItem(item.id),
                        );
                      },
                      onDelete: () {
                        HapticFeedback.mediumImpact();
                        _runCartAction(
                          item.id,
                          () => ref
                              .read(cartNotifierProvider.notifier)
                              .removeItem(item.id),
                        );
                      },
                    );
                  },
                );
              }

              if (isDesktop) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(28, 16, 28, 28),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 7,
                            child: buildItemList(
                              padding: const EdgeInsets.only(bottom: 40),
                            ),
                          ),
                          const SizedBox(width: 28),
                          SizedBox(
                            width: 360,
                            child: _buildDesktopSummaryCard(
                              context,
                              cart,
                              currencyFormat,
                              l10n,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return Column(
                children: [
                  Expanded(child: buildItemList()),
                  _buildBottomBar(context, cart, currencyFormat, l10n),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildDesktopSummaryCard(
    BuildContext context,
    CartModel cart,
    NumberFormat currencyFormat,
    AppLocalizations? l10n,
  ) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.hairlineDivider),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ORDER SUMMARY',
                style: AppType.label(size: 10.5, color: AppColors.sageInk, weight: FontWeight.w700, tracking: 1.4),
              ),
              Text(
                '${cart.totalItems} ${cart.totalItems == 1 ? 'item' : 'items'}',
                style: AppType.body(12, color: AppColors.secondaryMutedText),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.hairlineDivider),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n?.subtotal ?? 'Subtotal',
                style: AppType.body(14, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
              ),
              Text(
                currencyFormat.format(cart.subtotalDouble),
                style: AppType.label(size: 18, color: AppColors.deepLuxuryAccent, weight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Shipping calculated during checkout.',
            style: AppType.body(12, color: AppColors.secondaryMutedText),
          ),
          const SizedBox(height: 20),
          AppButton(
            label: l10n?.proceedToCheckout.toUpperCase() ?? 'PROCEED TO CHECKOUT',
            height: 50,
            onPressed: cart.items.any(
              (i) => !i.isAvailable || i.quantity > i.availableStock,
            )
                ? null
                : () {
                    HapticFeedback.mediumImpact();
                    context.push('/checkout');
                  },
          ),
        ],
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.subtotal.toUpperCase() ?? 'SUBTOTAL',
                        style: AppType.label(size: 10, color: AppColors.secondaryMutedText, weight: FontWeight.w700, tracking: 1.4),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${cart.totalItems} ${cart.totalItems == 1 ? 'item' : 'items'}',
                        style: AppType.body(12.5, color: AppColors.secondaryMutedText),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      currencyFormat.format(cart.subtotalDouble),
                      style: AppType.label(size: 19, color: AppColors.deepLuxuryAccent, weight: FontWeight.w800, tracking: 0.5),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppButton(
              label: l10n?.proceedToCheckout.toUpperCase() ??
                  'PROCEED TO CHECKOUT',
              height: 50,
              onPressed: cart.items.any(
                (i) => !i.isAvailable || i.quantity > i.availableStock,
              )
                  ? null
                  : () {
                      HapticFeedback.mediumImpact();
                      context.push('/checkout');
                    },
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
    required this.isBusy,
    required this.currencyFormat,
    required this.onIncrement,
    required this.onDecrement,
    required this.onDelete,
  });

  final CartItemModel item;
  final bool isBusy;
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
                        style: AppType.label(size: 9.0, color: AppColors.secondaryMutedText, weight: FontWeight.w700, tracking: 1.4),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      onPressed: isBusy ? null : onDelete,
                      tooltip: 'Remove ${item.productName}',
                      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                      padding: const EdgeInsets.all(10),
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: AppColors.secondaryMutedText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  item.productName,
                  style: AppType.body(14, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.label(size: 9.0, color: AppColors.deepLuxuryAccent, weight: FontWeight.w600),
                  ),
                ),
                if (!item.isAvailable || item.quantity > item.availableStock)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      !item.isAvailable
                          ? 'Currently unavailable — remove to checkout'
                          : 'Only ${item.availableStock} left in stock',
                      style: AppType.body(11.5, weight: FontWeight.w600, color: AppColors.danger),
                    ),
                  ),
                const SizedBox(height: 12),

                // Price & Stepper
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      currencyFormat.format(item.lineTotalDouble),
                      style: AppType.label(size: 13.5, color: AppColors.deepLuxuryAccent, weight: FontWeight.w700),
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
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildStepperButton(
                            icon: item.quantity == 1
                                ? Icons.delete_outline_rounded
                                : Icons.remove_rounded,
                            tooltip: item.quantity == 1
                                ? 'Remove item'
                                : 'Decrease quantity',
                            onTap: isBusy ? null : onDecrement,
                          ),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              '${item.quantity}',
                              style: AppType.label(size: 12, color: AppColors.primaryTypographyInk, weight: FontWeight.w700),
                            ),
                          ),
                          _buildStepperButton(
                            icon: Icons.add_rounded,
                            tooltip: 'Increase quantity',
                            onTap: (isBusy ||
                                    !item.isAvailable ||
                                    item.quantity >= item.availableStock)
                                ? null
                                : onIncrement,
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
    required String tooltip,
    required VoidCallback? onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: Icon(
              icon,
              size: 16,
              color: onTap == null
                  ? AppColors.secondaryMutedText.withValues(alpha: 0.45)
                  : AppColors.deepLuxuryAccent,
            ),
          ),
        ),
      ),
    );
  }
}
