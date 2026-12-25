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

  testWidgets(
    'Crystal kit shows app artwork, accepts the real move and dismisses its reward',
    (t) async {
      await t.pumpWidget(const GameTutorialExample());
      await layout(t);
      await t.tap(find.byTooltip('Customize'));
      await layout(t);
      await t.tapAt(t.getCenter(find.text('Crystal kit')));
      await layout(t);
      await layout(t);
      final hand = find.byType(GameTutorialGesturePointer);
      String asset() =>
          (t
                      .widget<Image>(
                        find.descendant(of: hand, matching: find.byType(Image)),
                      )
                      .image
                  as AssetImage)
              .assetName;
      expect(asset(), 'assets/star-swirl.png');
      final origin = t.getTopLeft(find.byType(GameTutorialHost));
      await t.tapAt(
        origin + t.widget<GameTutorialGesturePointer>(hand).targetBounds.center,
      );
      await layout(t);
      expect(asset(), 'assets/crystal-shine.png');
      final pointer = t.widget<GameTutorialGesturePointer>(hand);
      final start = pointer.targetBounds.center;
      await t.dragFrom(origin + start, pointer.destination! - start);
      await layout(t);
      expect(find.text('Crystal earned!'), findsOneWidget);
      await t.tap(find.text('Collect'));
      await layout(t);
      expect(find.text('Crystal earned!'), findsNothing);
      expect(find.text('Solved! Play again'), findsOneWidget);
    },
  );

  testWidgets('debug toggle preserves current quest and real input', (t) async {
    await t.pumpWidget(const GameTutorialExample());
    await layout(t);
    final host = find.byType(GameTutorialHost);
    final controller = t.widget<GameTutorialHost>(host).controller;
    final hand = find.byType(GameTutorialGesturePointer);
    Offset origin() => t.getTopLeft(host);
    GameTutorialGesturePointer pointer() => t.widget(hand);
    await t.tap(find.byTooltip('Enable debug overlay'));
    await layout(t);
    expect(t.widget<GameTutorialHost>(host).debugMode, isTrue);
    expect(t.widget<GameTutorialHost>(host).controller, same(controller));
    expect(controller.currentStep.id, 'select');
    await t.tapAt(origin() + pointer().targetBounds.center);
    await layout(t);
    expect(controller.currentStep.id, 'move');
    await t.tap(find.byTooltip('Disable debug overlay'));
    await layout(t);
    expect(t.widget<GameTutorialHost>(host).debugMode, isFalse);
    expect(t.widget<GameTutorialHost>(host).controller, same(controller));
    expect(controller.currentStep.id, 'move');
    await t.tap(find.byTooltip('Enable debug overlay'));
    await layout(t);
    final from = pointer().targetBounds.center;
    final to = pointer().destination!;
    await t.dragFrom(origin() + from, to - from);
    await layout(t);
    expect(find.text('Solved! Play again'), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('game3')));
    await layout(t);
    expect(t.widget<GameTutorialHost>(host).debugMode, isTrue);
    final first = pointer().targetBounds.center;
    await t.pump(const Duration(milliseconds: 600));
    await t.pump();
    expect(pointer().targetBounds.center, isNot(first));
  });
}
