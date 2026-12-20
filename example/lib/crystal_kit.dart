import 'package:game_tutorial_coach_mark/game_tutorial_coach_mark.dart';
import 'package:material_ui/material_ui.dart';

import 'art.dart';

/// A reusable skin. All PNGs belong to this app, never to the core library.
final crystalKit = GameTutorialGraphics(
  pointerBuilder: (_, animation) => RotationTransition(
    turns: animation,
    child: sprite(3, color: mint),
  ),
  pointerAnchor: Alignment.center,
  showGestureEffects: false,
  spotlightBuilder: (_, spot, standard) => Stack(
    fit: StackFit.expand,
    children: [
      standard,
      for (final rect in spot.bounds)
        Positioned.fromRect(
          rect: rect.inflate(9),
          child: CustomPaint(painter: _Brackets(spot.pulse)),
        ),
    ],
  ),
  tooltipBuilder: (_, card) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [mint, Color(0xff6f82ff), gold]),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Padding(padding: const EdgeInsets.all(2), child: card),
  ),
  progressBuilder: (_, number, total, label, _) => Semantics(
    label: label,
    excludeSemantics: true,
    child: Row(
      children: [
        for (int i = 0; i < total; i++)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: sprite(
              1,
              size: 23,
              color: i < number ? mint : Colors.white24,
            ),
          ),
        Text(
          label,
          style: const TextStyle(color: mint, fontWeight: FontWeight.w800),
        ),
      ],
    ),
  ),
  buttonBuilder: (_, role, label, action, child) {
    if (role != GameTutorialButton.skip) return child;
    return TextButton.icon(
      onPressed: action,
      style: TextButton.styleFrom(
        foregroundColor: gold,
        minimumSize: const Size(64, 48),
      ),
      icon: sprite(2, size: 22),
      label: Text(label),
    );
  },
  completionBuilder: (_, close, _) => ColoredBox(
    color: const Color(0xd9161234),
    child: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              sprite(2, size: 90),
              const SizedBox(height: 14),
              const Text(
                'Crystal earned!',
                style: TextStyle(
                  color: gold,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: close,
                icon: sprite(1, size: 22, color: const Color(0xff171334)),
                style: FilledButton.styleFrom(
                  backgroundColor: mint,
                  foregroundColor: const Color(0xff171334),
                  minimumSize: const Size(148, 48),
                ),
                label: const Text('Collect'),
              ),
            ],
          ),
        ),
      ),
    ),
  ),
);

/// Only the last move changes its sprite. Every other builder is inherited.
final crystalMove = GameTutorialGraphics(
  pointerBuilder: (_, _) =>
      Image.asset('assets/crystal-shine.png', color: gold),
);

const crystalTheme = GameTutorialTheme(
  backgroundColor: Color(0xff100c31),
  tooltipColor: Color(0xff221c48),
  tooltipTextColor: Colors.white,
  pointerSize: 44,
  pointerRotation: 0,
  borderColor: mint,
  glowColor: Color(0x7a59f7d5),
  borderWidth: 2,
);

class _Brackets extends CustomPainter {
  _Brackets(this.animation) : super(repaint: animation);
  final Animation<double> animation;
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final length = size.shortestSide * .14;
    final inset = animation.value * 3;
    for (final x in [0.0, size.width]) {
      for (final y in [0.0, size.height]) {
        canvas.save();
        canvas.translate(x, y);
        canvas.scale(x == 0 ? 1 : -1, y == 0 ? 1 : -1);
        canvas.translate(inset, inset);
        canvas.drawPath(
          Path()
            ..moveTo(0, length)
            ..lineTo(0, 0)
            ..lineTo(length, 0),
          pen,
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_Brackets old) => animation != old.animation;
}
