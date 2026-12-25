import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../animations/gesture_motion.dart';
import '../controller/game_tutorial_controller.dart';
import '../models/tutorial_debug_options.dart';
import '../targets/target_geometry.dart';

/// Internal, passive rendering backed by the same paths as the input mask.
class TutorialDebugOverlay extends StatelessWidget {
  const TutorialDebugOverlay({
    super.key,
    required this.controller,
    required this.options,
    required this.geometry,
    required this.allowed,
    required this.ready,
    required this.missing,
    required this.lastEvent,
    this.motion,
  });

  final GameTutorialController controller;
  final TutorialDebugOptions options;
  final ResolvedTargetGeometry geometry, allowed;
  final bool ready, missing;
  final String lastEvent;
  final GestureMotion? motion;

  @override
  Widget build(BuildContext context) => ExcludeFocus(
    child: ExcludeSemantics(
      child: IgnorePointer(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (ready &&
                (options.showTargetBounds ||
                    options.showTouchArea ||
                    options.showGesturePath))
              RepaintBoundary(
                child: CustomPaint(
                  key: const ValueKey('gameTutorialDebugGeometry'),
                  painter: TutorialDebugPainter(
                    geometry: geometry,
                    allowed: allowed,
                    motion: motion,
                    options: options,
                  ),
                ),
              ),
            if (options.showStepInfo || options.showCoordinates)
              _DebugPanel(
                key: const ValueKey('gameTutorialDebugPanel'),
                controller: controller,
                options: options,
                geometry: geometry,
                allowed: allowed,
                ready: ready,
                missing: missing,
                lastEvent: lastEvent,
              ),
          ],
        ),
      ),
    ),
  );
}

/// Exposes the same geometry objects to the diagnostics painter, not samples.
class TutorialDebugPainter extends CustomPainter {
  TutorialDebugPainter({
    required this.geometry,
    required this.allowed,
    required this.options,
    this.motion,
  });

