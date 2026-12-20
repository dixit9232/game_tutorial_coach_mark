# Implementation report · 0.1.0

Version [0.1.0](https://pub.dev/packages/game_tutorial_coach_mark/versions/0.1.0) is published. [Source tag](https://github.com/dixit9232/game_tutorial_coach_mark/tree/v0.1.0) · [Release checks](https://github.com/dixit9232/game_tutorial_coach_mark/actions/runs/50620630146). The library and example target Android, iOS, web, macOS, Windows and Linux.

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
| Linux | Native debug build and all four quests passed on the hosted Ubuntu runner with Xvfb. |
| Windows | Native debug build and all four quests passed on the hosted Windows runner. |

The integration tests use Flutter's test driver to deliver gestures to the running app. No physical hand-input study, screen-reader certification, sustained performance benchmark or measured memory profile was conducted. All five release jobs passed. Hosted Flutter 3.50.0 and stable checks both passed analysis, package and example tests including Chrome, web builds and documentation validation. The native jobs also built the Android debug APK and iOS simulator app. GitHub emitted a non-blocking Node runtime deprecation warning for actions/checkout@v4.

## Publication and follow-up

The pub dry run had zero warnings. An isolated consumer installed 0.1.0 from pub.dev and passed all 19 package tests. All 165 files in the downloaded archive matched the tagged source byte for byte. The archive SHA-256 matched pub.dev's value of `6785a57c28797c581a5622b0104573188f43c4b7f7ae2544ec1b70236cbd5ad0`. The package metadata points to this public repository and issue tracker. The generated API reference passed link validation. Standalone Android debug, iOS simulator, macOS debug and web builds succeeded.

Before a stable release, test real hardware with assistive technology and fast moving scenes. The library deliberately leaves audio playback, persistent storage and engine-specific projection to adapters. Flame integration is documented and has no runtime qualification. Progress counts declared steps, including conditional ones. Gesture observation tracks one pointer and cannot certify a legal move. Each example teaches one short action or sequence.
