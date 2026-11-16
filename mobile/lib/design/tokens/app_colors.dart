import 'package:flutter/material.dart';

/// Wardrobe Sense — "LIGHT SAGE GREEN LUXURY EDITORIAL" Design System Palette.
///
/// Refined High-Fashion Magazine visual specification:
/// - Primary Canvas Background: #FBF9F5 (Warm Ivory / Soft Cream)
/// - Secondary Surface / Card Canvas: #F2EFE9 (Oatmeal / Warm Stone)
/// - Sage Surface Tint: #E6ECE8 (Soft Mist Sage — editorial highlights, tags, AI containers)
/// - Primary Brand Accent: #8FA395 (Light Sage Green)
/// - Deep Luxury Accent / Primary CTA: #233329 (Dark Forest / Deep Olive Green)
/// - Primary Typography Ink: #1C1D1B (Botanical Charcoal)
/// - Secondary Muted Text: #686E66 (Muted Sage-Gray)
/// - Hairline Divider / Border: #DCE2DD (1px subtle botanical line)
abstract final class AppColors {
  // --- CORE SPECIFICATION PALETTE ---
  /// Primary Canvas Background: #FBF9F5 (Warm Ivory / Soft Cream)
  static const Color primaryCanvas = Color(0xFFFBF9F5);

  /// Secondary Surface / Card Canvas: #F2EFE9 (Oatmeal / Warm Stone)
  static const Color secondarySurface = Color(0xFFF2EFE9);

  /// Sage Surface Tint: #E6ECE8 (Soft Mist Sage)
  static const Color sageSurfaceTint = Color(0xFFE6ECE8);

  /// Primary Brand Accent: #8FA395 (Light Sage Green)
  static const Color primaryBrandAccent = Color(0xFF8FA395);

  /// Deep Luxury Accent / Primary CTA: #233329 (Dark Forest / Deep Olive Green)
  static const Color deepLuxuryAccent = Color(0xFF233329);

  /// Primary Typography Ink: #1C1D1B (Botanical Charcoal)
  static const Color primaryTypographyInk = Color(0xFF1C1D1B);

  /// Secondary Muted Text: #686E66 (Muted Sage-Gray)
  static const Color secondaryMutedText = Color(0xFF686E66);

  /// Hairline Divider / Border: #DCE2DD (1px subtle botanical line)
  static const Color hairlineDivider = Color(0xFFDCE2DD);

  // --- CANVASES & SURFACES ---
  static const Color warmIvory = primaryCanvas;
  static const Color lightCanvas = primaryCanvas;
  static const Color darkCanvas = Color(0xFF161E18); // Deep Luxury Olive-Forest Void
  static const Color canvasLight = primaryCanvas;
  static const Color canvasDark = darkCanvas;
  static const Color warmAlabaster = primaryCanvas;
  static const Color obsidianVoid = darkCanvas;
  static const Color pureWhite = Color(0xFFFFFFFF);

  // Hairline & Borders
  static const Color subtleBorder = hairlineDivider;
  static const Color hairline = hairlineDivider;
  static const Color hairlineStrong = Color(0xFFCCD5CE);

  // Surface Canvas Hierarchy
  static const Color oatmeal = secondarySurface;
  static const Color warmStone = secondarySurface;
  static const Color paperSurface = secondarySurface;
  static const Color paperRaised = Color(0xFFECE7DE);
  static const Color paperOverlay = sageSurfaceTint;
  static const Color surface = secondarySurface;
  static const Color raised = paperRaised;
  static const Color overlay = sageSurfaceTint;
  static const Color voidBlack = darkCanvas;
  static const Color surfaceBlack = darkCanvas;

  // --- TYPOGRAPHY INK HIERARCHY ---
  static const Color primaryInkLight = primaryTypographyInk;
  static const Color primaryInkDark = Color(0xFFF5F7F5);
  static const Color botanicalCharcoal = primaryTypographyInk;
  static const Color charcoal = primaryTypographyInk;
  static const Color softBlack = primaryTypographyInk;
  static const Color mutedSageGray = secondaryMutedText;
  static const Color mutedText = secondaryMutedText;
  static const Color muted = secondaryMutedText;
  static const Color inkSecondary = Color(0xFF4A5148);
  static const Color inkMuted = secondaryMutedText;
  static const Color inkFaint = Color(0xFF9EA69D);
  static const Color bone = primaryTypographyInk;
  static const Color boneDim = inkSecondary;
  static const Color faint = inkFaint;

  // --- BRAND & EDITORIAL ACCENTS ---
  static const Color lightSage = primaryBrandAccent;
  static const Color sage = primaryBrandAccent;
  static const Color deepOlive = deepLuxuryAccent;
  static const Color darkForest = deepLuxuryAccent;
  static const Color slate = deepLuxuryAccent;
  static const Color aiSlate = deepLuxuryAccent;
  static const Color acidVolt = primaryBrandAccent;
  static const Color highMatchVolt = primaryBrandAccent;
  static const Color olive = deepLuxuryAccent;
  static const Color oliveGrey = Color(0xFF424D44);
  static const Color mutedOlive = Color(0xFF5A665D);
  static const Color acid = primaryBrandAccent;
  static const Color terracotta = primaryBrandAccent;
  static const Color mutedTaupe = Color(0xFFA69C8E);
  static const Color champagne = Color(0xFFE2DDD3);
  static const Color danger = Color(0xFFB84234);

  // --- TRANSLUCENT & FROSTED GLASS SURFACES ---
  /// Warm Ivory at 90% opacity for frosted dock navigation & glass containers
  static const Color glassWhite = Color(0xE6FBF9F5);
  static const Color glass = Color(0xE6FBF9F5);
  static const Color glassSage = Color(0xE6E6ECE8);
}
