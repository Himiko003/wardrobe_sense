import 'package:flutter/material.dart';

/// Wardrobe Sense — "LIGHT SAGE GREEN LUXURY EDITORIAL" Design System Palette.
///
/// Refined High-Fashion Magazine visual specification (WCAG 2.1 AA audited):
/// - Primary Canvas Background: #FBF9F5 (Warm Ivory / Soft Cream)
/// - Secondary Surface / Card Canvas: #F2EFE9 (Oatmeal / Warm Stone)
/// - Sage Surface Tint: #E6ECE8 (Soft Mist Sage — editorial highlights, tags, active surfaces)
/// - Primary Brand Accent: #8FA395 (Light Sage Green — fills paired with dark ink / subtle indicators)
/// - Accessible Sage Ink: #3B5546 (Deep Botanical Sage — 6.81:1 on Mist Sage, 7.76:1 on Warm Ivory)
/// - Deep Luxury Accent / Primary CTA: #233329 (Dark Forest / Deep Olive Green — 12.66:1)
/// - Primary Typography Ink: #1C1D1B (Botanical Charcoal)
/// - Secondary Muted Text: #545B53 (Botanical Slate-Gray — 6.66:1 on Ivory, 6.10:1 on Stone, 5.85:1 on Mist Sage)
/// - Hairline Divider: #DCE2DD | Interactive Boundary Border: #838B81 (3.06:1+ non-text contrast)
abstract final class AppColors {
  // --- CORE SPECIFICATION PALETTE ---
  /// Primary Canvas Background: #FBF9F5 (Warm Ivory / Soft Cream)
  static const Color primaryCanvas = Color(0xFFFBF9F5);

  /// Secondary Surface / Card Canvas: #F2EFE9 (Oatmeal / Warm Stone)
  static const Color secondarySurface = Color(0xFFF2EFE9);

  /// Sage Surface Tint: #E6ECE8 (Soft Mist Sage)
  static const Color sageSurfaceTint = Color(0xFFE6ECE8);

  /// Primary Brand Accent: #8FA395 (Light Sage Green — decorative fill/surface accent)
  static const Color primaryBrandAccent = Color(0xFF8FA395);

  /// Accessible Sage Ink: #3B5546 (Botanical Sage for readable foreground text/icons)
  static const Color sageInk = Color(0xFF3B5546);

  /// Deep Luxury Accent / Primary CTA: #233329 (Dark Forest / Deep Olive Green)
  static const Color deepLuxuryAccent = Color(0xFF233329);

  /// Primary Typography Ink: #1C1D1B (Botanical Charcoal)
  static const Color primaryTypographyInk = Color(0xFF1C1D1B);

  /// Secondary Muted Text: #545B53 (WCAG AA compliant across Ivory, Stone, and Mist Sage)
  static const Color secondaryMutedText = Color(0xFF545B53);

  /// Hairline Divider: #DCE2DD (1px subtle structural divider)
  static const Color hairlineDivider = Color(0xFFDCE2DD);

  /// Interactive Control Border: #838B81 (WCAG 1.4.11 >= 3.0:1 boundary contrast)
  static const Color controlBorder = Color(0xFF838B81);

  // --- CANVASES & SURFACES ---
  static const Color warmIvory = primaryCanvas;
  static const Color lightCanvas = primaryCanvas;
  static const Color darkCanvas = Color(0xFF161E18);
  static const Color canvasLight = primaryCanvas;
  static const Color canvasDark = darkCanvas;
  static const Color warmAlabaster = primaryCanvas;
  static const Color obsidianVoid = darkCanvas;
  static const Color pureWhite = Color(0xFFFFFFFF);

  // Hairline & Borders
  static const Color subtleBorder = hairlineDivider;
  static const Color hairline = hairlineDivider;
  static const Color hairlineStrong = Color(0xFFB5BEB7);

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
  static const Color inkSecondary = Color(0xFF424940);
  static const Color inkMuted = secondaryMutedText;
  static const Color inkFaint = Color(0xFF5B6259);
  static const Color bone = primaryTypographyInk;
  static const Color boneDim = secondaryMutedText;
  static const Color faint = inkFaint;

  // --- BRAND & SEMANTIC ACCENTS ---
  static const Color lightSage = primaryBrandAccent;
  static const Color sage = primaryBrandAccent;
  static const Color deepOlive = deepLuxuryAccent;
  static const Color darkForest = deepLuxuryAccent;
  static const Color slate = deepLuxuryAccent;
  static const Color aiSlate = deepLuxuryAccent;
  static const Color olive = deepLuxuryAccent;
  static const Color oliveGrey = Color(0xFF424D44);
  static const Color mutedOlive = sageInk;
  static const Color mutedTaupe = Color(0xFF6B6358);
  static const Color champagne = Color(0xFFE2DDD3);

  // Legacy aliases mapped cleanly to WCAG-compliant botanical sage ink
  static const Color acidVolt = sageInk;
  static const Color highMatchVolt = sageInk;
  static const Color acid = sageInk;
  static const Color terracotta = sageInk;

  // --- SEMANTIC FEEDBACK STATUS TOKENS (WCAG AA VERIFIED) ---
  static const Color success = deepLuxuryAccent;
  static const Color successTint = sageSurfaceTint;
  static const Color warning = Color(0xFF7A4B0E); // 7.03:1 on Ivory, 6.48:1 on warningTint
  static const Color warningTint = Color(0xFFF7EFE2);
  static const Color warningBorder = Color(0xFFB57C33);
  static const Color danger = Color(0xFFB84234); // 5.16:1 on Ivory, 4.86:1 on dangerTint
  static const Color dangerTint = Color(0xFFFBF0EE);
  static const Color info = sageInk;
  static const Color infoTint = sageSurfaceTint;

  // --- TRANSLUCENT & FROSTED GLASS SURFACES ---
  /// Warm Ivory at 94% opacity for frosted dock navigation
  static const Color glassWhite = Color(0xF0FBF9F5);
  static const Color glass = Color(0xF0FBF9F5);
  static const Color glassSage = Color(0xE6E6ECE8);
}
