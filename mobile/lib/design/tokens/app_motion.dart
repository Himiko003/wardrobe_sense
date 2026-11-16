import 'package:flutter/widgets.dart';

/// Shared motion language: expressive "expo" easings, calm durations.
abstract final class AppMotion {
  /// Ambient, never-ending effects (shader loops, marquee, shimmer, sensors).
  /// Tests switch this off so `pumpAndSettle` can settle.
  static bool ambientEnabled = true;

  /// True when ambient effects should run for [context]. Honors the OS
  /// "remove animations" accessibility setting.
  static bool ambient(BuildContext context) =>
      ambientEnabled && !MediaQuery.disableAnimationsOf(context);

  static const Duration fast = Duration(milliseconds: 180);
  static const Duration base = Duration(milliseconds: 420);
  static const Duration slow = Duration(milliseconds: 760);
  static const Duration hero = Duration(milliseconds: 1100);

  /// Fast start, long soft landing. The signature curve of the app.
  static const Curve expoOut = Cubic(0.16, 1, 0.3, 1);
  static const Curve expoInOut = Cubic(0.87, 0, 0.13, 1);
  static const Curve quartOut = Cubic(0.25, 1, 0.5, 1);
  static const Curve backOut = Cubic(0.34, 1.56, 0.64, 1);
}

/// Spacing scale on a 4pt grid.
abstract final class AppSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double gutter = 20;
}

