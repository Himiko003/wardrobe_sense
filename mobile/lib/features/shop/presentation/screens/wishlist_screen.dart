import 'dart:math' as math;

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

  Widget _editorialWidth(Widget child) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlistAsync = ref.watch(wishlistNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.primaryCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.primaryCanvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 64,
        leading: EditorialBackButton(
          onPressed: () => context.pop(),
        ),
        title: Text(
          'WISHLIST',
          style: AppType.label(
            size: 11.5,
            tracking: 1.8,
            weight: FontWeight.w700,
            color: AppColors.primaryTypographyInk,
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
                    'Save pieces from the catalog to compare prices and revisit later.',
                actionLabel: 'Explore Collection',
                onAction: () => context.go('/shop'),
              ),
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final availableWidth = math.min(constraints.maxWidth, 1120.0);
              final crossAxisCount = availableWidth >= 900
                  ? 4
                  : availableWidth >= 560
                      ? 3
                      : 2;
              const spacing = 14.0;
              final tileWidth =
                  (availableWidth - 40.0 - (spacing * (crossAxisCount - 1))) /
                      crossAxisCount;
              final textScale = MediaQuery.textScalerOf(context).scale(1.0);
              final mainAxisExtent =
                  tileWidth * (4 / 3) + 86.0 * textScale.clamp(1.0, 1.45);

              return RefreshIndicator(
                color: AppColors.deepLuxuryAccent,
                backgroundColor: AppColors.primaryCanvas,
                onRefresh: () async {
                  ref.invalidate(wishlistNotifierProvider);
                },
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  slivers: [
                    SliverToBoxAdapter(
                      child: _editorialWidth(
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${items.length} ${items.length == 1 ? 'PIECE' : 'PIECES'} SAVED',
                                  style: AppType.label(
                                    size: 11,
                                    tracking: 1.1,
                                    weight: FontWeight.w700,
                                    color: AppColors.secondaryMutedText,
                                  ),
                                ),
                              ),
                              Text(
                                'Saved pieces',
                                style: AppType.body(
                                  12.5,
                                  color: AppColors.secondaryMutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: _editorialWidth(
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: items.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: spacing,
                              mainAxisSpacing: 22,
                              mainAxisExtent: mainAxisExtent,
                            ),
                            itemBuilder: (context, index) {
                              final product = items[index].product;
                              return ProductCard(
                                product: product,
                                onTap: () =>
                                    context.push('/shop/product/${product.id}'),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 36)),
                  ],
                ),
              );
            },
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
