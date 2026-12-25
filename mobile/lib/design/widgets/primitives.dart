import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../motion/motion_widgets.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_motion.dart';
import '../tokens/app_typography.dart';

/// Subtle frosted surface: blurred backdrop, warm ivory veil, hairline edge.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    required this.child,
    super.key,
    this.radius = 16,
    this.blur = 20,
    this.padding,
    this.tint = const Color(0xD9F4F0E8),
    this.borderColor = AppColors.hairlineStrong,
  });

  final Widget child;
  final double radius;
  final double blur;
  final EdgeInsetsGeometry? padding;
  final Color tint;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tint,
            borderRadius: borderRadius,
            border: Border.all(color: borderColor.withValues(alpha: 0.7)),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: padding == null
                ? child
                : Padding(padding: padding!, child: child),
          ),
        ),
      ),
    );
  }
}

enum AppButtonVariant { filled, accent, outline, ghost }

/// Editorial button with tailored corner radius and refined typography.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    super.key,
    this.onPressed,
    this.variant = AppButtonVariant.filled,
    this.icon,
    this.showArrow = false,
    this.useMonoArrow = false,
    this.isLoading = false,
    this.expand = true,
    this.height = 50,
    this.radius = AppRadius.xs,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;

  /// Optional leading icon.
  final IconData? icon;
  final bool showArrow;
  final bool useMonoArrow;
  final bool isLoading;
  final bool expand;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final effectiveHeight = height < 44 ? 44.0 : height;

    final (Color bg, Color fg, Color border, Color badge) = switch (variant) {
      AppButtonVariant.filled => (
        AppColors.deepLuxuryAccent,
        AppColors.primaryCanvas,
        AppColors.deepLuxuryAccent,
        AppColors.primaryCanvas,
      ),
      AppButtonVariant.accent => (
        AppColors.primaryBrandAccent,
        AppColors.primaryTypographyInk, // 6.32:1 WCAG AA pass on #8FA395
        AppColors.sageInk,
        AppColors.primaryTypographyInk,
      ),
      AppButtonVariant.outline => (
        Colors.transparent,
        AppColors.deepLuxuryAccent,
        AppColors.controlBorder,
        AppColors.deepLuxuryAccent,
      ),
      AppButtonVariant.ghost => (
        Colors.transparent,
        AppColors.deepLuxuryAccent,
        Colors.transparent,
        AppColors.deepLuxuryAccent,
      ),
    };

    final badgeFg = variant == AppButtonVariant.outline ||
            variant == AppButtonVariant.ghost
        ? AppColors.primaryCanvas
        : (variant == AppButtonVariant.accent
              ? AppColors.primaryBrandAccent
              : AppColors.deepLuxuryAccent);

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: (showArrow || useMonoArrow)
          ? MainAxisAlignment.spaceBetween
          : MainAxisAlignment.center,
      children: [
        Flexible(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.body(
                    14,
                    weight: FontWeight.w600,
                    color: fg,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!showArrow && !useMonoArrow && isLoading) ...[
          const SizedBox(width: 10),
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: fg,
            ),
          ),
        ] else if (useMonoArrow) ...[
          const SizedBox(width: 12),
          if (isLoading)
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: fg,
              ),
            )
          else
            Text(
              '→',
              style: AppType.monoStyle(
                size: 18,
                weight: FontWeight.w500,
                color: fg,
              ),
            ),
        ] else if (showArrow) ...[
          const SizedBox(width: 12),
          AnimatedContainer(
            duration: AppMotion.base,
            curve: AppMotion.expoOut,
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: badge,
            ),
            child: Center(
              child: isLoading
                  ? SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: badgeFg,
                      ),
                    )
                  : Icon(Icons.arrow_outward_rounded, size: 15, color: badgeFg),
            ),
          ),
        ],
      ],
    );

    return MouseRegion(
      cursor: enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.forbidden,
      child: Pressable(
        onTap: enabled ? onPressed : null,
        semanticLabel: label,
        focusRadius: radius,
        child: AnimatedOpacity(
          duration: AppMotion.fast,
          opacity: onPressed == null && !isLoading ? 0.45 : 1,
          child: Container(
            height: effectiveHeight,
            width: expand ? double.infinity : null,
            padding: EdgeInsets.fromLTRB(
              20,
              0,
              useMonoArrow ? 20 : (showArrow ? 10 : 20),
              0,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: border),
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}

/// Standardized 48x48 accessible editorial back button for sub-route AppBars.
class EditorialBackButton extends StatelessWidget {
  const EditorialBackButton({
    super.key,
    required this.onPressed,
    this.tooltip = 'Back',
    this.onDark = false,
  });

  final VoidCallback onPressed;
  final String tooltip;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final bg = onDark
        ? AppColors.primaryCanvas.withValues(alpha: 0.92)
        : AppColors.primaryCanvas;
    final fg = AppColors.deepLuxuryAccent;

    return Tooltip(
      message: tooltip,
      child: Pressable(
        onTap: onPressed,
        semanticLabel: tooltip,
        focusRadius: AppRadius.pill,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: bg,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.controlBorder, width: 1.0),
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: fg,
                size: 19,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Readable uppercase mono caption (minimum 11px for legibility).
class MonoLabel extends StatelessWidget {
  const MonoLabel(
    this.text, {
    super.key,
    this.color,
    this.size = 11.5,
    this.maxLines = 1,
    this.textAlign,
  });

  final String text;
  final Color? color;
  final double size;
  final int maxLines;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      textAlign: textAlign,
      style: AppType.label(size: size, color: color),
    );
  }
}

/// "02 — CURATED FOR YOU ─────────  SEE ALL" section divider.
class SectionLabel extends StatelessWidget {
  const SectionLabel({
    required this.title,
    super.key,
    this.index,
    this.trailing,
    this.onTrailingTap,
    this.trailingLabel,
  });

  final String title;
  final String? index;
  final Widget? trailing;
  final String? trailingLabel;
  final VoidCallback? onTrailingTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (index != null) ...[
          Text(
            index!,
            style: AppType.label(color: AppColors.terracotta, size: 10.5),
          ),
          const SizedBox(width: 10),
        ],
        Flexible(child: MonoLabel(title, color: AppColors.charcoal)),
        const SizedBox(width: 14),
        const Expanded(child: Divider()),
        if (trailing != null) ...[const SizedBox(width: 14), trailing!],
        if (trailing == null && trailingLabel != null) ...[
          const SizedBox(width: 14),
          Pressable(
            onTap: onTrailingTap,
            semanticLabel: trailingLabel,
            child: MonoLabel(trailingLabel!, color: AppColors.inkSecondary),
          ),
        ],
      ],
    );
  }
}

