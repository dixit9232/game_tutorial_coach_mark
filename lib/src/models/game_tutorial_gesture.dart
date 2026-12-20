import 'package:flutter/widgets.dart';

/// Direction of a demonstrated or expected swipe.
enum GameTutorialDirection { up, down, left, right }

typedef GameTutorialCustomGestureBuilder = Widget Function(
  BuildContext context,
  Animation<double> animation,
);

/// A built-in or custom gesture demonstration.
class GameTutorialGesture {
  const GameTutorialGesture._({
    required this.type,
    this.from,
    this.trail = true,
    this.to,
    this.direction,
    this.duration = const Duration(milliseconds: 1200),
    this.repeat = true,
    this.builder,
  });

  final String type;
  final Offset? from;
  final bool trail;
  final Offset? to;
  final GameTutorialDirection? direction;
  final Duration duration;
  final bool repeat;
  final GameTutorialCustomGestureBuilder? builder;

  const GameTutorialGesture.tap({
    Duration duration = const Duration(milliseconds: 1200),
    bool repeat = true,
  }) : this._(type: 'tap', duration: duration, repeat: repeat);

  /// Use host-local endpoints or omit both to follow the first and last targets.
  const GameTutorialGesture.drag({
    Offset? from,
    Offset? to,
    bool trail = true,
    Duration duration = const Duration(milliseconds: 1400),
    bool repeat = true,
  }) : this._(
         type: 'drag',
         trail: trail,
         from: from,
         to: to,
         duration: duration,
         repeat: repeat,
       );

  const GameTutorialGesture.swipe({
    required GameTutorialDirection direction,
    Duration duration = const Duration(milliseconds: 1400),
    bool repeat = true,
  }) : this._(
         type: 'swipe',
         direction: direction,
         duration: duration,
         repeat: repeat,
       );

  const GameTutorialGesture.longPress({
    Duration duration = const Duration(milliseconds: 1800),
    bool repeat = true,
  }) : this._(type: 'longPress', duration: duration, repeat: repeat);

  /// Receives a bounded animation from zero to one. Only used for presentation.
  const GameTutorialGesture.custom({
    required GameTutorialCustomGestureBuilder builder,
    Duration duration = const Duration(milliseconds: 1200),
    bool repeat = true,
  }) : this._(
         type: 'custom',
         builder: builder,
         duration: duration,
         repeat: repeat,
       );
}
