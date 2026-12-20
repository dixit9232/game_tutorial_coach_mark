# Implementation report · 0.1.0

This report describes pre-publication verification of version 0.1.0. The library and example target Android, iOS, web, macOS, Windows and Linux.

## What shipped

* GameTutorialController manages isolated sequences, history, branches, completion guards, skip confirmation, callbacks and progress. GameTutorialHost resolves geometry after layout. Call start before or after mounting, then dispose the controller with the owner.
* GameTutorialTarget supports transformed widgets, global geometry, host paths, groups and sampled bounds. Shared path data drives the mask and pointer filter. The passive observer never dispatches a substitute game action.
* GameTutorialGesture provides tap, drag, swipe, hold and custom demonstrations. GameTutorialStep separates presentation from expected input. Guided and developer modes both wait for game confirmation.
* Themes, localized controls, safe-area placement, scrollable content, focus, reduced motion, optional blur, glow, gradients, completion panel and custom builders are included. Spotlight transitions use fading and pulse. The animation does not morph arbitrary path contours.
* The SDK-only core has optional audio hooks and a storage interface with a session store. The example uses material_ui and four [credited game icons](../example/ASSETS.md). The code retains the existing MIT license.
* The [guide](guide.md), [architecture](architecture.md), [source examples](recipes.dart), [README](../README.md) and generated local API reference describe the public surface. The CI configuration targets stable and minimum SDK checks plus desktop builds and integration runs.

## Verification

Flutter 3.50.1 stable, Dart 3.14.0, macOS arm64. Formatting was clean and flutter analyze found no issues. All 19 core tests and four example tests passed in both the Flutter VM test runner and Chrome. A separate golden test matched four screenshot baselines. The tests exercise real input delivery, invalid destinations, duplicate prevention, pause/resume, idle tickers, disappearing targets, shape alignment, resize, keyboard progression and game-controlled acceptance.

| Target | Evidence |
| --- | --- |
| Android | Four-quest Flutter integration test passed on a physical RMX2202 running Android 14. A rerun after aligning the app ID and namespace passed with clean teardown. |
| iOS | Standalone simulator build and four-quest integration passed on iPhone 17 Pro simulator, iOS 26.4. The first linker failure did not recur on rebuild. No physical iOS run. |
| Web | Chrome package and example tests passed. Flutter web build succeeded. |
| macOS | Desktop integration passed twice. The runner reported a foregrounding warning. No manual window-focus qualification. |
| Linux and Windows | Runners and CI jobs configured. Native builds and interaction tests remain unverified on these systems. |

The integration tests use Flutter's test driver to deliver gestures to the running app. No physical hand-input study, screen-reader certification, sustained performance benchmark or measured memory profile was conducted. The minimum SDK and hosted GitHub Actions jobs have not run here.

## Publication and follow-up

The exact name was absent from pub.dev's package index and search results, and its package API returned 404. This does not reserve the name. The owner authorized publishing under [dixit9232/game_tutorial_coach_mark](https://github.com/dixit9232/game_tutorial_coach_mark). The package metadata points to this public repository and issue tracker. The generated API reference passed link validation. Standalone Android debug, iOS simulator, macOS debug and web builds succeeded.

Before a stable release, run the hosted matrix including Windows and Linux, and test real hardware with assistive technology and fast moving scenes. The library deliberately leaves audio playback, persistent storage and engine-specific projection to adapters. Flame integration is documented and has no runtime qualification. Progress counts declared steps, including conditional ones. Gesture observation tracks one pointer and cannot certify a legal move. Each example teaches one short action or sequence.
