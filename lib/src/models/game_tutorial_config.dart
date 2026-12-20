import 'package:flutter/widgets.dart';

import 'game_tutorial_graphics.dart';

/// Which pointer downs can reach the game. Controls remain active.
enum GameTutorialInputPolicy {
  blockAll,
  allowTargets,
  allowExplicitRegions,
  controlsOnly,
}

/// Preferred placement relative to all highlights, subject to safe constraints.
enum GameTutorialTooltipPosition {
  auto,
  above,
  below,
  left,
  right,
  center,
  custom,
}

enum GameTutorialThemePreset { classic, dark, neon, minimal }

/// Translated control labels. Progress receives a one-based number and total.
class GameTutorialLabels {
  const GameTutorialLabels({
    this.next = 'Next',
    this.back = 'Back',
    this.skip = 'Skip',
    this.finish = 'Finish',
    this.close = 'Close',
    this.progress,
  });

  final String next;
  final String back;
  final String skip;
  final String finish, close;
  final String Function(int number, int total)? progress;
}

/// Defaults shared across the controller. Step options take precedence.
class GameTutorialConfig {
  /// Visual overrides for this config.
  final GameTutorialGraphics graphics;
  final bool reduceMotion;

  /// Asynchronous guard used by the built-in Skip button.
  final Future<bool> Function()? confirmSkip;

  /// Overrides the solid overlay fill. Include opacity in gradient stops.
  final Gradient? backgroundGradient;

  /// If provided, present a dismissible success panel after finishing.
  final String? completionTitle;
  final Duration transitionDuration;
  final Widget Function(BuildContext, Animation<double>, Widget)?
  transitionBuilder;

  const GameTutorialConfig({
    this.graphics = const GameTutorialGraphics(),
    this.reduceMotion = false,
    this.confirmSkip,
    this.backgroundGradient,
    this.completionTitle,
    this.transitionDuration = const Duration(milliseconds: 250),
    this.transitionBuilder,

    this.enableHandPointer = true,
    this.enableSpotlightAnimation = true,
    this.enableProgressIndicator = true,
    this.enableSkipButton = true,
    this.enableBackButton = true,
    this.inputPolicy = GameTutorialInputPolicy.allowTargets,
    this.backgroundOpacity = 0.68,
    this.backgroundBlur = 0,
    this.dynamicTargetUpdateDuration = const Duration(milliseconds: 16),
    this.labels = const GameTutorialLabels(),
  });

  final bool enableHandPointer;
  final bool enableSpotlightAnimation;
  final bool enableProgressIndicator;
  final bool enableSkipButton;
  final bool enableBackButton;
  final GameTutorialInputPolicy inputPolicy;
  final double backgroundOpacity;
  final double backgroundBlur;

  /// Minimum time between active tracking samples. Must be positive.
  final Duration dynamicTargetUpdateDuration;
  final GameTutorialLabels labels;
}
