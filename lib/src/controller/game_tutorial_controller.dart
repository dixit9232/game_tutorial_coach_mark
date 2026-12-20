import 'package:flutter/foundation.dart';

import '../models/game_tutorial_graphics.dart';
import '../models/game_tutorial_step.dart';
import '../models/game_tutorial_config.dart';
import '../models/game_tutorial_gesture.dart';

/// Lifecycle, observation and audio hooks. Observation never fabricates input.
class GameTutorialCallbacks {
  const GameTutorialCallbacks({
    this.onTutorialStarted,
    this.onTutorialFinished,
    this.onTutorialSkipped,
    this.onTutorialPaused,
    this.onTutorialResumed,
    this.onStepStarted,
    this.onStepCompleted,
    this.onTargetTapped,
    this.onGestureDetected,
    this.onTargetMissing,
    this.onDemonstrationPress,
  });
  final VoidCallback? onTutorialStarted,
      onTutorialFinished,
      onTutorialSkipped,
      onTutorialPaused,
      onTutorialResumed,
      onDemonstrationPress;
  final ValueChanged<GameTutorialStep>? onTargetTapped, onTargetMissing;
  final ValueChanged<GameTutorialGesture>? onGestureDetected;
  final void Function(GameTutorialStep step, int index)? onStepStarted,
      onStepCompleted;
}

/// Position in the declared list, including conditional steps.
class GameTutorialProgress {
  const GameTutorialProgress({
    required this.currentIndex,
    required this.stepCount,
  });
  final int currentIndex, stepCount;
  double get value =>
      stepCount == 0 ? 0 : (currentIndex + 1).clamp(0, stepCount) / stepCount;
}

/// Own one per game session. Safe to start before mounting the host.
class GameTutorialController extends ChangeNotifier {
  GameTutorialController({
    required List<GameTutorialStep> steps,
    this.config = const GameTutorialConfig(),
    this.callbacks = const GameTutorialCallbacks(),
  }) : steps = List.unmodifiable(steps) {
    if (steps.isEmpty ||
        !(config.backgroundOpacity >= 0 && config.backgroundOpacity <= 1) ||
        !config.backgroundBlur.isFinite ||
        config.backgroundBlur < 0 ||
        config.dynamicTargetUpdateDuration.inMicroseconds <= 0 ||
        config.transitionDuration.isNegative) {
      throw ArgumentError('Invalid steps, opacity, blur or duration');
    }
    final ids = <String>{};
    for (final s in steps) {
      final expected = s.expectedGesture ?? s.gesture;
      if (s.id.trim().isEmpty ||
          !ids.add(s.id) ||
          (s.gesture?.duration.inMicroseconds ?? 1) <= 0 ||
          (s.transitionDuration?.isNegative ?? false) ||
          (s.interaction == GameTutorialInteraction.waitForGesture &&
              (expected == null || expected.type == 'custom')) ||
          ((s.inputPolicy ?? config.inputPolicy) ==
                  GameTutorialInputPolicy.allowExplicitRegions &&
              s.allowedRegion == null) ||
          (s.tooltipPosition == GameTutorialTooltipPosition.custom &&
              s.positionBuilder == null)) {
        throw ArgumentError('Invalid tutorial step: ${s.id}');
      }
    }
  }
  final List<GameTutorialStep> steps;
  final GameTutorialConfig config;
  final GameTutorialCallbacks callbacks;
  int _index = 0, _revision = 0;
  bool _active = false, _paused = false, _finished = false, _disposed = false;
  final _history = <int>[];

  /// Changes with each navigation or lifecycle transition. Useful for rejecting stale asynchronous results.
  int get revision => _revision;
  int get currentIndex => _index;
  bool get isActive => _active;
  bool get isPaused => _paused;
  bool _dismissed = false;

  /// Current step artwork with controller defaults applied.
  GameTutorialGraphics get graphics =>
      config.graphics.merge(currentStep.graphics);
  bool get showsCompletion =>
      _finished &&
      !_dismissed &&
      (config.completionTitle != null || graphics.completionBuilder != null);

