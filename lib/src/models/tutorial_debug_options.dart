import 'package:flutter/widgets.dart';

/// Opt-in diagnostic appearance for a `GameTutorialHost`.
///
/// The visualizations never participate in input or change step progression.
@immutable
class TutorialDebugOptions {
  const TutorialDebugOptions({
    this.showTargetBounds = true,
    this.showTouchArea = true,
    this.showGesturePath = true,
    this.showStepInfo = true,
    this.showCoordinates = true,
    this.targetBoundsColor = const Color(0xff38e786),
    this.touchAreaColor = const Color(0xff42a5ff),
    this.blockedAreaColor = const Color(0xffff5252),
    this.gesturePathColor = const Color(0xffffc947),
    this.strokeWidth = 2,
    this.panelAlignment = Alignment.topRight,
  }) : assert(strokeWidth > 0 && strokeWidth < double.infinity);

  /// Trace the actual resolved target paths, not their bounding rectangles.
  final bool showTargetBounds;

  /// Color the regions that admit or block game pointer downs.
  final bool showTouchArea;

  /// Draw the planned route of a visible built-in drag or swipe.
  final bool showGesturePath;

  /// Display the current step ID, declared index, state and interaction mode.
  final bool showStepInfo;

  /// Display axis-aligned bounds of resolved paths in host-local logical pixels.
  final bool showCoordinates;

  final Color targetBoundsColor,
      touchAreaColor,
      blockedAreaColor,
      gesturePathColor;

  /// Width in logical pixels of the target, allowed-region and route strokes.
  final double strokeWidth;

  /// Preferred position in the host's safe area. The panel can move or shrink
  /// to avoid the tooltip, targets and gesture route when space permits.
  final Alignment panelAlignment;
}
