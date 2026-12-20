import 'package:flutter/widgets.dart';

import 'game_tutorial_graphics.dart';

import '../theme/game_tutorial_theme.dart';
import 'game_tutorial_target.dart';
import 'game_tutorial_gesture.dart';
import 'game_tutorial_config.dart';

/// Replaces all built-in content and actions. Capture the controller for navigation.
typedef GameTutorialTooltipBuilder = Widget Function(
  BuildContext context,
  GameTutorialStepState state,
);

/// Manual instructions, observed gestures, or game-verified progression.
enum GameTutorialInteraction {
  demonstration,
  waitForGesture,
  guided,
  developer,
}

enum GameTutorialStepEvent { started, completed, skipped }

/// Position passed to a replacement tooltip. The index is zero-based.
class GameTutorialStepState {
  const GameTutorialStepState({
    required this.stepIndex,
    required this.stepCount,
  });

  final int stepIndex;
  final int stepCount;
}

/// An immutable instruction. Keep the id unique and stable within a tutorial.
class GameTutorialStep {
  /// Visual overrides for this step.
  final GameTutorialGraphics? graphics;

  /// Only demonstration mode shows a forward button by default.
  final GameTutorialInteraction interaction;

  /// Observed action for waitForGesture. Defaults to the visual gesture.
  final GameTutorialGesture? expectedGesture;
  final GameTutorialInputPolicy? inputPolicy;

  /// Pointer-down region for allowExplicitRegions, independent of the artwork.
  final GameTutorialTarget? allowedRegion;

  /// Refresh after layout and at the configured interval while active.
  final bool followTarget;

  /// Inclusion predicate evaluated on start or sequential navigation.
  final bool Function()? enabledWhen;

  /// Synchronous gate evaluated before callbacks or navigation.
  final bool Function()? canComplete;

  /// Return a destination id after completing this step, or null for sequential navigation.
  final String? Function()? nextStepId;

  /// Replaces the complete host theme for this step.
  final GameTutorialTheme? theme;
  final bool? showNext;
  final bool? showBack;
  final bool? showSkip;
  final bool? showProgress;
  final bool? showPointer;
  final bool? animateSpotlight;
  final Offset Function(Size host, Size tooltip, Rect targets)? positionBuilder;

  /// Alternative text when the system or tutorial suppresses movement.
  final String? reducedMotionDescription;
  final Duration? transitionDuration;

  const GameTutorialStep({
    this.graphics,
    this.interaction = GameTutorialInteraction.demonstration,
    this.expectedGesture,
    this.inputPolicy,
    this.allowedRegion,
    this.followTarget = false,
    this.enabledWhen,
    this.canComplete,
    this.nextStepId,
    this.theme,
    this.showNext,
    this.showBack,
    this.showSkip,
    this.showProgress,
    this.showPointer,
    this.animateSpotlight,
    this.positionBuilder,
    this.reducedMotionDescription,
    this.transitionDuration,

    required this.id,
    required this.title,
    required this.description,
    this.target,
    this.gesture,
    this.tooltipPosition = GameTutorialTooltipPosition.auto,
    this.customTooltipBuilder,
    this.customAction,
    this.onStart,
    this.onComplete,
    this.subtitle,
    this.icon,
  });

  final String id;
  final String title;
  final String description;
  final String? subtitle;
  final Widget? icon;

  /// The highlighted region. Omit for a centered instruction.
  final GameTutorialTarget? target;
  final GameTutorialGesture? gesture;
  final GameTutorialTooltipPosition tooltipPosition;
  final GameTutorialTooltipBuilder? customTooltipBuilder;
  final Widget? customAction;
  final VoidCallback? onStart;
  final VoidCallback? onComplete;
}
