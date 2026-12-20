import 'package:flutter/widgets.dart';

/// The geometry of an object that a tutorial can highlight.
typedef GameTutorialGeometryResolver = Rect? Function();
typedef GameTutorialPathBuilder = Path Function(Size overlaySize);

/// A graphics-aware target used by [GameTutorialHost].
class GameTutorialTarget {
  const GameTutorialTarget._({
    this.key,
    this.localShape,
    this.rect,
    this.center,
    this.radius,
    this.borderRadius,
    this.pathBuilder,
    this.geometryResolver,
    this.targets,
  });

  final GlobalKey? key;
  final GameTutorialPathBuilder? localShape;
  final Rect? rect;
  final Offset? center;
  final double? radius;
  final BorderRadius? borderRadius;
  final GameTutorialPathBuilder? pathBuilder;
  final GameTutorialGeometryResolver? geometryResolver;
  final List<GameTutorialTarget>? targets;

  /// Map the widget outline to the host, including paint transforms. Shape uses widget-local coordinates.
  factory GameTutorialTarget.fromKey(
    GlobalKey key, {
    GameTutorialPathBuilder? shape,
  }) => GameTutorialTarget._(key: key, localShape: shape);

  /// Global rectangle in logical pixels.
  factory GameTutorialTarget.fromRect(Rect rect) =>
      GameTutorialTarget._(rect: rect);

  /// Global center in logical pixels and a positive radius.
  factory GameTutorialTarget.fromCircle({
    required Offset center,
    required double radius,
  }) {
    if (!center.isFinite || !radius.isFinite || radius <= 0) {
      throw ArgumentError('Invalid circle');
    }
    return GameTutorialTarget._(center: center, radius: radius);
  }

  /// Global rectangle with explicit corner radii.
  factory GameTutorialTarget.fromRoundedRect({
    required Rect rect,
    BorderRadius borderRadius = const BorderRadius.all(Radius.circular(12)),
  }) => GameTutorialTarget._(rect: rect, borderRadius: borderRadius);

  /// Provide a host-local path. Enable followTarget for a moving path.
  factory GameTutorialTarget.fromCustomPath(
    GameTutorialPathBuilder pathBuilder,
  ) => GameTutorialTarget._(pathBuilder: pathBuilder);

  /// Sample a global rectangle on active frames. Return null when unavailable.
  factory GameTutorialTarget.dynamic(GameTutorialGeometryResolver resolver) =>
      GameTutorialTarget._(geometryResolver: resolver);

  /// Highlight the union. Missing members invalidate the entire group.
  factory GameTutorialTarget.multiple(List<GameTutorialTarget> targets) {
    if (targets.isEmpty) throw ArgumentError('Provide at least one target');
    return GameTutorialTarget._(targets: List.unmodifiable(targets));
  }
  bool get isDynamic =>
      geometryResolver != null || (targets?.any((e) => e.isDynamic) ?? false);

  bool get isMultiple => targets != null;
}
