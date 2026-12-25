import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/app_motion.dart';

/// Fades + lifts its child into place on first build. Delay is expressed with
/// an `Interval` on one controller (no Timers), so tests settle cleanly and
/// staggered lists stay in lock-step.
class Reveal extends StatefulWidget {
  const Reveal({
    required this.child,
    super.key,
    this.delay = Duration.zero,
    this.duration = AppMotion.slow,
    this.offset = const Offset(0, 28),
    this.curve = AppMotion.expoOut,
  });

  /// Convenience for list items: delay grows 70ms per [index] (capped).
  Reveal.index({
    required this.child,
    required int index,
    super.key,
    this.duration = AppMotion.slow,
    this.offset = const Offset(0, 28),
    this.curve = AppMotion.expoOut,
  }) : delay = Duration(milliseconds: 70 * index.clamp(0, 10));

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset offset;
  final Curve curve;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    final total = widget.delay + widget.duration;
    _controller = AnimationController(vsync: this, duration: total);
    final start = total.inMicroseconds == 0
        ? 0.0
        : widget.delay.inMicroseconds / total.inMicroseconds;
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, 1.0, curve: widget.curve),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      child: widget.child,
      builder: (context, child) {
        final v = _animation.value;
        return Opacity(
          opacity: v.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(
              widget.offset.dx * (1 - v),
              widget.offset.dy * (1 - v),
            ),
            child: child,
          ),
        );
      },
    );
  }
}

/// Signature editorial headline: every word slides up out of an invisible
/// mask, staggered. Wrap words in `*asterisks*` to set them in serif italic.
class RevealHeadline extends StatefulWidget {
  const RevealHeadline(
    this.text, {
    required this.style,
    super.key,
    this.delay = Duration.zero,
    this.stagger = const Duration(milliseconds: 70),
    this.textAlign = WrapAlignment.start,
    this.italicColor,
  });

  final String text;
  final TextStyle style;
  final Duration delay;
  final Duration stagger;
  final WrapAlignment textAlign;
  final Color? italicColor;

  @override
  State<RevealHeadline> createState() => _RevealHeadlineState();
}

class _RevealHeadlineState extends State<RevealHeadline>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Word> _words;

  static const Duration _wordDuration = Duration(milliseconds: 900);

  @override
  void initState() {
    super.initState();
    _words = _parse(widget.text);
    final total =
        widget.delay + widget.stagger * (_words.length - 1) + _wordDuration;
    _controller = AnimationController(vsync: this, duration: total)..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static List<_Word> _parse(String text) {
    final words = <_Word>[];
    var italic = false;
    for (final raw in text.split(' ')) {
      if (raw.isEmpty) continue;
      final starts = raw.startsWith('*');
      final ends = raw.endsWith('*') && raw.length > 1;
      if (starts) italic = true;
      final clean = raw.replaceAll('*', '');
      words.add(_Word(clean, italic));
      if (ends) italic = false;
    }
    return words;
  }

  @override
  Widget build(BuildContext context) {
    final plain = _words.map((w) => w.text).join(' ');
    final total = _controller.duration!.inMicroseconds;

    return Semantics(
      header: true,
      label: plain,
      child: ExcludeSemantics(
        child: Wrap(
          alignment: widget.textAlign,
          spacing: widget.style.fontSize == null
              ? 8
              : widget.style.fontSize! * 0.22,
          runSpacing: 0,
          children: [
            for (var i = 0; i < _words.length; i++)
              _buildWord(_words[i], i, total),
          ],
        ),
      ),
    );
  }

  Widget _buildWord(_Word word, int i, int totalMicros) {
    final startMicros = widget.delay.inMicroseconds +
        widget.stagger.inMicroseconds * i;
    final begin = startMicros / totalMicros;
    final end = (startMicros + _wordDuration.inMicroseconds) / totalMicros;
    final animation = CurvedAnimation(
      parent: _controller,
      curve: Interval(begin, end.clamp(0.0, 1.0), curve: AppMotion.expoOut),
    );

    final style = word.italic
        ? widget.style.copyWith(
            fontStyle: FontStyle.italic,
            color: widget.italicColor ?? widget.style.color,
          )
        : widget.style;

    return ClipRect(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          return FractionalTranslation(
            translation: Offset(0, 1.15 * (1 - animation.value)),
            child: Opacity(
              opacity: animation.value.clamp(0.0, 1.0),
              child: child,
            ),
          );
        },
        child: Text(word.text, style: style),
      ),
    );
  }
}

class _Word {
  const _Word(this.text, this.italic);
  final String text;
  final bool italic;
}

/// Tactile press feedback with full keyboard focus & mouse cursor affordances.
class Pressable extends StatefulWidget {
  const Pressable({
    required this.child,
    super.key,
    this.onTap,
    this.onLongPress,
    this.scale = 0.96,
    this.haptic = true,
    this.semanticLabel,
    this.focusRadius = 6,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final bool haptic;
  final String? semanticLabel;
  final double focusRadius;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  bool _focused = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  void _triggerTap() {
    if (widget.haptic) HapticFeedback.selectionClick();
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;

    Widget content = AnimatedScale(
      scale: _down ? widget.scale : 1,
      duration: _down ? const Duration(milliseconds: 90) : AppMotion.fast,
      curve: _down ? Curves.easeOut : AppMotion.expoOut,
      child: widget.child,
    );

    if (!enabled) return content;

    if (_focused) {
      content = DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.focusRadius),
          border: Border.all(
            color: const Color(0xFF233329),
            width: 2,
          ),
        ),
        child: content,
      );
    }

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      onTap: widget.onTap,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (focused) {
          if (_focused != focused) {
            setState(() => _focused = focused);
          }
        },
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _triggerTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _set(true),
          onTapUp: (_) => _set(false),
          onTapCancel: () => _set(false),
          onTap: _triggerTap,
          onLongPress: widget.onLongPress == null
              ? null
              : () {
                  if (widget.haptic) HapticFeedback.mediumImpact();
                  widget.onLongPress!.call();
                },
          child: content,
        ),
      ),
    );
  }
}

/// Numbers that roll up to their value.
class CountUp extends StatelessWidget {
  const CountUp({
    required this.value,
    required this.style,
    super.key,
    this.duration = AppMotion.hero,
    this.suffix = '',
    this.prefix = '',
  });

  final num value;
  final TextStyle style;
  final Duration duration;
  final String suffix;
  final String prefix;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: AppMotion.expoOut,
      builder: (context, v, _) =>
          Text('$prefix${v.round()}$suffix', style: style),
    );
  }
}

