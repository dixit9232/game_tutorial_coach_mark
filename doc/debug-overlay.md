# Debug overlay architecture and release preparation

## Inspected baseline

The public repository at commit `47f71bc` (published version 0.2.1) was
inspected before development. The root package supports Flutter 3.50 and Dart
3.14 and depends only on the Flutter SDK. The example is a separate project.

| Concern | Verified source and behavior |
| --- | --- |
| Tutorial definitions | `lib/src/models/game_tutorial_step.dart` defines immutable GameTutorialStep values, optional input policy and allowed region, conditional inclusion and completion, branching, gesture and theme overrides. |
| Controller and navigation | `lib/src/controller/game_tutorial_controller.dart` owns the declared steps, active/paused/finished state, revision and visited indices; callbacks and conditions precede navigation. |
| Host and execution | `lib/src/overlay/game_tutorial_host.dart` subscribes to the controller. It keeps the game mounted and creates the active overlay scoped by controller and revision. The overlay updates geometry after layout and tracks moving targets at the configured sampling interval. |
| Geometry | `lib/src/models/game_tutorial_target.dart` represents key, global rect/circle/rounded rect, dynamic rect, custom host-local path or a multiple-target group. `lib/src/targets/target_geometry.dart` resolves all paths into host-local logical pixels; missing or invalid geometry fails resolution and a missing group member invalidates the group. |
| Spotlight and hit testing | `lib/src/overlay/spotlight_painter.dart` supplies GameTutorialSpotlightPainter and InputMask. The mask hit-tests against the same resolved allowed paths used by the active overlay. Pointer admission occurs at pointer down, not along each segment of a drag. |
| Gesture demonstration | `lib/src/models/game_tutorial_gesture.dart` models tap, drag, swipe, hold and custom builders; `lib/src/animations/hand_pointer.dart` animates the built-in pointer using host-local endpoints. The built-in path for drag/swipe is straight, not curved. |
| Real gesture observation | `lib/src/overlay/observation.dart` observes events passively and only completes waitForGesture steps when the existing conditions match. Guided steps depend on actual game acceptance. |
| Configuration | `lib/src/models/game_tutorial_config.dart`, theme, graphics and public exports configure the existing tutorial surfaces. There is no separate target-padding API. |
| Tutorial controls | `lib/src/overlay/tooltip.dart` lays out the controls in the safe area. Controls may intentionally receive events before the game input mask. |
| Example and test entry points | `example/lib/main.dart` contains Water Sort (custom bottle shape), Gem Match (multi-target drag), Crown Drop (circular drag) and Star Catch (moving CustomPainter path). Package tests cover controller, gestures, interaction and graphics; example tests play the four quests. |
| CI | `.github/workflows/flutter.yml` validates format, analysis, native/widget and Chrome tests, example builds, docs and cross-platform native smoke builds. No publishing job is present. |

## Design and integration

The debug API belongs on GameTutorialHost because it is a presentation and
inspection concern, not a tutorial-controller state transition. Existing
constructor calls remain valid. The host accepts an immutable
TutorialDebugOptions and opts in with debugMode; when disabled the debug layer
is not built. The arcade allows toggling this property without recreating its
controller or game board.

The overlay consumes the production resolver's actual target and allowed
geometry rather than resolving the target again. The geometry renderer is
separate from the production spotlight. Green outlines follow the paths
themselves; technical X/Y/width/height labels report their axis-aligned host
bounds. Blue/red colors distinguish admitted and blocked pointer-down
regions, not a promise to validate every game gesture. The built-in animation
and route diagnostics share endpoints; custom gesture builders do not
publish their own trajectories.

The information panel is a developer diagnostic surface; it reflects the
current controller step and execution state without advancing the tutorial.
Its total and index describe the declared step list, so branches can jump
indices. An unresolved target must be called out, never shown at zero as if
successfully resolved. There is no invented target padding or projection from
arbitrary game-world coordinates.

Debug graphics ignore pointer input, focus and accessibility semantics.
They introduce no independent animation controller or target tracker.
Controls remain higher-priority UI; the developer can position the panel away
from important game content.

## Verification scope

The implementation plan is to validate each independently configurable
visualization, resolved and missing geometry, multiple/explicit regions,
moving paths, resize, gesture endpoint parity, live toggling and unchanged
actual game interaction. The existing tap, drag, swipe, long-press, branching,
pause/resume, restart and custom-theme behavior remains in the regression
suite. The example demonstrates static and moving targets and successful
actual gameplay with the debug overlay active.

Run the baseline package/example tests, analysis, formatting, browser tests,
example web build, documentation validation and dry-run publish checks.
Record actual results and platform limitations separately in the release
handoff; this architecture note does not assert that any test has passed.
No merge, deployment or publication is authorized for this preparation.