/// Filter / category chip with tailored corner radius.
class AppChip extends StatelessWidget {
  const AppChip({
    required this.label,
    required this.selected,
    super.key,
    this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      focusRadius: AppRadius.xs,
      scale: 0.96,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.expoOut,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.deepLuxuryAccent
                : AppColors.secondarySurface,
            borderRadius: BorderRadius.circular(AppRadius.xs),
            border: Border.all(
              color: selected
                  ? AppColors.deepLuxuryAccent
                  : AppColors.controlBorder,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 16,
                  color: selected
                      ? AppColors.primaryCanvas
                      : AppColors.secondaryMutedText,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: AppType.label(
                  size: 11.5,
                  color: selected
                      ? AppColors.primaryCanvas
                      : AppColors.primaryTypographyInk,
                  weight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Animated arc gauge for match scores.
class ScoreRing extends StatelessWidget {
  const ScoreRing({
    required this.score,
    super.key,
    this.size = 88,
    this.strokeWidth = 3,
    this.child,
    this.color = AppColors.acid,
  });

  /// 0..100
  final int score;
  final double size;
  final double strokeWidth;
  final Widget? child;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: (score / 100).clamp(0.0, 1.0)),
        duration: AppMotion.hero,
        curve: AppMotion.expoOut,
        builder: (context, v, _) => CustomPaint(
          painter: _RingPainter(v, strokeWidth, color),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.stroke, this.color);

  final double value;
  final double stroke;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final inset = rect.deflate(stroke / 2);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AppColors.hairlineStrong;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(inset, 0, 6.2831853, false, track);
    canvas.drawArc(inset, -1.5707963, 6.2831853 * value, false, arc);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.value != value || old.color != color || old.stroke != stroke;
}

/// Thin horizontal progress bar with animated fill.
class MeterBar extends StatelessWidget {
  const MeterBar({
    required this.value,
    super.key,
    this.color = AppColors.bone,
    this.height = 2,
  });

  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Stack(
        children: [
          Container(height: height, color: AppColors.hairlineStrong),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
            duration: AppMotion.hero,
            curve: AppMotion.expoOut,
            builder: (context, v, _) => FractionallySizedBox(
              widthFactor: v,
              child: Container(height: height, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

