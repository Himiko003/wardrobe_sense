import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../design/tokens/app_colors.dart';

/// Wardrobe Sense — Light Sage Green Luxury Editorial Frosted Container.
///
/// Weightless frosted glass container implementing:
/// - [ClipRRect] with configurable border radius (defaults to 24)
/// - [BackdropFilter] with [ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16)]
/// - Translucent Warm Ivory background (#FBF9F5 at 90% opacity)
/// - 1px subtle botanical hairline border (#DCE2DD)
/// - Whisper-soft ambient diffusion
class FloatingGlassContainer extends StatelessWidget {
  const FloatingGlassContainer({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.blur = 16.0,
    this.backgroundColor,
    this.borderColor,
    this.boxShadow,
  });

  final Widget child;
  final BorderRadiusGeometry borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final double blur;
  final Color? backgroundColor;
  final Color? borderColor;
  final List<BoxShadow>? boxShadow;

  @override
  Widget build(BuildContext context) {
    final effectiveBorderRadius =
        borderRadius.resolve(Directionality.of(context));
    final defaultBg = AppColors.primaryCanvas.withValues(alpha: 0.90);
    final defaultBorder = AppColors.hairlineDivider;
    final defaultShadow = [
      BoxShadow(
        color: AppColors.deepLuxuryAccent.withValues(alpha: 0.04),
        blurRadius: 24,
        offset: const Offset(0, 8),
      ),
    ];

    Widget content = DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? defaultBg,
        borderRadius: effectiveBorderRadius,
        border: Border.all(
          color: borderColor ?? defaultBorder,
          width: 1.0,
        ),
        boxShadow: boxShadow ?? defaultShadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: padding == null
            ? child
            : Padding(padding: padding!, child: child),
      ),
    );

    Widget blurred = ClipRRect(
      borderRadius: effectiveBorderRadius,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: content,
      ),
    );

    if (width != null || height != null) {
      blurred = SizedBox(
        width: width,
        height: height,
        child: blurred,
      );
    }

    if (margin != null) {
      blurred = Padding(padding: margin!, child: blurred);
    }

    return blurred;
  }
}
