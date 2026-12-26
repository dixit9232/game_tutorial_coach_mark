import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:game_tutorial_coach_mark/game_tutorial_coach_mark.dart';

import 'art.dart';
import 'crystal_kit.dart';

void main() => runApp(const GameTutorialExample());

class GameTutorialExample extends StatelessWidget {
  const GameTutorialExample({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(useMaterial3: true),
    home: const Arcade(),
  );
}

class Arcade extends StatefulWidget {
  const Arcade({super.key});
  @override
  State<Arcade> createState() => _ArcadeState();
}

class _ArcadeState extends State<Arcade> {
  int game = 0, round = 0;
  bool custom = false, still = false, crystal = false, debug = false;
  static const names = ['Water Sort', 'Gem Match', 'Crown Drop', 'Star Catch'];
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xff111431),
    body: SafeArea(
      child: Column(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      names[game],
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -.5,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Start tutorial',
                    onPressed: () => setState(() => round++),
                    icon: const Icon(Icons.replay_rounded, color: mint),
                  ),
                  IconButton(
                    tooltip: debug
                        ? 'Disable debug overlay'
                        : 'Enable debug overlay',
                    onPressed: () => setState(() => debug = !debug),
                    icon: Icon(
                      debug ? Icons.bug_report : Icons.bug_report_outlined,
                      color: debug ? mint : Colors.white70,
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Customize',
                    onSelected: (v) {
                      if (v == 'credits') {
                        showDialog<void>(
                          context: context,
                          builder: (context) => const AlertDialog(
                            title: Text('Game art'),
                            content: Text(
                              'Potion ball, Crystal shine, Crown and Star swirl by Lorc at game-icons.net · CC BY 3.0\nhttps://creativecommons.org/licenses/by/3.0/',
                            ),
                          ),
                        );
                        return;
                      }
                      setState(() {
                        if (v == 'style') {
                          custom = !custom;
                          crystal = false;
                        } else if (v == "crystal") {
                          crystal = !crystal;
                          custom = false;
                        } else {
                          still = !still;
                        }
                      });
                    },
                    itemBuilder: (_) => [
                      CheckedPopupMenuItem(
                        value: 'style',
                        checked: custom,
                        child: const Text('Neon kit'),
                      ),
                      CheckedPopupMenuItem(
                        value: 'crystal',
                        checked: crystal,
                        child: const Text('Crystal kit'),
                      ),
                      CheckedPopupMenuItem(
                        value: 'motion',
                        checked: still,
                        child: const Text('Reduce motion'),
                      ),
                      const PopupMenuItem(
                        value: 'credits',
                        child: Text('Art credits'),
                      ),
                    ],
                    icon: const Icon(Icons.tune_rounded),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Quest(
              key: ValueKey((game, round, custom, still, crystal)),
              game: game,
              custom: custom,
              crystal: crystal,
              debug: debug,
              still: still,
              replay: () => setState(() => round++),
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: Row(
              children: [
                for (int i = 0; i < 4; i++)
                  Expanded(
                    child: Semantics(
                      selected: game == i,
                      button: true,
                      child: InkWell(
                        key: ValueKey('game$i'),
                        onTap: () => setState(() => game = i),
                        child: Container(
                          margin: const EdgeInsets.all(4),
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                            color: game == i ? const Color(0xff333261) : null,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              sprite(
                                i,
                                size: 30,
                                color: game == i
                                    ? gold
                                    : const Color(0xffaaaad2),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                ['Sort', 'Match', 'Drop', 'Catch'][i],
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: game == i ? gold : Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class Quest extends StatefulWidget {
  const Quest({
    super.key,
    required this.game,
    required this.custom,
    this.crystal = false,
    this.debug = false,
    required this.still,
    required this.replay,
  });
  final int game;
  final bool custom, still, crystal, debug;
  final VoidCallback replay;
  @override
  State<Quest> createState() => _QuestState();
}

class _QuestState extends State<Quest> with SingleTickerProviderStateMixin {
  final keys = List.generate(9, (_) => GlobalKey());
  late final phase = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );
  bool selected = false, won = false;
  Offset? start, drag;
  Size board = Size.zero;
  int get game => widget.game;
  int get source => game == 1 ? 4 : 0;
  int get destination => 1;
  late final controller = GameTutorialController(
    callbacks: GameTutorialCallbacks(onTutorialSkipped: () => setState(() {})),
    config: GameTutorialConfig(
      graphics: widget.crystal ? crystalKit : const GameTutorialGraphics(),
      enableBackButton: false,
      reduceMotion: widget.still,
      backgroundOpacity: .48,
    ),
    steps: steps(),
  );
  @override
  void initState() {
    super.initState();
    controller.start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (game == 3 &&
        !won &&
        !widget.still &&
        !MediaQuery.disableAnimationsOf(context)) {
      phase.repeat(reverse: true);
    } else {
      phase.stop();
    }
  }

  @override
  void dispose() {
    phase.dispose();
    controller.dispose();
    super.dispose();
  }

  static const _tileRadius = BorderRadius.all(Radius.circular(14));

  Path _itemShape(Size size) => switch (game) {
    0 => bottle(size),
    1 => Path()..addRRect(_tileRadius.toRRect(Offset.zero & size)),
    _ => Path()..addOval(Offset.zero & size),
  };

  List<GameTutorialStep> steps() {
    GameTutorialTarget item(int i) =>
        GameTutorialTarget.fromKey(keys[i], shape: _itemShape);
    GameTutorialStep lesson(
      String id,
      String title,
      String text,
      GameTutorialTarget target,
      GameTutorialGesture gesture,
    ) => GameTutorialStep(
      id: id,
      title: title,
      description: text,
      target: target,
      gesture: gesture,
      interaction: GameTutorialInteraction.guided,
      followTarget: game == 3 && !widget.still,
      graphics: widget.crystal && id == 'move' ? crystalMove : null,
      theme: widget.custom && id == 'move'
          ? const GameTutorialTheme(
              tooltipColor: Color(0xff281453),
              tooltipTextColor: Colors.white,
              borderColor: mint,
              pointer: Icon(Icons.touch_app_rounded, color: mint, size: 54),
            )
          : null,
      customTooltipBuilder: widget.custom
          ? (context, state) => Material(
              color: const Color(0xff281453),
              borderRadius: BorderRadius.circular(22),
              child: ListTile(
                leading: sprite(game, color: mint),
                title: Text(title),
                subtitle: Text(text),
                trailing: TextButton(
                  onPressed: controller.skip,
                  child: const Text('Skip'),
                ),
              ),
            )
          : null,
    );
    return [
      if (game == 0)
        lesson(
          'select',
          'Select a bottle',
          'Tap the bottle with blue on top.',
          item(0),
          const GameTutorialGesture.tap(),
        ),
      if (game == 1)
        lesson(
          'select',
          'Find the crystal',
          'Tap the blue crystal in the middle.',
          item(4),
          const GameTutorialGesture.tap(),
        ),
      if (game < 3)
        lesson(
          'move',
          ['Pour the blue', 'Make a match', 'Claim the throne'][game],
          [
            'Drag the first bottle onto the blue bottle.',
            'Slide the blue crystal up to complete the row.',
            'Drag the crown into the golden ring.',
          ][game],
          GameTutorialTarget.multiple([item(source), item(destination)]),
          const GameTutorialGesture.drag(),
        ),
      if (game == 3)
        lesson(
          'catch',
          'Catch the star',
          'Tap inside the golden star.',
          GameTutorialTarget.fromCustomPath((s) => comet(s, phase.value)),
          const GameTutorialGesture.tap(),
        ),
    ];
  }

  bool hit(int i, Offset p) {
    final box = keys[i].currentContext!.findRenderObject()! as RenderBox;
    return _itemShape(box.size).contains(box.globalToLocal(p));
  }

  void selectSource() {
    if (selected || won) return;
    setState(() => selected = true);
    controller.completeCurrentStep();
  }

  // Expose the current legal move as a single switch/screen-reader action.
  // Physical input still goes through the game's shape and drop checks.
  String get _moveLabel => switch (game) {
    0 => selected ? 'Pour into the second bottle' : 'Select the first bottle',
    1 => selected ? 'Swap with the crystal above' : 'Select the center crystal',
    2 => 'Move the crown into the ring',
    _ => 'Catch the golden star',
  };

  void success() {
    if (won) return;
    phase.stop();
    setState(() {
      won = true;
      drag = null;
    });
    controller.completeCurrentStep();
  }

  void tap(TapUpDetails d) {
    if (won) return;
    if (game == 3) {
      if (comet(board, phase.value).contains(d.localPosition)) success();
    } else if (game < 2 && !selected && hit(source, d.globalPosition)) {
      selectSource();
    }
  }

  void drop(DragEndDetails d) {
    if (start == null) return;
    start = null;
    if (hit(destination, d.globalPosition)) {
      success();
    } else {
      setState(() => drag = null);
    }
  }

  Widget pieces(double unit) {
    if (game == 0) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < 3; i++)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: unit * .19),
              child: CustomPaint(
                key: keys[i],
                size: Size(unit, unit * 1.86),
                painter: Flask(
                  [
                    [pink, pink, pink, if (!won) const Color(0xff36bcff)],
                    [
                      for (int j = 0; j < (won ? 4 : 3); j++)
                        const Color(0xff36bcff),
                    ],
                    [mint, mint, mint, mint],
                  ][i],
                  i == 0 && selected && !won,
                ),
              ),
            ),
        ],
      );
    }
    if (game == 1) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int r = 0; r < 3; r++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int j = 0; j < 3; j++) tile(3 * r + j, unit * .76),
              ],
            ),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < 2; i++)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: unit * .44),
            child: Container(
              key: keys[i],
              width: unit,
              height: unit,
              decoration: BoxDecoration(
                color: Colors.black26,
                shape: BoxShape.circle,
                border: Border.all(
                  color: i == 1 ? gold : Colors.white24,
                  width: 4,
                ),
              ),
              child: (won ? 1 : 0) == i ? sprite(2) : null,
            ),
          ),
      ],
    );
  }

  Widget tile(int i, double size) {
    final type = [1, won ? 1 : 0, 1, 3, won ? 0 : 1, 2, 2, 3, 0][i];
    final color = [pink, const Color(0xff41c4ff), gold, mint][type];
    return Padding(
      padding: const EdgeInsets.all(3),
      child: Container(
        key: keys[i],
        width: size,
        height: size,
        padding: EdgeInsets.all(size * .14),
        decoration: BoxDecoration(
          borderRadius: _tileRadius,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color, Color.lerp(color, Colors.black, .38)!],
          ),
          border: Border.all(
            color: selected && i == 4 ? Colors.white : Colors.white30,
            width: 2,
          ),
        ),
        child: sprite(type, color: Colors.white),
      ),
    );
  }

  GameTutorialTheme get _theme {
    if (widget.crystal) return crystalTheme;
    if (widget.custom) return GameTutorialTheme.neon;
    // Leave room for the full 48 px Skip control in short arcade windows.
    if (board.height < 220) {
      return const GameTutorialTheme(
        tooltipPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        titleStyle: TextStyle(fontSize: 18),
        bodyStyle: TextStyle(fontSize: 14, height: 1.2),
      );
    }
    return GameTutorialTheme.classic;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, size) {
      board = size.biggest;
      final unit = math.min(
        102.0,
        math.min(board.width / 4.45, board.height * .245),
      );
      return GameTutorialHost(
        controller: controller,
        debugMode: widget.debug,
        theme: _theme,
        child: Semantics(
          container: true,
          button: won ? null : true,
          label: won ? null : _moveLabel,
          onTap: won
              ? null
              : game < 2 && !selected
              ? selectSource
              : success,
          child: GestureDetector(
            excludeFromSemantics: true,
            behavior: HitTestBehavior.opaque,
            onTapUp: tap,
            onPanDown: (d) {
              if (!won &&
                  game < 3 &&
                  (selected || game == 2) &&
                  hit(source, d.globalPosition)) {
                start = d.localPosition;
              }
            },
            onPanUpdate: (d) {
              if (start != null) setState(() => drag = d.localPosition);
            },
            onPanCancel: () {
              start = null;
              if (drag != null) setState(() => drag = null);
            },
            onPanEnd: drop,
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: CustomPaint(painter: Sky(phase, game == 3)),
                ),
                if (game != 3)
                  Center(
                    child: Transform.translate(
                      offset: Offset(0, -board.height * .1),
                      child: pieces(unit),
                    ),
                  ),
                if (drag != null)
                  Positioned(
                    left: drag!.dx - 27,
                    top: drag!.dy - 27,
                    child: IgnorePointer(child: sprite(game, size: 54)),
                  ),
                if (won || !controller.isActive)
                  Align(
                    alignment: const Alignment(0, .83),
                    child: won
                        ? FilledButton.icon(
                            onPressed: widget.replay,
                            icon: const Icon(Icons.replay),
                            label: const Text('Solved! Play again'),
                          )
                        : Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              [
                                'Sort the colors',
                                'Match three crystals',
                                'Move the crown',
                                'Catch a falling star',
                              ][game],
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
