import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../design/design.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/feedback/error_state.dart';
import '../../../../shared/widgets/feedback/loading_state.dart';
import '../providers/shop_providers.dart';
import '../widgets/product_card.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlistAsync = ref.watch(wishlistNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.pureWhite,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.subtleBorder),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.softBlack, size: 20),
              tooltip: 'Back',
              onPressed: () => context.pop(),
            ),
          ),
        ),
        title: Text(
          'WISHLIST',
          style: AppType.label(
            size: 11,
            tracking: 2.0,
            weight: FontWeight.w800,
            color: AppColors.softBlack,
          ),
        ),
      ),
      body: wishlistAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: EmptyState(
                icon: Icons.favorite_border_outlined,
                title: 'Your wishlist is empty',
                message:
                    'Save pieces that complement your wardrobe to track prices and pair with your outfits.',
                actionLabel: 'Explore Collection',
                onAction: () => context.go('/shop'),
              ),
            );
          }

          return RefreshIndicator(
            color: AppColors.acid,
            backgroundColor: AppColors.raised,
            onRefresh: () async {
              ref.invalidate(wishlistNotifierProvider);
            },
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${items.length} ${items.length == 1 ? 'PIECE' : 'PIECES'} SAVED',
                            style: AppType.label(
                              size: 11,
                              tracking: 1.2,
                              weight: FontWeight.w700,
                              color: AppColors.boneDim,
                            ),
                          ),
                        ),
                        Text(
                          'Ranked by compatibility',
                          style: AppType.body(
                            12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 20,
                      childAspectRatio: 0.60,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final wishlistItem = items[index];
                        final product = wishlistItem.product;

                        return ProductCard(
                          product: product,
                          onTap: () =>
                              context.push('/shop/product/${product.id}'),
                        );
                      },
                      childCount: items.length,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: 100),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(
          child: LoadingState(message: 'Loading saved pieces...'),
        ),
        error: (error, _) => Center(
          child: ErrorState(
            title: 'Unable to load wishlist',
            message: error.toString(),
            onRetry: () => ref.refresh(wishlistNotifierProvider),
          ),
        ),
      ),
    );
  }
}
