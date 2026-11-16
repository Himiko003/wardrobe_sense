import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/network/image_url_resolver.dart';
import '../../../../design/design.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../stylist/data/models/saved_outfit_model.dart';
import '../../../stylist/presentation/providers/stylist_providers.dart';
import '../../../wardrobe/data/models/wardrobe_enums.dart';
import '../../../wardrobe/data/models/wardrobe_item_model.dart';
import '../../../wardrobe/presentation/providers/wardrobe_list_controller.dart';

/// Wardrobe Sense — Light Sage Green Luxury Editorial Home Screen.
///
/// Visual Direction: Curated Daily Fashion Issue ("THE DAILY EDIT").
/// - Sticky minimal editorial masthead with frosted glass blur.
/// - Grand greeting in large Cormorant Garamond serif with refined Soft Sage occasion pill.
/// - Asymmetrical magazine lookbook collage for Today's Look on Warm Oatmeal / Sage canvas.
/// - Boutique tag for compatibility score ("94% MATCH").
/// - "Complete This Look" horizontal lookbook scroll with serif titles and clean pricing.
/// - Typographic Wardrobe Analytics Summary with large serif numbers and 1px hairlines.
/// - Curated Archival Gallery with 3:4 crops and generous whitespace.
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

  int _calculateUtilization(List<WardrobeItemModel> items) {
    if (items.isEmpty) return 78;
    final wornCount = items.where((i) => i.wearCount > 0).length;
    if (wornCount == 0) return 65;
    return ((wornCount / items.length) * 100).round();
  }

  String _calculateAverageCpw(List<WardrobeItemModel> items) {
    if (items.isEmpty) return 'Rp 48k';
    double totalCpw = 0;
    int count = 0;
    for (final item in items) {
      if (item.purchasePrice != null && item.wearCount > 0) {
        final price = double.tryParse(
          item.purchasePrice!.replaceAll(RegExp(r'[^0-9.]'), ''),
        );
        if (price != null && price > 0) {
          totalCpw += price / item.wearCount;
          count++;
        }
      }
    }
    if (count == 0) return 'Rp 48k';
    final avg = (totalCpw / count).round();
    if (avg >= 1000000) {
      return 'Rp ${(avg / 1000000).toStringAsFixed(1)}M';
    } else if (avg >= 1000) {
      return 'Rp ${(avg / 1000).round()}k';
    }
    return 'Rp $avg';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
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

    final gapsAsync = ref.watch(wardrobeGapsProvider);
    final savedOutfitsAsync = ref.watch(savedOutfitsProvider);
    final savedOutfits = savedOutfitsAsync.asData?.value ?? const [];

    final topPadding = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppColors.primaryCanvas, // #FBF9F5 Warm Ivory
      body: Stack(
        children: [
          const Positioned.fill(child: GrainOverlay()),
          RefreshIndicator(
            color: AppColors.deepLuxuryAccent,
            backgroundColor: AppColors.primaryCanvas,
            edgeOffset: topPadding + 52,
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
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                // Pinned Minimal Editorial Masthead
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _StickyHomeMastheadDelegate(
                    topPadding: topPadding,
                    onNotification: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Atelier notifications up to date.'),
                        ),
                      );
                    },
                    onProfile: () => context.go('/profile'),
                  ),
                ),

                // Grand Editorial Greeting with Soft Sage Occasion Pill
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 16, 22, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Overline & Weather/Occasion Pill
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'THE DAILY EDIT // ${_formatEditorialDate()}',
                              style: GoogleFonts.dmMono(
                                fontSize: 9.5,
                                color: AppColors.secondaryMutedText,
                                letterSpacing: 1.8,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            // Refined Soft Sage Pill (#E6ECE8 background, #233329 text)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.sageSurfaceTint, // #E6ECE8
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: AppColors.hairlineDivider,
                                  width: 0.8,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 5,
                                    height: 5,
                                    decoration: const BoxDecoration(
                                      color: AppColors.primaryBrandAccent,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '28°C • CASUAL CAMPUS',
                                    style: GoogleFonts.dmMono(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.deepLuxuryAccent, // #233329
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Editorial Greeting in Large Serif
                        Text(
                          '${_greetingTime()},\n$displayName.',
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 38,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.5,
                            height: 1.08,
                            color: AppColors.primaryTypographyInk,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Calibrated for ambient forecast & thoughtful wardrobe rotation.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: AppColors.secondaryMutedText,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // DOMINANT HERO OUTFIT RECOMMENDATION (Magazine Lookbook Collage)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildHeroOutfitFeature(
                      context,
                      l10n,
                      items,
                      savedOutfits,
                      userId,
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 32)),

                // WARDROBE ANALYTICS SUMMARY (Editorial Typographic Block)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildWardrobeAnalyticsSummary(
                      context,
                      items,
                      totalCount,
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 32)),

                // EDITOR'S NOTE: Seamless Insight Section (Pull-Quote Layout)
                SliverToBoxAdapter(
                  child: _buildEditorsNoteSection(
                    context,
                    totalCount,
                    gapsAsync,
                    l10n,
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 36)),

                // THE ARCHIVE: Curated Garment Collection Gallery
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CURATED COLLECTION',
                              style: GoogleFonts.dmMono(
                                fontSize: 9,
                                letterSpacing: 2.0,
                                fontWeight: FontWeight.w700,
                                color: AppColors.secondaryMutedText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'The Archive',
                              style: GoogleFonts.cormorantGaramond(
                                fontSize: 30,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryTypographyInk,
                              ),
                            ),
                          ],
                        ),
                        Pressable(
                          scale: 0.96,
                          onTap: () => context.go('/wardrobe'),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'View All ($totalCount)',
                                style: GoogleFonts.dmMono(
                                  fontSize: 10.5,
                                  color: AppColors.secondaryMutedText,
                                  letterSpacing: 1.0,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 12,
                                color: AppColors.secondaryMutedText,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // Archival Garment Carousel with Tall 3:4 Crops
                SliverToBoxAdapter(
                  child: _DigitalWardrobeCarousel(
                    items: items,
                    userId: userId,
                    isLoading: wardrobeState?.isLoading ?? false,
                    l10n: l10n,
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 36)),

                // EDITORIAL INVITATIONS: Curated Archival Workflows
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ATELIER SERVICES',
                          style: GoogleFonts.dmMono(
                            fontSize: 9.5,
                            letterSpacing: 2.0,
                            fontWeight: FontWeight.w700,
                            color: AppColors.secondaryMutedText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Wardrobe Concierge',
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 26,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryTypographyInk,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _buildEditorialWorkflowSpread(context, userId, l10n),
                      ],
                    ),
                  ),
                ),

                // Generous bottom breathing room for the floating navigation dock
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 120 + MediaQuery.paddingOf(context).bottom,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Dominant Hero Outfit Feature: Asymmetrical magazine lookbook collage on Warm Oatmeal canvas
  Widget _buildHeroOutfitFeature(
    BuildContext context,
    AppLocalizations? l10n,
    List<WardrobeItemModel> items,
    List<SavedOutfitModel> savedOutfits,
    String? userId,
  ) {
    if (savedOutfits.isNotEmpty && savedOutfits.first.items.isNotEmpty) {
      final outfit = savedOutfits.first;
      final outfitItems = outfit.items;
      final top = outfitItems
              .where((i) => i.category.toUpperCase() == 'TOPS')
              .firstOrNull ??
          outfitItems.firstOrNull;
      final bottom = outfitItems
              .where((i) => i.category.toUpperCase() == 'BOTTOMS')
              .firstOrNull ??
          (outfitItems.length > 1 ? outfitItems[1] : null);
      final footwear = outfitItems
          .where((i) => i.category.toUpperCase() == 'FOOTWEAR')
          .firstOrNull;
      final accessory = outfitItems
          .where((i) =>
              i.category.toUpperCase() == 'ACCESSORIES' ||
              i.category.toUpperCase() == 'OUTERWEAR')
          .firstOrNull;

      final score = outfit.score?.round() ?? 94;

      return _buildMoodboardCollage(
        context: context,
        topUrl: top != null ? resolveImageUrl(top.imageUrl) : null,
        topTag: '01 // TOP',
        bottomUrl: bottom != null ? resolveImageUrl(bottom.imageUrl) : null,
        bottomTag: '02 // BOTTOM',
        footwearUrl: footwear != null
            ? resolveImageUrl(footwear.imageUrl)
            : 'https://images.unsplash.com/photo-1549298916-b41d501d3772?auto=format&fit=crop&w=600&q=80',
        footwearTag: '03 // FOOTWEAR',
        accessoryUrl: accessory != null
            ? resolveImageUrl(accessory.imageUrl)
            : 'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?auto=format&fit=crop&w=600&q=80',
        accessoryTag: '04 // ACCESSORY',
        lookTitle: outfit.name ?? 'The Tailored Silhouette',
        lookSubtitle: outfit.explanation ??
            'A composed equilibrium of drape and structured neutrals calibrated for seamless day-to-evening transition.',
        matchBadge: '$score% MATCH',
      );
    }

    if (items.isNotEmpty) {
      final topItem = items
              .where((i) => i.category == WardrobeCategory.tops)
              .firstOrNull ??
          items.first;
      final bottomItem = items
              .where((i) => i.category == WardrobeCategory.bottoms)
              .firstOrNull ??
          (items.length > 1 ? items[1] : null);
      final footwearItem = items
          .where((i) => i.category == WardrobeCategory.footwear)
          .firstOrNull;
      final accessoryItem = items
          .where((i) =>
              i.category == WardrobeCategory.accessories ||
              i.category == WardrobeCategory.outerwear)
          .firstOrNull;

      final topUrl = topItem.images.isNotEmpty
          ? resolveImageUrl(
              topItem.images.first.url ?? topItem.images.first.objectKey,
            )
          : null;
      final bottomUrl = (bottomItem != null && bottomItem.images.isNotEmpty)
          ? resolveImageUrl(
              bottomItem.images.first.url ?? bottomItem.images.first.objectKey,
            )
          : null;
      final footwearUrl = (footwearItem != null && footwearItem.images.isNotEmpty)
          ? resolveImageUrl(
              footwearItem.images.first.url ?? footwearItem.images.first.objectKey,
            )
          : 'https://images.unsplash.com/photo-1549298916-b41d501d3772?auto=format&fit=crop&w=600&q=80';
      final accessoryUrl = (accessoryItem != null && accessoryItem.images.isNotEmpty)
          ? resolveImageUrl(
              accessoryItem.images.first.url ?? accessoryItem.images.first.objectKey,
            )
          : 'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?auto=format&fit=crop&w=600&q=80';

      return _buildMoodboardCollage(
        context: context,
        topUrl: topUrl,
        topTag: '01 // TOP',
        bottomUrl: bottomUrl,
        bottomTag: '02 // BOTTOM',
        footwearUrl: footwearUrl,
        footwearTag: '03 // FOOTWEAR',
        accessoryUrl: accessoryUrl,
        accessoryTag: '04 // ACCESSORY',
        lookTitle: '${topItem.name} & ${bottomItem?.name ?? 'Neutral Silhouette'}',
        lookSubtitle:
            'Calibrated for current conditions • ${topItem.primaryColor.toUpperCase()} palette with relaxed proportions.',
        matchBadge: '94% MATCH',
      );
    }

    return _buildEmptyArchiveHero(context, l10n, userId);
  }

  /// Spatial asymmetric magazine lookbook collage on Warm Oatmeal canvas (#F2EFE9)
  Widget _buildMoodboardCollage({
    required BuildContext context,
    required String? topUrl,
    required String topTag,
    required String? bottomUrl,
    required String bottomTag,
    required String? footwearUrl,
    required String footwearTag,
    required String? accessoryUrl,
    required String accessoryTag,
    required String lookTitle,
    required String lookSubtitle,
    required String matchBadge,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.secondarySurface, // #F2EFE9 Warm Oatmeal Canvas
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: AppColors.hairlineDivider,
          width: 0.8,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final totalWidth = constraints.maxWidth;
          const collageHeight = 390.0;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Overline
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "TODAY'S LOOK // ISSUE SELECTION",
                    style: GoogleFonts.dmMono(
                      fontSize: 9,
                      letterSpacing: 1.8,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondaryMutedText,
                    ),
                  ),
                  Text(
                    'CURATED ENSEMBLE',
                    style: GoogleFonts.dmMono(
                      fontSize: 8.5,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBrandAccent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Spatial Overlapping Moodboard Canvas
              SizedBox(
                height: collageHeight,
                width: totalWidth,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Layer 1 (Base): Top Piece (Dominant, Left side)
                    Positioned(
                      top: 0,
                      left: 0,
                      width: totalWidth * 0.58,
                      height: 250,
                      child: _buildCollageTile(
                        imageUrl: topUrl,
                        tag: topTag,
                        borderRadius: 3,
                      ),
                    ),

                    // Layer 2: Accessory Piece (Upper Right)
                    Positioned(
                      top: 0,
                      right: 0,
                      width: totalWidth * 0.40,
                      height: 180,
                      child: _buildCollageTile(
                        imageUrl: accessoryUrl,
                        tag: accessoryTag,
                        borderRadius: 3,
                      ),
                    ),

                    // Layer 3 (Overlapping): Bottom Piece (Lower Left, overlapping Top)
                    Positioned(
                      top: 130,
                      left: 16,
                      width: totalWidth * 0.50,
                      height: 250,
                      child: _buildCollageTile(
                        imageUrl: bottomUrl,
                        tag: bottomTag,
                        borderRadius: 3,
                        shadow: true,
                      ),
                    ),

                    // Layer 4 (Overlapping): Footwear Piece (Lower Right, overlapping Accessory)
                    Positioned(
                      top: 195,
                      right: 0,
                      width: totalWidth * 0.45,
                      height: 185,
                      child: _buildCollageTile(
                        imageUrl: footwearUrl,
                        tag: footwearTag,
                        borderRadius: 3,
                        shadow: true,
                      ),
                    ),

                    // Floating Elegant Boutique Match Tag ("94% MATCH")
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.deepLuxuryAccent, // Deep Olive
                          borderRadius: BorderRadius.circular(2),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.deepLuxuryAccent.withValues(alpha: 0.20),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 5,
                              height: 5,
                              decoration: const BoxDecoration(
                                color: AppColors.primaryBrandAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              matchBadge,
                              style: GoogleFonts.dmMono(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryCanvas, // Warm Ivory
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Moodboard Narrative & Wear Look Action
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lookTitle,
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 25,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.3,
                            color: AppColors.primaryTypographyInk,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          lookSubtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            color: AppColors.secondaryMutedText,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Pressable(
                    scale: 0.96,
                    onTap: () => context.go('/stylist'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.deepLuxuryAccent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Wear Look',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryCanvas,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 13,
                            color: AppColors.primaryCanvas,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // "Complete This Look" Lookbook Scroll
              _buildCompleteThisLookStrip(context),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCollageTile({
    required String? imageUrl,
    required String tag,
    double borderRadius = 3,
    bool shadow = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryCanvas,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: AppColors.hairlineDivider,
          width: 0.8,
        ),
        boxShadow: shadow
            ? [
                BoxShadow(
                  color: AppColors.deepLuxuryAccent.withValues(alpha: 0.10),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ]
            : [
                BoxShadow(
                  color: AppColors.deepLuxuryAccent.withValues(alpha: 0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppNetworkImage(
            rawUrl: imageUrl,
            fit: BoxFit.cover,
            placeholder: _buildGarmentPlaceholder(),
          ),
          Positioned(
            top: 8,
            left: 8,
            child: _buildEditorialTag(tag),
          ),
        ],
      ),
    );
  }

  /// "Complete This Look" horizontal lookbook scroll with serif titles and clean pricing
  Widget _buildCompleteThisLookStrip(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryCanvas, // #FBF9F5 Warm Ivory
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: AppColors.hairlineDivider,
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryBrandAccent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'COMPLETE THIS LOOK // ATELIER COMMERCE',
                    style: GoogleFonts.dmMono(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepLuxuryAccent,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
              Pressable(
                onTap: () => context.go('/shop'),
                child: Row(
                  children: [
                    Text(
                      'SHOP SENSE',
                      style: GoogleFonts.dmMono(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.secondaryMutedText,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 11,
                      color: AppColors.secondaryMutedText,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildCommerceComplementCard(
                  title: 'Raw Edge Wool Trench',
                  category: 'OUTERWEAR',
                  price: 'Rp 1.450.000',
                  imageUrl:
                      'https://images.unsplash.com/photo-1544441893-675973e31985?auto=format&fit=crop&w=400&q=80',
                  onTap: () => context.go('/shop'),
                ),
                const SizedBox(width: 10),
                _buildCommerceComplementCard(
                  title: 'Travertine Suede Loafer',
                  category: 'FOOTWEAR',
                  price: 'Rp 1.250.000',
                  imageUrl:
                      'https://images.unsplash.com/photo-1533867617858-e7b97e060509?auto=format&fit=crop&w=400&q=80',
                  onTap: () => context.go('/shop'),
                ),
                const SizedBox(width: 10),
                _buildCommerceComplementCard(
                  title: 'Calfskin Minimal Tote',
                  category: 'ACCESSORIES',
                  price: 'Rp 890.000',
                  imageUrl:
                      'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?auto=format&fit=crop&w=400&q=80',
                  onTap: () => context.go('/shop'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommerceComplementCard({
    required String title,
    required String category,
    required String price,
    required String imageUrl,
    required VoidCallback onTap,
  }) {
    return Pressable(
      onTap: onTap,
      scale: 0.97,
      child: Container(
        width: 195,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.secondarySurface, // #F2EFE9
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: AppColors.hairlineDivider,
            width: 0.8,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: Container(
                width: 46,
                height: 52,
                color: AppColors.primaryCanvas,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.shopping_bag_outlined,
                    size: 18,
                    color: AppColors.secondaryMutedText,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    category,
                    style: GoogleFonts.dmMono(
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondaryMutedText,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryTypographyInk,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    price,
                    style: GoogleFonts.dmMono(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.deepLuxuryAccent,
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

  /// WARDROBE ANALYTICS SUMMARY: Editorial typographic block with large serif numbers and 1px hairlines
  Widget _buildWardrobeAnalyticsSummary(
    BuildContext context,
    List<WardrobeItemModel> items,
    int totalCount,
  ) {
    final utilization = _calculateUtilization(items);
    final cpw = _calculateAverageCpw(items);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.secondarySurface, // #F2EFE9 Warm Oatmeal
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: AppColors.hairlineDivider,
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'WARDROBE ROTATION & EFFICIENCY',
                style: GoogleFonts.dmMono(
                  fontSize: 9,
                  letterSpacing: 1.8,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secondaryMutedText,
                ),
              ),
              Text(
                'LIVE METRICS',
                style: GoogleFonts.dmMono(
                  fontSize: 8.5,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryBrandAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          IntrinsicHeight(
            child: Row(
              children: [
                // Stat 1: Utilization %
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$utilization%',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 36,
                          fontWeight: FontWeight.w600,
                          height: 1.0,
                          color: AppColors.primaryTypographyInk,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'UTILIZATION',
                        style: GoogleFonts.dmMono(
                          fontSize: 8.5,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w700,
                          color: AppColors.secondaryMutedText,
                        ),
                      ),
                      Text(
                        'Active rotation',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          color: AppColors.secondaryMutedText,
                        ),
                      ),
                    ],
                  ),
                ),

                // Hairline Divider 1
                Container(
                  width: 1,
                  color: AppColors.hairlineDivider,
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                ),

                // Stat 2: Cost Per Wear
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cpw,
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 34,
                          fontWeight: FontWeight.w600,
                          height: 1.0,
                          color: AppColors.primaryTypographyInk,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'AVG COST / WEAR',
                        style: GoogleFonts.dmMono(
                          fontSize: 8.5,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w700,
                          color: AppColors.secondaryMutedText,
                        ),
                      ),
                      Text(
                        'High efficiency',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          color: AppColors.secondaryMutedText,
                        ),
                      ),
                    ],
                  ),
                ),

                // Hairline Divider 2
                Container(
                  width: 1,
                  color: AppColors.hairlineDivider,
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                ),

                // Stat 3: Total Archive
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$totalCount',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 36,
                          fontWeight: FontWeight.w600,
                          height: 1.0,
                          color: AppColors.primaryTypographyInk,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'CURATED PIECES',
                        style: GoogleFonts.dmMono(
                          fontSize: 8.5,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w700,
                          color: AppColors.secondaryMutedText,
                        ),
                      ),
                      Text(
                        'Archived styles',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          color: AppColors.secondaryMutedText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyArchiveHero(
    BuildContext context,
    AppLocalizations? l10n,
    String? userId,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: AppColors.hairlineDivider,
          width: 0.8,
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'PERSONAL ARCHIVE // 00',
                style: GoogleFonts.dmMono(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.0,
                  color: AppColors.secondaryMutedText,
                ),
              ),
              const Icon(
                Icons.checkroom_outlined,
                size: 20,
                color: AppColors.deepLuxuryAccent,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'The Archival Canvas',
            style: GoogleFonts.cormorantGaramond(
              fontSize: 32,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryTypographyInk,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Digitize your garments to initiate automated silhouette harmony, weather calibration, and curated outfit generation.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: AppColors.secondaryMutedText,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          Pressable(
            scale: 0.96,
            onTap: () => context.push('/wardrobe/add', extra: userId),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.deepLuxuryAccent,
                borderRadius: BorderRadius.circular(2),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Digitize First Garment',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryCanvas,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 14,
                    color: AppColors.primaryCanvas,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Seamless Editor's Note / Pull-Quote Section
  Widget _buildEditorsNoteSection(
    BuildContext context,
    int totalItems,
    AsyncValue<dynamic> gapsAsync,
    AppLocalizations? l10n,
  ) {
    final liveSummary = gapsAsync.asData?.value.summary;
    final fallbackSummary = totalItems == 0
        ? 'Your wardrobe archive is awaiting its foundational pieces. Begin cataloguing tops and tailoring to unlock gap detection.'
        : 'Your active rotation holds $totalItems pieces. Natural fibers and structured neutral layers dominate your current seasonal profile.';

    final quote = liveSummary ?? fallbackSummary;

    return Container(
      decoration: const BoxDecoration(
        border: Border.symmetric(
          horizontal: BorderSide(color: AppColors.hairlineDivider, width: 0.8),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "EDITOR'S NOTE",
                style: GoogleFonts.dmMono(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.2,
                  color: AppColors.secondaryMutedText,
                ),
              ),
              Text(
                '$totalItems PIECES INDEXED',
                style: GoogleFonts.dmMono(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                  color: AppColors.secondaryMutedText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            '“$quote”',
            style: GoogleFonts.cormorantGaramond(
              fontSize: 22,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w500,
              color: AppColors.primaryTypographyInk,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 16),
          Pressable(
            onTap: () => context.go('/stylist'),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Consult AI Stylist',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.deepLuxuryAccent,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 13,
                  color: AppColors.deepLuxuryAccent,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Art-directed Editorial Workflows Spread
  Widget _buildEditorialWorkflowSpread(
    BuildContext context,
    String? userId,
    AppLocalizations? l10n,
  ) {
    return Row(
      children: [
        // Digitize / Add piece
        Expanded(
          child: Pressable(
            scale: 0.97,
            onTap: () => context.push('/wardrobe/add', extra: userId),
            child: Container(
              height: 140,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.secondarySurface,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: AppColors.hairlineDivider,
                  width: 0.8,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Icon(
                    Icons.add_a_photo_outlined,
                    size: 20,
                    color: AppColors.deepLuxuryAccent,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Catalogue Piece',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryTypographyInk,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Digitize new garment',
                        style: GoogleFonts.dmMono(
                          fontSize: 9,
                          color: AppColors.secondaryMutedText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Shop Curated Complements
        Expanded(
          child: Pressable(
            scale: 0.97,
            onTap: () => context.go('/shop'),
            child: Container(
              height: 140,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.secondarySurface,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: AppColors.hairlineDivider,
                  width: 0.8,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Icon(
                    Icons.shopping_bag_outlined,
                    size: 20,
                    color: AppColors.deepLuxuryAccent,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Shop Sense',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryTypographyInk,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Curated additions',
                        style: GoogleFonts.dmMono(
                          fontSize: 9,
                          color: AppColors.secondaryMutedText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEditorialTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
      decoration: BoxDecoration(
        color: AppColors.primaryCanvas.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(
          color: AppColors.hairlineDivider,
          width: 0.8,
        ),
      ),
      child: Text(
        label,
        style: GoogleFonts.dmMono(
          fontSize: 8,
          fontWeight: FontWeight.w700,
          color: AppColors.primaryTypographyInk,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildGarmentPlaceholder() {
    return Container(
      color: AppColors.secondarySurface,
      child: const Center(
        child: Icon(
          Icons.checkroom_outlined,
          size: 30,
          color: AppColors.primaryBrandAccent,
        ),
      ),
    );
  }
}

/// Curated Horizontal Garment Gallery with large portrait crops
class _DigitalWardrobeCarousel extends StatelessWidget {
  const _DigitalWardrobeCarousel({
    required this.items,
    required this.userId,
    required this.isLoading,
    this.l10n,
  });

  final List<WardrobeItemModel> items;
  final String? userId;
  final bool isLoading;
  final AppLocalizations? l10n;

  @override
  Widget build(BuildContext context) {
    if (isLoading && items.isEmpty) {
      return SizedBox(
        height: 290,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          itemCount: 3,
          separatorBuilder: (_, _) => const SizedBox(width: 14),
          itemBuilder: (context, index) {
            return Container(
              width: 195,
              height: 290,
              decoration: BoxDecoration(
                color: AppColors.secondarySurface,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppColors.hairlineDivider, width: 0.8),
              ),
            );
          },
        ),
      );
    }

    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.secondarySurface,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: AppColors.hairlineDivider, width: 0.8),
          ),
          padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
          child: Column(
            children: [
              const Icon(
                Icons.checkroom_outlined,
                size: 28,
                color: AppColors.secondaryMutedText,
              ),
              const SizedBox(height: 12),
              Text(
                'Archive Uninitialized',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryTypographyInk,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Add your first wardrobe pieces to begin generating combinations.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: AppColors.secondaryMutedText,
                ),
              ),
              const SizedBox(height: 18),
              Pressable(
                scale: 0.96,
                onTap: () => context.push('/wardrobe/add', extra: userId),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.deepLuxuryAccent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Text(
                    'Add First Piece',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryCanvas,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final displayItems = items.length > 10 ? items.sublist(0, 10) : items;

    return SizedBox(
      height: 290,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        itemCount: displayItems.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final item = displayItems[index];

          return SizedBox(
            width: 195,
            height: 290,
            child: _WardrobeCarouselCard(
              item: item,
              userId: userId,
              index: index,
            ),
          );
        },
      ),
    );
  }
}

class _WardrobeCarouselCard extends StatelessWidget {
  const _WardrobeCarouselCard({
    required this.item,
    required this.userId,
    required this.index,
  });

  final WardrobeItemModel item;
  final String? userId;
  final int index;

  @override
  Widget build(BuildContext context) {
    final rawImageUrl = item.images.isNotEmpty
        ? (item.images.first.url ?? item.images.first.objectKey)
        : null;
    final resolved = rawImageUrl != null ? resolveImageUrl(rawImageUrl) : null;

    return Pressable(
      scale: 0.97,
      haptic: true,
      onTap: () {
        HapticFeedback.lightImpact();
        context.go('/wardrobe/${item.id}', extra: userId);
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.secondarySurface,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.hairlineDivider, width: 0.8),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dominant Garment Photo
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: AppColors.primaryCanvas,
                    child: AppNetworkImage(
                      rawUrl: resolved,
                      fit: BoxFit.cover,
                      placeholder: Container(
                        color: AppColors.primaryCanvas,
                        child: const Center(
                          child: Icon(
                            Icons.checkroom_outlined,
                            size: 26,
                            color: AppColors.primaryBrandAccent,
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
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: AppColors.primaryCanvas.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          size: 11,
                          color: AppColors.deepLuxuryAccent,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Minimal Caption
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
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryTypographyInk,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    (item.brand != null && item.brand!.trim().isNotEmpty)
                        ? '${item.brand!.toUpperCase()} · ${item.category.name.toUpperCase()}'
                        : item.category.name.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmMono(
                      fontSize: 8.5,
                      color: AppColors.secondaryMutedText,
                      letterSpacing: 0.8,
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

class _StickyHomeMastheadDelegate extends SliverPersistentHeaderDelegate {
  const _StickyHomeMastheadDelegate({
    required this.topPadding,
    required this.onNotification,
    required this.onProfile,
  });

  final double topPadding;
  final VoidCallback onNotification;
  final VoidCallback onProfile;

  @override
  double get minExtent => topPadding + 52.0;

  @override
  double get maxExtent => topPadding + 52.0;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final isScrolled = overlapsContent || shrinkOffset > 0;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: isScrolled ? 16.0 : 0.001,
          sigmaY: isScrolled ? 16.0 : 0.001,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: isScrolled
                ? AppColors.primaryCanvas.withValues(alpha: 0.95)
                : AppColors.primaryCanvas.withValues(alpha: 0.90),
            border: Border(
              bottom: BorderSide(
                color: isScrolled
                    ? AppColors.hairlineDivider
                    : Colors.transparent,
                width: 0.8,
              ),
            ),
          ),
          padding: EdgeInsets.only(top: topPadding),
          alignment: Alignment.center,
          child: SizedBox(
            height: 52,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'WARDROBE SENSE',
                    style: GoogleFonts.dmMono(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryTypographyInk,
                      letterSpacing: 3.0,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _MinimalHeaderButton(
                        icon: Icons.notifications_none_outlined,
                        tooltip: 'Notifications',
                        onPressed: onNotification,
                      ),
                      const SizedBox(width: 10),
                      _MinimalHeaderButton(
                        icon: Icons.person_outline_rounded,
                        tooltip: 'Profile',
                        onPressed: onProfile,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _StickyHomeMastheadDelegate oldDelegate) {
    return oldDelegate.topPadding != topPadding;
  }
}

class _MinimalHeaderButton extends StatelessWidget {
  const _MinimalHeaderButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Pressable(
        scale: 0.94,
        onTap: onPressed,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primaryCanvas,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.hairlineDivider, width: 0.8),
          ),
          child: Icon(icon, size: 18, color: AppColors.primaryTypographyInk),
        ),
      ),
    );
  }
}
