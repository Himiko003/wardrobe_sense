import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../effects/tilt_source.dart';
import '../tokens/app_motion.dart';

/// Rebuilds with the live device tilt (-1..1 per axis) while mounted.
/// Tilt is `Offset.zero` when sensors are unavailable or motion is off.
class TiltBuilder extends StatefulWidget {
  const TiltBuilder({required this.builder, super.key, this.child});

  final Widget Function(BuildContext context, Offset tilt, Widget? child)
  builder;
  final Widget? child;

  @override
  State<TiltBuilder> createState() => _TiltBuilderState();
}

class _TiltBuilderState extends State<TiltBuilder> {
  @override
  void initState() {
    super.initState();
    TiltSource.instance.attach();
  }

  @override
  void dispose() {
    TiltSource.instance.detach();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Offset>(
      valueListenable: TiltSource.instance.value,
      child: widget.child,
      builder: (context, tilt, child) => widget.builder(context, tilt, child),
    );
  }
}

/// A card that tilts in true 3D perspective toward your finger (and with the
/// phone), with a travelling specular glare. Springs back when released.
class TiltCard extends StatefulWidget {
  const TiltCard({
    this.child,
    this.builder,
    super.key,
    this.maxAngle = 0.26,
    this.perspective = 0.0012,
    this.glare = true,
    this.useGyro = true,
    this.borderRadius = const BorderRadius.all(Radius.circular(28)),
  }) : assert(child != null || builder != null, 'Either child or builder must be provided');

  final Widget? child;
  final Widget Function(BuildContext context, Offset tilt, Widget? child)? builder;
  final double maxAngle;
  final double perspective;
  final bool glare;
  final bool useGyro;
  final BorderRadius borderRadius;

  @override
  State<TiltCard> createState() => _TiltCardState();
}

