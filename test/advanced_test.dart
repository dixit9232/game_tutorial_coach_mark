import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_tutorial_coach_mark/game_tutorial_coach_mark.dart';

import 'interaction_test.dart' show a, b, circle, mount, tutorial;

void main() {
  testWidgets('wait for release, distinguish tap and hold', (t) async {
    final c = tutorial(
      mode: GameTutorialInteraction.waitForGesture,
      gesture: const GameTutorialGesture.longPress(),
      motion: true,
    );
    await mount(t, c);
    await t.tapAt(a);
    expect(c.isActive, isTrue);
    final pointer = await t.startGesture(a);
    await t.pump(const Duration(milliseconds: 650));
    expect(c.isActive, isTrue);
    await pointer.up(timeStamp: const Duration(milliseconds: 650));
    expect(c.isFinished, isTrue);
  });
  testWidgets('swipes must match direction and distance', (t) async {
    final c = tutorial(
      mode: GameTutorialInteraction.waitForGesture,
      gesture: const GameTutorialGesture.swipe(
        direction: GameTutorialDirection.right,
      ),
      motion: true,
    );
    await mount(t, c);
    await t.dragFrom(a, const Offset(0, 90));
    expect(c.isActive, isTrue);
    await t.dragFrom(a, const Offset(28, 0));
    expect(c.isActive, isTrue);
    await t.dragFrom(a, const Offset(90, 0));
    expect(c.isFinished, isTrue);
  });
  testWidgets('manual keyboard completion, localization and dismissal', (
    t,
  ) async {
    final c = GameTutorialController(
      config: GameTutorialConfig(
        reduceMotion: true,
        completionTitle: 'Won',
        labels: GameTutorialLabels(finish: 'Done', close: 'Dismiss'),
        confirmSkip: () async => false,
      ),
      steps: const [
        GameTutorialStep(
          id: '1',
          title: 'Quest',
          description: 'Try',
          theme: GameTutorialTheme.dark,
        ),
      ],
    );
    int taps = 0;
    await mount(t, c, tap: () => taps++);
    await t.tap(find.text('Skip'));
    await t.pumpAndSettle();
    expect(c.isActive, isTrue);
    expect(
      t.widget<Text>(find.text('Quest')).style!.color,
      GameTutorialTheme.dark.tooltipTextColor,
    );
    final action = Focus.of(t.element(find.text('Done')));
    // Browsers can focus Skip on click. Traverse to the forward action.
    if (!action.hasPrimaryFocus) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
    }
    expect(action.hasPrimaryFocus, isTrue);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(find.text('Won'), findsOneWidget);
    await t.tapAt(a);
    expect(taps, 0);
    await t.tap(find.text('Dismiss'));
    await t.pumpAndSettle();
    await t.tapAt(a);
    expect(taps, 1);
  });
  testWidgets('overlapping holes and rounded corner hit tests in offset host', (
    t,
  ) async {
    final c = tutorial(
      motion: true,
      gesture: const GameTutorialGesture.tap(),
      target: GameTutorialTarget.multiple([
        circle(a),
        GameTutorialTarget.fromRoundedRect(
          rect: const Rect.fromLTWH(100, 80, 120, 80),
          borderRadius: BorderRadius.circular(30),
        ),
      ]),
    );
    int count = 0;
    await c.start();
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xff000000),
        builder: (_, _) => Padding(
          padding: const EdgeInsets.all(50),
          child: GameTutorialHost(
            controller: c,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => count++,
            ),
          ),
        ),
      ),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    await t.tapAt(a + const Offset(12, 0));
    await t.tapAt(const Offset(218, 82));
    expect(count, 1);
    final layer = t.widget<GameTutorialGesturePointer>(
      find.byType(GameTutorialGesturePointer),
    );
    expect(layer.targetBounds.center, const Offset(50, 70));
  });
  testWidgets('removed key fails closed, refresh restores input', (t) async {
    final key = GlobalKey();
    int missing = 0;
    final c = tutorial(
      target: GameTutorialTarget.fromKey(key),
      callbacks: GameTutorialCallbacks(onTargetMissing: (_) => missing++),
    );
    final visible = ValueNotifier(true);
    await mount(
      t,
      c,
      child: ValueListenableBuilder(
        valueListenable: visible,
        builder: (_, show, _) => show ? SizedBox(key: key) : const SizedBox(),
      ),
    );
    visible.value = false;
    c.refreshTargets();
    await t.pumpAndSettle();
    expect(missing, 1);
    visible.value = true;
    c.refreshTargets();
    await t.pumpAndSettle();
    visible.value = false;
    c.refreshTargets();
    await t.pumpAndSettle();
    expect(missing, 2);
  });
  testWidgets('custom demonstration and audio lifecycle', (t) async {
    int sounds = 0;
    final c = tutorial(
      motion: true,
      gesture: GameTutorialGesture.custom(
        repeat: false,
        builder: (_, animation) => Text('frame ${animation.value.toInt()}'),
      ),
      callbacks: GameTutorialCallbacks(onDemonstrationPress: () => sounds++),
    );
    await mount(t, c);
    await t.pump(const Duration(seconds: 2));
    expect(find.text('frame 1'), findsOneWidget);
    expect(sounds, 1);
    c.skip();
    await t.pumpAndSettle();
    expect(t.binding.transientCallbackCount, 0);
  });
  testWidgets('tap waits for game condition', (t) async {
    bool accepted = false;
    final c = GameTutorialController(
      steps: [
        GameTutorialStep(
          id: 'tap',
          title: 'Tap',
          description: 'Try',
          interaction: GameTutorialInteraction.waitForGesture,
          expectedGesture: const GameTutorialGesture.tap(),
          target: circle(b),
          canComplete: () => accepted,
        ),
      ],
    );
    await mount(t, c);
    await t.tapAt(b);
    expect(c.isActive, isTrue);
    accepted = true;
    await t.tapAt(b);
    expect(c.isFinished, isTrue);
  });
}
