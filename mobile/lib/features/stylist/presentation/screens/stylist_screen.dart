import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/network/image_url_resolver.dart';
import '../../../../design/design.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/buttons/secondary_button.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/feedback/loading_state.dart';
import '../../../ai/presentation/providers/ai_providers.dart';
import '../../data/models/outfit_recommendation_model.dart';
import '../providers/stylist_providers.dart';

/// Formats errors thrown while saving an outfit into a user-friendly message.
String formatSaveOutfitError(Object error) {
  if (error is ApiException) {
    return error.message;
  }
  if (error is DioException) {
    final statusCode = error.response?.statusCode;
    if (statusCode != null) {
      final parsed = ApiException.fromResponseData(
        statusCode,
        error.response?.data,
      );
      if (statusCode == 409 &&
          parsed.message == 'An unexpected error occurred.') {
        return 'This outfit combination has already been saved.';
      }
      return parsed.message;
    }
    return 'Network error while saving outfit. Please try again.';
  }
  return 'Failed to save outfit. Please try again.';
}

class StylistScreen extends ConsumerStatefulWidget {
  const StylistScreen({super.key});

  @override
  ConsumerState<StylistScreen> createState() => _StylistScreenState();
}

class _StylistScreenState extends ConsumerState<StylistScreen> {
  final _occasions = const [
    ('CASUAL', 'Casual'),
    ('CAMPUS', 'Campus'),
    ('WORK', 'Work'),
    ('DINNER', 'Dinner'),
    ('PARTY', 'Party'),
    ('SPORT', 'Sport'),
  ];

  final _styles = const [
    ('CASUAL', 'Casual'),
    ('STREETWEAR', 'Streetwear'),
    ('SMART_CASUAL', 'Smart Casual'),
    ('FORMAL', 'Formal'),
    ('MINIMAL', 'Minimal'),
    ('VINTAGE', 'Vintage'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(outfitGeneratorProvider);
      if (!state.hasOutfits && !state.isLoading) {
        ref.read(outfitGeneratorProvider.notifier).generate();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(outfitGeneratorProvider);
    final notifier = ref.read(outfitGeneratorProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: AppColors.warmIvory,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.wardrobeIntelligenceTitle.toUpperCase(),
              style: AppType.label(size: 9.5, color: AppColors.mutedSageGray, weight: FontWeight.w600, tracking: 1.5),
            ),
            const SizedBox(height: 2),
            Text(
              context.l10n.stylistTitle,
              style: AppType.heading(26, weight: FontWeight.w600, color: AppColors.deepOlive),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.chat_bubble_outline_rounded,
              color: AppColors.deepLuxuryAccent,
              size: 22,
            ),
            tooltip: context.l10n.aiStylistConsultation,
            onPressed: () => context.push('/stylist/chat'),
          ),
          IconButton(
            icon: const Icon(
              Icons.bookmarks_outlined,
              color: AppColors.deepLuxuryAccent,
              size: 22,
            ),
            tooltip: context.l10n.savedOutfitsTooltip,
            onPressed: () => context.push('/stylist/saved'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 960;

            Widget buildResultsSection() {
              if (state.isLoading) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: LoadingState(message: context.l10n.assemblingLooks),
                );
              }
              if (state.error != null) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 48,
                          color: AppColors.danger,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          state.error!,
                          textAlign: TextAlign.center,
                          style: AppType.body(13, color: AppColors.primaryTypographyInk),
                        ),
                        const SizedBox(height: 16),
                        PrimaryButton(
                          label: context.l10n.retry,
                          onPressed: () => notifier.generate(),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (!state.hasOutfits) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: EmptyState(
                    title: 'No Matching Outfits',
                    message: state.selectedStyle != null || state.temperatureC <= 18
                        ? 'No outfits matched your current filters (such as style "${state.selectedStyle ?? 'current'}" or cold weather requiring outerwear). Try resetting filters!'
                        : 'Add more tops, bottoms, and footwear to your digital wardrobe so our stylist can create complete outfits.',
                    actionLabel: state.selectedStyle != null || state.temperatureC <= 18
                        ? 'Reset Filters'
                        : 'Add Garment',
                    onAction: () {
                      if (state.selectedStyle != null || state.temperatureC <= 18) {
                        notifier.setStyle(null);
                        notifier.setTemperature(25.0);
                        notifier.setOccasion('CASUAL');
                        notifier.generate();
                      } else {
                        context.push('/wardrobe/add');
                      }
                    },
                  ),
                );
              }
              return _buildOutfitDisplay(state, notifier);
            }

