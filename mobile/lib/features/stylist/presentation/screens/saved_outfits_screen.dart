import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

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
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GlassIconButton(
          icon: Icons.arrow_back,
          tooltip: 'Back',
          size: 40,
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Saved Looks',
          style: AppType.display(
            24,
            color: AppColors.softBlack,
          ),
        ),
        actions: [
          GlassIconButton(
            icon: Icons.refresh,
            tooltip: 'Refresh',
            size: 40,
            onPressed: () => notifier.refresh(),
          ),
          const SizedBox(width: 14),
        ],
      ),
      body: savedState.when(
        loading: () => const LoadingState(message: 'Loading saved looks...'),
        error: (err, _) => Center(
          child: Text(
            'Failed to load looks: $err',
            style: AppType.body(13, color: AppColors.danger),
          ),
        ),
        data: (outfits) {
          if (outfits.isEmpty) {
            return const EmptyState(
              title: 'No Saved Looks Yet',
              message:
                  'Use the AI Stylist to generate tailored outfits and save your favorites here.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            physics: const BouncingScrollPhysics(),
            itemCount: outfits.length,
            separatorBuilder: (_, _) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final outfit = outfits[index];

              return Container(
                decoration: BoxDecoration(
                  color: AppColors.secondarySurface,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppColors.hairlineDivider),
                ),
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            outfit.name ?? 'Custom Look',
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryTypographyInk,
                            ),
                          ),
                        ),
                        Pressable(
                          onTap: () {
                            notifier.toggleFavorite(
                              outfit.id,
                              !outfit.isFavorite,
                            );
                          },
                          child: Icon(
                            outfit.isFavorite
                                ? Icons.bookmark
                                : Icons.bookmark_border,
                            color: outfit.isFavorite
                                ? AppColors.terracotta
                                : AppColors.inkMuted,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Pressable(
                          onTap: () async {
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
                          child: const Icon(
                            Icons.delete_outline,
                            color: AppColors.inkMuted,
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
                          color: AppColors.inkSecondary,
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
                              color: AppColors.secondarySurface,
                              borderRadius: BorderRadius.circular(4),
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
                                            color: AppColors.inkMuted,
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
                                        color: AppColors.inkMuted,
                                      ),
                                    ),
                                  ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Wear stats & Wear Today button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Worn ${outfit.wearCount} ${outfit.wearCount == 1 ? 'time' : 'times'}',
                          style: AppType.label(
                            size: 11,
                            color: AppColors.inkMuted,
                            tracking: 0.5,
                          ),
                        ),
                        AppButton(
                          label: 'Wear Today',
                          variant: AppButtonVariant.filled,
                          expand: false,
                          height: 38,
                          showArrow: false,
                          onPressed: () async {
                            await notifier.recordWear(outfit.id);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Logged outfit wear for today! Wardrobe wear counts updated.'),
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
