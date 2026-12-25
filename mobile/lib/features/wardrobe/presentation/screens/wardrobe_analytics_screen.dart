import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/image_url_resolver.dart';
import '../../../../design/design.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/feedback/loading_state.dart';
import '../../data/models/wardrobe_analytics_model.dart';
import '../providers/wardrobe_analytics_provider.dart';

class WardrobeAnalyticsScreen extends ConsumerWidget {
  const WardrobeAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(wardrobeAnalyticsProvider);

    return Scaffold(
      backgroundColor: AppColors.primaryCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.primaryCanvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leadingWidth: 64,
        leading: EditorialBackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/wardrobe');
            }
          },
        ),
        title: Text(
          'WARDROBE ANALYTICS',
          style: AppType.label(
            size: 11.5,
            color: AppColors.primaryTypographyInk,
            weight: FontWeight.w700,
            tracking: 1.6,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Refresh analytics',
            onPressed: () => ref.invalidate(wardrobeAnalyticsProvider),
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.deepLuxuryAccent,
              size: 20,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: analyticsAsync.when(
          loading: () =>
              const LoadingState(message: 'Analyzing your wardrobe...'),
          error: (error, _) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.dangerTint,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    border: Border.all(
                      color: AppColors.danger.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.danger,
                        size: 28,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Analytics Unavailable',
                        style: AppType.heading(
                          20,
                          weight: FontWeight.w700,
                          color: AppColors.primaryTypographyInk,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        error.toString(),
                        textAlign: TextAlign.center,
                        style: AppType.body(
                          13,
                          color: AppColors.secondaryMutedText,
                        ),
                      ),
                      const SizedBox(height: 18),
                      AppButton(
                        label: 'RETRY',
                        variant: AppButtonVariant.filled,
                        onPressed: () =>
                            ref.invalidate(wardrobeAnalyticsProvider),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          data: (analytics) {
            if (analytics == null || analytics.totalItems == 0) {
              return EmptyState(
                title: 'No Analytics Yet',
                message:
                    'Add garments with purchase prices and log your wears to unlock wardrobe utilization and Cost Per Wear insights.',
                icon: Icons.bar_chart_outlined,
                actionLabel: 'ADD GARMENT',
                onAction: () => context.push('/wardrobe/add'),
              );
            }

            return RefreshIndicator(
              color: AppColors.deepLuxuryAccent,
              onRefresh: () async {
                ref.invalidate(wardrobeAnalyticsProvider);
                await ref.read(wardrobeAnalyticsProvider.future);
              },
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Closet Insights',
                          style: AppType.display(
                            28,
                            color: AppColors.primaryTypographyInk,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Verified wear activity, value distribution, and cost-per-wear rankings from your active archive.',
                          style: AppType.body(
                            13,
                            color: AppColors.secondaryMutedText,
                          ),
                        ),
                        const SizedBox(height: 20),

                        _KpiGrid(analytics: analytics),
                        const SizedBox(height: 20),

                        LayoutBuilder(
                          builder: (context, constraints) {
                            final twoColumns = constraints.maxWidth >= 720;
                            final catCard = _DistributionCard(
                              title: 'CATEGORY DISTRIBUTION',
                              entries: analytics.categoryDistribution,
                              formatLabel: _formatEnumLabel,
                              barColor: AppColors.deepLuxuryAccent,
                            );
                            final colorCard = _DistributionCard(
                              title: 'DOMINANT COLORS',
                              entries: analytics.colorDistribution,
                              formatLabel: (v) => v,
                              barColor: AppColors.sageInk,
                            );

                            if (twoColumns) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: catCard),
                                  const SizedBox(width: 16),
                                  Expanded(child: colorCard),
                                ],
                              );
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                catCard,
                                const SizedBox(height: 16),
                                colorCard,
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 20),

                        if (analytics.bestCpwItems.isNotEmpty) ...[
                          _ItemRankingSection(
                            title: 'BEST COST PER WEAR',
                            subtitle:
                                'Pieces delivering the strongest value per outing.',
                            items: analytics.bestCpwItems,
                            isBestCpw: true,
                          ),
                          const SizedBox(height: 20),
                        ],

                        if (analytics.needsMoreWearItems.isNotEmpty) ...[
                          _ItemRankingSection(
                            title: 'NEEDS MORE WEAR',
                            subtitle:
                                'Higher-value garments with the lowest wear frequency.',
                            items: analytics.needsMoreWearItems,
                            isBestCpw: false,
                          ),
                          const SizedBox(height: 20),
                        ],

                        _UnusedItemsSection(items: analytics.unusedItems),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.analytics});

  final WardrobeAnalyticsModel analytics;

  @override
  Widget build(BuildContext context) {
    final avgCpwLabel = analytics.averageCostPerWear != null
        ? _formatCompactCurrency(
            analytics.averageCostPerWear!,
            analytics.currency,
          )
        : '—';

    final cards = [
      _KpiCard(
        label: 'TOTAL ITEMS',
        value: '${analytics.totalItems}',
        hint: '${analytics.wornItemsCount} worn • ${analytics.unusedItemsCount} unused',
      ),
      _KpiCard(
        label: 'UTILIZED',
        value: '${analytics.utilizationPercent}%',
        hint: analytics.totalItems == 0
            ? 'No garments yet'
            : '${analytics.wornItemsCount} of ${analytics.totalItems} active',
      ),
      _KpiCard(
        label: 'TOTAL VALUE',
        value: analytics.valuedItemsCount > 0
            ? _formatCompactCurrency(
                analytics.totalEstimatedValue,
                analytics.currency,
              )
            : '—',
        hint: '${analytics.valuedItemsCount} priced items',
      ),
      _KpiCard(
        label: 'AVG CPW',
        value: avgCpwLabel,
        hint: analytics.trackedCpwItemsCount > 0
            ? '${analytics.trackedCpwItemsCount} tracked'
            : 'Add price & wears',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossCount = constraints.maxWidth >= 700 ? 4 : 2;
        final spacing = 12.0;
        final cardWidth =
            (constraints.maxWidth - (spacing * (crossCount - 1))) / crossCount;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards
              .map((c) => SizedBox(width: cardWidth, child: c))
              .toList(growable: false),
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.hint,
  });

  final String label;
  final String value;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.hairlineDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.label(
              size: 9.5,
              color: AppColors.secondaryMutedText,
              weight: FontWeight.w700,
              tracking: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppType.display(
                24,
                color: AppColors.primaryTypographyInk,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            hint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.body(11.5, color: AppColors.secondaryMutedText),
          ),
        ],
      ),
    );
  }
}

