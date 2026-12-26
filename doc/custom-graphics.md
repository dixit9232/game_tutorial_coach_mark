# Use your own tutorial graphics

Use version 0.2.0 or newer. Declare your assets in the game’s pubspec.yaml and run `flutter pub get`.

```yaml
dependencies:
  game_tutorial_coach_mark: ^0.3.0

flutter:
  assets:
    - assets/tutorial/
```

Put your own image in `assets/tutorial/wand.png` in the game. The package never reads a hardcoded game asset path. Import `package:flutter/widgets.dart` and `package:game_tutorial_coach_mark/game_tutorial_coach_mark.dart`.

```dart
final art = GameTutorialGraphics(
  pointerBuilder: (_, animation) => Image.asset('assets/tutorial/wand.png'),
  pointerAnchor: Alignment.topLeft,
  showGestureEffects: false,
  spotlightBuilder: (_, spot, standard) => Stack(
    fit: StackFit.expand,
    children: [
      standard,
      for (final bounds in spot.bounds)
        Positioned.fromRect(
          rect: bounds.inflate(6),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffffd46b), width: 2),
            ),
          ),
        ),
    ],
  ),
);

GameTutorialController guideFor(GlobalKey target) => GameTutorialController(
  config: GameTutorialConfig(graphics: art),
  steps: [
    GameTutorialStep(
      id: 'cast',
      title: 'Cast a spell',
      description: 'Tap the rune to cast.',
      target: GameTutorialTarget.fromKey(target),
      gesture: const GameTutorialGesture.tap(),
      interaction: GameTutorialInteraction.guided,
      graphics: GameTutorialGraphics(
        progressBuilder: (_, number, total, label, child) =>
            Text('Spell $number of $total'),
      ),
    ),
  ],
);
```

Keep the controller in your State. Pass it to GameTutorialHost, call start, then call completeCurrentStep when the game accepts the spell. Dispose it with the State. For an upright sprite, set `pointerRotation: 0` on GameTutorialTheme. The anchor identifies which pixel of the square sprite box contacts the target. Use center for a crosshair and topLeft for a wand pointing up and left.

## Pick the smallest override

| Option | Behavior |
| --- | --- |
| GameTutorialTheme.pointer | Supply an Image, Icon, CustomPaint or any other widget. |
| pointerBuilder | Use the built-in motion with your sprite. The timeline is a listenable animation. Use AnimatedBuilder or RotationTransition to animate the sprite itself. |
| showGestureEffects | Hide the ripple, trail or hold ring independently of the pointer. |
| GameTutorialGesture.custom | Replace the entire gesture, including motion and timing visuals. This bypasses the built-in pointer. |
| spotlightBuilder | Include the default child to decorate the mask or omit it to paint the whole layer. Bounds and copied paths are host-local. They can be empty during target loss. Use the pulse animation for synchronized effects. |
| tooltipBuilder | Wrap the complete card or return a new widget. A step's customTooltipBuilder has priority. tooltipMaxWidth belongs to GameTutorialTheme. |
| progressBuilder | Receive one-based number, total, translated label and default indicator. |
| buttonBuilder | Choose by GameTutorialButton role, including close. Wire the supplied action to a keyboard-accessible button. Return the default child for roles you want to keep. |
| completionBuilder | Replace or decorate the full-host success panel. The builder enables completion even without completionTitle. Invoke the supplied close action to restore input. |

Step graphics override only supplied fields. A step theme still replaces the entire host theme. The final active step determines completion graphics. The spotlight and pointer are decorative layers. Their widgets cannot intercept gameplay taps, and mutating a copied path cannot change the input filter. Put interactive widgets inside the tooltip or completion screen. Custom controls are responsible for semantics, focus, text scaling and contrast. Check spot.reducedMotion before starting your own animations. The package hides gesture demonstrations under reduced motion.

Images, vectors, sprite sheets and third-party animation widgets can all be composed here. Add any specialized renderer to your game. The core depends only on Flutter. Use assets you own or have permission to redistribute.

## Working example

Run `flutter run` from `example`, open **Customize → Crystal kit**, and select the first bottle. The moving crystal uses an app PNG. The spotlight frame uses a CustomPainter and the progress indicator uses gems. The last move changes only its sprite. A successful pour shows a custom reward panel. See [crystal_kit.dart](../example/lib/crystal_kit.dart) and [its screenshot](images/crystal-kit.png).
