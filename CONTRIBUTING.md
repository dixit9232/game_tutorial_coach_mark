# Contributing

Report issues through the [issue tracker](https://github.com/dixit9232/game_tutorial_coach_mark/issues). Include Flutter and Dart versions, device, window size, input method, target coordinates, policy and a minimal runnable reproduction. Remove private game data. For sensitive reports contact the maintainer privately.

Use a focused branch, include a regression test and update the changelog and public documentation. Keep game engines, platform services and art dependencies outside the core. Identify the creator, source, modifications and license of every contributed asset.

Run these checks from the repository root.

```sh
flutter pub get
(cd example && flutter pub get)
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter test --platform chrome
(cd example && flutter test)
(cd example && flutter test integration_test -d macos)
dart doc
dart pub publish --dry-run
```

To compare the screenshot goldens, use Flutter 3.50.4 on macOS, set FLUTTER_ROOT to your Flutter SDK and run `flutter test test/render_preview.dart test/render_debug_preview.dart` from the example directory. Add `--update-goldens` only when deliberately refreshing the previews.

Replace macos with a connected device ID as appropriate. Describe platforms actually tested in the pull request. Review golden changes visually before accepting them. Releases follow semantic versioning. Document deprecations and provide a migration path before removing public APIs. Publishing requires explicit owner approval.
