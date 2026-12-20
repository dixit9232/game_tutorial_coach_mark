# Architecture and API decisions

[ tutorial_coach_mark ](https://pub.dev/packages/tutorial_coach_mark) describes focus targets and configurable overlays. [tutorial_overlay](https://pub.dev/packages/tutorial_overlay) covers keyed widgets and indicators across screens. [showcaseview](https://pub.dev/packages/showcaseview) demonstrates sequences and simultaneous widget highlights. This package adds a shared game geometry model, gesture demonstrations and independent gameplay verification. The implementation uses Flutter SDK widgets and rendering directly.

## Ownership and sequencing

Create a controller once per game session and dispose it with the owning State. A bounded GameTutorialHost subscribes to its controller and keeps its game child mounted. Starting before attachment is supported. The start future reports sequence initialization. Widget geometry becomes available after layout. Replacing the controller or changing the revision disposes the previous overlay and animation controllers. A paused tutorial removes the input barrier. Pause the game separately if needed.

A start selects the first enabled step. Sequential completion checks canComplete, runs the step and controller callbacks, then evaluates nextStepId. Explicit jumps bypass enabledWhen. Back pops the visited indices. Progress uses the declared list size, so branches may jump numbers. Keep conditions synchronous and side-effect free. For async validation capture revision and verify it is unchanged before completing. Restart resets navigation, while resetting game state remains the game's responsibility.

## Geometry and input

Global logical coordinates are transformed by the inverse host transform. A keyed shape receives its local size and follows its paint transform. Custom paths, demonstration offsets and positioning callbacks use host-local logical pixels. Return a fresh path when the shape changes. The renderer caches the merged path so overlapping cutouts stay transparent. The input painter checks individual paths in the same coordinates. The tooltip is above it and accepts its own input. A translucent listener observes the pointer stream without joining the gesture arena or synthesizing events.

Pointer admission is decided on down. An admitted drag retains its route when leaving the source. The visual path cannot constrain the rest of a gesture or stop a pointer that was already down before start. A missing group member suppresses the entire highlight. The default target policy blocks until geometry returns. Explicit regions stay independent. onTargetMissing runs once per missing interval. Use refreshTargets after internal scrolling, removal or movement of static keys. Dynamic rectangles opt into tracking automatically. Enable followTarget for moving keys or paths. Global transforms and positions are sampled at the configured cadence, so very fast objects can move between samples.

## Performance and accessibility

Static geometry has no polling loop. Only an active overlay owns its pulse, entrance, optional tracking and gesture tickers. Pointer animation is isolated by a repaint boundary. Gradient fills, blur, large paths and a high sample rate add cost. Profile these on the target device. The supplied controls use focus traversal, Enter, Space, semantics and scrolling. Reduced motion suppresses demonstrations and transitions. Tracking may continue when the game itself still moves. Pointer filters do not restrict every keyboard or assistive action inside an interactive game. Validate state changes in game logic.
