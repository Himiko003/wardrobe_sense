import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../data/models/wardrobe_enums.dart';
import '../../data/models/wardrobe_item_model.dart';

enum WardrobeItemAction { edit, markAsWorn, archive, restore, delete }

class WardrobeActionSheet extends StatelessWidget {
  const WardrobeActionSheet({super.key, required this.item});

  final WardrobeItemModel item;

  @override
  Widget build(BuildContext context) {
    final archived = item.status == WardrobeItemStatus.archived;

    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: ColoredBox(
                color: AppColors.secondarySurface,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          height: 4,
                          width: 38,
                          decoration: BoxDecoration(
                            color: AppColors.controlBorder,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'ITEM ACTIONS',
                        style: AppType.label(
                          size: 11,
                          weight: FontWeight.w700,
                          tracking: 1.2,
                          color: AppColors.secondaryMutedText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.heading(24, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
                      ),
                      const SizedBox(height: 16),
                      _ActionSheetTile(
                        icon: Icons.edit_outlined,
                        title: 'Edit item',
                        subtitle: 'Update details and preferences',
                        onTap: () => Navigator.of(context)
                            .pop(WardrobeItemAction.edit),
                      ),
                      if (!archived)
                        _ActionSheetTile(
                          icon: Icons.check_rounded,
                          title: 'Mark as worn',
                          subtitle: 'Record another wear event',
                          onTap: () => Navigator.of(context)
                              .pop(WardrobeItemAction.markAsWorn),
                        ),
                      _ActionSheetTile(
                        icon: archived
                            ? Icons.unarchive_outlined
                            : Icons.archive_outlined,
                        title: archived ? 'Restore' : 'Archive',
                        subtitle: archived
                            ? 'Return it to your active wardrobe'
                            : 'Hide it from your active wardrobe',
                        onTap: () => Navigator.of(context).pop(
                          archived
                              ? WardrobeItemAction.restore
                              : WardrobeItemAction.archive,
                        ),
                      ),
                      _ActionSheetTile(
                        icon: Icons.delete_forever_outlined,
                        title: 'Delete permanently',
                        subtitle: 'Remove forever with photos and wear history',
                        destructive: true,
                        onTap: () => Navigator.of(context)
                            .pop(WardrobeItemAction.delete),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionSheetTile extends StatelessWidget {
  const _ActionSheetTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final accent =
        destructive ? AppColors.danger : AppColors.primaryTypographyInk;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Pressable(
        semanticLabel: '$title: $subtitle',
        focusRadius: AppRadius.xs,
        scale: 0.985,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primaryCanvas,
            borderRadius: BorderRadius.circular(AppRadius.xs),
            border: Border.all(
              color: destructive
                  ? AppColors.danger.withValues(alpha: 0.45)
                  : AppColors.hairlineDivider,
            ),
          ),
          child: Row(
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: destructive
                      ? AppColors.dangerTint
                      : AppColors.secondarySurface,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: Icon(icon, color: accent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppType.body(14, weight: FontWeight.w700, color: accent),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppType.body(12.5, color: AppColors.secondaryMutedText),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.secondaryMutedText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WardrobeUpdatingDialog extends StatelessWidget {
  const WardrobeUpdatingDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.primaryCanvas,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        side: const BorderSide(color: AppColors.hairlineDivider),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              height: 24,
              width: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: AppColors.deepLuxuryAccent,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Updating wardrobe',
                    style: AppType.body(14.5, weight: FontWeight.w700, color: AppColors.primaryTypographyInk),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Applying your changes...',
                    style: AppType.body(12.5, color: AppColors.secondaryMutedText),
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