class _DistributionCard extends StatelessWidget {
  const _DistributionCard({
    required this.title,
    required this.entries,
    required this.formatLabel,
    required this.barColor,
  });

  final String title;
  final List<WardrobeAnalyticsDistribution> entries;
  final String Function(String) formatLabel;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.hairlineDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppType.label(
              size: 10,
              color: AppColors.secondaryMutedText,
              weight: FontWeight.w700,
              tracking: 1.3,
            ),
          ),
          const SizedBox(height: 14),
          if (entries.isEmpty)
            Text(
              'No data recorded yet.',
              style: AppType.body(12.5, color: AppColors.secondaryMutedText),
            )
          else
            ...entries.map((entry) {
              final ratio = (entry.percentage / 100).clamp(0.0, 1.0);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            formatLabel(entry.label),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppType.body(
                              13,
                              weight: FontWeight.w600,
                              color: AppColors.primaryTypographyInk,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${entry.count} (${entry.percentage}%)',
                          style: AppType.label(
                            size: 10.5,
                            color: AppColors.secondaryMutedText,
                            weight: FontWeight.w600,
                            tracking: 0.3,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 6,
                        backgroundColor: AppColors.primaryCanvas,
                        color: barColor,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _ItemRankingSection extends StatelessWidget {
  const _ItemRankingSection({
    required this.title,
    required this.subtitle,
    required this.items,
    required this.isBestCpw,
  });

  final String title;
  final String subtitle;
  final List<WardrobeAnalyticsItemSummary> items;
  final bool isBestCpw;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.hairlineDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppType.label(
              size: 10,
              color: AppColors.secondaryMutedText,
              weight: FontWeight.w700,
              tracking: 1.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: AppType.body(12, color: AppColors.secondaryMutedText),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.hairlineDivider),
          ...items.map(
            (item) => _AnalyticsItemRow(
              item: item,
              trailingValue: item.costPerWear != null
                  ? '${_formatCompactCurrency(item.costPerWear!, item.currency)}/wear'
                  : (item.purchasePrice != null
                      ? '${_formatCompactCurrency(item.purchasePrice!, item.currency)} unworn'
                      : '—'),
              accentColor:
                  isBestCpw ? AppColors.deepLuxuryAccent : AppColors.warning,
            ),
          ),
        ],
      ),
    );
  }
}