class _TiltCardState extends State<TiltCard>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<Offset> _pointer = ValueNotifier<Offset>(Offset.zero);
  late final AnimationController _return;
  Offset _from = Offset.zero;
  bool _attached = false;

  @override
  void initState() {
    super.initState();
    _return = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..addListener(_onReturn);
    if (widget.useGyro) {
      TiltSource.instance.attach();
      _attached = true;
    }
  }

  void _onReturn() {
    _pointer.value = Offset.lerp(
      _from,
      Offset.zero,
      Curves.elasticOut.transform(_return.value),
    )!;
  }

  @override
  void dispose() {
    _return.dispose();
    _pointer.dispose();
    if (_attached) TiltSource.instance.detach();
    super.dispose();
  }

  void _track(PointerEvent e) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    _return.stop();
    final s = box.size;
    _pointer.value = Offset(
      (e.localPosition.dx / s.width * 2 - 1).clamp(-1.0, 1.0),
      (e.localPosition.dy / s.height * 2 - 1).clamp(-1.0, 1.0),
    );
  }

  void _release() {
    _from = _pointer.value;
    _return
      ..reset()
      ..forward();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _track,
      onPointerMove: _track,
      onPointerUp: (_) => _release(),
      onPointerCancel: (_) => _release(),
      child: AnimatedBuilder(
        animation: Listenable.merge([_pointer, TiltSource.instance.value]),
        child: widget.child,
        builder: (context, child) {
          final gyro = widget.useGyro
              ? TiltSource.instance.value.value
              : Offset.zero;
          final e = Offset(
            (_pointer.value.dx + gyro.dx).clamp(-1.0, 1.0),
            (_pointer.value.dy + gyro.dy).clamp(-1.0, 1.0),
          );

          final matrix = Matrix4.identity()
            ..setEntry(3, 2, widget.perspective)
            ..rotateX(-e.dy * widget.maxAngle)
            ..rotateY(e.dx * widget.maxAngle);

          final content = widget.builder != null
              ? widget.builder!(context, e, child)
              : child!;

          return Transform(
            alignment: Alignment.center,
            transform: matrix,
            child: ClipRRect(
              borderRadius: widget.borderRadius,
              child: Stack(
                fit: StackFit.passthrough,
                children: [
                  content,
                  if (widget.glare)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              center: Alignment(-e.dx * 1.1, -e.dy * 1.1),
                              radius: 0.9,
                              colors: const [
                                Color(0x2BFFFFFF),
                                Color(0x00FFFFFF),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Coverflow on a cylinder. Items live on a ring in 3D space: drag to spin
/// with inertia, release to spring-snap to the nearest item.
class Carousel3D extends StatefulWidget {
  const Carousel3D({
    required this.itemCount,
    required this.itemBuilder,
    super.key,
    this.itemWidth = 230,
    this.itemHeight = 320,
    this.initialIndex = 0,
    this.onIndexChanged,
    this.onTap,
    this.step = 0.62,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double itemWidth;
  final double itemHeight;
  final int initialIndex;
  final ValueChanged<int>? onIndexChanged;
  final ValueChanged<int>? onTap;

  /// Angle (radians) between neighbouring items on the ring.
  final double step;

  @override
  State<Carousel3D> createState() => _Carousel3DState();
}

class _Carousel3DState extends State<Carousel3D>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int _lastIndex = 0;

  double get _pxPerItem => widget.itemWidth * 0.62;

  @override
  void initState() {
    super.initState();
    _lastIndex = widget.initialIndex;
    _controller = AnimationController.unbounded(
      vsync: this,
      value: widget.initialIndex.toDouble(),
    )..addListener(_notifyIndex);
  }

  void _notifyIndex() {
    final i = _controller.value.round().clamp(0, widget.itemCount - 1);
    if (i != _lastIndex) {
      _lastIndex = i;
      HapticFeedback.selectionClick();
      widget.onIndexChanged?.call(i);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _snapTo(double target, {double velocity = 0}) {
    final spring = SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: 140,
      ratio: 0.82,
    );
    _controller.animateWith(
      SpringSimulation(spring, _controller.value, target, velocity),
    );
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.itemCount;
    if (n == 0) return SizedBox(height: widget.itemHeight);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (_) => _controller.stop(),
      onHorizontalDragUpdate: (d) {
        _controller.value = (_controller.value - d.delta.dx / _pxPerItem)
            .clamp(-0.35, n - 1 + 0.35);
      },
      onHorizontalDragEnd: (d) {
        final v = -(d.primaryVelocity ?? 0) / _pxPerItem;
        final target = (_controller.value + v * 0.16).round().clamp(0, n - 1);
        _snapTo(target.toDouble(), velocity: v.clamp(-12.0, 12.0));
      },
      child: SizedBox(
        height: widget.itemHeight + 24,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final pos = _controller.value;
            final indices = <int>[
              for (var i = 0; i < n; i++)
                if ((i - pos).abs() < 2.7) i,
            ]..sort((a, b) => (b - pos).abs().compareTo((a - pos).abs()));

            final radius = widget.itemWidth * 1.1;

            return Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                for (final i in indices)
                  _buildItem(i, i - pos, radius),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildItem(int i, double delta, double radius) {
    final angle = delta * widget.step;
    final dx = math.sin(angle) * radius;
    final dz = (math.cos(angle) - 1) * radius;

    final m = Matrix4.identity()..setEntry(3, 2, 0.0011);
    m.multiply(Matrix4.translationValues(dx, 0, dz));
    m.multiply(Matrix4.rotationY(-angle));

    final fade = (1 - delta.abs() * 0.3).clamp(0.0, 1.0);
    final focused = delta.abs() < 0.5;

    return Opacity(
      opacity: fade,
      child: Transform(
        alignment: Alignment.center,
        transform: m,
        child: GestureDetector(
          onTap: () {
            if (focused) {
              widget.onTap?.call(i);
            } else {
              _snapTo(i.toDouble());
            }
          },
          child: SizedBox(
            width: widget.itemWidth,
            height: widget.itemHeight,
            child: widget.itemBuilder(context, i),
          ),
        ),
      ),
    );
  }
}

/// "Exploded view" of an outfit: pieces float on separate depth planes and
/// slide against each other as the phone tilts or you drag.
class ExplodedStack extends StatefulWidget {
  const ExplodedStack({
    required this.layers,
    super.key,
    this.height = 360,
    this.spread = 1,
  });

  /// Back-to-front. Each layer is positioned by [ExplodedLayer].
  final List<ExplodedLayer> layers;
  final double height;
  final double spread;

  @override
  State<ExplodedStack> createState() => _ExplodedStackState();
}

class ExplodedLayer {
  const ExplodedLayer({
    required this.child,
    this.alignment = Alignment.center,
    this.depth = 0,
    this.width = 180,
    this.height = 180,
  });

  final Widget child;
  final Alignment alignment;

  /// 0 = plane of the stack, +1 = nearest to the viewer.
  final double depth;
  final double width;
  final double height;
}

class _ExplodedStackState extends State<ExplodedStack> {
  Offset _drag = Offset.zero;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanUpdate: (d) => setState(() {
        _drag = Offset(
          (_drag.dx + d.delta.dx / 120).clamp(-1.0, 1.0),
          (_drag.dy + d.delta.dy / 120).clamp(-1.0, 1.0),
        );
      }),
      onPanEnd: (_) => setState(() => _drag = Offset.zero),
      onPanCancel: () => setState(() => _drag = Offset.zero),
      child: TiltBuilder(
        builder: (context, tilt, _) {
          return TweenAnimationBuilder<Offset>(
            tween: Tween(begin: Offset.zero, end: _drag),
            duration: _drag == Offset.zero ? AppMotion.slow : Duration.zero,
            curve: AppMotion.expoOut,
            builder: (context, drag, _) {
              final e = Offset(
                (drag.dx + tilt.dx).clamp(-1.0, 1.0),
                (drag.dy + tilt.dy).clamp(-1.0, 1.0),
              );
              final scene = Matrix4.identity()
                ..setEntry(3, 2, 0.0009)
                ..rotateX(-e.dy * 0.35 - 0.12)
                ..rotateY(e.dx * 0.45);

              return SizedBox(
                height: widget.height,
                child: Transform(
                  alignment: Alignment.center,
                  transform: scene,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (final layer in widget.layers)
                        Positioned.fill(
                          child: Align(
                            alignment: layer.alignment,
                            child: Transform(
                              transform: Matrix4.translationValues(
                                e.dx * layer.depth * -22 * widget.spread,
                                e.dy * layer.depth * -22 * widget.spread,
                                layer.depth * 70 * widget.spread,
                              ),
                              child: SizedBox(
                                width: layer.width,
                                height: layer.height,
                                child: layer.child,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

