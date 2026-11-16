import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../tokens/app_motion.dart';

/// Device-tilt source shared by every parallax / 3D widget.
///
/// Publishes a smoothed, self-calibrating offset in roughly `-1..1` on both
/// axes. The baseline continuously relaxes toward the current gravity vector,
/// so the value represents *relative* tilt however the phone is being held.
/// Subscribes to the accelerometer lazily (ref-counted) and is a no-op when
/// ambient motion is disabled (tests, reduced-motion).
class TiltSource {
  TiltSource._();
  static final TiltSource instance = TiltSource._();

  final ValueNotifier<Offset> value = ValueNotifier<Offset>(Offset.zero);

  StreamSubscription<AccelerometerEvent>? _sub;
  int _refs = 0;
  Offset _baseline = Offset.zero;
  bool _primed = false;

  void attach() {
    _refs++;
    if (_sub != null || !AppMotion.ambientEnabled) return;
    try {
      _sub = accelerometerEventStream(
        samplingPeriod: SensorInterval.gameInterval,
      ).listen(_onEvent, onError: (_) {}, cancelOnError: false);
    } catch (_) {
      _sub = null;
    }
  }

  void detach() {
    _refs = (_refs - 1).clamp(0, 1 << 30);
    if (_refs == 0) {
      _sub?.cancel();
      _sub = null;
      _primed = false;
      value.value = Offset.zero;
    }
  }

  void _onEvent(AccelerometerEvent e) {
    // Gravity-ish vector in m/s^2. x: left/right, y: top/bottom.
    final raw = Offset(-e.x, e.y);
    if (!_primed) {
      _baseline = raw;
      _primed = true;
    }
    _baseline = Offset.lerp(_baseline, raw, 0.015)!;
    final rel = (raw - _baseline) / 3.2;
    final target = Offset(rel.dx.clamp(-1.0, 1.0), rel.dy.clamp(-1.0, 1.0));
    value.value = Offset.lerp(value.value, target, 0.18)!;
  }
}

