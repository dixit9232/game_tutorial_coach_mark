import 'package:example/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_tutorial_coach_mark/game_tutorial_coach_mark.dart';

Future<void> layout(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(milliseconds: 60));
  await t.pump(const Duration(milliseconds: 350));
}

void quests() {
  testWidgets('solve all four quests with real taps and drags', (t) async {
    await t.pumpWidget(const GameTutorialExample());
    final hand = find.byType(GameTutorialGesturePointer);
    GameTutorialGesturePointer pointer() => t.widget(hand);
    Offset origin() => t.getTopLeft(find.byType(GameTutorialHost));
    Offset source() => origin() + pointer().targetBounds.center;
    for (int i = 0; i < 4; i++) {
      await t.tap(find.byKey(ValueKey('game$i')));
      await layout(t);
      if (i < 2) {
        await t.tapAt(source());
        await layout(t);
      }
      if (i < 3) {
        final from = source(), to = origin() + pointer().destination!;
        await t.dragFrom(from, const Offset(0, 80));
        await layout(t);
        expect(find.text('Solved! Play again'), findsNothing);
        await t.dragFrom(from, to - from);
      } else {
        await t.tapAt(source());
      }
      await layout(t);
      expect(
        find.text('Solved! Play again'),
        findsOneWidget,
        reason: 'game $i',
      );
    }
  });
}
