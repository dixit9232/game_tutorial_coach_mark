import 'package:flutter/widgets.dart';

import '../models/game_tutorial_target.dart';

/// All paths are host-local and shared by painting and input.
class ResolvedTargetGeometry {
  ResolvedTargetGeometry([this.paths = const []]);
  final List<Path> paths;
  bool get isEmpty => paths.isEmpty;
  late final List<Rect> rects = paths.map((p) => p.getBounds()).toList();
  late final Rect bounds = isEmpty
      ? Rect.zero
      : rects.reduce((a, b) => a.expandToInclude(b));
  bool contains(Offset point) => paths.any((p) => p.contains(point));
  late final Path union = isEmpty
      ? Path()
      : paths.reduce((a, b) => Path.combine(PathOperation.union, a, b));
  Path outside(Size size) => Path.combine(
    PathOperation.difference,
    Path()..addRect(Offset.zero & size),
    union,
  );
}

class GameTutorialTargetResolver {
  static ResolvedTargetGeometry resolve(
    GameTutorialTarget? target,
    BuildContext hostContext,
    Size size,
  ) {
    final host = hostContext.findRenderObject()! as RenderBox;
    final inverse = Matrix4.tryInvert(host.getTransformTo(null));
    final paths = <Path>[];
    bool visit(GameTutorialTarget t) {
      if (t.isMultiple) return t.targets!.every(visit);
      Path path;
      if (t.pathBuilder != null) {
        path = t.pathBuilder!(size);
      } else {
        if (inverse == null) return false;
        if (t.key != null) {
          final box = t.key!.currentContext?.findRenderObject();
          if (box is! RenderBox ||
              !box.attached ||
              !box.hasSize ||
              box.size.isEmpty) {
            return false;
          }
          final shape =
              t.localShape?.call(box.size) ??
              (Path()..addRect(Offset.zero & box.size));
          path = shape.transform(
            (inverse.clone()..multiply(box.getTransformTo(null))).storage,
          );
        } else {
          final rect = t.rect ?? t.geometryResolver?.call();
          path = Path();
          if (t.center != null) {
            path.addOval(Rect.fromCircle(center: t.center!, radius: t.radius!));
          } else if (rect == null || rect.isEmpty || !rect.isFinite) {
            return false;
          } else if (t.borderRadius != null) {
            path.addRRect(t.borderRadius!.toRRect(rect));
          } else {
            path.addRect(rect);
          }
          path = path.transform(inverse.storage);
        }
      }
      final bounds = path.getBounds();
      if (!bounds.isFinite ||
          bounds.isEmpty ||
          !bounds.overlaps(Offset.zero & size)) {
        return false;
      }
      paths.add(path);
      return true;
    }

    return ResolvedTargetGeometry(
      target != null && visit(target) ? paths : const [],
    );
  }
}
