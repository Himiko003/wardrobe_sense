import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../design/design.dart';
import '../../../wardrobe/data/models/wardrobe_enums.dart';

/// Interactive tactile lookbook card for a style archetype in onboarding.
///
/// Features:
/// - Selected cards receive a 1.5px Deep Olive border (#233329) and a Light Sage badge (#8FA395).
/// - Unselected cards sit calmly on secondary surface (#F2EFE9) with subtle 1px hairline (#DCE2DD).
/// - Editorial typography with DM Mono metadata.
class StyleArchetypeCard extends StatelessWidget {
  const StyleArchetypeCard({
    super.key,
    required this.style,
    required this.title,
    required this.vibe,
    required this.description,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final WardrobeStyle style;
  final String title;
  final String vibe;
  final String description;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.98,
      child: AnimatedScale(
        scale: isSelected ? 1.02 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryCanvas : AppColors.secondarySurface,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: isSelected
                  ? AppColors.deepLuxuryAccent // 1.5px Deep Olive border (#233329)
                  : AppColors.hairlineDivider, // 1px subtle botanical border (#DCE2DD)
              width: isSelected ? 1.5 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.deepLuxuryAccent.withValues(
                  alpha: isSelected ? 0.06 : 0.02,
                ),
                blurRadius: isSelected ? 12 : 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Minimalist Square Pill for Icon
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.deepLuxuryAccent
                          : AppColors.sageSurfaceTint,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Icon(
                      icon,
                      size: 18,
                      color: isSelected
                          ? AppColors.primaryCanvas
                          : AppColors.deepLuxuryAccent,
                    ),
                  ),
                  // Light Sage Badge (#8FA395) when selected
                  if (isSelected)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBrandAccent, // #8FA395 Light Sage Badge
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(
                        'SELECTED',
                        style: GoogleFonts.dmMono(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                          color: AppColors.deepLuxuryAccent,
                        ),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(
                          color: AppColors.hairlineDivider,
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        '+ ADD',
                        style: GoogleFonts.dmMono(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.8,
                          color: AppColors.secondaryMutedText,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              // Vibe tag in DM Mono
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.sageSurfaceTint
                      : AppColors.primaryCanvas.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(
                  vibe.toUpperCase(),
                  style: GoogleFonts.dmMono(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepLuxuryAccent,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryTypographyInk,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: AppColors.secondaryMutedText,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
