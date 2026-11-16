import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_motion.dart';

/// Infinite horizontal ticker text. Static (single copy) when ambient motion
/// is off.
class Marquee extends StatefulWidget {
  const Marquee({
    required this.text,
    required this.style,
    super.key,
    this.pixelsPerSecond = 38,
    this.gap = 36,
  });

  final String text;
  final TextStyle style;
  final double pixelsPerSecond;
  final double gap;

  @override
  State<Marquee> createState() => _MarqueeState();
}

class _MarqueeState extends State<Marquee> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _unit = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _measure() {
    final painter = TextPainter(
      text: TextSpan(text: widget.text, style: widget.style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();

    if (!width.isFinite || width <= 0) return;

    final newUnit = width + widget.gap;
    if ((_unit - newUnit).abs() > 0.5) {
      _unit = newUnit;
      final speed = widget.pixelsPerSecond > 0 ? widget.pixelsPerSecond : 38.0;
      final seconds = _unit / speed;
      if (seconds > 0 && seconds.isFinite) {
        _controller.duration = Duration(milliseconds: (seconds * 1000).round());
        if (!_controller.isAnimating && AppMotion.ambientEnabled) {
          _controller.repeat();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!AppMotion.ambient(context)) {
      return Text(
        widget.text,
        style: widget.style,
        maxLines: 1,
        overflow: TextOverflow.clip,
      );
    }
    _measure();

    return SizedBox(
      height: 24,
      child: ClipRect(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final double progress = _controller.value;
            final double dx = (progress.isFinite && _unit.isFinite && _unit > 0)
                ? -(progress % 1.0) * _unit
                : 0.0;
            return Transform.translate(
              offset: Offset(dx.isFinite ? dx : 0.0, 0.0),
              child: child,
            );
          },
          child: OverflowBox(
            alignment: Alignment.centerLeft,
            minWidth: 0,
            maxWidth: double.infinity,
            minHeight: 0,
            maxHeight: 24,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 6; i++)
                  Padding(
                    padding: EdgeInsets.only(right: widget.gap),
                    child: Text(widget.text, style: widget.style, maxLines: 1),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Loading placeholder with a slow light sweep. Static when ambient is off.
class Skeleton extends StatefulWidget {
  const Skeleton({
    super.key,
    this.width,
    this.height,
    this.radius = 16,
  });

  final double? width;
  final double? height;
  final double radius;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animate = AppMotion.ambient(context);
    if (animate && !_controller.isAnimating) {
      _controller.repeat();
    }

    final radius = BorderRadius.circular(widget.radius);

    if (!animate) {
      return Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(color: AppColors.raised, borderRadius: radius),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment(-1.6 + t * 3.2, -0.3),
              end: Alignment(-0.6 + t * 3.2, 0.3),
              colors: const [
                AppColors.raised,
                AppColors.overlay,
                AppColors.raised,
              ],
            ),
          ),
        );
      },
    );
  }
}

