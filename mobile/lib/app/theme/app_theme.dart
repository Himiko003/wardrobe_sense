import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../design/tokens/app_colors.dart';
import '../../design/tokens/app_motion.dart';
import '../../design/tokens/app_typography.dart';

/// Wardrobe Sense — "LIGHT SAGE GREEN LUXURY EDITORIAL" Theme.
///
/// High-fashion magazine editorial visual specification:
/// - Primary Canvas Background: #FBF9F5 (Warm Ivory / Soft Cream)
/// - Secondary Surface / Card Canvas: #F2EFE9 (Oatmeal / Warm Stone)
/// - Sage Surface Tint: #E6ECE8 (Soft Mist Sage — highlights, tags, AI insights)
/// - Primary Brand Accent: #8FA395 (Light Sage Green)
/// - Deep Luxury Accent / Primary CTA: #233329 (Dark Forest / Deep Olive Green)
/// - Primary Typography Ink: #1C1D1B (Botanical Charcoal)
/// - Secondary Muted Text: #686E66 (Muted Sage-Gray)
/// - Hairline Divider / Border: #DCE2DD (1px subtle botanical line)
/// - Editorial Typography: Cormorant Garamond (Headlines), Plus Jakarta Sans (Body), DM Mono (Metadata)
abstract final class AppTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme.light(
      primary: AppColors.deepLuxuryAccent, // #233329 (Deep Olive / Primary CTA)
      onPrimary: AppColors.primaryCanvas, // #FBF9F5 (Warm Ivory)
      secondary: AppColors.primaryBrandAccent, // #8FA395 (Light Sage Green)
      onSecondary: AppColors.primaryCanvas,
      tertiary: AppColors.sageSurfaceTint, // #E6ECE8 (Soft Mist Sage)
      onTertiary: AppColors.deepLuxuryAccent,
      surface: AppColors.primaryCanvas, // #FBF9F5 (Warm Ivory)
      onSurface: AppColors.primaryTypographyInk, // #1C1D1B (Botanical Charcoal)
      onSurfaceVariant: AppColors.secondaryMutedText, // #686E66 (Muted Sage-Gray)
      surfaceContainerLowest: AppColors.pureWhite,
      surfaceContainerLow: AppColors.secondarySurface, // #F2EFE9 (Oatmeal / Warm Stone)
      surfaceContainer: AppColors.primaryCanvas,
      surfaceContainerHigh: AppColors.sageSurfaceTint, // #E6ECE8 (Sage Tint)
      surfaceContainerHighest: AppColors.hairlineDivider, // #DCE2DD
      outline: AppColors.hairlineDivider, // #DCE2DD (1px subtle botanical line)
      outlineVariant: AppColors.sageSurfaceTint,
      error: AppColors.danger,
      onError: AppColors.pureWhite,
    );

    final textTheme = AppType.textTheme;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.primaryCanvas, // #FBF9F5
      canvasColor: AppColors.primaryCanvas,
      fontFamily: AppType.sans,
      textTheme: textTheme,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      dividerColor: AppColors.hairlineDivider,
      dividerTheme: const DividerThemeData(
        color: AppColors.hairlineDivider,
        thickness: 1,
        space: 1,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _AppPageTransitionsBuilder(),
          TargetPlatform.iOS: _AppPageTransitionsBuilder(),
          TargetPlatform.windows: _AppPageTransitionsBuilder(),
          TargetPlatform.macOS: _AppPageTransitionsBuilder(),
          TargetPlatform.linux: _AppPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.primaryTypographyInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.cormorantGaramond(
          color: AppColors.primaryTypographyInk,
          fontSize: 22,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          height: 1.08,
        ),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      cardTheme: const CardThemeData(
        color: AppColors.secondarySurface, // #F2EFE9 (Oatmeal / Warm Stone)
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
          side: BorderSide(color: AppColors.hairlineDivider, width: 1),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.primaryCanvas,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: AppColors.primaryCanvas,
        showDragHandle: true,
        dragHandleColor: AppColors.hairlineStrong,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.primaryCanvas,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: const BorderSide(color: AppColors.hairlineDivider),
        ),
        titleTextStyle: GoogleFonts.cormorantGaramond(
          fontSize: 26,
          fontWeight: FontWeight.w600,
          color: AppColors.primaryTypographyInk,
          letterSpacing: -0.5,
          height: 1.08,
        ),
        contentTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          color: AppColors.secondaryMutedText,
          height: 1.45,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.deepLuxuryAccent,
        contentTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.primaryCanvas,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        insetPadding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
      ),
      // Minimalist boutique inputs: subtle hairlines or soft sage-tinted fills with serif/uppercase labels
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.sageSurfaceTint.withValues(alpha: 0.50),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          color: AppColors.secondaryMutedText.withValues(alpha: 0.70),
        ),
        labelStyle: GoogleFonts.dmMono(
          fontSize: 11,
          letterSpacing: 1.2,
          color: AppColors.secondaryMutedText,
          fontWeight: FontWeight.w500,
        ),
        floatingLabelStyle: GoogleFonts.cormorantGaramond(
          fontSize: 15,
          letterSpacing: 0.2,
          color: AppColors.deepLuxuryAccent,
          fontWeight: FontWeight.w600,
        ),
        border: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.hairlineDivider, width: 1),
        ),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.hairlineDivider, width: 1),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.deepLuxuryAccent, width: 1.5),
        ),
        errorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.danger, width: 1),
        ),
        focusedErrorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.danger, width: 1.5),
        ),
        errorStyle: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          color: AppColors.danger,
        ),
      ),
      // Buttons: Deep Olive (#233329) background with Warm Ivory (#FBF9F5) text, zero elevation,
      // refined sharp/slightly softened corners (BorderRadius.circular(4)), generous padding (18v, 28h)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.deepLuxuryAccent, // #233329
          foregroundColor: AppColors.primaryCanvas, // #FBF9F5
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 28),
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
            height: 1.2,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.deepLuxuryAccent,
          foregroundColor: AppColors.primaryCanvas,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 28),
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
            height: 1.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.deepLuxuryAccent,
          backgroundColor: Colors.transparent,
          elevation: 0,
          side: const BorderSide(color: AppColors.hairlineDivider, width: 1),
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 28),
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
            height: 1.2,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.deepLuxuryAccent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
            height: 1.2,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: AppColors.primaryTypographyInk),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.secondarySurface, // #F2EFE9
        selectedColor: AppColors.deepLuxuryAccent, // #233329
        disabledColor: AppColors.secondarySurface.withValues(alpha: 0.6),
        side: const BorderSide(color: AppColors.hairlineDivider),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        labelStyle: GoogleFonts.dmMono(
          color: AppColors.primaryTypographyInk,
          fontSize: 11,
          letterSpacing: 1.0,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: GoogleFonts.dmMono(
          color: AppColors.primaryCanvas,
          fontSize: 11,
          letterSpacing: 1.0,
          fontWeight: FontWeight.w600,
        ),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.deepLuxuryAccent,
        linearTrackColor: AppColors.hairlineDivider,
        circularTrackColor: AppColors.hairlineDivider,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.primaryCanvas
              : AppColors.secondaryMutedText,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.deepLuxuryAccent
              : AppColors.secondarySurface,
        ),
        trackOutlineColor: WidgetStateProperty.all(AppColors.hairlineDivider),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: AppColors.deepLuxuryAccent,
        inactiveTrackColor: AppColors.hairlineDivider,
        thumbColor: AppColors.deepLuxuryAccent,
        trackHeight: 2,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.primaryTypographyInk,
        textColor: AppColors.primaryTypographyInk,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.deepLuxuryAccent,
          borderRadius: BorderRadius.circular(4),
        ),
        textStyle: GoogleFonts.dmMono(
          color: AppColors.primaryCanvas,
          fontSize: 10,
          letterSpacing: 0.8,
        ),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.deepLuxuryAccent,
        selectionColor: Color(0x338FA395),
        selectionHandleColor: AppColors.deepLuxuryAccent,
      ),
    );
  }

  static ThemeData get dark {
    // For consistency with Luxury Editorial styling while preserving dark support
    const colorScheme = ColorScheme.dark(
      primary: AppColors.primaryBrandAccent,
      onPrimary: AppColors.darkCanvas,
      secondary: AppColors.sageSurfaceTint,
      onSecondary: AppColors.darkCanvas,
      tertiary: AppColors.primaryBrandAccent,
      onTertiary: AppColors.darkCanvas,
      surface: AppColors.darkCanvas,
      onSurface: AppColors.primaryInkDark,
      onSurfaceVariant: AppColors.secondaryMutedText,
      surfaceContainerLowest: Color(0xFF101612),
      surfaceContainerLow: Color(0xFF161E18),
      surfaceContainer: AppColors.darkCanvas,
      surfaceContainerHigh: Color(0xFF1E2821),
      surfaceContainerHighest: Color(0xFF28362D),
      outline: Color(0xFF2B3A30),
      outlineVariant: Color(0xFF202A23),
      error: Color(0xFFE05243),
      onError: AppColors.pureWhite,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.darkCanvas,
      canvasColor: AppColors.darkCanvas,
      fontFamily: AppType.sans,
      textTheme: AppType.textTheme,
      dividerColor: const Color(0xFF2B3A30),
      cardTheme: const CardThemeData(
        color: Color(0xFF161E18),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
          side: BorderSide(color: Color(0xFF2B3A30), width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF161E18),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          color: AppColors.secondaryMutedText,
        ),
        labelStyle: GoogleFonts.dmMono(
          fontSize: 11,
          letterSpacing: 1.2,
          color: AppColors.secondaryMutedText,
          fontWeight: FontWeight.w500,
        ),
        floatingLabelStyle: GoogleFonts.cormorantGaramond(
          fontSize: 15,
          letterSpacing: 0.2,
          color: AppColors.primaryBrandAccent,
          fontWeight: FontWeight.w600,
        ),
        border: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF2B3A30), width: 1),
        ),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF2B3A30), width: 1),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.primaryBrandAccent, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBrandAccent,
          foregroundColor: AppColors.darkCanvas,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 28),
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}

class _AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const _AppPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: AppMotion.expoOut,
      reverseCurve: Curves.easeInCubic,
    );
    final recede = CurvedAnimation(
      parent: secondaryAnimation,
      curve: AppMotion.expoOut,
    );

    return FadeTransition(
      opacity: Tween<double>(begin: 0, end: 1).animate(curved),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.03),
          end: Offset.zero,
        ).animate(curved),
        child: ScaleTransition(
          scale: Tween<double>(begin: 1, end: 0.98).animate(recede),
          child: child,
        ),
      ),
    );
  }
}
