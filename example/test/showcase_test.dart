import 'package:example/basic.dart' as basic;
import 'package:example/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_tutorial_coach_mark/game_tutorial_coach_mark.dart';

import 'quests.dart';

void main() {
  testWidgets('the README coin game accepts a real tap', (t) async {
    basic.main();
    await layout(t);
    await t.tapAt(t.getCenter(find.byType(GameTutorialHost)));
    await layout(t);
    expect(find.text('Coin collected'), findsOneWidget);
  });
  testWidgets('phone layout, custom controls and still mode', (t) async {
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.binding.setSurfaceSize(const Size(320, 640));
    await t.pumpWidget(const GameTutorialExample());
    await layout(t);
    for (final label in ['Neon kit', 'Reduce motion']) {
      await t.tap(find.byTooltip('Customize'));
      await layout(t);
      await t.tapAt(t.getCenter(find.text(label)));
      await layout(t);
      await layout(t);
    }
    expect(t.widget<Quest>(find.byType(Quest)).custom, isTrue);
    expect(t.widget<Quest>(find.byType(Quest)).still, isTrue);
    expect(find.byType(GameTutorialGesturePointer), findsNothing);
    expect(find.text('Select a bottle'), findsOneWidget);
    await t.binding.setSurfaceSize(const Size(640, 320));
    await layout(t);
    await t.tap(find.text('Skip'));
    await layout(t);
    expect(find.text('Select a bottle'), findsNothing);
  });
}
