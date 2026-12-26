## 0.3.0

* Add an opt-in debug overlay with `debugMode` and `TutorialDebugOptions` on `GameTutorialHost`.
* Show target outlines, allowed and blocked touch areas, drag and swipe routes, step details and target coordinates. Each layer can be switched independently.
* Place the debug panel around the tooltip and targets, with scaling for small screens.
* Add a debug toggle and labeled accessibility actions to the example arcade.
* Match Gem Match input to the painted tile in the example.
* Expand the README and add debug overlay and platform support guides.

## 0.2.1

* Add the Buy Me a Coffee link to the package support section.

## 0.2.0

* Add GameTutorialGraphics with global and per-step builders for spotlight artwork, pointer sprites, tooltip cards, progress, buttons and completion.
* Separate input filtering from custom painting. Expose copied target paths, a configurable pointer anchor, independent gesture effects and a tooltip width limit.
* Add a Crystal kit example using app-supplied images and a custom painter.

## 0.1.0

* Resolve screen, widget, moving and custom targets into shared paths for hit testing and painting.
* Add game-controlled progression, passive gesture detection, conditional steps and navigation history.
* Add animated gestures, configurable pointers, themes, keyboard controls and reduced motion.
* Include four playable quests, platform runners, example assets and automated interaction checks.
* Dynamic bounds may now return null when unavailable. Invalid steps and empty target groups throw ArgumentError.

## 0.0.1

* Initial tutorial host, models, controller and in-memory progress storage.
