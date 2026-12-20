import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_tutorial_coach_mark/game_tutorial_coach_mark.dart';

import 'interaction_test.dart' show a, b, circle, mount;

void main() {
  testWidgets(
    'replacement artwork cannot absorb taps or change the hit geometry',
    (t) async {
      int taps = 0, artTaps = 0;
      final c = GameTutorialController(
        config: GameTutorialConfig(
          reduceMotion: true,
          graphics: GameTutorialGraphics(
            spotlightBuilder: (_, state, _) {
              expect(state.reducedMotion, isTrue);
              expect(state.bounds.single.center, a);
              state.paths.single.reset();
              return GestureDetector(
                onTap: () => artTaps++,
                behavior: HitTestBehavior.opaque,
                child: const ColoredBox(color: Color(0x33123456)),
              );
            },
          ),
        ),
        steps: [
          GameTutorialStep(
            id: 'paint',
            title: 'Art',
            description: 'Try',
            target: circle(a),
            gesture: const GameTutorialGesture.tap(),
          ),
        ],
      );
      await mount(t, c, tap: () => taps++);
      await t.tapAt(a);
      await t.tapAt(b);
      expect(artTaps, 0);
      expect(taps, 1);
      expect(find.byType(GameTutorialGesturePointer), findsNothing);
    },
  );
  testWidgets(
    'step sprite replaces global sprite and inherits other graphics',
    (t) async {
      final c = GameTutorialController(
        config: GameTutorialConfig(
          graphics: GameTutorialGraphics(
            pointerBuilder: (_, _) => const Text('Global'),
            progressBuilder: (_, n, count, _, _) => Text('Level $n of $count'),
            tooltipBuilder: (_, child) =>
                KeyedSubtree(key: const ValueKey('wrapper'), child: child),
            buttonBuilder: (_, role, _, run, _) =>
                GestureDetector(onTap: run, child: Text('Custom ${role.name}')),
            completionBuilder: (_, dismiss, _) => Center(
              child: GestureDetector(
                onTap: dismiss,
                child: const Text('Collect'),
              ),
            ),
          ),
        ),
        steps: [
          GameTutorialStep(
            id: 'one',
            title: 'Intro',
            description: 'A',
            target: circle(a),
            gesture: const GameTutorialGesture.tap(),
          ),
          GameTutorialStep(
            id: 'two',
            title: 'Move',
            description: 'B',
            target: circle(b),
            gesture: const GameTutorialGesture.tap(),
            graphics: GameTutorialGraphics(
              pointerBuilder: (_, _) => const Text('Local'),
              showGestureEffects: false,
              pointerAnchor: Alignment.topLeft,
            ),
          ),
        ],
      );
      int taps = 0;
      await mount(t, c, tap: () => taps++);
      expect(find.text('Global'), findsOneWidget);
      await t.tap(find.text('Custom next'));
      await t.pump();
      await t.pump();
      await t.pump(const Duration(milliseconds: 350));
      expect(find.text('Global'), findsNothing);
      expect(find.text('Local'), findsOneWidget);
      expect(find.text('Level 2 of 2'), findsOneWidget);
      expect(find.byKey(const ValueKey('wrapper')), findsOneWidget);
      expect(t.getTopLeft(find.text('Local')).dx, closeTo(b.dx, .1));
      await t.tap(find.text('Custom finish'));
      await t.pumpAndSettle();
      expect(c.showsCompletion, isTrue);
      await t.tapAt(a);
      expect(taps, 0);
      await t.tap(find.text('Collect'));
      await t.pumpAndSettle();
      await t.tapAt(a);
      expect(taps, 1);
    },
  );
  testWidgets(
    'replacement skip preserves confirmation and default close can be styled',
    (t) async {
      int checks = 0;
      final c = GameTutorialController(
        config: GameTutorialConfig(
          completionTitle: 'Complete',
          reduceMotion: true,
          confirmSkip: () async {
            checks++;
            return false;
          },
          graphics: GameTutorialGraphics(
            buttonBuilder: (_, role, label, action, child) =>
                role == GameTutorialButton.finish
                ? child
                : GestureDetector(onTap: action, child: Text('Art $label')),
          ),
        ),
        steps: const [
          GameTutorialStep(id: '1', title: 'Win', description: 'Try'),
        ],
      );
      await mount(t, c);
      await t.tap(find.text('Art Skip'));
      await t.pumpAndSettle();
      expect(checks, 1);
      expect(c.isActive, isTrue);
      await t.tap(find.text('Finish'));
      await t.pumpAndSettle();
      await t.tap(find.text('Art Close'));
      await t.pumpAndSettle();
      expect(c.showsCompletion, isFalse);
    },
  );
}
