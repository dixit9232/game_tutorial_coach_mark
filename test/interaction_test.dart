import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_tutorial_coach_mark/game_tutorial_coach_mark.dart';

const a = Offset(100, 120), b = Offset(300, 120);
GameTutorialTarget circle(Offset p) =>
    GameTutorialTarget.fromCircle(center: p, radius: 40);
GameTutorialController tutorial({
  GameTutorialTarget? target,
  GameTutorialInputPolicy? policy,
  GameTutorialGesture? gesture,
  GameTutorialCallbacks callbacks = const GameTutorialCallbacks(),
  GameTutorialInteraction mode = GameTutorialInteraction.guided,
  bool motion = false,
}) => GameTutorialController(
  config: GameTutorialConfig(reduceMotion: !motion),
  callbacks: callbacks,
  steps: [
    GameTutorialStep(
      id: 'main',
      title: 'Quest',
      description: 'Play',
      target: target ?? circle(a),
      inputPolicy: policy,
      allowedRegion: circle(b),
      gesture: gesture,
      interaction: mode,
    ),
  ],
);
Future<void> mount(
  WidgetTester t,
  GameTutorialController c, {
  VoidCallback? tap,
  GestureDragUpdateCallback? drag,
  Widget? child,
}) async {
  await c.start();
  await t.pumpWidget(
    WidgetsApp(
      color: const Color(0xff112233),
      builder: (_, _) => GameTutorialHost(
        controller: c,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: tap,
          onPanUpdate: drag,
          child: child,
        ),
      ),
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets(
    'circle corners and outside blocked, exactly one real tap, game owns completion',
    (t) async {
      int taps = 0, observed = 0;
      final c = tutorial(
        callbacks: GameTutorialCallbacks(onTargetTapped: (_) => observed++),
      );
      await mount(t, c, tap: () => taps++);
      expect(find.text('Finish'), findsNothing);
      for (final p in [a, a + const Offset(35, 35), b]) {
        await t.tapAt(p);
      }
      expect(taps, 1);
      expect(observed, 1);
      expect(c.isActive, isTrue);
      c.completeCurrentStep();
      await t.pump();
      await t.tapAt(b);
      expect(taps, 2);
    },
  );
  for (final policy in [
    GameTutorialInputPolicy.controlsOnly,
    GameTutorialInputPolicy.blockAll,
    GameTutorialInputPolicy.allowExplicitRegions,
  ]) {
    testWidgets('policy $policy', (t) async {
      int taps = 0;
      final c = tutorial(policy: policy);
      await mount(t, c, tap: () => taps++);
      await t.tapAt(a);
      expect(taps, 0);
      await t.tapAt(b);
      expect(
        taps,
        policy == GameTutorialInputPolicy.allowExplicitRegions ? 1 : 0,
      );
      await t.tap(find.text('Skip'));
      await t.pump();
      expect(c.isActive, isFalse);
    });
  }
  testWidgets('pan leaves hole, invalid drop stays, valid drop finishes', (
    t,
  ) async {
    int moves = 0;
    final c = tutorial(
      target: GameTutorialTarget.multiple([circle(a), circle(b)]),
      gesture: const GameTutorialGesture.drag(),
      mode: GameTutorialInteraction.waitForGesture,
    );
    await mount(t, c, drag: (_) => moves++);
    await t.dragFrom(a, const Offset(90, 0));
    expect(moves, greaterThan(0));
    expect(c.isFinished, isFalse);
    await t.dragFrom(a, b - a);
    expect(c.isFinished, isTrue);
  });
  testWidgets('follow, pause, resume, missing and dispose', (t) async {
    Offset? center = a;
    int missing = 0, taps = 0;
    final c = tutorial(
      motion: true,
      target: GameTutorialTarget.dynamic(
        () =>
            center == null ? null : Rect.fromCircle(center: center, radius: 24),
      ),
      gesture: const GameTutorialGesture.tap(),
      callbacks: GameTutorialCallbacks(onTargetMissing: (_) => missing++),
    );
    await mount(t, c, tap: () => taps++);
    expect(find.byType(GameTutorialGesturePointer), findsOneWidget);
    center = b;
    await t.pump(const Duration(milliseconds: 40));
    await t.pump();
    await t.tapAt(a);
    await t.tapAt(b);
    expect(taps, 1);
    center = null;
    await t.pump(const Duration(milliseconds: 40));
    await t.pump();
    expect(missing, 1);
    c.pause();
    await t.pumpAndSettle();
    expect(t.binding.transientCallbackCount, 0);
    c.resume();
    await t.pump();
    await t.pumpWidget(const SizedBox());
    c.dispose();
    await t.pump();
    expect(t.binding.transientCallbackCount, 0);
  });
  testWidgets('real keyed shape and manual controls, responsive scroll area', (
    t,
  ) async {
    final key = GlobalKey();
    final c = tutorial(
      target: GameTutorialTarget.fromKey(
        key,
        shape: (s) => Path()..addOval(Offset.zero & s),
      ),
      gesture: const GameTutorialGesture.tap(),
      mode: GameTutorialInteraction.demonstration,
    );
    int taps = 0;
    await mount(
      t,
      c,
      tap: () => taps++,
      child: Center(child: SizedBox.square(key: key, dimension: 90)),
    );
    expect(find.byType(GameTutorialGesturePointer), findsNothing);
    expect(find.text('1 / 1'), findsOneWidget);
    await t.tapAt(const Offset(400, 300));
    await t.tapAt(const Offset(361, 261));
    expect(taps, 1);
    addTearDown(() => t.binding.setSurfaceSize(null));
    for (final size in [const Size(320, 640), const Size(640, 320)]) {
      await t.binding.setSurfaceSize(size);
      await t.pumpAndSettle();
      expect(
        (Offset.zero & size).contains(t.getCenter(find.text('Quest'))),
        isTrue,
      );
      expect(
        t.getRect(find.text('Quest')).overlaps(t.getRect(find.byKey(key))),
        isFalse,
      );
    }
    await t.tap(find.text('Finish'));
    await t.pump();
    expect(c.isFinished, isTrue);
  });
  test(
    'conditional navigation, branches, validation and instance isolation',
    () {
      const step = GameTutorialStep(id: 's', title: '', description: '');
      expect(() => GameTutorialController(steps: []), throwsArgumentError);
      expect(
        () => GameTutorialController(steps: [step, step]),
        throwsArgumentError,
      );
      final c = GameTutorialController(
        steps: [
          step,
          GameTutorialStep(
            id: 'off',
            title: '',
            description: '',
            enabledWhen: () => false,
          ),
          GameTutorialStep(
            id: 'end',
            title: '',
            description: '',
            nextStepId: () => 's',
          ),
        ],
      );
      final other = tutorial();
      c.start();
      c.next();
      expect(c.currentIndex, 2);
      c.next();
      expect(c.currentIndex, 0);
      c.previous();
      expect(c.currentIndex, 2);
      expect(other.isActive, isFalse);
    },
  );
}
