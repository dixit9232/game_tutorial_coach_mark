import 'package:flutter/widgets.dart';

/// The action represented by a built-in control, independent of translation.
enum GameTutorialButton { next, back, skip, finish, close }

/// Host-local geometry for decorating a spotlight. Paths are defensive copies.
class GameTutorialSpotlight {
  GameTutorialSpotlight({
    required this.size,
    required Iterable<Path> paths,
    required this.pulse,
    required this.reducedMotion,
  }) : paths = List<Path>.unmodifiable(paths.map(Path.from));

  /// Available logical pixels inside the host.
  final Size size;

  /// One outline per resolved target, in declaration order.
  final List<Path> paths;

  /// Bounds in the same order, for positioning sprites.
  late final List<Rect> bounds = List<Rect>.unmodifiable(
    paths.map((p) => p.getBounds()),
  );

  /// Shared pulse. Use AnimatedBuilder to listen, without owning a ticker.
  final Animation<double> pulse;

  /// Avoid additional motion when true.
  final bool reducedMotion;
}

/// Decorate the supplied child or omit it to replace the entire spotlight including blur.
typedef GameTutorialSpotlightBuilder = Widget Function(
  BuildContext context,
  GameTutorialSpotlight spotlight,
  Widget child,
);

/// The pointer sprite receives the gesture timeline. The engine moves it.
typedef GameTutorialPointerBuilder = Widget Function(
  BuildContext context,
  Animation<double> animation,
);

/// Build an interactive control. Wire the supplied action to respect navigation
/// and skip confirmation, or return the default child.
typedef GameTutorialButtonBuilder = Widget Function(
  BuildContext context,
  GameTutorialButton button,
  String label,
  VoidCallback onPressed,
  Widget child,
);

/// Replace or decorate progress with a one-based number and localized label.
typedef GameTutorialProgressBuilder = Widget Function(
  BuildContext context,
  int number,
  int total,
  String label,
  Widget child,
);

/// Draw a full-host completion screen. Call close to restore game input.
typedef GameTutorialCompletionBuilder = Widget Function(
  BuildContext context,
  VoidCallback close,
  Widget child,
);

/// Optional art and control replacements. Configure once on GameTutorialConfig
/// or override individual builders on a GameTutorialStep.
@immutable
class GameTutorialGraphics {
  const GameTutorialGraphics({
    this.spotlightBuilder,
    this.pointerBuilder,
    this.pointerAnchor,
    this.showGestureEffects,
    this.tooltipBuilder,
    this.progressBuilder,
    this.buttonBuilder,
    this.completionBuilder,
  });

  /// Passive full-host layer. The input mask always uses the original targets.
  final GameTutorialSpotlightBuilder? spotlightBuilder;

  /// Takes precedence over the theme's pointer for built-in gestures.
  final GameTutorialPointerBuilder? pointerBuilder;

  /// Contact point within the sprite. Defaults to center for custom art.
  final Alignment? pointerAnchor;

  /// Set false to hide ripples, trails and hold rings while keeping movement.
  final bool? showGestureEffects;

  /// Wrap or replace the positioned card. A step's customTooltipBuilder wins.
  final Widget Function(BuildContext context, Widget child)? tooltipBuilder;

  /// Shown only when step progress is enabled.
  final GameTutorialProgressBuilder? progressBuilder;

  /// Change buttons individually, including the completion close button.
  final GameTutorialButtonBuilder? buttonBuilder;

  /// Enables completion even without a completionTitle.
  final GameTutorialCompletionBuilder? completionBuilder;

  /// Apply only non-null fields from [overrides].
  GameTutorialGraphics merge(GameTutorialGraphics? overrides) {
    if (overrides == null) return this;
    return GameTutorialGraphics(
      spotlightBuilder: overrides.spotlightBuilder ?? spotlightBuilder,
      pointerBuilder: overrides.pointerBuilder ?? pointerBuilder,
      pointerAnchor: overrides.pointerAnchor ?? pointerAnchor,
      showGestureEffects: overrides.showGestureEffects ?? showGestureEffects,
      tooltipBuilder: overrides.tooltipBuilder ?? tooltipBuilder,
      progressBuilder: overrides.progressBuilder ?? progressBuilder,
      buttonBuilder: overrides.buttonBuilder ?? buttonBuilder,
      completionBuilder: overrides.completionBuilder ?? completionBuilder,
    );
  }
}
