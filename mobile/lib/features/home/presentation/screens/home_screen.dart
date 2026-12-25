import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/image_url_resolver.dart';
import '../../../../design/design.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../stylist/presentation/providers/stylist_providers.dart';
import '../../../wardrobe/data/models/wardrobe_item_model.dart';
import '../../../wardrobe/presentation/providers/wardrobe_list_controller.dart';
import '../widgets/home_editorial_header.dart';
import '../widgets/home_outfit_feature.dart';
import '../widgets/home_wardrobe_summary.dart';

/// Wardrobe Sense Home Screen — Light Sage Luxury Editorial.
///
/// Renders only authentic wardrobe/outfit data, non-overlapping outfit spreads,
/// readable WCAG AA ink contrast, and a responsive editorial measure (`<= 1120px`).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _formatEditorialDate() {
    final now = DateTime.now();
    const months = [
      'JANUARY',
      'FEBRUARY',
      'MARCH',
      'APRIL',
      'MAY',
      'JUNE',
      'JULY',
      'AUGUST',
      'SEPTEMBER',
      'OCTOBER',
      'NOVEMBER',
      'DECEMBER',
    ];
    return '${months[now.month - 1]} ${now.day}, ${now.year}';
  }

  String _greetingTime() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Widget _editorialWidth(Widget child) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    final displayName = authState is AuthStateAuthenticated
        ? authState.displayName ?? 'Curator'
        : 'Curator';
    final userId = authState.userId;

    final wardrobeState = userId != null
        ? ref.watch(wardrobeListControllerProvider(userId))
        : null;

    final items =
        wardrobeState?.asData?.value.items ?? const <WardrobeItemModel>[];
    final totalCount = wardrobeState?.asData?.value.total ?? items.length;
    final hasWardrobeError = wardrobeState?.hasError ?? false;

    final gapsAsync = ref.watch(wardrobeGapsProvider);
    final savedOutfitsAsync = ref.watch(savedOutfitsProvider);
    final savedOutfits = savedOutfitsAsync.asData?.value ?? const [];

    final topPadding = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppColors.primaryCanvas,
      body: RefreshIndicator(
        color: AppColors.deepLuxuryAccent,
        backgroundColor: AppColors.primaryCanvas,
        edgeOffset: topPadding + 56,
        onRefresh: () async {
          if (userId != null) {
            await Future.wait([
              ref
                  .read(wardrobeListControllerProvider(userId).notifier)
                  .refresh(),
              ref.refresh(wardrobeGapsProvider.future),
              ref.refresh(savedOutfitsProvider.future),
            ]);
          }
        },
        child: FocusTraversalGroup(
          policy: ReadingOrderTraversalPolicy(),
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: StickyHomeMastheadDelegate(
                  topPadding: topPadding,
                  onProfile: () => context.go('/profile'),
                ),
              ),
              SliverToBoxAdapter(
                child: _editorialWidth(
                  HomeGreetingHeader(
                    greeting: _greetingTime(),
                    displayName: displayName,
                    formattedDate: _formatEditorialDate(),
                    totalPieces: totalCount,
                    savedLookCount: savedOutfits.length,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: _editorialWidth(
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: HomeOutfitFeature(
                      items: items,
                      savedOutfits: savedOutfits,
                      userId: userId,
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 28)),
              SliverToBoxAdapter(
                child: _editorialWidth(
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: HomeWardrobeSummary(
                      items: items,
                      totalCount: totalCount,
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 28)),
              SliverToBoxAdapter(
                child: _editorialWidth(
                  _EditorsNoteSection(
                    totalItems: totalCount,
                    gapsAsync: gapsAsync,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
              SliverToBoxAdapter(
                child: _editorialWidth(
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'YOUR CLOSET',
                                style: AppType.label(
                                  size: 11,
                                  weight: FontWeight.w700,
                                  tracking: 1.4,
                                  color: AppColors.secondaryMutedText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Recent Pieces',
                                style: AppType.heading(28, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
                              ),
                            ],
                          ),
                        ),
                        Pressable(
                          semanticLabel: 'View all wardrobe items ($totalCount)',
                          focusRadius: AppRadius.xs,
                          onTap: () => context.go('/wardrobe'),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 44),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'View All ($totalCount)',
                                  style: AppType.label(
                                    size: 11.5,
                                    weight: FontWeight.w700,
                                    tracking: 0.7,
                                    color: AppColors.sageInk,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 14,
                                  color: AppColors.sageInk,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 14)),
              SliverToBoxAdapter(
                child: _editorialWidth(
                  _DigitalWardrobeCarousel(
                    items: items,
                    userId: userId,
                    isLoading: wardrobeState?.isLoading ?? false,
                    hasError: hasWardrobeError,
                    onRetry: userId == null
                        ? null
                        : () => ref
                              .read(wardrobeListControllerProvider(userId).notifier)
                              .refresh(),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
              SliverToBoxAdapter(
                child: _editorialWidth(
                  _QuickActionsSection(userId: userId),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 36)),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditorsNoteSection extends StatelessWidget {
  const _EditorsNoteSection({
    required this.totalItems,
    required this.gapsAsync,
  });

  final int totalItems;
  final AsyncValue<dynamic> gapsAsync;

  @override
  Widget build(BuildContext context) {
    final liveSummary = gapsAsync.asData?.value.summary?.toString().trim();
    final hasLiveSummary = liveSummary != null && liveSummary.isNotEmpty;

    final String quote;
    if (hasLiveSummary) {
      quote = liveSummary;
    } else if (totalItems == 0) {
      quote =
          'Your wardrobe is empty. Add your everyday essentials to track rotation and surface gap suggestions.';
    } else {
      quote =
          '$totalItems ${totalItems == 1 ? 'garment is' : 'garments are'} active in your wardrobe.';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: const BoxDecoration(
          border: Border.symmetric(
            horizontal: BorderSide(color: AppColors.hairlineDivider, width: 0.9),
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(
                  'WARDROBE NOTE',
                  style: AppType.label(
                    size: 11,
                    weight: FontWeight.w700,
                    tracking: 1.4,
                    color: AppColors.secondaryMutedText,
                  ),
                ),
                Text(
                  '$totalItems PIECES',
                  style: AppType.label(
                    size: 11,
                    weight: FontWeight.w600,
                    tracking: 1.0,
                    color: AppColors.secondaryMutedText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              quote,
              style: AppType.heading(22, weight: FontWeight.w500, color: AppColors.primaryTypographyInk, height: 1.35, italic: true),
            ),
            const SizedBox(height: 14),
            AppButton(
              label: 'Open Stylist',
              variant: AppButtonVariant.outline,
              expand: false,
              onPressed: () => context.go('/stylist'),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionsSection extends StatelessWidget {
  const _QuickActionsSection({required this.userId});

  final String? userId;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SHORTCUTS',
            style: AppType.label(
              size: 11,
              weight: FontWeight.w700,
              tracking: 1.4,
              color: AppColors.secondaryMutedText,
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final stackCards = constraints.maxWidth < 460;
              final addCard = _ActionTileCard(
                icon: Icons.add_a_photo_outlined,
                title: 'Add Garment',
                subtitle: 'Catalog a new piece from your closet',
                onTap: () => context.push('/wardrobe/add', extra: userId),
              );
              final shopCard = _ActionTileCard(
                icon: Icons.shopping_bag_outlined,
                title: 'Browse Catalog',
                subtitle: 'Explore curated pieces that match your wardrobe',
                onTap: () => context.go('/shop'),
              );

              if (stackCards) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    addCard,
                    const SizedBox(height: 12),
                    shopCard,
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: addCard),
                  const SizedBox(width: 14),
                  Expanded(child: shopCard),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ActionTileCard extends StatelessWidget {
  const _ActionTileCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      semanticLabel: '$title: $subtitle',
      focusRadius: AppRadius.xs,
      scale: 0.985,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 112),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.secondarySurface,
          borderRadius: BorderRadius.circular(AppRadius.xs),
          border: Border.all(color: AppColors.hairlineDivider, width: 0.9),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primaryCanvas,
                borderRadius: BorderRadius.circular(AppRadius.xs),
                border: Border.all(color: AppColors.hairlineDivider),
              ),
              child: Icon(
                icon,
                size: 20,
                color: AppColors.deepLuxuryAccent,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: AppType.heading(20, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.body(12.5, color: AppColors.secondaryMutedText, height: 1.35),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.secondaryMutedText,
            ),
          ],
        ),
      ),
    );
  }
}

class _DigitalWardrobeCarousel extends StatelessWidget {
  const _DigitalWardrobeCarousel({
    required this.items,
    required this.userId,
    required this.isLoading,
    required this.hasError,
    this.onRetry,
  });

  final List<WardrobeItemModel> items;
  final String? userId;
  final bool isLoading;
  final bool hasError;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoading && items.isEmpty) {
      return SizedBox(
        height: 280,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: 3,
          separatorBuilder: (_, _) => const SizedBox(width: 14),
          itemBuilder: (_, _) => Container(
            width: 185,
            decoration: BoxDecoration(
              color: AppColors.secondarySurface,
              borderRadius: BorderRadius.circular(AppRadius.xs),
              border: Border.all(color: AppColors.hairlineDivider),
            ),
          ),
        ),
      );
    }

    if (hasError && items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.secondarySurface,
            borderRadius: BorderRadius.circular(AppRadius.xs),
            border: Border.all(color: AppColors.hairlineDivider),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 26,
                color: AppColors.secondaryMutedText,
              ),
              const SizedBox(height: 10),
              Text(
                'Unable to load recent pieces',
                style: AppType.heading(22, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
              ),
              const SizedBox(height: 14),
              if (onRetry != null)
                AppButton(
                  label: 'Try Again',
                  variant: AppButtonVariant.outline,
                  expand: false,
                  onPressed: onRetry,
                ),
            ],
          ),
        ),
      );
    }

    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.secondarySurface,
            borderRadius: BorderRadius.circular(AppRadius.xs),
            border: Border.all(color: AppColors.hairlineDivider, width: 0.9),
          ),
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
          child: Column(
            children: [
              const Icon(
                Icons.checkroom_outlined,
                size: 28,
                color: AppColors.secondaryMutedText,
              ),
              const SizedBox(height: 10),
              Text(
                'No Garments Yet',
                style: AppType.heading(24, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
              ),
              const SizedBox(height: 6),
              Text(
                'Add your first wardrobe pieces to see them organized here.',
                textAlign: TextAlign.center,
                style: AppType.body(13, color: AppColors.secondaryMutedText),
              ),
              const SizedBox(height: 16),
              AppButton(
                label: 'Add First Piece',
                variant: AppButtonVariant.filled,
                expand: false,
                onPressed: () => context.push('/wardrobe/add', extra: userId),
              ),
            ],
          ),
        ),
      );
    }

    final displayItems = items.length > 10 ? items.sublist(0, 10) : items;

    return SizedBox(
      height: 286,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: displayItems.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, index) => SizedBox(
          width: 185,
          child: _WardrobeCarouselCard(
            item: displayItems[index],
            userId: userId,
          ),
        ),
      ),
    );
  }
}

