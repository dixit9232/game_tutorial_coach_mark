import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

const gold = Color(0xffffd46b),
    mint = Color(0xff59f7d5),
    pink = Color(0xffff667e);
const icons = ['potion-ball', 'crystal-shine', 'crown', 'star-swirl'];
Widget sprite(int index, {double size = 32, Color color = gold}) => Image.asset(
  'assets/${icons[index]}.png',
  width: size,
  height: size,
  color: color,
  excludeFromSemantics: true,
);

Path bottle(Size s) {
  final w = s.width, h = s.height;
  return Path()
    ..moveTo(.27 * w, 0)
    ..lineTo(.73 * w, 0)
    ..lineTo(.73 * w, h * .08)
    ..lineTo(.67 * w, h * .08)
    ..lineTo(.67 * w, h * .22)
    ..cubicTo(.67 * w, .32 * h, w, .27 * h, w, .46 * h)
    ..lineTo(w, .84 * h)
    ..quadraticBezierTo(w, h, .72 * w, h)
    ..lineTo(.28 * w, h)
    ..quadraticBezierTo(0, h, 0, .84 * h)
    ..lineTo(0, .46 * h)
    ..cubicTo(0, .27 * h, .33 * w, .32 * h, .33 * w, .22 * h)
    ..lineTo(.33 * w, .08 * h)
    ..lineTo(.27 * w, .08 * h)
    ..close();
}

class Flask extends CustomPainter {
  Flask(this.layers, this.selected);
  final List<Color> layers;
  final bool selected;
  @override
  void paint(Canvas c, Size size) {
    final shape = bottle(size), w = size.width, h = size.height;
    final pen = Paint();
    c.drawShadow(
      shape,
      selected ? mint : Colors.black,
      selected ? 18 : 8,
      false,
    );
    c.drawPath(shape, pen..color = const Color(0xff464979));
    c.save();
    c.clipPath(shape);
    for (int i = 0; i < layers.length; i++) {
      final top = h * (.96 - .15 * (i + 1));
      final color = layers[i];
      final rect = Rect.fromLTWH(0, top, w, h * .19);
      c.drawRect(
        rect,
        pen
          ..color = Colors.white
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color, Color.lerp(color, Colors.black, .24)!],
          ).createShader(rect),
      );
      c.drawOval(
        Rect.fromCenter(center: Offset(w / 2, top), width: w, height: h * .065),
        pen
          ..shader = null
          ..color = Color.lerp(color, Colors.white, .28)!,
      );
      for (int j = 0; j < 3; j++) {
        c.drawCircle(
          Offset(w * (.26 + j * .24), top + h * (.05 + .026 * ((j + i) % 3))),
          w * (.02 + .009 * j),
          pen..color = Colors.white38,
        );
      }
    }
    c.drawPath(
      shape,
      pen
        ..shader = const LinearGradient(
          colors: [
            Colors.white38,
            Colors.transparent,
            Colors.transparent,
            Colors.black26,
          ],
          stops: [0, .28, .73, 1],
        ).createShader(Offset.zero & size),
    );
    c.restore();
    pen
      ..shader = null
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    c.drawPath(
      shape,
      pen
        ..color = selected ? gold : const Color(0xffc9eaff)
        ..strokeWidth = 3,
    );
    c.drawLine(
      Offset(w * .14, h * .46),
      Offset(w * .14, h * .71),
      pen
        ..color = Colors.white60
        ..strokeWidth = w * .064,
    );
    c.drawLine(
      Offset(w * .33, h * .048),
      Offset(w * .67, h * .048),
      pen..strokeWidth = h * .038,
    );
  }

  @override
  bool shouldRepaint(Flask old) =>
      old.layers != layers || old.selected != selected;
}

Path comet(Size size, double phase) {
  final center = Offset(size.width * (.28 + .44 * phase), size.height * .4);
  final radius = math.min(47.0, size.shortestSide * .13);
  return Path()..addPolygon(
    List.generate(
      10,
      (i) =>
          center +
          Offset.fromDirection(
            -math.pi / 2 + i * math.pi / 5,
            i.isEven ? radius : radius * .57,
          ),
    ),
    true,
  );
}

class Sky extends CustomPainter {
  Sky(this.phase, this.star) : super(repaint: star ? phase : null);
  final Animation<double> phase;
  final bool star;
  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    final pen = Paint();
    c.drawRect(
      Offset.zero & s,
      pen
        ..shader = const RadialGradient(
          center: Alignment(0, -.22),
          radius: .72,
          colors: [Color(0xff56428c), Color(0xff242252), Color(0xff111431)],
        ).createShader(Offset.zero & s),
    );
    pen.shader = null;
    final random = math.Random(7);
    for (int i = 0; i < 85; i++) {
      final p = Offset(random.nextDouble() * w, random.nextDouble() * h * .84);
      c.drawCircle(
        p,
        random.nextDouble() * 1.4 + .35,
        pen..color = i % 4 == 0 ? gold : Colors.white38,
      );
    }
    for (int i = 0; i < 3; i++) {
      final path = Path()..moveTo(0, h);
      for (int j = 0; j <= 12; j++) {
        path.lineTo(
          w * j / 12,
          h *
              (.48 +
                  i * .115 +
                  random.nextDouble() * .19 +
                  .18 * math.sin(math.pi * j / 12)),
        );
      }
      path.lineTo(w, h);
      path.close();
      c.drawPath(
        path,
        pen
          ..color = [
            const Color(0xff352d67),
            const Color(0xff211e4d),
            const Color(0xff141436),
          ][i],
      );
    }
    if (star) {
      final shape = comet(s, phase.value);
      c.drawShadow(shape, gold, 16, false);
      c.drawPath(
        shape,
        pen
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xfffff49e), Color(0xffff9814)],
          ).createShader(shape.getBounds()),
      );
      c.drawPath(
        shape,
        pen
          ..shader = null
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
  }

  @override
  bool shouldRepaint(Sky old) => star != old.star || phase != old.phase;
}
