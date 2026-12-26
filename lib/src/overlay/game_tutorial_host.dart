import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../controller/game_tutorial_controller.dart';
import '../models/game_tutorial_graphics.dart';
import '../models/game_tutorial_config.dart';
import '../models/tutorial_debug_options.dart';
import '../theme/game_tutorial_theme.dart';
import '../targets/target_geometry.dart';
import '../animations/hand_pointer.dart';
import '../animations/gesture_motion.dart';
import 'spotlight_painter.dart';
import 'observation.dart';
import 'tooltip.dart';
import 'tutorial_debug_overlay.dart';

/// Place in a bounded area. The child stays mounted across step changes.
class GameTutorialHost extends StatelessWidget {
  const GameTutorialHost({
    super.key,
    required this.controller,
    required this.child,
    this.theme = GameTutorialTheme.classic,
    this.debugMode = false,
    this.debugOptions = const TutorialDebugOptions(),
  });
  final GameTutorialController controller;
  final Widget child;
  final GameTutorialTheme theme;

  /// Display developer diagnostics without affecting the tutorial's input.
  ///
  /// Off by default. Diagnostics are hidden when the tutorial is not active.
  final bool debugMode;

  /// Select individual debug visualizations and their appearance.
  final TutorialDebugOptions debugOptions;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    child: child,
    builder: (context, game) {
      final active = controller.isActive && !controller.isPaused;
      final done = controller.showsCompletion;
      final policy =
          controller.currentStep.inputPolicy ?? controller.config.inputPolicy;
      final modal =
          done ||
          active &&
              (policy == GameTutorialInputPolicy.blockAll ||
                  policy == GameTutorialInputPolicy.controlsOnly);
      return Stack(
        fit: StackFit.expand,
        children: [
          ExcludeFocus(
            excluding: modal,
            child: ExcludeSemantics(excluding: modal, child: game!),
          ),
          if (active)
            _Overlay(
              key: ValueKey((controller, controller.revision)),
              controller: controller,
              theme: controller.currentStep.theme ?? theme,
              debugMode: debugMode,
              debugOptions: debugOptions,
            ),
          if (done)
            CompletionPanel(
              key: ValueKey((controller, controller.revision)),
              controller: controller,
              theme: theme,
            ),
        ],
      );
    },
  );
}

class _Overlay extends StatefulWidget {
  const _Overlay({
    super.key,
    required this.controller,
    required this.theme,
    required this.debugMode,
    required this.debugOptions,
  });
  final GameTutorialController controller;
  final GameTutorialTheme theme;
  final bool debugMode;
  final TutorialDebugOptions debugOptions;
  @override
  State<_Overlay> createState() => _OverlayState();
}

