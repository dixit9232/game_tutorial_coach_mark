# Platform support

game_tutorial_coach_mark 0.3.0 supports Android, iOS, web, Windows, macOS and Linux. It is written in Dart on the Flutter SDK, with no platform plugins or third-party runtime dependencies.

## Requirements

Flutter 3.50 or newer and Dart 3.14 or newer.

## Test matrix

The integration test plays all four example quests with taps and drags in the running app.

| Platform | Test environment | Coverage |
| --- | --- | --- |
| Android | Pixel 9 Pro emulator | Four-quest integration test |
| iOS | iPhone 17 simulator, iOS 26.4 | Four-quest integration test |
| Web | Chrome | Package and example tests, release build |
| Windows | GitHub-hosted Windows runner | Native build and four-quest integration test |
| macOS | macOS 27.3 on Apple silicon | Native build and four-quest integration test |
| Linux | GitHub-hosted Ubuntu runner | Native build and four-quest integration test |

The suite has 36 package tests and 10 example tests. They cover input delivery, target geometry, gestures, navigation, resizing, reduced motion, accessible quest actions and the debug overlay.

[Continuous integration](https://github.com/dixit9232/game_tutorial_coach_mark/actions/workflows/flutter.yml) runs formatting, analysis, tests and documentation checks on Flutter 3.50.0 and the current stable release.

## Run the tests

```sh
flutter test
flutter test --platform chrome
cd example
flutter test
flutter test integration_test -d <device-id>
```