class _WardrobeCarouselCard extends StatelessWidget {
  const _WardrobeCarouselCard({
    required this.item,
    required this.userId,
  });

  final WardrobeItemModel item;
  final String? userId;

  @override
  Widget build(BuildContext context) {
    final rawImageUrl = item.images.isNotEmpty
        ? (item.images.first.url ?? item.images.first.objectKey)
        : null;
    final resolved = rawImageUrl != null ? resolveImageUrl(rawImageUrl) : null;

    return Pressable(
      semanticLabel: item.name,
      focusRadius: AppRadius.xs,
      scale: 0.98,
      onTap: () => context.push('/wardrobe/${item.id}', extra: userId),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.secondarySurface,
          borderRadius: BorderRadius.circular(AppRadius.xs),
          border: Border.all(color: AppColors.hairlineDivider, width: 0.9),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: AppColors.primaryCanvas,
                    child: AppNetworkImage(
                      rawUrl: resolved,
                      fit: BoxFit.cover,
                      placeholder: const ColoredBox(
                        color: AppColors.primaryCanvas,
                        child: Center(
                          child: Icon(
                            Icons.checkroom_outlined,
                            size: 26,
                            color: AppColors.sageInk,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (item.isFavorite)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primaryCanvas.withValues(alpha: 0.94),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.controlBorder),
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          size: 12,
                          color: AppColors.deepLuxuryAccent,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.heading(17, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    (item.brand != null && item.brand!.trim().isNotEmpty)
                        ? '${item.brand!.toUpperCase()} · ${item.category.name.toUpperCase()}'
                        : item.category.name.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.label(
                      size: 10.5,
                      color: AppColors.secondaryMutedText,
                      tracking: 0.7,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
