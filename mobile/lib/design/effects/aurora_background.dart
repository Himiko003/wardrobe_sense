import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_motion.dart';
import 'shader_library.dart';
import 'tilt_source.dart';

/// Living, GPU-rendered background (domain-warped aurora). Reacts to touch
/// and device tilt. Falls back to a static gradient wash when shaders are
/// unavailable or ambient motion is off.
class AuroraBackground extends StatefulWidget {
  const AuroraBackground({super.key, this.child, this.opacity = 1});

  final Widget? child;
  final double opacity;

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _time = ValueNotifier<double>(0);
  final ValueNotifier<Offset> _pointer = ValueNotifier<Offset>(
    const Offset(0.5, 0.5),
  );
  Ticker? _ticker;
  ui.FragmentShader? _shader;
  bool _touching = false;
  bool _attached = false;

  @override
  void initState() {
    super.initState();
    if (!AppMotion.ambientEnabled) return;
    ShaderLibrary.load(ShaderLibrary.aurora).then((program) {
      if (!mounted || program == null) return;
      setState(() => _shader = program.fragmentShader());
      _ticker = createTicker((elapsed) {
        _time.value = elapsed.inMicroseconds / 1e6;
        if (!_touching) {
          final t = TiltSource.instance.value.value;
          _pointer.value = Offset(0.5 + t.dx * 0.35, 0.5 + t.dy * 0.35);
        }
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
    _pointer.dispose();
    super.dispose();
  }

  void _touch(PointerEvent e, Size size) {
    _touching = true;
    _pointer.value = Offset(
      (e.localPosition.dx / size.width).clamp(0.0, 1.0),
      (e.localPosition.dy / size.height).clamp(0.0, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shader = _shader;
    final ambient = AppMotion.ambient(context);

    final Widget background = (shader == null || !ambient)
        ? const _StaticAurora()
        : LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.biggest;
              return Listener(
                behavior: HitTestBehavior.translucent,
                onPointerDown: (e) => _touch(e, size),
                onPointerMove: (e) => _touch(e, size),
                onPointerUp: (_) => _touching = false,
                onPointerCancel: (_) => _touching = false,
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _AuroraPainter(
                      shader: shader,
                      time: _time,
                      pointer: _pointer,
                    ),
                  ),
                ),
              );
            },
          );

    return Stack(
      fit: StackFit.expand,
      children: [
        Opacity(opacity: widget.opacity, child: background),
        if (widget.child != null) widget.child!,
      ],
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter({
    required this.shader,
    required this.time,
    required this.pointer,
  }) : super(repaint: Listenable.merge([time, pointer]));

  final ui.FragmentShader shader;
  final ValueNotifier<double> time;
  final ValueNotifier<Offset> pointer;

  @override
  void paint(Canvas canvas, Size size) {
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, time.value)
      ..setFloat(3, pointer.value.dx)
      ..setFloat(4, pointer.value.dy);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant _AuroraPainter old) => old.shader != shader;
}

class _StaticAurora extends StatelessWidget {
  const _StaticAurora();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.voidBlack,
        gradient: RadialGradient(
          center: Alignment(-0.6, -0.8),
          radius: 1.3,
          colors: [Color(0xFF26231D), AppColors.voidBlack],
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.9, 0.7),
            radius: 1.1,
            colors: [Color(0x22D2FF4D), Color(0x00000000)],
          ),
        ),
        child: SizedBox.expand(),
      ),
    );
  }
}

