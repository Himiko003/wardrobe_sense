import 'dart:async';

import 'package:wardrobe_sense/design/tokens/app_motion.dart';

/// Runs once for every test file. Ambient effects (shader loops, marquee,
/// shimmer, sensors) never finish, so they are disabled under test to keep
/// `pumpAndSettle` deterministic. Production code paths are unchanged.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  AppMotion.ambientEnabled = false;
  await testMain();
}

