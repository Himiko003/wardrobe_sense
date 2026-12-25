import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../design/design.dart';
import '../../data/models/wardrobe_enums.dart';
import '../../data/models/wardrobe_item_model.dart';
import 'wardrobe_item_gallery.dart';

class WardrobeItemHeaderMeta extends StatelessWidget {
  const WardrobeItemHeaderMeta({super.key, required this.item});

  final WardrobeItemModel item;

  @override
  Widget build(BuildContext context) {
    final subtitleParts = <String>[
      item.primaryColor,
      if (item.brand != null && item.brand!.trim().isNotEmpty) item.brand!,
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                style: AppType.heading(34, weight: FontWeight.w600, color: AppColors.primaryTypographyInk, height: 1.08),
              ),
              const SizedBox(height: 6),
              Text(
                subtitleParts.join(' · '),
                style: AppType.body(14, color: AppColors.secondaryMutedText),
              ),
            ],
          ),
        ),
        if (item.isFavorite) ...[
          const SizedBox(width: 12),
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: AppColors.sageSurfaceTint,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.controlBorder),
            ),
            child: const Icon(
              Icons.favorite_rounded,
              color: AppColors.deepLuxuryAccent,
              size: 19,
            ),
          ),
        ],
      ],
    );
  }
}

class WardrobeItemQuickStats extends StatelessWidget {
  const WardrobeItemQuickStats({super.key, required this.item});

  final WardrobeItemModel item;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickStatTile(
            icon: Icons.repeat_rounded,
            eyebrow: 'WORN',
            value: '${item.wearCount}×',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickStatTile(
            icon: Icons.palette_outlined,
            eyebrow: 'COLOR',
            value: item.primaryColor,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickStatTile(
            icon: Icons.layers_outlined,
            eyebrow: 'STYLE',
            value: item.style == null
                ? '—'
                : formatWardrobeEnumLabel(item.style!.name),
          ),
        ),
      ],
    );
  }
}

class _QuickStatTile extends StatelessWidget {
  const _QuickStatTile({
    required this.icon,
    required this.eyebrow,
    required this.value,
  });

  final IconData icon;
  final String eyebrow;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.hairlineDivider, width: 0.9),
      ),
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.sageInk),
          const SizedBox(height: 12),
          Text(
            eyebrow,
            style: AppType.label(
              size: 10.5,
              weight: FontWeight.w700,
              tracking: 1.1,
              color: AppColors.secondaryMutedText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.body(13.5, weight: FontWeight.w700, color: AppColors.primaryTypographyInk),
          ),
        ],
      ),
    );
  }
}

class WardrobeWearActionCard extends StatelessWidget {
  const WardrobeWearActionCard({
    super.key,
    required this.item,
    required this.onPressed,
  });

  final WardrobeItemModel item;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null;
    final bgColor =
        disabled ? AppColors.secondarySurface : AppColors.deepLuxuryAccent;
    final fgPrimary =
        disabled ? AppColors.secondaryMutedText : AppColors.primaryCanvas;
    final fgOverline =
        disabled ? AppColors.secondaryMutedText : AppColors.sageSurfaceTint;

    return Pressable(
      semanticLabel: disabled
          ? 'Archived piece: restore to mark as worn'
          : 'Mark ${item.name} as worn',
      focusRadius: AppRadius.xs,
      scale: 0.985,
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.xs),
          color: bgColor,
          border: Border.all(
            color: disabled
                ? AppColors.hairlineDivider
                : AppColors.deepLuxuryAccent,
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: disabled
                    ? AppColors.primaryCanvas
                    : AppColors.primaryCanvas.withValues(alpha: 0.16),
              ),
              child: Icon(
                Icons.check_rounded,
                color: fgPrimary,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    disabled ? 'ARCHIVED PIECE' : 'ACTIVE ROTATION',
                    style: AppType.label(
                      size: 10.5,
                      weight: FontWeight.w700,
                      tracking: 1.2,
                      color: fgOverline,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    disabled
                        ? 'Restore to wear this piece'
                        : 'Mark this piece as worn',
                    style: AppType.body(14.5, weight: FontWeight.w700, color: fgPrimary),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_rounded,
              color: fgPrimary,
              size: 19,
            ),
          ],
        ),
      ),
    );
  }
}

class WardrobeDetailsCard extends StatelessWidget {
  const WardrobeDetailsCard({super.key, required this.item});

  final WardrobeItemModel item;

  @override
  Widget build(BuildContext context) {
    final rows = [
      (
        icon: Icons.palette_outlined,
        label: context.l10n.primaryColorLabel,
        value: item.primaryColor,
        color: null,
      ),
      (
        icon: Icons.grid_view_rounded,
        label: 'Pattern',
        value: formatWardrobeEnumLabel(item.pattern.name),
        color: null,
      ),
      if (item.material != null)
        (
          icon: Icons.texture_outlined,
          label: context.l10n.materialLabel,
          value: item.material!,
          color: null,
        ),
      if (item.style != null)
        (
          icon: Icons.style_outlined,
          label: context.l10n.styleLabel,
          value: formatWardrobeEnumLabel(item.style!.name),
          color: null,
        ),
      if (item.size != null)
        (
          icon: Icons.straighten_outlined,
          label: context.l10n.sizeLabel,
          value: item.size!,
          color: null,
        ),
      if (item.brand != null)
        (
          icon: Icons.sell_outlined,
          label: context.l10n.brandLabel,
          value: item.brand!,
          color: null,
        ),
      (
        icon: Icons.repeat_rounded,
        label: context.l10n.timesWorn,
        value: item.wearCount.toString(),
        color: null,
      ),
      (
        icon: Icons.radio_button_checked_rounded,
        label: 'Status',
        value: formatWardrobeEnumLabel(item.status.name),
        color: item.status == WardrobeItemStatus.archived
            ? AppColors.danger
            : AppColors.sageInk,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.hairlineDivider, width: 0.9),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              const Divider(
                height: 18,
                color: AppColors.hairlineDivider,
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  height: 36,
                  width: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primaryCanvas,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    border: Border.all(
                      color: AppColors.hairlineDivider,
                      width: 0.9,
                    ),
                  ),
                  child: Icon(
                    rows[i].icon,
                    size: 17,
                    color: AppColors.deepLuxuryAccent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rows[i].label,
                        style: AppType.label(
                          size: 10.5,
                          color: AppColors.secondaryMutedText,
                          tracking: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        rows[i].value,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.body(14, weight: FontWeight.w600, color: rows[i].color ?? AppColors.primaryTypographyInk),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class WardrobeNotesCard extends StatelessWidget {
  const WardrobeNotesCard({super.key, required this.notes});

  final String notes;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.sageSurfaceTint,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.hairlineDivider, width: 0.9),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'NOTES',
            style: AppType.label(
              size: 11,
              weight: FontWeight.w700,
              tracking: 1.2,
              color: AppColors.deepLuxuryAccent,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            notes.trim(),
            style: AppType.body(14, color: AppColors.primaryTypographyInk, height: 1.55),
          ),
        ],
      ),
    );
  }
}
