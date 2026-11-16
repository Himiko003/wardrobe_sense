import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../design/tokens/app_colors.dart';

enum BadgeVariant {
  /// Sage Surface Tint (#E6ECE8) with Deep Olive (#233329) text
  sage,

  /// Deep Luxury Olive (#233329) with Warm Ivory (#FBF9F5) text
  olive,

  /// Oatmeal / Warm Stone (#F2EFE9) with Botanical Charcoal text
  stone,

  /// Soft Mist Sage with Light Sage pulse dot for AI insights
  aiInsight,
}

/// Luxury Editorial Badge.
///
/// Refined boutique badge for AI compatibility match scores, status indicators,
/// and category stamps.
class Badge extends StatelessWidget {
  const Badge({
    super.key,
    required this.label,
    this.variant = BadgeVariant.sage,
    this.showDot = false,
    this.dotColor,
    this.padding,
    this.fontSize = 9.5,
  });

  /// Factory helper for AI compatibility scores (e.g., "[95% MATCH]")
  factory Badge.matchScore(int score) {
    return Badge(
      label: '[$score% MATCH]',
      variant: BadgeVariant.aiInsight,
      showDot: true,
      dotColor: AppColors.primaryBrandAccent,
    );
  }

  final String label;
  final BadgeVariant variant;
  final bool showDot;
  final Color? dotColor;
  final EdgeInsetsGeometry? padding;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, Color border) = switch (variant) {
      BadgeVariant.sage || BadgeVariant.aiInsight => (
        AppColors.sageSurfaceTint, // #E6ECE8
        AppColors.deepLuxuryAccent, // #233329
        AppColors.hairlineDivider, // #DCE2DD
      ),
      BadgeVariant.olive => (
        AppColors.deepLuxuryAccent, // #233329
        AppColors.primaryCanvas, // #FBF9F5
        AppColors.deepLuxuryAccent,
      ),
      BadgeVariant.stone => (
        AppColors.secondarySurface, // #F2EFE9
        AppColors.primaryTypographyInk, // #1C1D1B
        AppColors.hairlineDivider,
      ),
    };

    final effectiveDotColor = dotColor ??
        (variant == BadgeVariant.olive
            ? AppColors.primaryBrandAccent
            : AppColors.deepLuxuryAccent);

    return Container(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: border, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showDot) ...[
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: effectiveDotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label.toUpperCase(),
            style: GoogleFonts.dmMono(
              fontSize: fontSize,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

