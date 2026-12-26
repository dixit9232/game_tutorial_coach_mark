import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_tutorial_coach_mark/game_tutorial_coach_mark.dart';
import 'package:game_tutorial_coach_mark/src/overlay/tutorial_debug_overlay.dart';

import 'interaction_test.dart' show a, b, circle, tutorial;

const _overlay = ValueKey('gameTutorialDebugOverlay');
const _geometry = ValueKey('gameTutorialDebugGeometry');
const _panel = ValueKey('gameTutorialDebugPanel');

Widget _app(
  GameTutorialController c, {
  bool debugMode = true,
  TutorialDebugOptions options = const TutorialDebugOptions(),
  VoidCallback? tap,
  GestureDragUpdateCallback? drag,
  Widget? child,
  EdgeInsets padding = EdgeInsets.zero,
}) => WidgetsApp(
  color: const Color(0xff112233),
  builder: (_, _) => Padding(
    padding: padding,
    child: GameTutorialHost(
      controller: c,
      debugMode: debugMode,
      debugOptions: options,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: tap,
        onPanUpdate: drag,
        child: child,
      ),
    ),
  ),
);

Future<void> _frames(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(milliseconds: 300));
}

Future<void> _mount(
  WidgetTester t,
  GameTutorialController c, {
  bool debugMode = true,
  TutorialDebugOptions options = const TutorialDebugOptions(),
  VoidCallback? tap,
  GestureDragUpdateCallback? drag,
  Widget? child,
  EdgeInsets padding = EdgeInsets.zero,
}) async {
  await c.start();
  await t.pumpWidget(
    _app(
      c,
      debugMode: debugMode,
      options: options,
      tap: tap,
      drag: drag,
      child: child,
      padding: padding,
    ),
  );
  await _frames(t);
}

TutorialDebugPainter _painter(WidgetTester t) =>
    t.widget<CustomPaint>(find.byKey(_geometry)).painter!
        as TutorialDebugPainter;

