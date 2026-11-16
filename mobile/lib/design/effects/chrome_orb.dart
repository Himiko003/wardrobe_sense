import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_motion.dart';
import 'shader_library.dart';
import 'tilt_source.dart';

/// A raymarched liquid-chrome orb (true per-pixel 3D shading on the GPU).
/// Drag to spin it; it also leans with the phone. Falls back to a lit disc.
class ChromeOrb extends StatefulWidget {
  const ChromeOrb({super.key, this.size = 280});

  final double size;

  @override
  State<ChromeOrb> createState() => _ChromeOrbState();
}

class _ChromeOrbState extends State<ChromeOrb>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _time = ValueNotifier<double>(0);
  final ValueNotifier<Offset> _tilt = ValueNotifier<Offset>(Offset.zero);
  Ticker? _ticker;
  ui.FragmentShader? _shader;
  Offset _drag = Offset.zero;
  Offset _dragVelocity = Offset.zero;
  bool _dragging = false;
  bool _attached = false;

  @override
  void initState() {
    super.initState();
    if (!AppMotion.ambientEnabled) return;
    ShaderLibrary.load(ShaderLibrary.orb).then((program) {
      if (!mounted || program == null) return;
      setState(() => _shader = program.fragmentShader());
      _ticker = createTicker((elapsed) {
        _time.value = elapsed.inMicroseconds / 1e6;
        if (!_dragging) {
          // Inertia + ease back toward the device tilt.
          _drag += _dragVelocity;
          _dragVelocity *= 0.94;
          _drag = Offset.lerp(_drag, Offset.zero, 0.015)!;
        }
        final t = TiltSource.instance.value.value;
        _tilt.value = _drag + t * 0.8;
      })..start();
      TiltSource.instance.attach();
      _attached = true;
    });
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _shader?.dispose();
    if (_attached) TiltSource.instance.detach();
    _time.dispose();
    _tilt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shader = _shader;
    final size = widget.size;

    if (shader == null || !AppMotion.ambient(context)) {
      return SizedBox(width: size, height: size, child: const _FallbackOrb());
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (_) {
        _dragging = true;
        _dragVelocity = Offset.zero;
      },
      onPanUpdate: (d) {
        _drag += Offset(d.delta.dx, d.delta.dy) / 140;
        _dragVelocity = Offset(d.delta.dx, d.delta.dy) / 140;
      },
      onPanEnd: (_) => _dragging = false,
      onPanCancel: () => _dragging = false,
      child: SizedBox(
        width: size,
        height: size,
        child: ClipOval(
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size(size, size),
              painter: _OrbPainter(shader: shader, time: _time, tilt: _tilt),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrbPainter extends CustomPainter {
  _OrbPainter({required this.shader, required this.time, required this.tilt})
    : super(repaint: Listenable.merge([time, tilt]));

  final ui.FragmentShader shader;
  final ValueNotifier<double> time;
  final ValueNotifier<Offset> tilt;

  @override
  void paint(Canvas canvas, Size size) {
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, time.value)
      ..setFloat(3, tilt.value.dx)
      ..setFloat(4, tilt.value.dy);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant _OrbPainter old) => old.shader != shader;
}

class _FallbackOrb extends StatelessWidget {
  const _FallbackOrb();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: Alignment(-0.35, -0.4),
          radius: 0.95,
          colors: [
            Color(0xFFEDE9E0),
            Color(0xFF6A675F),
            Color(0xFF111112),
          ],
          stops: [0.0, 0.45, 1.0],
        ),
        boxShadow: [BoxShadow(color: Color(0x33D2FF4D), blurRadius: 60)],
        border: Border.fromBorderSide(
          BorderSide(color: AppColors.hairlineStrong),
        ),
      ),
    );
  }
}

