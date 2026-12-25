import 'package:flutter/widgets.dart';

import '../models/game_tutorial_gesture.dart';

/// Exact host-local endpoints shared by the pointer and its debug route.
typedef GestureMotion = ({Offset start, Offset end});

GestureMotion resolveGestureMotion(
  GameTutorialGesture gesture,
  Rect targetBounds,
  Offset? destination,
) {
  final start = gesture.from ?? targetBounds.center;
  final end = gesture.type == 'swipe'
      ? start +
            switch (gesture.direction!) {
              GameTutorialDirection.right => const Offset(90, 0),
              GameTutorialDirection.left => const Offset(-90, 0),
              GameTutorialDirection.up => const Offset(0, -90),
              GameTutorialDirection.down => const Offset(0, 90),
            }
      : gesture.type == 'drag'
      ? gesture.to ?? destination ?? start
      : start;
  return (start: start, end: end);
}

/// Custom animations and gestures without displacement have no known route.
GestureMotion? resolveDebugGestureMotion(
  GameTutorialGesture gesture,
  Rect targetBounds,
  Offset? destination,
) {
  if (gesture.builder != null ||
      (gesture.type != 'drag' && gesture.type != 'swipe')) {
    return null;
  }
  final motion = resolveGestureMotion(gesture, targetBounds, destination);
  if (!motion.start.isFinite ||
      !motion.end.isFinite ||
      !(motion.end - motion.start).distance.isFinite ||
      motion.start == motion.end) {
    return null;
  }
  return motion;
}
