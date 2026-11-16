import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../tokens/app_motion.dart';
import 'shader_library.dart';

/// Full-bleed film-grain overlay. Never intercepts touches. Renders at ~18fps
/// (the cadence of real film grain) to stay cheap on the GPU.
class GrainOverlay extends StatefulWidget {
  const GrainOverlay({super.key});

  @override
  State<GrainOverlay> createState() => _GrainOverlayState();
}

class _GrainOverlayState extends State<GrainOverlay>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _time = ValueNotifier<double>(0);
  Ticker? _ticker;
  ui.FragmentShader? _shader;
  double _last = 0;

  @override
  void initState() {
    super.initState();
    if (!AppMotion.ambientEnabled) return;
    ShaderLibrary.load(ShaderLibrary.grain).then((program) {
      if (!mounted || program == null) return;
      setState(() => _shader = program.fragmentShader());
      _ticker = createTicker((elapsed) {
        final t = elapsed.inMicroseconds / 1e6;
        if (t - _last >= 1 / 18) {
          _last = t;
          _time.value = t;
        }
      })..start();
    });
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _shader?.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shader = _shader;
    if (shader == null || !AppMotion.ambient(context)) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _GrainPainter(shader: shader, time: _time),
        ),
      ),
    );
  }
}

class _GrainPainter extends CustomPainter {
  _GrainPainter({required this.shader, required this.time})
    : super(repaint: time);

  final ui.FragmentShader shader;
  final ValueNotifier<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, time.value);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant _GrainPainter old) => old.shader != shader;
}

