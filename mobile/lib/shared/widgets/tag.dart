import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../design/tokens/app_colors.dart';

enum TagVariant {
  /// Soft Mist Sage fill (#E6ECE8) with Deep Olive text (#233329)
  sageTint,

  /// Oatmeal / Warm Stone fill (#F2EFE9) with botanical line
  stone,

  /// Transparent background with 1px hairline border (#DCE2DD)
  outline,

  /// Deep Luxury Olive fill (#233329) with Warm Ivory text (#FBF9F5)
  filled,
}

/// Luxury Editorial Boutique Tag.
///
/// Features tracked-out uppercase DM Mono typography, softened sharp corners,
/// and subtle botanical hairline borders.
class Tag extends StatelessWidget {
  const Tag({
    super.key,
    required this.label,
    this.variant = TagVariant.sageTint,
    this.icon,
    this.onTap,
    this.isSelected = false,
    this.padding,
  });

  final String label;
  final TagVariant variant;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool isSelected;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final effectiveVariant = isSelected ? TagVariant.filled : variant;

    final (Color bg, Color fg, Color border) = switch (effectiveVariant) {
      TagVariant.sageTint => (
        AppColors.sageSurfaceTint, // #E6ECE8
        AppColors.deepLuxuryAccent, // #233329
        AppColors.hairlineDivider, // #DCE2DD
      ),
      TagVariant.stone => (
        AppColors.secondarySurface, // #F2EFE9
        AppColors.primaryTypographyInk, // #1C1D1B
        AppColors.hairlineDivider,
      ),
      TagVariant.outline => (
        Colors.transparent,
        AppColors.secondaryMutedText, // #686E66
        AppColors.hairlineDivider,
      ),
      TagVariant.filled => (
        AppColors.deepLuxuryAccent, // #233329
        AppColors.primaryCanvas, // #FBF9F5
        AppColors.deepLuxuryAccent,
      ),
    };

    Widget content = Container(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: border, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 5),
          ],
          Text(
            label.toUpperCase(),
            style: GoogleFonts.dmMono(
              fontSize: 10,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(3),
        child: content,
      );
    }

    return content;
  }
}