  final ResolvedTargetGeometry geometry, allowed;
  final TutorialDebugOptions options;
  final GestureMotion? motion;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = options.strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    if (options.showTouchArea) {
      canvas.drawPath(
        allowed.outside(size),
        Paint()
          ..color = options.blockedAreaColor.withValues(
            alpha: options.blockedAreaColor.a * .10,
          ),
      );
      if (!allowed.isEmpty) {
        canvas.drawPath(
          allowed.union,
          Paint()
            ..color = options.touchAreaColor.withValues(
              alpha: options.touchAreaColor.a * .20,
            ),
        );
        canvas.drawPath(allowed.union, pen..color = options.touchAreaColor);
      }
    }
    if (options.showTargetBounds) {
      // Use each original path (including overlaps), not rectangular bounds.
      // When it also defines the allowed region, the slightly wider blue
      // stroke remains visible on either side of the green centerline.
      if (options.showTouchArea && !allowed.isEmpty) {
        canvas.drawPath(
          allowed.union,
          pen
            ..strokeWidth = options.strokeWidth * 2.5
            ..color = options.touchAreaColor,
        );
      }
      pen
        ..strokeWidth = options.strokeWidth
        ..color = options.targetBoundsColor;
      for (final path in geometry.paths) {
        canvas.drawPath(path, pen);
      }
    }
    final route = motion;
    if (options.showGesturePath && route != null) {
      final start = route.start, end = route.end;
      final delta = end - start;
      final length = delta.distance;
      if (start.isFinite && end.isFinite && length.isFinite && length > 0) {
        pen
          ..strokeWidth = options.strokeWidth
          ..color = options.gesturePathColor;
        canvas.drawLine(start, end, pen);
        canvas.drawCircle(start, math.min(5.0, length / 4), pen);
        final unit = delta / length;
        final side = Offset(-unit.dy, unit.dx);
        final back = math.min(12.0, length * .4);
        final wing = math.min(6.0, back * .5);
        final tail = end - unit * back;
        canvas.drawPath(
          Path()
            ..moveTo(tail.dx + side.dx * wing, tail.dy + side.dy * wing)
            ..lineTo(end.dx, end.dy)
            ..lineTo(tail.dx - side.dx * wing, tail.dy - side.dy * wing),
          pen,
        );
        canvas.drawCircle(
          end,
          math.min(3.0, length / 4),
          Paint()..color = options.gesturePathColor,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(TutorialDebugPainter oldDelegate) =>
      oldDelegate.geometry != geometry ||
      oldDelegate.allowed != allowed ||
      oldDelegate.motion != motion ||
      oldDelegate.options != options;
}

class _DebugPanel extends StatelessWidget {
  const _DebugPanel({
    super.key,
    required this.controller,
    required this.options,
    required this.geometry,
    required this.allowed,
    required this.ready,
    required this.missing,
    required this.lastEvent,
  });

  final GameTutorialController controller;
  final TutorialDebugOptions options;
  final ResolvedTargetGeometry geometry, allowed;
  final bool ready, missing;
  final String lastEvent;

  String _coordinate(double value) => value.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final step = c.currentStep;
    final policy = step.inputPolicy ?? c.config.inputPolicy;
    final lines = <String>[
      if (options.showStepInfo) ...[
        'Step: ${step.id}',
        'Index: ${c.currentIndex} / ${c.stepCount} (declared)',
        'Status: active',
        'Targets: ${geometry.paths.length} resolved',
        'Interaction: ${step.interaction.name}',
        'Input: ${policy.name}',
        if ((step.expectedGesture ?? step.gesture) != null)
          'Gesture: ${(step.expectedGesture ?? step.gesture)!.type}',
        'Last event: $lastEvent',
      ],
      if (options.showCoordinates) ...[
        'Host-local logical px (path bounds)',
        if (!ready)
          'Coordinates: pending'
        else if (geometry.isEmpty && step.target == null)
          'Coordinates: no target'
        else if (geometry.isEmpty)
          'Coordinates: unavailable'
        else ...[
          for (var i = 0; i < math.min(6, geometry.rects.length); i++)
            '#${i + 1} x=${_coordinate(geometry.rects[i].left)} '
                'y=${_coordinate(geometry.rects[i].top)} '
                'w=${_coordinate(geometry.rects[i].width)} '
                'h=${_coordinate(geometry.rects[i].height)}',
          if (geometry.rects.length > 6)
            '+${geometry.rects.length - 6} more target bounds',
        ],
      ],
      if (options.showStepInfo && missing) 'Unresolved target or input region',
      if (options.showStepInfo && options.showTouchArea)
        'Allowed regions: ${allowed.paths.length}',
    ];
    return SafeArea(
      minimum: const EdgeInsets.all(6),
      child: Align(
        alignment: options.panelAlignment,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = math.min(312.0, constraints.maxWidth);
            if (width <= 0 || constraints.maxHeight <= 0) {
              return const SizedBox.shrink();
            }
            return FittedBox(
              fit: BoxFit.scaleDown,
              alignment: options.panelAlignment,
              child: SizedBox(
                width: width,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xdc101820),
                    border: Border.all(color: const Color(0x99ffffff)),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: DefaultTextStyle(
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 10,
                        height: 1.25,
                        color: Color(0xffffffff),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('TUTORIAL DEBUG'),
                          if (options.showStepInfo && options.showTouchArea)
                            Wrap(
                              spacing: 8,
                              children: [
                                Text(
                                  'Allowed down',
                                  style: TextStyle(
                                    color: options.touchAreaColor,
                                  ),
                                ),
                                Text(
                                  'Blocked down',
                                  style: TextStyle(
                                    color: options.blockedAreaColor,
                                  ),
                                ),
                              ],
                            ),
                          for (final line in lines)
                            Text(
                              line,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
