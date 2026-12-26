import 'package:example/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_tutorial_coach_mark/game_tutorial_coach_mark.dart';

import 'quests.dart';

void main() {
  final host = find.byType(GameTutorialHost);
  final hand = find.byType(GameTutorialGesturePointer);
  Future<void> start(WidgetTester t, Size size) async {
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.binding.setSurfaceSize(size);
    await t.pumpWidget(const GameTutorialExample());
    await layout(t);
  }

  testWidgets('debug panel avoids both rings and the tooltip after resize', (
    t,
  ) async {
    await start(t, const Size(390, 844));
    await t.tap(find.byKey(const ValueKey('game2')));
    await layout(t);
    await t.tap(find.byTooltip('Enable debug overlay'));
    await layout(t);
    final controller = t.widget<GameTutorialHost>(host).controller;
    for (final size in const [
      Size(640, 320),
      Size(844, 390),
      Size(320, 640),
      Size(1024, 768),
    ]) {
      await t.binding.setSurfaceSize(size);
      await layout(t);
      final panel = t.getRect(
        find
            .ancestor(
              of: find.text('TUTORIAL DEBUG'),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final tooltip = t.getRect(
        find
            .ancestor(
              of: find.text('Claim the throne'),
              matching: find.byType(SingleChildScrollView),
            )
            .first,
      );
      final pointer = t.widget<GameTutorialGesturePointer>(hand);
      final from = pointer.targetBounds.shift(t.getTopLeft(host));
      final to = from.shift(pointer.destination! - pointer.targetBounds.center);
      expect(
        panel.overlaps(from.expandToInclude(to)),
        isFalse,
        reason: '$size',
      );
      expect(panel.overlaps(tooltip), isFalse, reason: '$size');
      expect(panel.contains(t.getCenter(find.textContaining('#2 x='))), isTrue);
      expect(t.widget<GameTutorialHost>(host).controller, same(controller));
    }
    final pointer = t.widget<GameTutorialGesturePointer>(hand);
    await t.dragFrom(
      t.getTopLeft(host) + pointer.targetBounds.center,
      pointer.destination! - pointer.targetBounds.center,
    );
    await layout(t);
    expect(find.text('Solved! Play again'), findsOneWidget);
  });

  testWidgets(
    'Gem Match uses the painted tile, excluding gaps and rounded corners',
    (t) async {
      await start(t, const Size(390, 844));
      await t.tap(find.byKey(const ValueKey('game1')));
      await layout(t);
      final tiles = find.byWidgetPredicate(
        (w) => w is Container && w.key is GlobalKey,
      );
      Rect tile(int index) => t.getRect(
        find
            .descendant(
              of: tiles.at(index),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final center = tile(4), top = tile(1);
      final pointer = t.widget<GameTutorialGesturePointer>(hand);
      expect(pointer.targetBounds.width, closeTo(center.width, .01));
      for (final point in [
        center.centerLeft - const Offset(2, 0),
        center.topLeft + const Offset(1, 1),
      ]) {
        await t.tapAt(point);
        await layout(t);
        expect(find.text('Find the crystal'), findsOneWidget);
      }
      await t.tapAt(center.center);
      await layout(t);
      for (final point in [
        top.centerLeft - const Offset(2, 0),
        top.topLeft + const Offset(1, 1),
        top.center,
      ]) {
        await t.dragFrom(center.center, point - center.center);
        await layout(t);
        expect(
          find.text('Solved! Play again'),
          point == top.center ? findsOneWidget : findsNothing,
        );
      }
    },
  );

  for (final debug in [false, true]) {
    testWidgets('each quest has labeled accessible moves, debug=$debug', (
      t,
    ) async {
      await start(t, const Size(390, 844));
      if (debug) {
        await t.tap(find.byTooltip('Enable debug overlay'));
        await layout(t);
      }
      const moves = [
        ['Select the first bottle', 'Pour into the second bottle'],
        ['Select the center crystal', 'Swap with the crystal above'],
        ['Move the crown into the ring'],
        ['Catch the golden star'],
      ];
      for (var game = 0; game < moves.length; game++) {
        await t.tap(find.byKey(ValueKey('game$game')));
        await layout(t);
        for (final label in moves[game]) {
          await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
          t.semantics.tap(find.semantics.byLabel(label));
          await layout(t);
        }
        expect(find.text('Solved! Play again'), findsOneWidget);
      }
    });
  }
}