  /// Dismiss the success panel while retaining the finished state.
  void closeCompletion() {
    if (showsCompletion) {
      _dismissed = true;
      notifyListeners();
    }
  }

  bool get isFinished => _finished;
  bool get hasPrevious => _history.isNotEmpty;
  int get stepCount => steps.length;
  GameTutorialStep get currentStep => steps[_index];
  GameTutorialProgress get progress =>
      GameTutorialProgress(currentIndex: _index, stepCount: stepCount);
  bool get _running => _active && !_paused;
  int _enabled(int i) {
    while (i < stepCount && !(steps[i].enabledWhen?.call() ?? true)) {
      i++;
    }
    return i;
  }

  void _enter(int i) {
    if (i >= stepCount) {
      finish();
      return;
    }
    _index = i;
    final token = ++_revision;
    callbacks.onStepStarted?.call(currentStep, i);
    if (token == _revision) currentStep.onStart?.call();
    if (!_disposed) notifyListeners();
  }

  /// Completes when the sequence starts. Layout resolves after the next frame.
  Future<void> start() async {
    if (_disposed) throw StateError('Disposed controller');
    _history.clear();
    _active = true;
    _finished = _paused = false;
    _index = 0;
    final token = ++_revision;
    callbacks.onTutorialStarted?.call();
    if (token == _revision) _enter(_enabled(0));
  }

  /// Start from the first eligible step and clear navigation history.
  void restart() => start();

  /// Hide the overlay and allow normal game input without losing the step.
  void pause() {
    if (!_running) return;
    _paused = true;
    _revision++;
    callbacks.onTutorialPaused?.call();
    notifyListeners();
  }

  /// Restore the paused instruction and resolve its geometry again.
  void resume() {
    if (!_paused) return;
    _paused = false;
    _revision++;
    callbacks.onTutorialResumed?.call();
    notifyListeners();
  }

  /// Call after the game accepts a move. A false condition leaves this step open.
  void completeCurrentStep() {
    if (!_running || !(currentStep.canComplete?.call() ?? true)) return;
    final step = currentStep;
    final index = _index;
    final token = _revision;
    step.onComplete?.call();
    if (token != _revision) return;
    callbacks.onStepCompleted?.call(step, index);
    if (token != _revision) return;
    final branch = step.nextStepId?.call();
    final next = branch == null ? _enabled(index + 1) : _lookup(branch);
    _history.add(index);
    _enter(next);
  }

  void next() => completeCurrentStep();

  /// Revisit the actual previous step, including branches.
  void previous() {
    if (_running && hasPrevious) _enter(_history.removeLast());
  }

  int _lookup(String id) {
    final i = steps.indexWhere((s) => s.id == id);
    if (i < 0) throw ArgumentError.value(id, 'stepId');
    return i;
  }

  /// Explicit jumps bypass inclusion predicates.
  void goToStep(String stepId) {
    if (_disposed) throw StateError('Disposed controller');
    final i = _lookup(stepId);
    if (_active) {
      _history.add(_index);
    } else {
      _history.clear();
    }
    _active = true;
    _finished = _paused = false;
    _enter(i);
  }

  /// Re-resolve geometry after changes to the game layout.
  void refreshTargets() {
    if (_running) notifyListeners();
  }

  /// Immediately end without recording success. The built-in button separately checks confirmSkip.
  void skip() {
    if (!_active) return;
    _active = _paused = false;
    _revision++;
    callbacks.onTutorialSkipped?.call();
    notifyListeners();
  }

  /// Explicitly finish the entire tutorial and optionally display a completion panel.
  void finish() {
    if (!_active) return;
    _active = _paused = false;
    _dismissed = false;
    _finished = true;
    _revision++;
    callbacks.onTutorialFinished?.call();
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _active = _paused = false;
    _revision++;
    super.dispose();
  }
}
