import 'package:flutter/widgets.dart';
import 'package:game_tutorial_coach_mark/game_tutorial_coach_mark.dart';

void main() => runApp(
  WidgetsApp(
    color: const Color(0xff121731),
    builder: (_, _) => const FirstQuest(),
  ),
);

class FirstQuest extends StatefulWidget {
  const FirstQuest({super.key});
  @override
  State<FirstQuest> createState() => _FirstQuestState();
}

class _FirstQuestState extends State<FirstQuest> {
  final coin = GlobalKey();
  bool collected = false;
  late final guide = GameTutorialController(
    steps: [
      GameTutorialStep(
        id: 'coin',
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
            ? const Text(
                'Coin collected',
                style: TextStyle(color: Color(0xffffffff)),
              )
            : Semantics(
                label: 'Collect coin',
                button: true,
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
