import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../core/network/image_url_resolver.dart';
import '../../../../design/design.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/buttons/secondary_button.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/feedback/loading_state.dart';
import '../../../ai/presentation/providers/ai_providers.dart';
import '../../data/models/outfit_recommendation_model.dart';
import '../providers/stylist_providers.dart';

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
              style: GoogleFonts.dmMono(
                fontSize: 9.5,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w600,
                color: AppColors.mutedSageGray,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              context.l10n.stylistTitle,
              style: GoogleFonts.cormorantGaramond(
                fontSize: 26,
                fontWeight: FontWeight.w600,
                color: AppColors.deepOlive,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome, color: AppColors.deepOlive, size: 22),
            tooltip: context.l10n.aiStylistConsultation,
            onPressed: () => context.push('/stylist/chat'),
          ),
          IconButton(
            icon: const Icon(Icons.bookmarks_outlined, color: AppColors.deepOlive, size: 22),
            tooltip: context.l10n.savedOutfitsTooltip,
            onPressed: () => context.push('/stylist/saved'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // AI Stylist Consultation Banner
              _buildStylistChatBanner(),
              const SizedBox(height: 18),

              // Context Controls Header
              _buildContextSelector(state, notifier),
              const SizedBox(height: 24),

              // Generator Results
              if (state.isLoading)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: LoadingState(message: context.l10n.assemblingLooks),
                )
              else if (state.error != null)
                Padding(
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
                          style: AppType.body(13, color: AppColors.softBlack),
                        ),
                        const SizedBox(height: 16),
                        PrimaryButton(
                          label: context.l10n.retry,
                          onPressed: () => notifier.generate(),
                        ),
                      ],
                    ),
                  ),
                )
              else if (!state.hasOutfits)
                Padding(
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
                )
              else
                _buildOutfitDisplay(state, notifier),

              // Bottom padding for dock
              const SizedBox(height: 110),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStylistChatBanner() {
    return Pressable(
      onTap: () => context.push('/stylist/chat'),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.warmStone,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.hairline),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.deepOlive,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Icon(
                Icons.auto_awesome,
                size: 20,
                color: AppColors.warmIvory,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'ATELIER CONSULTATION',
                        style: GoogleFonts.dmMono(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepOlive,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.sageSurfaceTint,
                          borderRadius: BorderRadius.circular(2),
                          border: Border.all(color: AppColors.hairline),
                        ),
                        child: Text(
                          'ACTIVE',
                          style: GoogleFonts.dmMono(
                            fontSize: 8,
                            fontWeight: FontWeight.w600,
                            color: AppColors.deepOlive,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.stylistChatBannerDesc,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      color: AppColors.mutedSageGray,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 13,
              color: AppColors.mutedSageGray,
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
                style: GoogleFonts.dmMono(
                  fontSize: 10,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mutedSageGray,
                ),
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
                  style: GoogleFonts.dmMono(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepOlive,
                  ),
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
          Text(
            'STYLE TARGET',
            style: GoogleFonts.dmMono(
              fontSize: 10,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
              color: AppColors.mutedSageGray,
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: _styles.map((sty) {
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
              }).toList(),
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
            Row(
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
                          color: AppColors.lightSage,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${outfit.score.round()}% MATCH',
                        style: GoogleFonts.dmMono(
                          fontSize: 10.5,
                          color: AppColors.deepOlive,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Look $current of $total',
                  style: GoogleFonts.dmMono(
                    fontSize: 11,
                    color: AppColors.mutedSageGray,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            Row(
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
                          style: GoogleFonts.dmMono(
                            fontSize: 9.5,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w700,
                            color: AppColors.mutedSageGray,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.name,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.botanicalCharcoal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          [
                            item.primaryColor,
                            if (item.style != null) item.style,
                          ].join(' • '),
                          style: GoogleFonts.dmMono(
                            fontSize: 10.5,
                            color: AppColors.mutedSageGray,
                          ),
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
                    style: GoogleFonts.dmMono(
                      fontSize: 10,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w700,
                      color: AppColors.mutedSageGray,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '“${outfit.explanation}”',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 18,
                  height: 1.45,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w500,
                  color: AppColors.botanicalCharcoal,
                ),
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
                SnackBar(content: Text('Failed to save outfit: $e')),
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
                label: 'AI Critique',
                icon: Icons.auto_awesome,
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'COMPATIBILITY MATRIX',
                style: GoogleFonts.dmMono(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mutedSageGray,
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                'AI SYNTHESIS',
                style: GoogleFonts.dmMono(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.mutedSageGray,
                  letterSpacing: 1.0,
                ),
              ),
            ],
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
            style: GoogleFonts.dmMono(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.mutedSageGray,
              letterSpacing: 0.6,
            ),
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
            style: GoogleFonts.dmMono(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.deepOlive,
            ),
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
      isScrollControlled: true,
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
              const Icon(Icons.auto_awesome, size: 20, color: AppColors.deepOlive),
              const SizedBox(width: 8),
              Text(
                'AI STYLIST CRITIQUE',
                style: GoogleFonts.dmMono(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: AppColors.deepOlive,
                ),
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
                                style: GoogleFonts.dmMono(
                                  fontSize: 11,
                                  color: AppColors.mutedSageGray,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${critique.overallScore}/100',
                                style: GoogleFonts.cormorantGaramond(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.deepOlive,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      critique.critique,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        height: 1.5,
                        color: AppColors.botanicalCharcoal,
                      ),
                    ),
                    if (critique.strengths.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        'STRENGTHS',
                        style: GoogleFonts.dmMono(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepOlive,
                          letterSpacing: 1.0,
                        ),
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
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    color: AppColors.botanicalCharcoal,
                                  ),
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
                        style: GoogleFonts.dmMono(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.mutedSageGray,
                          letterSpacing: 1.0,
                        ),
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
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    color: AppColors.botanicalCharcoal,
                                  ),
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
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: AppColors.botanicalCharcoal,
                        ),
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
