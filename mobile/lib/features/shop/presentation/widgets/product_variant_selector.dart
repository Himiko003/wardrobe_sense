import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../data/models/product_variant_model.dart';

const Map<String, int> _standardSizeRank = {
  'XXXS': 0,
  '3XS': 0,
  'XXS': 1,
  '2XS': 1,
  'XS': 2,
  'S': 3,
  'SMALL': 3,
  'M': 4,
  'MEDIUM': 4,
  'L': 5,
  'LARGE': 5,
  'XL': 6,
  'XXL': 7,
  '2XL': 7,
  'XXXL': 8,
  '3XL': 8,
  '4XL': 9,
  'XXXXL': 9,
};

/// Returns a deterministic sort comparator for garment & footwear sizes
/// (`XXS < XS < S < M < L < XL < XXL`, numeric `28 < 30 < 32 < 34`, etc.).
List<ProductVariantModel> sortProductVariants(
  List<ProductVariantModel> variants,
) {
  final sorted = List<ProductVariantModel>.from(variants);
  sorted.sort((a, b) {
    final cmpSize = compareSizeLabels(a.size, b.size);
    if (cmpSize != 0) return cmpSize;
    return (a.color ?? '').compareTo(b.color ?? '');
  });
  return sorted;
}

int compareSizeLabels(String rawA, String rawB) {
  final a = rawA.trim().toUpperCase();
  final b = rawB.trim().toUpperCase();

  final rankA = _standardSizeRank[a];
  final rankB = _standardSizeRank[b];
  if (rankA != null && rankB != null) return rankA.compareTo(rankB);
  if (rankA != null) return -1;
  if (rankB != null) return 1;

  final numA = double.tryParse(a.replaceAll(RegExp(r'[^0-9.]'), ''));
  final numB = double.tryParse(b.replaceAll(RegExp(r'[^0-9.]'), ''));
  final hasNumA = RegExp(r'^\d').hasMatch(a) && numA != null;
  final hasNumB = RegExp(r'^\d').hasMatch(b) && numB != null;
  if (hasNumA && hasNumB) return numA.compareTo(numB);
  if (hasNumA) return -1;
  if (hasNumB) return 1;

  final oneSizeA = a == 'ONE SIZE' || a == 'OS' || a == 'FREE';
  final oneSizeB = b == 'ONE SIZE' || b == 'OS' || b == 'FREE';
  if (oneSizeA && !oneSizeB) return 1;
  if (!oneSizeA && oneSizeB) return -1;

  return a.compareTo(b);
}

class ProductVariantSelector extends StatelessWidget {
  const ProductVariantSelector({
    super.key,
    required this.variants,
    required this.selectedVariantId,
    required this.defaultColor,
    required this.onVariantSelected,
  });

  final List<ProductVariantModel> variants;
  final String? selectedVariantId;
  final String defaultColor;
  final ValueChanged<ProductVariantModel> onVariantSelected;

  @override
  Widget build(BuildContext context) {
    if (variants.isEmpty) return const SizedBox.shrink();

    final sortedVariants = sortProductVariants(variants);
    final selected = sortedVariants.firstWhere(
      (v) => v.id == selectedVariantId,
      orElse: () => sortedVariants.first,
    );

    final distinctColors = <String>[];
    for (final v in sortedVariants) {
      final c = v.color?.trim();
      if (c != null && c.isNotEmpty && !distinctColors.contains(c)) {
        distinctColors.add(c);
      }
    }

    final activeColor = selected.color?.trim().isNotEmpty == true
        ? selected.color!.trim()
        : (distinctColors.isNotEmpty ? distinctColors.first : defaultColor);

    final sizeVariants = distinctColors.length > 1
        ? sortedVariants
            .where((v) => v.color?.trim() == activeColor)
            .toList(growable: false)
        : sortedVariants;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (activeColor.trim().isNotEmpty) ...[
          Row(
            children: [
              Text(
                'COLOR',
                style: AppType.label(
                  size: 11,
                  weight: FontWeight.w700,
                  tracking: 1.2,
                  color: AppColors.secondaryMutedText,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                activeColor,
                style: AppType.body(13.5, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
              ),
            ],
          ),
          if (distinctColors.length > 1) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: distinctColors.map((color) {
                final matching = sortedVariants
                    .where((v) => v.color?.trim() == color)
                    .toList(growable: false);
                final preferred = matching.firstWhere(
                  (v) => v.size == selected.size && v.isPurchasable,
                  orElse: () => matching.firstWhere(
                    (v) => v.isPurchasable,
                    orElse: () => matching.first,
                  ),
                );
                return AppChip(
                  label: color,
                  selected: color == activeColor,
                  onTap: () => onVariantSelected(preferred),
                );
              }).toList(growable: false),
            ),
          ],
          const SizedBox(height: 18),
        ],
        Text(
          'SELECT SIZE',
          style: AppType.label(
            size: 11,
            weight: FontWeight.w700,
            tracking: 1.2,
            color: AppColors.secondaryMutedText,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: sizeVariants.map((variant) {
            final isSelected = variant.id == selected.id;
            final isOutOfStock = !variant.isPurchasable;

            return _SizeOptionChip(
              sizeLabel: variant.size,
              selected: isSelected,
              outOfStock: isOutOfStock,
              onTap: isOutOfStock ? null : () => onVariantSelected(variant),
            );
          }).toList(growable: false),
        ),
        const SizedBox(height: 10),
        _StockStatusLine(variant: selected),
      ],
    );
  }
}

