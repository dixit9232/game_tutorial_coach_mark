import 'package:flutter/widgets.dart';

import '../models/game_tutorial_config.dart';
import '../theme/game_tutorial_theme.dart';
import '../targets/target_geometry.dart';

class OutsideClip extends CustomClipper<Path> {
  OutsideClip(this.geometry);
  final ResolvedTargetGeometry geometry;
  @override
  Path getClip(Size size) => geometry.outside(size);
  @override
  bool shouldReclip(OutsideClip oldClipper) => geometry != oldClipper.geometry;
}

/// Flutter hit-tests a pointer once, so an admitted drag can leave its source.
class InputMask extends CustomPainter {
  InputMask(this.allowed);
  final ResolvedTargetGeometry allowed;
  @override
  bool hitTest(Offset position) => !allowed.contains(position);
  @override
  void paint(Canvas canvas, Size size) {}
  @override
  bool shouldRepaint(InputMask oldDelegate) => false;
}

class GameTutorialSpotlightPainter extends CustomPainter {
  GameTutorialSpotlightPainter(
    this.geometry,

    this.config,
    this.theme,
    this.pulse,
  ) : super(repaint: pulse);
  final ResolvedTargetGeometry geometry;
  final GameTutorialConfig config;
  final GameTutorialTheme theme;
  final Animation<double> pulse;
  Size? _size;
  Path? _mask;

  @override
  void paint(Canvas canvas, Size size) {
    if (_size != size) {
      _mask = geometry.outside(size);
      _size = size;
    }
    canvas.drawPath(
      _mask!,
      Paint()
        ..color = theme.backgroundColor.withValues(
          alpha: config.backgroundOpacity,
        )
        ..shader = config.backgroundGradient?.createShader(Offset.zero & size),
    );
    if (geometry.isEmpty || theme.borderWidth <= 0) return;
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = theme.borderWidth * (1 + 0.35 * pulse.value);
    if (theme.glowRadius > 0) {
      canvas.drawPath(
        geometry.union,
        outline
          ..color = theme.glowColor
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, theme.glowRadius),
      );
    }
    canvas.drawPath(
      geometry.union,
      outline
        ..color = theme.borderColor
        ..maskFilter = null,
    );
  }

  @override
  bool shouldRepaint(GameTutorialSpotlightPainter old) =>
      old.geometry != geometry ||
      old.theme != theme ||
      old.config != config ||
      old.pulse != pulse;
}
