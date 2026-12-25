import 'package:flutter/material.dart';

import '../../../../design/design.dart';

class StickyHomeMastheadDelegate extends SliverPersistentHeaderDelegate {
  const StickyHomeMastheadDelegate({
    required this.topPadding,
    required this.onProfile,
  });

  final double topPadding;
  final VoidCallback onProfile;

  @override
  double get minExtent => topPadding + 56.0;

  @override
  double get maxExtent => topPadding + 56.0;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final isScrolled = overlapsContent || shrinkOffset > 0;
    final showProfileButton = MediaQuery.sizeOf(context).width < 900;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryCanvas,
        border: Border(
          bottom: BorderSide(
            color: isScrolled ? AppColors.hairlineDivider : Colors.transparent,
            width: 0.9,
          ),
        ),
      ),
      padding: EdgeInsets.only(top: topPadding),
      alignment: Alignment.center,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: SizedBox(
            height: 56,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'WARDROBE SENSE',
                        style: AppType.label(size: 12, color: AppColors.primaryTypographyInk, weight: FontWeight.w700, tracking: 2.4),
                      ),
                    ),
                  ),
                  if (showProfileButton) ...[
                    const SizedBox(width: 8),
                    Tooltip(
                      message: 'Profile',
                      child: Pressable(
                        semanticLabel: 'Profile',
                        focusRadius: AppRadius.pill,
                        scale: 0.94,
                        onTap: onProfile,
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: Center(
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: AppColors.secondarySurface,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.controlBorder,
                                  width: 0.9,
                                ),
                              ),
                              child: const Icon(
                                Icons.person_outline_rounded,
                                size: 19,
                                color: AppColors.primaryTypographyInk,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant StickyHomeMastheadDelegate oldDelegate) {
    return oldDelegate.topPadding != topPadding;
  }
}

class HomeGreetingHeader extends StatelessWidget {
  const HomeGreetingHeader({
    super.key,
    required this.greeting,
    required this.displayName,
    required this.formattedDate,
    required this.totalPieces,
    required this.savedLookCount,
  });

  final String greeting;
  final String displayName;
  final String formattedDate;
  final int totalPieces;
  final int savedLookCount;

  @override
  Widget build(BuildContext context) {
    final subtitle = totalPieces == 0
        ? 'Add your first garments to start composing outfits.'
        : savedLookCount > 0
            ? '$totalPieces garments archived · $savedLookCount saved ${savedLookCount == 1 ? 'look' : 'looks'}'
            : '$totalPieces ${totalPieces == 1 ? 'garment' : 'garments'} archived and ready to style.';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                formattedDate,
                style: AppType.label(
                  size: 11,
                  weight: FontWeight.w600,
                  tracking: 1.4,
                  color: AppColors.secondaryMutedText,
                ),
              ),
              if (totalPieces > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.sageSurfaceTint,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    border: Border.all(
                      color: AppColors.hairlineDivider,
                      width: 0.9,
                    ),
                  ),
                  child: Text(
                    '$totalPieces IN ROTATION',
                    style: AppType.label(
                      size: 10.5,
                      weight: FontWeight.w700,
                      tracking: 0.9,
                      color: AppColors.deepLuxuryAccent,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '$greeting,\n$displayName.',
            style: AppType.heading(36, weight: FontWeight.w600, color: AppColors.primaryTypographyInk, letterSpacing: -0.5, height: 1.08),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: AppType.body(13.5, color: AppColors.secondaryMutedText, height: 1.45),
          ),
        ],
      ),
    );
  }
}