class _SizeOptionChip extends StatelessWidget {
  const _SizeOptionChip({
    required this.sizeLabel,
    required this.selected,
    required this.outOfStock,
    required this.onTap,
  });

  final String sizeLabel;
  final bool selected;
  final bool outOfStock;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = selected
        ? AppColors.deepLuxuryAccent
        : outOfStock
            ? AppColors.secondarySurface
            : AppColors.primaryCanvas;
    final fgColor = selected
        ? AppColors.primaryCanvas
        : outOfStock
            ? AppColors.secondaryMutedText
            : AppColors.primaryTypographyInk;
    final borderColor = selected
        ? AppColors.deepLuxuryAccent
        : outOfStock
            ? AppColors.hairlineDivider
            : AppColors.controlBorder;

    return Pressable(
      semanticLabel: outOfStock ? 'Size $sizeLabel, out of stock' : 'Size $sizeLabel',
      focusRadius: AppRadius.xs,
      scale: 0.96,
      onTap: outOfStock ? null : onTap,
      child: Container(
        constraints: const BoxConstraints(minWidth: 52, minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppRadius.xs),
          border: Border.all(
            color: borderColor,
            width: selected ? 1.4 : 0.9,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              sizeLabel,
              style: AppType.label(size: 12.5, color: fgColor, weight: selected ? FontWeight.w700 : FontWeight.w600).copyWith(decoration: outOfStock ? TextDecoration.lineThrough : null, decorationColor: AppColors.secondaryMutedText),
            ),
          ],
        ),
      ),
    );
  }
}

class _StockStatusLine extends StatelessWidget {
  const _StockStatusLine({required this.variant});

  final ProductVariantModel variant;

  @override
  Widget build(BuildContext context) {
    final qty = variant.availableStock;
    final available = variant.isPurchasable;

    if (!available) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.dangerTint,
          borderRadius: BorderRadius.circular(AppRadius.xs),
          border: Border.all(color: AppColors.danger, width: 0.8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 15,
              color: AppColors.danger,
            ),
            const SizedBox(width: 6),
            Text(
              'Out of stock in size ${variant.size}',
              style: AppType.body(12, weight: FontWeight.w600, color: AppColors.danger),
            ),
          ],
        ),
      );
    }

    if (qty <= 3) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.warningTint,
          borderRadius: BorderRadius.circular(AppRadius.xs),
          border: Border.all(color: AppColors.warningBorder, width: 0.8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 15,
              color: AppColors.warning,
            ),
            const SizedBox(width: 6),
            Text(
              'Only $qty left in stock',
              style: AppType.body(12, weight: FontWeight.w600, color: AppColors.warning),
            ),
          ],
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.check_circle_outline_rounded,
          size: 15,
          color: AppColors.sageInk,
        ),
        const SizedBox(width: 6),
        Text(
          'In stock ($qty available)',
          style: AppType.body(12.5, weight: FontWeight.w500, color: AppColors.sageInk),
        ),
      ],
    );
  }
}
