# Coach Quest

From this folder run `flutter pub get`, then `flutter run`. Select a device with `-d` when necessary. For the smallest integration run `flutter run -t lib/basic.dart`.

* Water Sort — Select the first bottle and pour into the second.
* Gem Match — Select the center crystal and slide it up.
* Crown Drop — Drag the crown into the ring.
* Star Catch — Tap the moving star inside its outline.

The bug icon toggles live diagnostics without resetting the current move.
With a screen reader, activate the labeled board action for each move. For
example, activate **Select the center crystal** and then **Swap with the crystal above**
to solve Gem Match. Ordinary taps and drags still use the actual shapes.

Replay resets the quest. Customize switches the visual kit and reduced motion. Choose Crystal kit for the [app-supplied graphics example](lib/crystal_kit.dart) and [customization guide](../doc/custom-graphics.md). The settings start a fresh round. Each puzzle teaches one move. [Game art credits](ASSETS.md).

## Tests

Run `flutter test` for the widget tests and `flutter test integration_test -d <device-id>` to play all four quests on a device. The [contribution guide](../CONTRIBUTING.md) covers the full set of checks.
