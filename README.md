# game_tutorial_coach_mark

[![pub.dev version](https://img.shields.io/pub/v/game_tutorial_coach_mark?logo=dart&label=pub.dev&color=0175C2)](https://pub.dev/packages/game_tutorial_coach_mark)
[![Flutter checks](https://github.com/dixit9232/game_tutorial_coach_mark/actions/workflows/flutter.yml/badge.svg?branch=main)](https://github.com/dixit9232/game_tutorial_coach_mark/actions/workflows/flutter.yml)
[![MIT license](https://img.shields.io/badge/license-MIT-279469)](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/LICENSE)

**Teach players their first move on the real Flutter game board.** Trace a bottle’s outline, demonstrate a tile swap, or follow a moving sprite. Players interact with the game through the spotlight, and your game decides when a move counts.

[API reference](https://pub.dev/documentation/game_tutorial_coach_mark/latest/) · [Integration guide](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/doc/guide.md) · [Examples](https://github.com/dixit9232/game_tutorial_coach_mark/tree/main/example) · [Support](#support-the-project)

| Water Sort | Gem Match | Crown Drop | Star Catch |
| :---: | :---: | :---: | :---: |
| ![Bottle-shaped spotlight with a tap gesture](https://raw.githubusercontent.com/dixit9232/game_tutorial_coach_mark/main/doc/images/quest0.png) | ![Two highlighted tiles with a swap demonstration](https://raw.githubusercontent.com/dixit9232/game_tutorial_coach_mark/main/doc/images/quest1.png) | ![A crown and its circular drop zone](https://raw.githubusercontent.com/dixit9232/game_tutorial_coach_mark/main/doc/images/quest2.png) | ![A moving star with a matching outline](https://raw.githubusercontent.com/dixit9232/game_tutorial_coach_mark/main/doc/images/quest3.png) |

## Install

Requires **Flutter 3.50+** and **Dart 3.14+**. The core library depends only on the Flutter SDK.

```sh
flutter pub add game_tutorial_coach_mark
```

Supports Android, iOS, web, Windows, macOS and Linux. See the [platform test report](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/doc/report.md) for device, simulator and CI coverage.

## Quick start

This example highlights a coin and demonstrates a tap. The coin’s own handler collects it, then tells the tutorial to finish. Paste the following into `lib/main.dart` after installing the package.

```dart
import 'package:flutter/widgets.dart';
import 'package:game_tutorial_coach_mark/game_tutorial_coach_mark.dart';

void main() => runApp(
  WidgetsApp(
    color: const Color(0xff121731),
    builder: (_, _) => const CoinQuest(),
  ),
);

class CoinQuest extends StatefulWidget {
  const CoinQuest({super.key});

  @override
  State<CoinQuest> createState() => _CoinQuestState();
}

class _CoinQuestState extends State<CoinQuest> {
  final coin = GlobalKey();
  bool collected = false;

  late final guide = GameTutorialController(
    steps: [
      GameTutorialStep(
        id: 'collect',
        title: 'Collect a coin',
        description: 'Tap the gold coin.',
        target: GameTutorialTarget.fromKey(
          coin,
          shape: (size) => Path()..addOval(Offset.zero & size),
        ),
        gesture: const GameTutorialGesture.tap(),
        interaction: GameTutorialInteraction.guided,
      ),
    ],
  );

  @override
  void initState() {
    super.initState();
    guide.start();
  }

  @override
  void dispose() {
    guide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GameTutorialHost(
    controller: guide,
    child: ColoredBox(
      color: const Color(0xff121731),
      child: Center(
        child: collected
            ? const Text('Coin collected', style: TextStyle(color: Color(0xffffffff)))
            : Semantics(
                button: true,
                label: 'Collect coin',
                child: GestureDetector(
                  onTap: () {
                    setState(() => collected = true);
                    guide.completeCurrentStep();
                  },
                  child: Container(
                    key: coin,
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xffffcc44),
                    ),
                  ),
                ),
              ),
      ),
    ),
  );
}
```

Already have a board? Wrap it in `GameTutorialHost`, attach a key to the game object, and call `completeCurrentStep()` only after your game accepts the move. Keep the controller in your screen’s State and dispose it with the screen.

## Choose how players advance

| `GameTutorialInteraction` | What advances the step | Example |
| --- | --- | --- |
| `demonstration` | The player presses Next or Finish | Preview a power-up |
| `waitForGesture` | An allowed gesture matches the expected action | Practice a left swipe |
| `guided` | Your game confirms a valid move | Pour into a matching bottle |
| `developer` | Your code advances the controller | Wait for a round to end |

The controller also supports pause, resume, backtracking, restart, skip confirmation, conditional steps and branching by ID. For stateful puzzles, use `guided`. A drag can end in the correct place while still breaking a game rule.

## Highlight multiple objects

Pass a source and destination in order. With no explicit endpoints, the drag animation travels from the first target to the last.

```dart
final swap = GameTutorialStep(
  id: 'swap',
  title: 'Make a match',
  description: 'Slide the first tile onto the second.',
  target: GameTutorialTarget.multiple([
    GameTutorialTarget.fromCircle(center: const Offset(64, 120), radius: 28),
    GameTutorialTarget.fromRect(const Rect.fromLTWH(180, 90, 60, 60)),
  ]),
  gesture: const GameTutorialGesture.drag(),
  interaction: GameTutorialInteraction.guided,
);
```

| Target | Coordinate space |
| --- | --- |
| `fromKey` | The keyed widget’s local shape, transformed into the host |
| `fromRect`, `fromRoundedRect`, `fromCircle` | Global logical pixels |
| `fromCustomPath` | Host-local logical pixels |
| `dynamic` | A global rectangle sampled while active, or `null` when missing |

For a `CustomPainter` board, reuse the path that draws the object. For Flame, project the component through the active camera before converting to Flutter coordinates. See the [working recipes](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/doc/recipes.dart).

## Make it look like your game

Start with the classic, dark, neon or minimal theme. Supply your own pointer widget, tooltip, target outline or gesture animation. The built-in demonstrations cover tap, drag, swipe and long press.

To use your own pointer, declare the image in your app’s `pubspec.yaml` and pass this theme to `GameTutorialHost`.

```dart
final theme = GameTutorialTheme(
  pointer: Image.asset('assets/tutorial/hand.png'),
  pointerSize: 72,
  pointerRotation: 0,
  borderColor: const Color(0xff59f7d5),
);
```

Translate controls with `GameTutorialLabels`, provide still instructions with `reducedMotionDescription`, and connect audio through lifecycle callbacks. Implement `GameTutorialStorage` to save completion across launches, or use `InMemoryGameTutorialStorage` for a single session.

**New in 0.2.0** · Use `GameTutorialGraphics` to replace spotlight artwork, pointer sprites, progress, buttons, tooltip cards and the completion screen independently. Set defaults on `GameTutorialConfig` and override individual builders on a `GameTutorialStep`. The original target geometry still controls which touches reach the game.

```dart
final graphics = GameTutorialGraphics(
  pointerBuilder: (_, animation) => RotationTransition(
    turns: animation,
    child: Image.asset('assets/tutorial/crystal.png'),
  ),
  showGestureEffects: false,
);
final config = GameTutorialConfig(graphics: graphics);
```

Declare `assets/tutorial/crystal.png` in your app and pass `config` to your controller. The package archive includes a customization guide in `doc/custom-graphics.md` and a complete example in `example/lib/crystal_kit.dart`.

## Debugging Game Tutorials

The optional debug overlay helps diagnose tutorial geometry and input without
changing tutorial progression. It is off by default. Enable it on the
existing host rather than creating a second controller:

```dart
import 'package:flutter/widgets.dart';
import 'package:game_tutorial_coach_mark/game_tutorial_coach_mark.dart';

Widget debugTutorialBoard(GameTutorialController controller, Widget board) =>
    GameTutorialHost(
      controller: controller,
      debugMode: true,
      debugOptions: const TutorialDebugOptions(
        showTargetBounds: true,
        showTouchArea: true,
        showGesturePath: true,
        showStepInfo: true,
        showCoordinates: true,
        panelAlignment: Alignment.topRight,
      ),
      child: board,
    );
```

Pass your existing controller and playable board to this function (the same
controller lifecycle and input handlers as the quick start above). The recipe
is also available in [doc/recipes.dart](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/doc/recipes.dart), and the four-game
arcade in `example/lib/main.dart` has a bug icon that switches debugging on or
off without restarting the current quest.

| Visualization | How to read it |
| --- | --- |
| Green outline | The actual resolved spotlight path, including custom shapes and multiple targets. |
| Blue allowed area and red blocked area | The underlying game's pointer-down admission mask for the current input policy. Blue allows a pointer down; red blocks it. Existing tutorial controls remain available. |
| Amber gesture route | Start and end markers and travel direction for the visible built-in drag or swipe demonstration. No invented routes for taps, holds or arbitrary custom builders. |
| Step information | Current ID, declared index and total, resolved target count, interaction mode, execution status and the latest diagnostic event. A branching tutorial can jump indices. |
| Coordinates | Axis-aligned bounding boxes of resolved paths in host-local logical pixels, not the shape itself or physical screen pixels. Unresolved geometry is reported explicitly. |

![Crown Drop debug overlay showing allowed regions, actual target geometry, a drag route, and live step coordinates](doc/images/debug-overlay.png)

All five layers can be switched independently. Adjust `targetBoundsColor`,
`touchAreaColor`, `blockedAreaColor`, `gesturePathColor`, `strokeWidth` and
`panelAlignment` on the immutable `TutorialDebugOptions`. Choose a panel
alignment away from important game art when needed.

The touch region does not guarantee that a gesture is accepted by your board,
that a drop is valid, or that a tutorial step completes. Tooltips may consume
their own input. A drag that starts in an allowed region may continue outside
it because Flutter routes the pointer sequence from its original hit test.
With an explicit input region the blue area can intentionally differ from the
green spotlight. The overlay never changes pointer admission.

All values use resolved host-local coordinates, even when the target was
defined in global or widget-local coordinates. For a custom board or Flame
component, apply its camera/viewport and host transformations first.
Check key placement, layout and scroll offsets; call `refreshTargets()` after
static layout changes and use `followTarget` for moving keyed or custom-path
targets. Dynamic rectangles already opt into tracking, so the overlay follows
their existing sample cadence. The package has no separate target-padding
setting: the green outline represents the actual resolved shape, not an
extra padded rectangle.

The debug overlay is noninteractive and appears only during an active,
unpaused tutorial. A deliberate reduced-motion or hidden-pointer setting
suppresses the route demonstration; it does not suppress target or input
diagnostics. Disable with `debugMode: false` (or omit the argument) for normal
gameplay. For a development-only flag, pass `debugMode: kDebugMode` after
importing `package:flutter/foundation.dart`.

See the [debug architecture notes](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/doc/debug-overlay.md) for implementation details.

## Run the examples

From the package root (clone the repository or extract the pub.dev package archive), launch the four playable quests.

```sh
flutter pub get
cd example
flutter pub get
flutter run
```

For the smallest example, run `flutter run -t lib/basic.dart` from the example directory. Open **Customize → Crystal kit** to try the custom artwork.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| Taps miss the object | Place the host around the game’s actual gesture detector. Check the input policy, key placement and coordinate space. |
| A drag stops at the source | Start inside an allowed region. Make sure the board’s gesture handler accepts the drag and validates the drop. |
| A spotlight drifts after scrolling | Call `refreshTargets()` after layout changes. Enable `followTarget` for a moving key or path. |
| A step stays open | Check `canComplete` and the interaction mode. Guided and developer steps wait for the controller. |

## Support the project

[![Buy Me a Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-FFDD00?style=for-the-badge&logo=buymeacoffee&logoColor=black)](https://buymeacoffee.com/dixitpambhf)

You can also support development by sharing the package with another Flutter game developer.

If this package helped you teach a game mechanic, [star the repository](https://github.com/dixit9232/game_tutorial_coach_mark) or [share feedback](https://github.com/dixit9232/game_tutorial_coach_mark/issues). A short recording of a tricky interaction helps reproduce it.

## Contributing

Bug reports, example games and improvements to accessibility are welcome. Include your Flutter version, platform, input method and a minimal reproduction when [opening an issue](https://github.com/dixit9232/game_tutorial_coach_mark/issues/new).

[Contribution guide](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/CONTRIBUTING.md) · [Code of conduct](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/CODE_OF_CONDUCT.md) · [Architecture](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/doc/architecture.md) · [Changelog](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/CHANGELOG.md)

## License and credits

Maintained by [Dixit Pambhar](https://github.com/dixit9232) under the [MIT License](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/LICENSE).

The example uses icons by Lorc from [Game-icons.net](https://game-icons.net/) under [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/). See the [asset credits](https://github.com/dixit9232/game_tutorial_coach_mark/blob/main/example/ASSETS.md) for individual sources and modifications.
