## 0.3.0

* Add opt-in GameTutorialHost debug mode and immutable TutorialDebugOptions.
* Visualize resolved custom and moving target paths, allowed and blocked
  pointer-down regions, and built-in drag/swipe demonstration routes.
* Show step execution details, resolved target coordinates and diagnostic
  events without changing tutorial state or intercepting input.
* Add an in-game debug toggle to the example arcade and document geometry,
  hit-testing and developer workflow.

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
