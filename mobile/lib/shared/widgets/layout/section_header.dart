import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../design/tokens/app_colors.dart';

/// Luxury Editorial Section Header.
///
/// Displays a small uppercase tracked-out overline in Sage / Muted Gray
/// (e.g., "CURATED FOR YOU") above a large Serif editorial title
/// (`Cormorant Garamond`), with an optional minimal text link on the right.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.overline,
    this.trailing,
    this.actionLabel,
    this.onActionTap,
    this.padding,
    this.crossAxisAlignment = CrossAxisAlignment.end,
  });

  /// The main large Serif editorial title.
  final String title;

  /// Small uppercase tracked-out overline in Sage / Muted Gray.
  final String? overline;

  /// Optional custom trailing widget.
  final Widget? trailing;

  /// Minimal text link label on the right (e.g., "VIEW ALL", "EXPLORE").
  final String? actionLabel;

  /// Action callback for [actionLabel].
  final VoidCallback? onActionTap;

  /// Optional padding.
  final EdgeInsetsGeometry? padding;

  /// Alignment of the trailing action with respect to title block.
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    Widget? rightWidget = trailing;

    if (rightWidget == null && actionLabel != null) {
      rightWidget = Semantics(
        button: true,
        label: actionLabel,
        child: InkWell(
          onTap: onActionTap,
          borderRadius: BorderRadius.circular(2),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  actionLabel!.toUpperCase(),
                  style: GoogleFonts.dmMono(
                    fontSize: 11,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600,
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
      );
    }

    final header = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (overline != null && overline!.trim().isNotEmpty) ...[
                Text(
                  overline!.toUpperCase(),
                  style: GoogleFonts.dmMono(
                    fontSize: 10,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondaryMutedText,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              Text(
                title,
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  height: 1.08,
                  letterSpacing: -0.3,
                  color: AppColors.primaryTypographyInk,
                ),
              ),
            ],
          ),
        ),
        if (rightWidget != null) ...[
          const SizedBox(width: 12),
          rightWidget,
        ],
      ],
    );

    if (padding != null) {
      return Padding(padding: padding!, child: header);
    }

    return header;
  }
}