            if (isDesktop) {
              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1160),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(28, 16, 28, 110),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 360,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildContextSelector(state, notifier),
                              const SizedBox(height: 16),
                              _buildStylistChatBanner(),
                            ],
                          ),
                        ),
                        const SizedBox(width: 28),
                        Expanded(
                          child: buildResultsSection(),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildContextSelector(state, notifier),
                  const SizedBox(height: 20),
                  buildResultsSection(),
                  const SizedBox(height: 16),
                  _buildStylistChatBanner(),
                  const SizedBox(height: 110),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStylistChatBanner() {
    return Pressable(
      onTap: () => context.push('/stylist/chat'),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.secondarySurface,
          borderRadius: BorderRadius.circular(AppRadius.xs),
          border: Border.all(color: AppColors.hairlineDivider),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.deepLuxuryAccent,
                borderRadius: BorderRadius.circular(AppRadius.xs),
              ),
              child: const Icon(
                Icons.chat_bubble_outline_rounded,
                size: 18,
                color: AppColors.primaryCanvas,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.aiStylistConsultation,
                    style: AppType.body(13.5, weight: FontWeight.w700, color: AppColors.primaryTypographyInk),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    context.l10n.stylistChatBannerDesc,
                    style: AppType.body(12.5, color: AppColors.secondaryMutedText),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 13,
              color: AppColors.secondaryMutedText,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContextSelector(
    OutfitGeneratorState state,
    OutfitGeneratorNotifier notifier,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.warmStone,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.hairline),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'OCCASION',
                style: AppType.label(size: 10, color: AppColors.mutedSageGray, weight: FontWeight.w700, tracking: 1.2),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.sageSurfaceTint,
                  borderRadius: BorderRadius.circular(2),
                  border: Border.all(color: AppColors.hairline),
                ),
                child: Text(
                  '${state.temperatureC.round()}°C',
                  style: AppType.label(size: 11, color: AppColors.deepOlive, weight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: _occasions.map((occ) {
                final isSelected = state.selectedOccasion == occ.$1;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: AppChip(
                    label: occ.$2,
                    selected: isSelected,
                    onTap: () {
                      notifier.setOccasion(isSelected ? null : occ.$1);
                      notifier.generate();
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'STYLE TARGET',
                style: AppType.label(size: 10, color: AppColors.secondaryMutedText, weight: FontWeight.w700, tracking: 1.2),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  state.selectedStyle == null
                      ? 'All styles'
                      : _styles
                          .firstWhere(
                            (s) => s.$1 == state.selectedStyle,
                            orElse: () => (state.selectedStyle!, state.selectedStyle!),
                          )
                          .$2,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.body(11.5, weight: FontWeight.w600, color: AppColors.sageInk),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: AppChip(
                    label: 'All Styles',
                    selected: state.selectedStyle == null,
                    onTap: () {
                      notifier.setStyle(null);
                      notifier.generate();
                    },
                  ),
                ),
                ..._styles.map((sty) {
                  final isSelected = state.selectedStyle == sty.$1;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: AppChip(
                      label: sty.$2,
                      selected: isSelected,
                      onTap: () {
                        notifier.setStyle(isSelected ? null : sty.$1);
                        notifier.generate();
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutfitDisplay(
    OutfitGeneratorState state,
    OutfitGeneratorNotifier notifier,
  ) {
    final outfit = state.currentOutfit!;
    final total = state.recommendations.length;
    final current = state.currentIndex + 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Navigation & Score row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.sageSurfaceTint,
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(color: AppColors.hairline),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          decoration: const BoxDecoration(
                            color: AppColors.sageInk,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${outfit.score.round()}% MATCH',
                          style: AppType.label(size: 10.5, color: AppColors.deepLuxuryAccent, weight: FontWeight.w700, tracking: 1.0),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Look $current of $total',
                    style: AppType.label(size: 11, color: AppColors.secondaryMutedText, weight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left, color: AppColors.deepOlive, size: 22),
                  tooltip: 'Previous look',
                  onPressed: state.currentIndex > 0
                      ? () => notifier.selectOutfit(state.currentIndex - 1)
                      : null,
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right, color: AppColors.deepOlive, size: 22),
                  tooltip: 'Next look',
                  onPressed: state.currentIndex < total - 1
                      ? () => notifier.selectOutfit(state.currentIndex + 1)
                      : null,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Garments List in Tailored Lookbook Cards
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: outfit.items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = outfit.items[index];
            return Container(
              decoration: BoxDecoration(
                color: AppColors.warmStone,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppColors.hairline),
              ),
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.warmIvory,
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(color: AppColors.hairline),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: resolveImageUrl(item.imageUrl) != null
                        ? Image.network(
                            resolveImageUrl(item.imageUrl)!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) {
                              return Center(
                                child: Icon(
                                  _categoryIcon(item.category),
                                  color: AppColors.mutedSageGray,
                                  size: 24,
                                ),
                              );
                            },
                          )
                        : Center(
                            child: Icon(
                              _categoryIcon(item.category),
                              color: AppColors.mutedSageGray,
                              size: 24,
                            ),
                          ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.category.toUpperCase(),
                          style: AppType.label(size: 9.5, color: AppColors.mutedSageGray, weight: FontWeight.w700, tracking: 1.2),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.name,
                          style: AppType.body(15, weight: FontWeight.w600, color: AppColors.botanicalCharcoal),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          [
                            item.primaryColor,
                            if (item.style != null) item.style,
                          ].join(' • '),
                          style: AppType.label(size: 10.5, color: AppColors.mutedSageGray),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 16),

        // Editorial Pull-Quote Rationale
        Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
          decoration: const BoxDecoration(
            border: Border(
              left: BorderSide(
                color: AppColors.lightSage,
                width: 2.0,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.lightSage,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'STYLIST RATIONALE',
                    style: AppType.label(size: 10, color: AppColors.mutedSageGray, weight: FontWeight.w700, tracking: 1.2),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '“${outfit.explanation}”',
                style: AppType.heading(18, weight: FontWeight.w500, color: AppColors.botanicalCharcoal, height: 1.45, italic: true),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Visual Breakdown Percentages
        _buildBreakdownSection(outfit.matchPercentages),
        const SizedBox(height: 24),

        // Actions: Save / Wear Today / Regenerate
        PrimaryButton(
          label: 'Save This Look',
          icon: Icons.bookmark_add_outlined,
          onPressed: () async {
            try {
              await ref.read(savedOutfitsProvider.notifier).saveOutfit(
                    name: '${state.selectedOccasion ?? 'Casual'} Look',
                    signature: outfit.signature,
                    score: outfit.score,
                    matchPercentages: {
                      'styleMatch': outfit.matchPercentages.styleMatch,
                      'colorHarmony': outfit.matchPercentages.colorHarmony,
                      'occasionMatch': outfit.matchPercentages.occasionMatch,
                      'weatherMatch': outfit.matchPercentages.weatherMatch,
                      'personalPreference':
                          outfit.matchPercentages.personalPreference,
                    },
                    explanation: outfit.explanation,
                    occasion: state.selectedOccasion,
                    style: state.selectedStyle,
                    items: outfit.items
                        .map((i) => {
                              'itemId': i.id,
                              'slot': i.category,
                            })
                        .toList(),
                  );
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Outfit saved to your looks!')),
              );
            } catch (e) {
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(formatSaveOutfitError(e))),
              );
            }
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: context.l10n.regenerate,
                icon: Icons.refresh_outlined,
                onPressed: () => notifier.generate(isRegenerate: true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SecondaryButton(
                label: 'Fit Critique',
                icon: Icons.fact_check_outlined,
                onPressed: () =>
                    _showOutfitCritiqueModal(context, outfit, state),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildBreakdownSection(MatchPercentagesDto match) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.warmStone,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.hairline),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'MATCH BREAKDOWN',
            style: AppType.label(size: 10, color: AppColors.secondaryMutedText, weight: FontWeight.w700, tracking: 1.2),
          ),
          const SizedBox(height: 14),
          _buildBreakdownBar('Style Match', match.styleMatch),
          const SizedBox(height: 12),
          _buildBreakdownBar('Color Harmony', match.colorHarmony),
          const SizedBox(height: 12),
          _buildBreakdownBar('Occasion Match', match.occasionMatch),
          const SizedBox(height: 12),
          _buildBreakdownBar('Weather Adapt', match.weatherMatch),
        ],
      ),
    );
  }

  Widget _buildBreakdownBar(String label, int value) {
    return Row(
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label.toUpperCase(),
            style: AppType.label(size: 10, color: AppColors.mutedSageGray, weight: FontWeight.w600, tracking: 0.6),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(1),
            child: LinearProgressIndicator(
              value: value / 100.0,
              minHeight: 2.0,
              backgroundColor: AppColors.hairline,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.deepOlive,
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        SizedBox(
          width: 38,
          child: Text(
            '$value%',
            textAlign: TextAlign.right,
            style: AppType.label(size: 11, color: AppColors.deepOlive, weight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  void _showOutfitCritiqueModal(
    BuildContext context,
    OutfitRecommendationModel outfit,
    OutfitGeneratorState state,
  ) {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: AppColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (ctx) => _OutfitCritiqueSheet(
        outfit: outfit,
        occasion: state.selectedOccasion,
      ),
    );
  }

  IconData _categoryIcon(String category) {
    return switch (category.toUpperCase()) {
      'TOPS' => Icons.checkroom,
      'BOTTOMS' => Icons.dry_cleaning,
      'OUTERWEAR' => Icons.layers_outlined,
      'FOOTWEAR' => Icons.skateboarding,
      _ => Icons.widgets_outlined,
    };
  }
}

class _OutfitCritiqueSheet extends ConsumerWidget {
  const _OutfitCritiqueSheet({
    required this.outfit,
    this.occasion,
  });

  final OutfitRecommendationModel outfit;
  final String? occasion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final params = OutfitCritiqueParams(
      itemIds: outfit.items.map((i) => i.id).toList(),
      occasion: occasion ?? 'CASUAL',
      temperatureC: 25.0,
    );
    final critiqueAsync = ref.watch(outfitCritiqueProvider(params));

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.hairline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              const Icon(
                Icons.fact_check_outlined,
                size: 20,
                color: AppColors.deepLuxuryAccent,
              ),
              const SizedBox(width: 8),
              Text(
                'STYLIST FIT CRITIQUE',
                style: AppType.label(size: 12, color: AppColors.deepLuxuryAccent, weight: FontWeight.w700, tracking: 1.2),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: critiqueAsync.when(
              data: (critique) => SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ScoreRing(
                          score: critique.overallScore,
                          size: 64,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Overall Styling Index',
                                style: AppType.label(size: 11, color: AppColors.mutedSageGray),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${critique.overallScore}/100',
                                style: AppType.heading(26, weight: FontWeight.w600, color: AppColors.deepOlive),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      critique.critique,
                      style: AppType.body(14, color: AppColors.botanicalCharcoal, height: 1.5),
                    ),
                    if (critique.strengths.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        'STRENGTHS',
                        style: AppType.label(size: 10, color: AppColors.deepOlive, weight: FontWeight.w700, tracking: 1.0),
                      ),
                      const SizedBox(height: 8),
                      ...critique.strengths.map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('• ', style: TextStyle(color: AppColors.deepOlive)),
                              Expanded(
                                child: Text(
                                  s,
                                  style: AppType.body(13, color: AppColors.botanicalCharcoal),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (critique.suggestions.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        'POTENTIAL IMPROVEMENTS',
                        style: AppType.label(size: 10, color: AppColors.mutedSageGray, weight: FontWeight.w700, tracking: 1.0),
                      ),
                      const SizedBox(height: 8),
                      ...critique.suggestions.map(
                        (imp) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('• ', style: TextStyle(color: AppColors.mutedSageGray)),
                              Expanded(
                                child: Text(
                                  imp,
                                  style: AppType.body(13, color: AppColors.botanicalCharcoal),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              loading: () => const Center(
                child: LoadingState(message: 'Analyzing look with Gemini...'),
              ),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: AppColors.mutedSageGray,
                        size: 28,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Stylist analysis unavailable right now',
                        style: AppType.body(13, color: AppColors.botanicalCharcoal),
                      ),
                      const SizedBox(height: 14),
                      AppButton(
                        label: 'Retry Analysis',
                        variant: AppButtonVariant.outline,
                        expand: false,
                        height: 38,
                        onPressed: () =>
                            ref.invalidate(outfitCritiqueProvider(params)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
