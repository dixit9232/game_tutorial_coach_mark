import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:game_tutorial_coach_mark/game_tutorial_coach_mark.dart';

void main() {
  test('controller navigates, completes, skips, and restarts', () {
    final controller = GameTutorialController(
      steps: const [
        GameTutorialStep(id: 'one', title: 'One', description: 'First'),
        GameTutorialStep(id: 'two', title: 'Two', description: 'Second'),
      ],
    );

    controller.start();
    expect(controller.isActive, isTrue);
    expect(controller.currentIndex, 0);
    controller.next();
    expect(controller.currentIndex, 1);
    controller.previous();
    expect(controller.currentIndex, 0);
    controller.skip();
    expect(controller.isActive, isFalse);
    controller.restart();
    expect(controller.currentIndex, 0);
    controller.completeCurrentStep();
    controller.completeCurrentStep();
    expect(controller.isFinished, isTrue);
  });

  test('goToStep validates step ids', () {
    final controller = GameTutorialController(
      steps: const [
        GameTutorialStep(id: 'known', title: 'Known', description: 'Step'),
      ],
    );
    controller.goToStep('known');
    expect(controller.currentIndex, 0);
    expect(() => controller.goToStep('missing'), throwsArgumentError);
  });

  test('in-memory progress storage', () async {
    final storage = InMemoryGameTutorialStorage();
    expect(await storage.isCompleted('water-sort'), isFalse);
    await storage.markCompleted('water-sort');
    expect(await storage.isCompleted('water-sort'), isTrue);
    await storage.reset('water-sort');
    expect(await storage.isCompleted('water-sort'), isFalse);
  });

  test('target factories create supported geometry types', () {
    final key = GlobalKey();
    expect(GameTutorialTarget.fromKey(key).key, key);
    expect(
      GameTutorialTarget.fromRect(const Rect.fromLTWH(10, 20, 30, 40)).rect,
      const Rect.fromLTWH(10, 20, 30, 40),
    );
    expect(
      GameTutorialTarget.multiple([
        GameTutorialTarget.fromCircle(center: const Offset(10, 10), radius: 5),
      ]).isMultiple,
      isTrue,
    );
  });
}
