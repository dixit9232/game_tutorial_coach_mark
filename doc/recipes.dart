import 'package:flutter/widgets.dart';
import 'package:game_tutorial_coach_mark/game_tutorial_coach_mark.dart';

/// Widget shape in the keyed widget's own coordinate system.
GameTutorialTarget coin(GlobalKey key) => GameTutorialTarget.fromKey(
  key,
  shape: (s) => Path()..addOval(Offset.zero & s),
);

/// Global logical pixels. Refresh the source coordinates on resize.
final tile = GameTutorialTarget.fromRoundedRect(
  rect: const Rect.fromLTWH(16, 80, 64, 64),
  borderRadius: BorderRadius.circular(10),
);

/// Reuse this function inside CustomPainter.paint and the spotlight builder.
Path triangle(Size size) => Path()
  ..addPolygon([
    size.topCenter(Offset.zero),
    size.bottomLeft(Offset.zero),
    size.bottomRight(Offset.zero),
  ], true);
final flag = GameTutorialTarget.fromCustomPath(triangle);

GameTutorialStep swap(GlobalKey start, GlobalKey end) => GameTutorialStep(
  id: 'swap',
  title: 'Swap',
  description: 'Slide the first coin onto the second.',
  target: GameTutorialTarget.multiple([coin(start), coin(end)]),
  gesture: const GameTutorialGesture.drag(),
  interaction: GameTutorialInteraction.guided,
);

const gestures = [
  GameTutorialGesture.tap(repeat: false),
  GameTutorialGesture.drag(from: Offset(60, 150), to: Offset(200, 150)),
  GameTutorialGesture.swipe(direction: GameTutorialDirection.right),
  GameTutorialGesture.longPress(),
];

GameTutorialStep waitForTap(GameTutorialTarget target) => GameTutorialStep(
  id: 'tap',
  title: 'Pick a tile',
  description: 'Tap inside the border.',
  target: target,
  gesture: gestures.first,
  interaction: GameTutorialInteraction.waitForGesture,
);

GameTutorialStep replacement(GameTutorialController Function() owner) =>
    GameTutorialStep(
      id: 'intro',
      title: 'Ready',
      description: 'Begin the first round.',
      customTooltipBuilder: (context, state) => GestureDetector(
        onTap: () => owner().next(),
        child: Text('Start round ${state.stepIndex + 1}'),
      ),
    );

const custom = GameTutorialTheme(
  borderColor: Color(0xff32ffbe),
  pointer: Text(
    '★',
    textAlign: TextAlign.center,
    style: TextStyle(fontSize: 36, color: Color(0xffffdd44)),
  ),
  pointerRotation: 0,
  pointerSize: 48,
);

Future<void> firstLaunch(
  GameTutorialStorage store,
  String id,
  GameTutorialController controller,
) async {
  if (!await store.isCompleted(id)) await controller.start();
}

/// The caller projects the four component corners through its active camera.
/// Coordinates returned by project are game-widget logical pixels.
GameTutorialTarget engineTarget(
  GlobalKey gameView,
  List<Offset> Function() project,
) => GameTutorialTarget.dynamic(() {
  final box = gameView.currentContext?.findRenderObject();
  if (box is! RenderBox || !box.attached || !box.hasSize) return null;
  final points = project();
  if (points.length < 3) return null;
  return (Path()
        ..addPolygon(points.map((p) => box.localToGlobal(p)).toList(), true))
      .getBounds();
});

/// Optional developer-only visualization without changing tutorial state.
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