class _UnusedItemsSection extends StatelessWidget {
  const _UnusedItemsSection({required this.items});

  final List<WardrobeAnalyticsItemSummary> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.hairlineDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'UNUSED ITEMS (${items.length})',
            style: AppType.label(
              size: 10,
              color: AppColors.secondaryMutedText,
              weight: FontWeight.w700,
              tracking: 1.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            items.isEmpty
                ? 'Every active garment has been worn at least once.'
                : 'Oldest unworn garments ready to rotate into your week.',
            style: AppType.body(12, color: AppColors.secondaryMutedText),
          ),
          if (items.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: AppColors.hairlineDivider),
            ...items.map(
              (item) => _AnalyticsItemRow(
                item: item,
                trailingValue: '0 wears',
                accentColor: AppColors.secondaryMutedText,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AnalyticsItemRow extends StatelessWidget {
  const _AnalyticsItemRow({
    required this.item,
    required this.trailingValue,
    required this.accentColor,
  });

  final WardrobeAnalyticsItemSummary item;
  final String trailingValue;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final resolvedImage = resolveImageUrl(item.imageUrl);
    return InkWell(
      onTap: () => context.push('/wardrobe/${item.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.xs),
              child: Container(
                width: 44,
                height: 52,
                color: AppColors.primaryCanvas,
                child: resolvedImage != null
                    ? AppNetworkImage(
                        rawUrl: resolvedImage,
                        fit: BoxFit.cover,
                        placeholder: const Icon(
                          Icons.checkroom_outlined,
                          size: 18,
                          color: AppColors.secondaryMutedText,
                        ),
                      )
                    : const Icon(
                        Icons.checkroom_outlined,
                        size: 18,
                        color: AppColors.secondaryMutedText,
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.body(
                      13.5,
                      weight: FontWeight.w600,
                      color: AppColors.primaryTypographyInk,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_formatEnumLabel(item.category)} • ${item.primaryColor} • ${item.wearCount} ${item.wearCount == 1 ? 'wear' : 'wears'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.body(
                      11.5,
                      color: AppColors.secondaryMutedText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              trailingValue,
              style: AppType.label(
                size: 10,
                weight: FontWeight.w700,
                color: accentColor,
                tracking: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatEnumLabel(String raw) {
  final parts = raw.trim().split('_').where((p) => p.isNotEmpty);
  return parts
      .map((w) => '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
      .join(' ');
}

String _formatCompactCurrency(num value, String currency) {
  final rounded = value.round();
  final prefix = currency.toUpperCase() == 'IDR' ? 'Rp ' : '$currency ';
  if (rounded >= 1000000) {
    return '$prefix${(rounded / 1000000).toStringAsFixed(1)}M';
  }
  if (rounded >= 1000) {
    return '$prefix${(rounded / 1000).round()}k';
  }
  return '$prefix$rounded';
}
