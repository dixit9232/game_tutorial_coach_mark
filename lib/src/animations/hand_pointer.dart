import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../models/game_tutorial_graphics.dart';
import '../models/game_tutorial_gesture.dart';
import '../theme/game_tutorial_theme.dart';

/// A bounded demonstration layer. Coordinates are relative to its top left.
class GameTutorialGesturePointer extends StatefulWidget {
  const GameTutorialGesturePointer({
    super.key,
    required this.gesture,
    required this.targetBounds,
    this.destination,
    this.graphics = const GameTutorialGraphics(),
    this.onPress,
    this.theme = GameTutorialTheme.classic,
  });
  final GameTutorialGesture gesture;
  final Rect targetBounds;

  /// Optional custom sprite and effects.
  final GameTutorialGraphics graphics;
  final Offset? destination;
  final VoidCallback? onPress;
  final GameTutorialTheme theme;
  @override
  State<GameTutorialGesturePointer> createState() => _PointerState();
}

class _PointerState extends State<GameTutorialGesturePointer>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(vsync: this)..addListener(_sound);
  double _previous = 0;
  void _sound() {
    final now = _clock.value;
    if (_previous < .2 && now >= .2) widget.onPress?.call();
    _previous = now;
  }

  @override
  void initState() {
    super.initState();
    _play();
  }

  void _play() {
    _clock.duration = widget.gesture.duration;
    _clock.reset();
    if (widget.gesture.repeat) {
      _clock.repeat();
    } else {
      _clock.forward();
    }
  }

  @override
  void didUpdateWidget(GameTutorialGesturePointer old) {
    super.didUpdateWidget(old);
    if (old.gesture != widget.gesture) _play();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.gesture;
    final theme = widget.theme;
    final start = g.from ?? widget.targetBounds.center;
    final end = g.type == 'swipe'
        ? start +
              switch (g.direction!) {
                GameTutorialDirection.right => const Offset(90, 0),
                GameTutorialDirection.left => const Offset(-90, 0),
                GameTutorialDirection.up => const Offset(0, -90),
                GameTutorialDirection.down => const Offset(0, 90),
              }
        : g.type == 'drag'
        ? g.to ?? widget.destination ?? start
        : start;
    final size = theme.pointerSize;
    final graphics = widget.graphics;
    if (g.builder != null) {
      return AnimatedBuilder(
        animation: _clock,
        builder: (ctx, _) => g.builder!(ctx, _clock.view),
      );
    }
    return AnimatedBuilder(
      animation: _clock,
      child: SizedBox.square(
        dimension: size,
        child:
            graphics.pointerBuilder?.call(context, _clock.view) ??
            theme.pointer ??
            CustomPaint(painter: _Glove(theme.pointerColor)),
      ),
      builder: (context, child) {
        final t = _clock.value;
        double phase(double a, double b) =>
            Curves.easeInOut.transform(((t - a) / (b - a)).clamp(0.0, 1.0));
        final release = g.type == 'tap' ? 0.37 : 0.79;
        final press = phase(.06, .2) - phase(release, release + .12);
        final point = Offset.lerp(start, end, phase(.24, .77))!;
        final anchor =
            graphics.pointerAnchor ??
            (graphics.pointerBuilder == null && theme.pointer == null
                ? const Alignment(-.25, -.875)
                : Alignment.center);
        final tip = anchor.alongSize(Size.square(size));
        return Opacity(
          opacity: theme.pointerOpacity * phase(0, .1) * (1 - phase(.87, 1)),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (graphics.showGestureEffects ?? true)
                CustomPaint(
                  painter: _Trace(
                    start,
                    point,
                    g,
                    phase(.2, release),
                    theme.accentColor,
                  ),
                ),
              Positioned(
                left: point.dx - tip.dx,
                top: point.dy - tip.dy + 10 * (1 - press),
                child: Transform.rotate(
                  angle: theme.pointerRotation,
                  alignment: anchor,
                  child: Transform.scale(
                    alignment: anchor,
                    scale: 1 - .14 * press,
                    child: child,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Trace extends CustomPainter {
  _Trace(this.start, this.point, this.g, this.progress, this.color);
  final Offset start, point;
  final GameTutorialGesture g;
  final double progress;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..color = color;
    if (g.type == 'longPress') {
      canvas.drawArc(
        Rect.fromCircle(center: point, radius: 22),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        pen,
      );
    } else if (g.type == 'tap') {
      canvas.drawCircle(
        point,
        8 + 24 * progress,
        pen..color = color.withValues(alpha: 1 - progress),
      );
    } else if (g.trail) {
      canvas.drawLine(start, point, pen..color = color.withValues(alpha: .8));
      canvas.drawCircle(point, 9, pen);
    }
  }

  @override
  bool shouldRepaint(_Trace old) =>
      progress != old.progress ||
      start != old.start ||
      point != old.point ||
      color != old.color ||
      g != old.g;
}

class _Glove extends CustomPainter {
  _Glove(this.color);
  final Color color;
  static final _hand = Path()
    ..moveTo(18, 31)
    ..lineTo(18, 10)
    ..cubicTo(18, 2, 30, 2, 30, 10)
    ..lineTo(30, 23)
    ..quadraticBezierTo(36, 17, 41, 24)
    ..quadraticBezierTo(49, 21, 51, 29)
    ..quadraticBezierTo(60, 28, 59, 39)
    ..quadraticBezierTo(58, 59, 44, 60)
    ..lineTo(30, 60)
    ..quadraticBezierTo(21, 59, 8, 39)
    ..cubicTo(2, 30, 10, 25, 18, 34)
    ..close();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 64);
    canvas.drawShadow(_hand, const Color(0xaa000000), 6, true);
    canvas.drawPath(_hand, Paint()..color = color);
    final ink = Paint()
      ..color = const Color(0xff241d3e)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3;
    canvas.drawPath(_hand, ink);
    for (final x in [30.0, 41.0, 51.0]) {
      canvas.drawLine(Offset(x, x == 51 ? 30 : 24), Offset(x, 34), ink);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Glove old) => old.color != color;
}
