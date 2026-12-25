import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// "LIGHT SAGE GREEN LUXURY EDITORIAL" Typography System:
///
/// 1. Editorial Display & Headlines: [GoogleFonts.cormorantGaramond]
///    (SemiBold/Medium, tight line height 1.08, high-fashion magazine feel)
/// 2. UI Body & Controls: [GoogleFonts.plusJakartaSans]
///    (Clean, contemporary, approachable for young adults & Gen Z)
/// 3. Metadata / Price / Match Scores: [GoogleFonts.dmMono]
///    (Uppercase, letterSpacing: 1.2, refined boutique tag look)
abstract final class AppType {
  static const String serif = 'CormorantGaramond';
  static const String sans = 'PlusJakartaSans';
  static const String mono = 'DmMono';

  /// Editorial Display & Headlines: Cormorant Garamond
  /// (SemiBold/Medium, line height 1.08, high-fashion magazine feel, tight letterSpacing: -0.5)
  static TextStyle display(
    double size, {
    Color? color,
    FontWeight weight = FontWeight.w600,
    bool italic = false,
    double? height,
    double letterSpacing = -0.5,
  }) {
    return GoogleFonts.cormorantGaramond(
      fontSize: size,
      fontWeight: weight,
      height: height ?? 1.08,
      letterSpacing: letterSpacing,
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      color: color ?? AppColors.primaryTypographyInk,
    );
  }

  /// Headings / Section titles: Cormorant Garamond (SemiBold/Medium)
  static TextStyle heading(
    double size, {
    Color? color,
    FontWeight weight = FontWeight.w600,
    bool italic = false,
    double letterSpacing = -0.3,
    double height = 1.15,
  }) {
    return GoogleFonts.cormorantGaramond(
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      color: color ?? AppColors.primaryTypographyInk,
    );
  }

  /// UI Body & Controls: Plus Jakarta Sans (Clean, contemporary, approachable)
  static TextStyle body(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    double height = 1.45,
    double? letterSpacing,
    bool italic = false,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing ?? -0.1,
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      color: color ?? AppColors.primaryTypographyInk,
    );
  }

  /// Metadata / Price / Match Scores / Boutique Tags: DM Mono (Uppercase, minimum 11px readable)
  static TextStyle label({
    double size = 11.5,
    Color? color,
    FontWeight weight = FontWeight.w500,
    double tracking = 0.8,
  }) {
    return GoogleFonts.dmMono(
      fontSize: size,
      fontWeight: weight,
      height: 1.25,
      letterSpacing: tracking,
      color: color ?? AppColors.secondaryMutedText,
    );
  }

  /// Explicit Monospace Technical Data & Price helper
  static TextStyle monoStyle({
    double size = 12.0,
    Color? color,
    FontWeight weight = FontWeight.w500,
    double letterSpacing = 1.2,
  }) {
    return GoogleFonts.dmMono(
      fontSize: size,
      fontWeight: weight,
      height: 1.2,
      letterSpacing: letterSpacing,
      color: color ?? AppColors.primaryTypographyInk,
    );
  }

  /// Complete Light Sage Green Luxury Editorial TextTheme integration
  static TextTheme get textTheme {
    return TextTheme(
      // Editorial Display & Headlines (Cormorant Garamond)
      displayLarge: display(64, weight: FontWeight.w600, height: 1.05),
      displayMedium: display(48, weight: FontWeight.w600, height: 1.08),
      displaySmall: display(38, weight: FontWeight.w600, height: 1.08),
      headlineLarge: display(32, weight: FontWeight.w600, height: 1.08),
      headlineMedium: display(26, weight: FontWeight.w600, height: 1.12),
      headlineSmall: display(22, weight: FontWeight.w600, height: 1.15),
      titleLarge: heading(20, weight: FontWeight.w600),

      // UI Body & Controls (Plus Jakarta Sans)
      titleMedium: body(16, weight: FontWeight.w600),
      titleSmall: body(14, weight: FontWeight.w600),
      bodyLarge: body(16, weight: FontWeight.w400),
      bodyMedium: body(14, color: AppColors.secondaryMutedText),
      bodySmall: body(12, color: AppColors.secondaryMutedText),

      // Boutique Metadata & Labels (DM Mono / Tracked Plus Jakarta Sans)
      labelLarge: label(size: 13, weight: FontWeight.w600, tracking: 0.8),
      labelMedium: label(size: 11.5, weight: FontWeight.w500, tracking: 0.8),
      labelSmall: label(size: 11, weight: FontWeight.w500, tracking: 0.8),
    );
  }
}
