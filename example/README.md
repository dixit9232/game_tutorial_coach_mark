# Coach Quest

From this folder run `flutter pub get`, then `flutter run`. Select a device with `-d` when necessary. For the smallest integration run `flutter run -t lib/basic.dart`.

* Water Sort — Select the first bottle and pour into the second.
* Gem Match — Select the center crystal and slide it up.
* Crown Drop — Drag the crown into the ring.
* Star Catch — Tap the moving star inside its outline.

Replay resets the quest. Customize switches the visual kit and reduced motion. Choose Crystal kit for the [app-supplied graphics example](lib/crystal_kit.dart) and [customization guide](../doc/custom-graphics.md). The settings start a fresh round. Each puzzle teaches one move. [Game art credits](ASSETS.md).

Use `flutter test` for the examples and `flutter test integration_test -d macos` for a desktop run. To compare all five screenshot goldens, set FLUTTER_ROOT to your Flutter SDK and run `flutter test test/render_preview.dart` with Flutter 3.50.1 on macOS. The test loads the SDK's Roboto fonts. Only add `--update-goldens` when deliberately refreshing the previews.