void main() {
  test('debug mode defaults off; debug options independent and immutable', () {
    final c = tutorial();
    addTearDown(c.dispose);
    final host = GameTutorialHost(controller: c, child: const SizedBox());
    expect(host.debugMode, isFalse);
    const defaults = TutorialDebugOptions();
    expect(defaults.showTargetBounds, isTrue);
    expect(defaults.showTouchArea, isTrue);
    expect(defaults.showGesturePath, isTrue);
    expect(defaults.showStepInfo, isTrue);
    expect(defaults.showCoordinates, isTrue);
    const isolated = TutorialDebugOptions(
      showTargetBounds: false,
      showTouchArea: false,
      showGesturePath: false,
      showStepInfo: false,
      showCoordinates: true,
      panelAlignment: Alignment.bottomRight,
      strokeWidth: 3,
      targetBoundsColor: Color(0xff007700),
    );
    expect(isolated.showTargetBounds, isFalse);
    expect(isolated.showTouchArea, isFalse);
    expect(isolated.showGesturePath, isFalse);
    expect(isolated.showStepInfo, isFalse);
    expect(isolated.showCoordinates, isTrue);
    expect(isolated.panelAlignment, Alignment.bottomRight);
    expect(isolated.strokeWidth, 3);
    expect(isolated.targetBoundsColor, const Color(0xff007700));
    expect(defaults.showTargetBounds, isTrue);
  });

  testWidgets(
    'observed events update only diagnostics and preserve game input',
    (t) async {
      var tooltipBuilds = 0, taps = 0;
      final c = GameTutorialController(
        config: const GameTutorialConfig(reduceMotion: true),
        steps: [
          GameTutorialStep(
            id: 'play',
            title: 'Play',
            description: '',
            interaction: GameTutorialInteraction.guided,
            target: circle(a),
            customTooltipBuilder: (_, _) {
              tooltipBuilds++;
              return const Text('Keep playing');
            },
          ),
        ],
      );
      addTearDown(c.dispose);
      await _mount(t, c, tap: () => taps++);
      final initial = tooltipBuilds;
      for (var i = 0; i < 30; i++) {
        await t.tapAt(a);
        expect(taps, i + 1);
        await t.pump();
        expect(find.text('Last event: Observed tap'), findsOneWidget);
      }
      await t.dragFrom(a, const Offset(70, 0));
      await t.pump();
      expect(find.text('Last event: Observed drag'), findsOneWidget);
      expect(tooltipBuilds, initial);
    },
  );

  testWidgets('live debug toggle and options do not restart controller', (
    t,
  ) async {
    final c = tutorial(gesture: const GameTutorialGesture.tap());
    addTearDown(c.dispose);
    await _mount(t, c, debugMode: false);
    final revision = c.revision;
    expect(find.byKey(_overlay), findsNothing);
    expect(find.byKey(_geometry), findsNothing);
    expect(find.byKey(_panel), findsNothing);
    await t.pumpWidget(_app(c));
    await _frames(t);
    expect(find.byKey(_overlay), findsOneWidget);
    expect(find.byKey(_geometry), findsOneWidget);
    expect(find.byKey(_panel), findsOneWidget);
    expect(find.textContaining('Step: main'), findsOneWidget);
    expect(find.textContaining('Status: active'), findsOneWidget);
    expect(find.textContaining('Interaction: guided'), findsOneWidget);
    expect(find.textContaining('Host-local'), findsOneWidget);
    expect(c.revision, revision);
    await t.pumpWidget(
      _app(
        c,
        options: const TutorialDebugOptions(
          showTargetBounds: false,
          showTouchArea: false,
          showGesturePath: false,
          showStepInfo: false,
        ),
      ),
    );
    await _frames(t);
    expect(find.textContaining('Step: main'), findsNothing);
    expect(find.textContaining('Host-local'), findsOneWidget);
    expect(c.revision, revision);
    await t.pumpWidget(
      _app(
        c,
        options: const TutorialDebugOptions(
          showTargetBounds: false,
          showTouchArea: false,
          showGesturePath: false,
          showStepInfo: true,
          showCoordinates: false,
        ),
      ),
    );
    await _frames(t);
    expect(find.textContaining('Step: main'), findsOneWidget);
    expect(find.textContaining('Host-local'), findsNothing);
    await t.pumpWidget(_app(c, debugMode: false));
    await _frames(t);
    expect(find.byKey(_overlay), findsNothing);
    expect(c.currentStep.id, 'main');
    expect(c.revision, revision);
    expect(c.isActive, isTrue);
  });

  testWidgets(
    'debug paths reflect custom and multiple geometry and input mask',
    (t) async {
      final c = tutorial(
        target: GameTutorialTarget.multiple([
          GameTutorialTarget.fromCustomPath(
            (_) => Path()
              ..moveTo(20, 20)
              ..lineTo(80, 20)
              ..lineTo(20, 80)
              ..close(),
          ),
          circle(b),
        ]),
        gesture: const GameTutorialGesture.drag(),
      );
      addTearDown(c.dispose);
      int taps = 0;
      await _mount(t, c, padding: const EdgeInsets.all(50), tap: () => taps++);
      final painter = _painter(t);
      expect(painter.geometry.paths.length, 2);
      expect(painter.geometry.rects.first, const Rect.fromLTWH(20, 20, 60, 60));
      expect(painter.geometry.contains(const Offset(30, 30)), isTrue);
      // Inside the triangle's bounding box but outside its actual path.
      expect(painter.geometry.contains(const Offset(70, 70)), isFalse);
      expect(painter.allowed.contains(const Offset(30, 30)), isTrue);
      expect(painter.allowed.contains(const Offset(70, 70)), isFalse);
      // Global circle coordinates are translated to host-local logical pixels.
      expect(painter.geometry.rects.last.center, b - const Offset(50, 50));
      expect(find.textContaining('Targets: 2 resolved'), findsOneWidget);
      expect(
        find.textContaining('#1 x=20.0 y=20.0 w=60.0 h=60.0'),
        findsOneWidget,
      );
      expect(
        find.textContaining('#2 x=210.0 y=30.0 w=80.0 h=80.0'),
        findsOneWidget,
      );
      await t.tapAt(const Offset(80, 80));
      await t.tapAt(const Offset(120, 120));
      expect(taps, 1);
      expect(c.isActive, isTrue);
      c.completeCurrentStep();
      await t.pump();
      expect(c.isFinished, isTrue);
      expect(find.byKey(_overlay), findsNothing);
    },
  );

  for (final policy in GameTutorialInputPolicy.values) {
    testWidgets('debug touch mask preserves $policy and manual controls', (
      t,
    ) async {
      final c = tutorial(policy: policy);
      addTearDown(c.dispose);
      int taps = 0;
      await _mount(
        t,
        c,
        tap: () => taps++,
        options: const TutorialDebugOptions(panelAlignment: Alignment.topLeft),
      );
      final painter = _painter(t);
      final allowA = policy == GameTutorialInputPolicy.allowTargets;
      final allowB = policy == GameTutorialInputPolicy.allowExplicitRegions;
      expect(painter.allowed.contains(a), allowA);
      expect(painter.allowed.contains(b), allowB);
      await t.tapAt(a);
      await t.tapAt(b);
      await t.tapAt(const Offset(20, 20));
      expect(taps, allowA || allowB ? 1 : 0);
      expect(c.isActive, isTrue);
      await t.tap(find.text('Skip'));
      await t.pump();
      expect(c.isActive, isFalse);
      expect(find.byKey(_overlay), findsNothing);
    });
  }

  testWidgets(
    'moving targets and unresolved geometry update without stale touch areas',
    (t) async {
      Offset? center = a;
      int missing = 0, taps = 0;
      final c = tutorial(
        target: GameTutorialTarget.dynamic(
          () => center == null
              ? null
              : Rect.fromCircle(center: center, radius: 24),
        ),
        callbacks: GameTutorialCallbacks(onTargetMissing: (_) => missing++),
      );
      addTearDown(c.dispose);
      await _mount(t, c, tap: () => taps++);
      expect(_painter(t).geometry.bounds.center, a);
      center = b;
      await t.pump(const Duration(milliseconds: 40));
      await t.pump();
      expect(_painter(t).geometry.bounds.center, b);
      expect(_painter(t).allowed.contains(a), isFalse);
      expect(_painter(t).allowed.contains(b), isTrue);
      await t.tapAt(a);
      await t.tapAt(b);
      expect(taps, 1);
      center = null;
      await t.pump(const Duration(milliseconds: 40));
      await t.pump();
      expect(_painter(t).geometry.isEmpty, isTrue);
      expect(_painter(t).allowed.isEmpty, isTrue);
      expect(find.textContaining('Coordinates: unavailable'), findsOneWidget);
      expect(find.textContaining('Last event:'), findsOneWidget);
      expect(missing, 1);
      await t.tapAt(b);
      expect(taps, 1);
      expect(find.byKey(_panel), findsOneWidget);
      expect(t.takeException(), isNull);
      c.pause();
      await t.pumpAndSettle();
      expect(find.byKey(_overlay), findsNothing);
      expect(t.binding.transientCallbackCount, 0);
      c.resume();
      await _frames(t);
      expect(find.byKey(_overlay), findsOneWidget);
      center = a;
      await _frames(t);
      expect(_painter(t).geometry.bounds.center, a);
      await t.pumpWidget(const SizedBox());
      await t.pump();
      expect(t.binding.transientCallbackCount, 0);
    },
  );

  testWidgets(
    'keyed target coordinates and panel follow resize on small host',
    (t) async {
      addTearDown(() => t.binding.setSurfaceSize(null));
      final key = GlobalKey();
      final c = tutorial(target: GameTutorialTarget.fromKey(key));
      addTearDown(c.dispose);
      await _mount(
        t,
        c,
        padding: const EdgeInsets.all(16),
        child: Center(child: SizedBox.square(key: key, dimension: 80)),
        options: const TutorialDebugOptions(
          panelAlignment: Alignment.bottomRight,
        ),
      );
      for (final size in [
        const Size(320, 640),
        const Size(640, 320),
        const Size(220, 280),
      ]) {
        await t.binding.setSurfaceSize(size);
        await _frames(t);
        final bounds = _painter(t).geometry.bounds;
        expect(bounds.size, const Size(80, 80));
        expect(bounds.center, size.center(Offset.zero) - const Offset(16, 16));
        expect(
          (Offset.zero & size).contains(
            t.getCenter(find.text('TUTORIAL DEBUG')),
          ),
          isTrue,
        );
        expect(t.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'waitForGesture drag accepts only valid destination when debug active',
    (t) async {
      int moves = 0;
      final c = tutorial(
        target: GameTutorialTarget.multiple([circle(a), circle(b)]),
        gesture: const GameTutorialGesture.drag(),
        mode: GameTutorialInteraction.waitForGesture,
        motion: true,
      );
      addTearDown(c.dispose);
      await _mount(t, c, drag: (_) => moves++);
      expect(find.byKey(_geometry), findsOneWidget);
      await t.dragFrom(a, const Offset(90, 0));
      expect(moves, greaterThan(0));
      expect(c.isFinished, isFalse);
      await t.dragFrom(a, b - a);
      expect(c.isFinished, isTrue);
      await t.pump();
      expect(find.byKey(_overlay), findsNothing);
    },
  );

  testWidgets('each geometry visualization may run by itself', (t) async {
    final c = tutorial(
      gesture: const GameTutorialGesture.swipe(
        direction: GameTutorialDirection.right,
      ),
      motion: true,
    );
    addTearDown(c.dispose);
    await _mount(t, c);
    for (final options in [
      const TutorialDebugOptions(
        showTouchArea: false,
        showGesturePath: false,
        showStepInfo: false,
        showCoordinates: false,
      ),
      const TutorialDebugOptions(
        showTargetBounds: false,
        showGesturePath: false,
        showStepInfo: false,
        showCoordinates: false,
      ),
      const TutorialDebugOptions(
        showTargetBounds: false,
        showTouchArea: false,
        showStepInfo: false,
        showCoordinates: false,
      ),
    ]) {
      await t.pumpWidget(_app(c, options: options));
      await _frames(t);
      final painter = _painter(t);
      expect(painter.options.showTargetBounds, options.showTargetBounds);
      expect(painter.options.showTouchArea, options.showTouchArea);
      expect(painter.options.showGesturePath, options.showGesturePath);
      expect(find.byKey(_panel), findsNothing);
      expect(c.currentStep.id, 'main');
      expect(t.takeException(), isNull);
    }
    expect(_painter(t).motion?.start, a);
    expect(_painter(t).motion?.end, a + const Offset(90, 0));
  });

  testWidgets(
    'gesture diagnostics use pointer endpoints and omit absent paths',
    (t) async {
      final drag = tutorial(
        target: GameTutorialTarget.multiple([circle(a), circle(b)]),
        motion: true,
        gesture: const GameTutorialGesture.drag(),
      );
      addTearDown(drag.dispose);
      await _mount(t, drag);
      expect(_painter(t).motion?.start, a);
      expect(_painter(t).motion?.end, b);
      await t.pumpWidget(const SizedBox());
      final explicit = tutorial(
        motion: true,
        gesture: const GameTutorialGesture.drag(
          from: Offset(42, 64),
          to: Offset(333, 222),
        ),
      );
      addTearDown(explicit.dispose);
      await _mount(t, explicit);
      expect(_painter(t).motion?.start, const Offset(42, 64));
      expect(_painter(t).motion?.end, const Offset(333, 222));
      await t.pumpWidget(const SizedBox());
      final tap = tutorial(
        motion: true,
        gesture: const GameTutorialGesture.tap(),
      );
      addTearDown(tap.dispose);
      await _mount(t, tap);
      expect(_painter(t).motion, isNull);
      await t.pumpWidget(const SizedBox());
      final reduced = tutorial(
        gesture: const GameTutorialGesture.drag(
          from: Offset(42, 64),
          to: Offset(333, 222),
        ),
      );
      addTearDown(reduced.dispose);
      await _mount(t, reduced);
      expect(_painter(t).motion, isNull);
    },
  );

  testWidgets(
    'debug follows branches and restart, without forcing progression',
    (t) async {
      final c = GameTutorialController(
        config: const GameTutorialConfig(reduceMotion: true),
        steps: [
          GameTutorialStep(
            id: 'start',
            title: 'First',
            description: 'First move',
            nextStepId: () => 'end',
          ),
          const GameTutorialStep(
            id: 'unused',
            title: 'Unused',
            description: '',
          ),
          const GameTutorialStep(id: 'end', title: 'End', description: ''),
        ],
      );
      addTearDown(c.dispose);
      await _mount(t, c);
      expect(find.textContaining('Step: start'), findsOneWidget);
      c.next();
      await _frames(t);
      expect(c.currentIndex, 2);
      expect(find.textContaining('Step: end'), findsOneWidget);
      expect(find.textContaining('Index: 2 / 3'), findsOneWidget);
      c.previous();
      await _frames(t);
      expect(find.textContaining('Step: start'), findsOneWidget);
      c.finish();
      await t.pump();
      expect(find.byKey(_overlay), findsNothing);
      c.restart();
      await _frames(t);
      expect(find.textContaining('Step: start'), findsOneWidget);
      expect(c.currentIndex, 0);
    },
  );
}