class _OverlayState extends State<_Overlay> with TickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );
  late final _enter = AnimationController(vsync: this);
  late final _observer = GestureObservation(c);
  GameTutorialController get c => widget.controller;
  late final step = c.currentStep;
  late final revision = c.revision;
  late final config = c.config;
  late final _tracker = createTicker((elapsed) {
    if (elapsed - _last >= config.dynamicTargetUpdateDuration) {
      _last = elapsed;
      if (_ready) _resolve();
    }
  });
  Duration _last = Duration.zero;
  bool _scheduled = false, _missing = false, _ready = false, _reduced = false;
  var _geometry = ResolvedTargetGeometry(), _allowed = ResolvedTargetGeometry();
  ValueNotifier<String?>? _debugLastEvent;
  @override
  void initState() {
    super.initState();
    if (step.followTarget ||
        (step.target?.isDynamic ?? false) ||
        (step.allowedRegion?.isDynamic ?? false)) {
      _tracker.start();
    }
    _schedule();
  }

  @override
  void didUpdateWidget(_Overlay old) {
    super.didUpdateWidget(old);
    if (!widget.debugMode || !widget.debugOptions.showStepInfo) {
      _debugLastEvent?.value = null;
    }
    _schedule();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = config.reduceMotion || MediaQuery.disableAnimationsOf(context);
    if (!_reduced &&
        (step.animateSpotlight ?? config.enableSpotlightAnimation)) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
    _enter.duration = step.transitionDuration ?? config.transitionDuration;
    if (_reduced) {
      _enter.value = 1;
    } else if (!_enter.isAnimating) {
      _enter.forward();
    }
    _schedule();
  }

  void _schedule() {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      _resolve();
    });
  }

  void _resolve() {
    if (!mounted || revision != c.revision) return;
    final size = context.size!;
    final resolve = GameTutorialTargetResolver.resolve;
    final shape = resolve(step.target, context, size);
    final policy = step.inputPolicy ?? config.inputPolicy;
    final allowed = switch (policy) {
      GameTutorialInputPolicy.allowTargets => shape,
      GameTutorialInputPolicy.allowExplicitRegions => resolve(
        step.allowedRegion,
        context,
        size,
      ),
      _ => ResolvedTargetGeometry(),
    };
    final missing =
        (step.target != null && shape.isEmpty) ||
        (policy == GameTutorialInputPolicy.allowExplicitRegions &&
            allowed.isEmpty);
    setState(() {
      if (missing != _missing) _debugLastEvent?.value = null;
      _ready = true;
      _geometry = shape;
      _allowed = allowed;
    });
    if (missing && !_missing) c.callbacks.onTargetMissing?.call(step);
    _missing = missing;
  }

  void _observeDebugEvent(String event) {
    if (mounted && c.revision == revision) {
      _debugLastEvent?.value = event;
    }
  }

  @override
  void dispose() {
    _debugLastEvent?.dispose();
    _tracker.dispose();
    _pulse.dispose();
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final rects = _geometry.rects;
    final gesture = step.gesture;
    final padding = MediaQuery.paddingOf(context);
    Widget transition(Widget child) =>
        _reduced ? child : FadeTransition(opacity: _enter, child: child);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        if (_size != size) {
          _size = size;
          _schedule();
        }
        final graphics = c.graphics;
        final showsPointer =
            !_reduced &&
            gesture != null &&
            (step.showPointer ?? config.enableHandPointer) &&
            (rects.isNotEmpty || step.target == null);
        final pointerTarget = rects.isEmpty ? Offset.zero & size : rects.first;
        final destination = rects.length > 1 ? rects.last.center : null;
        final standard = Stack(
          fit: StackFit.expand,
          children: [
            if (config.backgroundBlur > 0)
              IgnorePointer(
                child: ClipPath(
                  clipper: OutsideClip(_geometry),
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(
                      sigmaX: config.backgroundBlur,
                      sigmaY: config.backgroundBlur,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),

            CustomPaint(
              painter: GameTutorialSpotlightPainter(
                _geometry,
                config,
                theme,
                _pulse,
              ),
            ),
          ],
        );
        final custom = graphics.spotlightBuilder;
        final art = !_ready
            ? const SizedBox.shrink()
            : custom == null
            ? standard
            : custom(
                context,
                GameTutorialSpotlight(
                  size: size,
                  paths: _geometry.paths,
                  pulse: _pulse.view,
                  reducedMotion: _reduced,
                ),
                standard,
              );
        final options = widget.debugOptions;
        final debugPanel =
            widget.debugMode &&
            (options.showStepInfo || options.showCoordinates);
        final motion =
            widget.debugMode && options.showGesturePath && showsPointer
            ? resolveDebugGestureMotion(gesture, pointerTarget, destination)
            : null;
        var debugBounds = _geometry.bounds;
        if (debugPanel && options.showTouchArea && !_allowed.isEmpty) {
          debugBounds = debugBounds.isEmpty
              ? _allowed.bounds
              : debugBounds.expandToInclude(_allowed.bounds);
        }
        if (debugPanel && motion != null) {
          final path = Rect.fromPoints(motion.start, motion.end).inflate(6);
          debugBounds = debugBounds.isEmpty
              ? path
              : debugBounds.expandToInclude(path);
        }
        final panel = TutorialTooltip(
          controller: c,
          theme: theme,
          reduced: _reduced,
        );
        return Stack(
          fit: StackFit.expand,
          children: [
            ExcludeFocus(
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: transition(RepaintBoundary(child: art)),
                ),
              ),
            ),
            Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (e) => _observer.down(e, _allowed),
              onPointerMove: _observer.move,
              onPointerCancel: _observer.cancel,
              onPointerUp: (e) => _observer.up(
                e,
                _geometry,
                _allowed,
                onDebugEvent:
                    widget.debugMode && widget.debugOptions.showStepInfo
                    ? _observeDebugEvent
                    : null,
              ),
              child: CustomPaint(painter: InputMask(_allowed)),
            ),
            if (showsPointer)
              ExcludeFocus(
                child: ExcludeSemantics(
                  child: IgnorePointer(
                    child: RepaintBoundary(
                      child: GameTutorialGesturePointer(
                        gesture: gesture,
                        graphics: graphics,
                        targetBounds: pointerTarget,
                        destination: destination,
                        theme: theme,
                        onPress: c.callbacks.onDemonstrationPress,
                      ),
                    ),
                  ),
                ),
              ),
            if (widget.debugMode)
              TutorialDebugOverlay(
                key: const ValueKey('gameTutorialDebugOverlay'),
                options: options,
                geometry: _geometry,
                allowed: _allowed,
                ready: _ready,
                motion: motion,
              ),
            CustomMultiChildLayout(
              delegate: TooltipLayout(
                _geometry.bounds,
                padding,
                step,
                theme.tooltipMaxWidth,
                panelAlignment: options.panelAlignment,
                debugBounds: debugBounds,
              ),
              children: [
                if (debugPanel)
                  LayoutId(
                    id: TutorialSlot.diagnostics,
                    child: ValueListenableBuilder<String?>(
                      valueListenable: _debugLastEvent ??=
                          ValueNotifier<String?>(null),
                      builder: (context, event, _) => TutorialDebugPanel(
                        key: const ValueKey('gameTutorialDebugPanel'),
                        controller: c,
                        options: options,
                        geometry: _geometry,
                        allowed: _allowed,
                        ready: _ready,
                        missing: _missing,
                        lastEvent:
                            event ??
                            (!_ready
                                ? 'Waiting for layout'
                                : _missing
                                ? 'Target unavailable'
                                : 'Geometry resolved'),
                      ),
                    ),
                  ),
                if (_ready)
                  LayoutId(
                    id: TutorialSlot.tooltip,
                    child: SingleChildScrollView(
                      child: _reduced
                          ? panel
                          : config.transitionBuilder?.call(
                                  context,
                                  _enter,
                                  panel,
                                ) ??
                                transition(panel),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  Size? _size;
}
