import 'package:flutter/gestures.dart';

import '../controller/game_tutorial_controller.dart';
import '../models/game_tutorial_gesture.dart';
import '../models/game_tutorial_step.dart';
import '../targets/target_geometry.dart';

/// Passive observation only. Never joins the gesture arena.
class GestureObservation {
  GestureObservation(this.controller) : revision = controller.revision;
  final GameTutorialController controller;
  final int revision;
  PointerDownEvent? _down;
  double _distance = 0;
  void down(PointerDownEvent event, ResolvedTargetGeometry allowed) {
    if (_down != null || !allowed.contains(event.localPosition)) return;
    _down = event;
    _distance = 0;
  }

  void move(PointerEvent event) {
    if (event.pointer != _down?.pointer) return;
    final d = (event.localPosition - _down!.localPosition).distance;
    if (d > _distance) _distance = d;
  }

  void cancel(PointerCancelEvent e) {
    if (_down?.pointer == e.pointer) _down = null;
  }

  void up(
    PointerUpEvent event,
    ResolvedTargetGeometry targets,
    ResolvedTargetGeometry allowed, {
    void Function(String event)? onDebugEvent,
  }) {
    final first = _down;
    if (first == null || event.pointer != first.pointer) return;
    move(event);
    _down = null;
    if (controller.revision != revision) return;
    final step = controller.currentStep;
    final expected = step.expectedGesture ?? step.gesture;
    final start = first.localPosition, end = event.localPosition;
    final delta = end - start;
    final held = event.timeStamp - first.timeStamp >= kLongPressTimeout;
    GameTutorialGesture? actual;
    if (_distance <= kTouchSlop && allowed.contains(end)) {
      actual = held
          ? const GameTutorialGesture.longPress()
          : const GameTutorialGesture.tap();
      if (!held && targets.contains(start)) {
        controller.callbacks.onTargetTapped?.call(step);
      }
    } else if (delta.distance >= 40 && expected?.type == 'swipe') {
      final direction = delta.dx.abs() > delta.dy.abs()
          ? (delta.dx > 0
                ? GameTutorialDirection.right
                : GameTutorialDirection.left)
          : (delta.dy > 0
                ? GameTutorialDirection.down
                : GameTutorialDirection.up);
      actual = GameTutorialGesture.swipe(direction: direction);
    } else if (delta.distance > kTouchSlop) {
      actual = GameTutorialGesture.drag(from: start, to: end);
    }
    if (actual == null || controller.revision != revision) return;
    onDebugEvent?.call('Observed ${actual.type}');
    controller.callbacks.onGestureDetected?.call(actual);
    if (controller.revision != revision ||
        step.interaction != GameTutorialInteraction.waitForGesture ||
        expected == null ||
        actual.type != expected.type ||
        actual.direction != expected.direction) {
      return;
    }
    if (actual.type == 'drag') {
      final paths = targets.paths;
      final validStart = expected.from != null
          ? (expected.from! - start).distance <= 24
          : paths.isNotEmpty && paths.first.contains(start);
      final validEnd = expected.to != null
          ? (expected.to! - end).distance <= 24
          : paths.length > 1 && paths.last.contains(end);
      if (!validStart || !validEnd) return;
    }
    controller.completeCurrentStep();
  }
}
