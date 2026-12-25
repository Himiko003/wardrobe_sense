import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/image_url_resolver.dart';
import '../../../../design/design.dart';
import '../../../../shared/widgets/dialogs/confirm_dialog.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/feedback/loading_state.dart';
import '../providers/stylist_providers.dart';

class SavedOutfitsScreen extends ConsumerWidget {
  const SavedOutfitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedState = ref.watch(savedOutfitsProvider);
    final notifier = ref.read(savedOutfitsProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.primaryCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.primaryCanvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leadingWidth: 64,
        leading: EditorialBackButton(
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Saved Looks',
          style: AppType.display(
            24,
            color: AppColors.primaryTypographyInk,
          ),
        ),
        actions: [
          GlassIconButton(
            icon: Icons.refresh,
            tooltip: 'Refresh saved looks',
            size: 40,
            onPressed: () => notifier.refresh(),
          ),
          const SizedBox(width: 14),
        ],
      ),
      body: savedState.when(
        loading: () => const LoadingState(message: 'Loading saved looks...'),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Failed to load saved looks.',
                  style: AppType.body(14, color: AppColors.danger, weight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: 'Retry',
                  expand: false,
                  onPressed: () => notifier.refresh(),
                ),
              ],
            ),
          ),
        ),
        data: (outfits) {
          if (outfits.isEmpty) {
            return EmptyState(
              title: 'No Saved Looks Yet',
              message:
                  'Generate outfits in AI Stylist and bookmark your favorites to revisit them here.',
              actionLabel: 'Open AI Stylist',
              onAction: () => context.pop(),
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final isTabletOrDesktop = constraints.maxWidth >= 760;

              Widget buildOutfitCard(int index) {
                final outfit = outfits[index];
                return Container(
                  decoration: BoxDecoration(
                    color: AppColors.secondarySurface,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    border: Border.all(color: AppColors.hairlineDivider),
                  ),
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              outfit.name ?? 'Custom Look',
                              style: AppType.heading(22, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
                            ),
                          ),
                          IconButton(
                            tooltip: outfit.isFavorite ? 'Remove favorite' : 'Favorite look',
                            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                            onPressed: () {
                              notifier.toggleFavorite(
                                outfit.id,
                                !outfit.isFavorite,
                              );
                            },
                            icon: Icon(
                              outfit.isFavorite
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                              color: outfit.isFavorite
                                  ? AppColors.deepLuxuryAccent
                                  : AppColors.secondaryMutedText,
                              size: 22,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Delete saved look',
                            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                            onPressed: () async {
                              final confirmed = await ConfirmDialog.show(
                                context,
                                title: 'Delete Saved Look',
                                message:
                                    'Are you sure you want to remove this look from your saved collection?',
                                confirmLabel: 'Delete',
                                isDestructive: true,
                              );
                              if (confirmed) {
                                await notifier.deleteOutfit(outfit.id);
                              }
                            },
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.secondaryMutedText,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      if (outfit.explanation != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          outfit.explanation!,
                          style: AppType.body(
                            13,
                            color: AppColors.secondaryMutedText,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      // Horizontal Garment Thumbnails
                      SizedBox(
                        height: 58,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: outfit.items.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 10),
                          itemBuilder: (context, iIndex) {
                            final item = outfit.items[iIndex];
                            return Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                color: AppColors.primaryCanvas,
                                borderRadius: BorderRadius.circular(AppRadius.xs),
                                border: Border.all(color: AppColors.hairlineDivider),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: resolveImageUrl(item.imageUrl) != null
                                  ? Image.network(
                                      resolveImageUrl(item.imageUrl)!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) {
                                        return Center(
                                          child: Text(
                                            item.slot.substring(0, 1),
                                            style: AppType.label(
                                              size: 12,
                                              weight: FontWeight.w700,
                                              color: AppColors.secondaryMutedText,
                                            ),
                                          ),
                                        );
                                      },
                                    )
                                  : Center(
                                      child: Text(
                                        item.slot.substring(0, 1),
                                        style: AppType.label(
                                          size: 12,
                                          weight: FontWeight.w700,
                                          color: AppColors.secondaryMutedText,
                                        ),
                                      ),
                                    ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Wear stats & Wear Today button
                      Builder(
                        builder: (context) {
                          final hasArchivedItem = outfit.items.any(
                            (item) => item.status != 'ACTIVE',
                          );
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  hasArchivedItem
                                      ? 'Worn ${outfit.wearCount} ${outfit.wearCount == 1 ? 'time' : 'times'} • Contains archived item'
                                      : 'Worn ${outfit.wearCount} ${outfit.wearCount == 1 ? 'time' : 'times'}',
                                  style: AppType.label(
                                    size: 11,
                                    color: hasArchivedItem
                                        ? AppColors.warning
                                        : AppColors.secondaryMutedText,
                                    tracking: 0.5,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              AppButton(
                                label: hasArchivedItem
                                    ? 'Archived Item'
                                    : 'Wear Today',
                                variant: AppButtonVariant.filled,
                                expand: false,
                                height: 40,
                                showArrow: false,
                                onPressed: hasArchivedItem
                                    ? null
                                    : () async {
                                        try {
                                          await notifier.recordWear(outfit.id);
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Logged outfit wear for today! Wardrobe wear counts updated.',
                                                ),
                                              ),
                                            );
                                          }
                                        } catch (_) {
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Unable to log outfit wear right now.',
                                                ),
                                              ),
                                            );
                                          }
                                        }
                                      },
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                );
              }

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: isTabletOrDesktop
                      ? GridView.builder(
                          padding: const EdgeInsets.all(24),
                          physics: const BouncingScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            mainAxisExtent: 280,
                          ),
                          itemCount: outfits.length,
                          itemBuilder: (_, index) => buildOutfitCard(index),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          physics: const BouncingScrollPhysics(),
                          itemCount: outfits.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 16),
                          itemBuilder: (_, index) => buildOutfitCard(index),
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
