import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../design/design.dart';
import '../../../wardrobe/data/models/wardrobe_item_model.dart';

/// Displays verified wardrobe counts and wear metrics without synthetic fallbacks.
class HomeWardrobeSummary extends StatelessWidget {
  const HomeWardrobeSummary({
    super.key,
    required this.items,
    required this.totalCount,
  });

  final List<WardrobeItemModel> items;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final wornCount = items.where((i) => i.wearCount > 0).length;
    final String rotationValue;
    final String rotationHint;

    if (items.isEmpty) {
      rotationValue = '—';
      rotationHint = 'No garments yet';
    } else {
      final pct = ((wornCount / items.length) * 100).round();
      rotationValue = '$pct%';
      rotationHint = '$wornCount of ${items.length} worn';
    }

    final cpw = computeAverageCpw(items);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.hairlineDivider, width: 0.9),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 430;
          final pieceMetric = _MetricBlock(
            value: '$totalCount',
            label: 'GARMENTS',
            hint: totalCount == 0 ? 'Empty closet' : 'In wardrobe',
          );
          final rotationMetric = _MetricBlock(
            value: rotationValue,
            label: 'WORN RATE',
            hint: rotationHint,
          );
          final cpwMetric = _MetricBlock(
            value: cpw.value,
            label: 'AVG COST / WEAR',
            hint: cpw.hint,
          );

          final headerRow = Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'WARDROBE SUMMARY',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.label(
                    size: 11,
                    weight: FontWeight.w700,
                    tracking: 1.4,
                    color: AppColors.secondaryMutedText,
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(AppRadius.xs),
                onTap: () {
                  if (GoRouter.maybeOf(context) != null) {
                    context.push('/wardrobe/analytics');
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'ANALYTICS',
                        style: AppType.label(
                          size: 10,
                          weight: FontWeight.w700,
                          tracking: 1.0,
                          color: AppColors.deepLuxuryAccent,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 13,
                        color: AppColors.deepLuxuryAccent,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );

          if (isCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                headerRow,
                const SizedBox(height: 14),
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(child: pieceMetric),
                      Container(
                        width: 1,
                        color: AppColors.hairlineDivider,
                        margin: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      Expanded(child: rotationMetric),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: AppColors.hairlineDivider),
                const SizedBox(height: 14),
                cpwMetric,
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              headerRow,
              const SizedBox(height: 16),
              IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(child: rotationMetric),
                    Container(
                      width: 1,
                      color: AppColors.hairlineDivider,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    Expanded(child: cpwMetric),
                    Container(
                      width: 1,
                      color: AppColors.hairlineDivider,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    Expanded(child: pieceMetric),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Computes the average Cost Per Wear across wardrobe items with valid price and wear count.
  static CpwResult computeAverageCpw(List<WardrobeItemModel> items) {
    double totalCpw = 0;
    int counted = 0;

    for (final item in items) {
      if (item.purchasePrice != null && item.wearCount > 0) {
        final numeric = double.tryParse(
          item.purchasePrice!.replaceAll(RegExp(r'[^0-9.]'), ''),
        );
        if (numeric != null && numeric > 0) {
          totalCpw += numeric / item.wearCount;
          counted++;
        }
      }
    }

    if (counted == 0) {
      return const CpwResult(value: '—', hint: 'Add price & wears');
    }

    final avg = (totalCpw / counted).round();
    final formatted = avg >= 1000000
        ? 'Rp ${(avg / 1000000).toStringAsFixed(1)}M'
        : avg >= 1000
            ? 'Rp ${(avg / 1000).round()}k'
            : 'Rp $avg';

    return CpwResult(
      value: formatted,
      hint: '$counted ${counted == 1 ? 'item' : 'items'} tracked',
    );
  }
}

/// Formatted Cost Per Wear summary value and item count hint.
class CpwResult {
  const CpwResult({required this.value, required this.hint});

  final String value;
  final String hint;
}

class _MetricBlock extends StatelessWidget {
  const _MetricBlock({
    required this.value,
    required this.label,
    required this.hint,
  });

  final String value;
  final String label;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppType.heading(34, weight: FontWeight.w600, color: AppColors.primaryTypographyInk, height: 1.0),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: AppType.label(
            size: 10.5,
            weight: FontWeight.w700,
            tracking: 1.1,
            color: AppColors.secondaryMutedText,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          hint,
          style: AppType.body(12, color: AppColors.secondaryMutedText),
        ),
      ],
    );
  }
}
