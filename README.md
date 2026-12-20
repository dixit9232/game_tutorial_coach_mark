# game_tutorial_coach_mark

[Install on pub.dev](https://pub.dev/packages/game_tutorial_coach_mark) · [Integration guide](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/doc/guide.md) · [Flutter checks](https://github.com/dixit9232/game_tutorial_coach_mark/actions/workflows/flutter.yml)

Teach a move on the real Flutter game board. Outline a bottle, show a drag between tiles, or follow an animated sprite. The game decides whether the move succeeded. The library uses only the Flutter SDK at runtime.

<img src="https://raw.githubusercontent.com/dixit9232/game_tutorial_coach_mark/main/doc/images/quest0.png" width="215" alt="Bottle-shaped tutorial with an animated glove"> <img src="https://raw.githubusercontent.com/dixit9232/game_tutorial_coach_mark/main/doc/images/quest1.png" width="215" alt="Two highlighted tiles for a swap"> <img src="https://raw.githubusercontent.com/dixit9232/game_tutorial_coach_mark/main/doc/images/quest2.png" width="215" alt="Crown and destination ring"> <img src="https://raw.githubusercontent.com/dixit9232/game_tutorial_coach_mark/main/doc/images/quest3.png" width="215" alt="Moving star with a matching path">

The example uses icons by Lorc from Game-icons.net ([`example/ASSETS.md`](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/example/ASSETS.md)) under CC BY 3.0. Its artwork stays outside the library.

## Installation

Use Dart 3.14 and Flutter 3.50 or newer. From your Flutter game directory, run

```sh
flutter pub add game_tutorial_coach_mark
```

To try the example from a source checkout, run `flutter pub get` at the root and then `cd example && flutter run`.

Six example runners target Android, iOS, web, Windows, macOS and Linux. See verification and remaining limitations ([`doc/report.md`](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/doc/report.md)) for the tested environments.

## First tutorial in five minutes

Run `cd example && flutter run -t lib/basic.dart` for the complete coin game ([`example/lib/basic.dart`](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/example/lib/basic.dart)). To integrate the same idea in an existing State, keep the key and controller as fields.

```dart
import 'package:game_tutorial_coach_mark/game_tutorial_coach_mark.dart';
```

```dart
final coin = GlobalKey();
late final guide = GameTutorialController(
  steps: [
    GameTutorialStep(
      id: 'collect',
      title: 'Collect a coin',
      description: 'Tap the gold coin.',
      target: GameTutorialTarget.fromKey(
        coin,
        shape: (s) => Path()..addOval(Offset.zero & s),
      ),
      gesture: const GameTutorialGesture.tap(),
      interaction: GameTutorialInteraction.guided,
    ),
  ],
);
```

Attach `coin` to the coin widget. Wrap your board with `GameTutorialHost(controller: guide, child: board)`. Call `guide.start()` in initState or on demand, `guide.completeCurrentStep()` in the successful pickup handler and `guide.dispose()` in dispose. For a manual walkthrough omit interaction and use the built-in Next and Finish buttons.

## Pick a progression rule

| Mode | What advances the step |
| --- | --- |
| demonstration | Next or Finish |
| waitForGesture | An allowed release matching expectedGesture or the demonstrated gesture |
| guided | The game confirms an action, usually inside a move handler |
| developer | Your own event, timer or explicit navigation |

Guided and developer modes both hide the forward button and wait for the controller. Input policy is independent. Use guided for stateful gameplay. The optional passive observer can recognize a physical gesture before the game judges the result.

## Targets and demonstrations

```dart
final pair = GameTutorialTarget.multiple([
  GameTutorialTarget.fromCircle(center: const Offset(64, 120), radius: 28),
  GameTutorialTarget.fromRect(const Rect.fromLTWH(180, 90, 60, 60)),
]);
final move = GameTutorialStep(
  id: 'move',
  title: 'Make a match',
  description: 'Slide the first tile onto the second.',
  target: pair,
  gesture: const GameTutorialGesture.drag(),
  interaction: GameTutorialInteraction.guided,
);
```

Use global logical pixels for rectangles, circles and dynamic bounds. A custom path receives the host size and uses host coordinates. A keyed shape receives the widget size. A drag with no endpoints follows the first and last targets. For other hints use `GameTutorialGesture.swipe(direction: GameTutorialDirection.left)`, `GameTutorialGesture.longPress()` or a custom builder.

## Customize

Choose `GameTutorialTheme.classic`, `.dark`, `.neon` or `.minimal` on the host, or supply a complete theme per step. Replace the hand with a widget, icon or image using `GameTutorialTheme(pointer: myWidget)`. Set `GameTutorialConfig(reduceMotion: true)` for still instructions. Translate the buttons and progress with GameTutorialLabels. Hook game sounds into onTutorialStarted, onStepStarted, onDemonstrationPress, onStepCompleted and onTutorialFinished.

## When input misses

Check that the host contains the actual game detector, has finite dimensions and uses the right coordinates. A drag must start inside an allowed region. Keep controls clear of it. A static target needs refreshTargets after internal layout changes. Use followTarget on moving paths. For a Flame camera, project each component corner into the game widget and transform it to global coordinates. See the integration recipes ([`doc/guide.md`](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/doc/guide.md)) and the implementation ([`doc/recipes.dart`](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/doc/recipes.dart)).

## More

* Playable arcade and visual checks ([`example/README.md`](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/example/README.md))
* API reference source ([`lib/game_tutorial_coach_mark.dart`](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/lib/game_tutorial_coach_mark.dart)) and architecture ([`doc/architecture.md`](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/doc/architecture.md)). Run `dart doc` to generate `doc/api/index.html`.
* Contributing ([`CONTRIBUTING.md`](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/CONTRIBUTING.md)), conduct ([`CODE_OF_CONDUCT.md`](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/CODE_OF_CONDUCT.md)), changelog ([`CHANGELOG.md`](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/CHANGELOG.md)) and MIT license ([`LICENSE`](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/LICENSE)).
