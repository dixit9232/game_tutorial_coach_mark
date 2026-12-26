# Debug overlay guide

The debug overlay draws the geometry and input rules used by the active tutorial step. Enable it with `debugMode` on `GameTutorialHost` and configure it with `TutorialDebugOptions`.

## Options

| Option | Behavior |
| --- | --- |
| `showTargetBounds` | Outlines the resolved target paths, including custom shapes and groups. |
| `showTouchArea` | Fills the areas where the current input policy allows or blocks a new touch. |
| `showGesturePath` | Draws the route of the visible built-in drag or swipe demonstration. |
| `showStepInfo` | Shows the step ID, index, target count, interaction mode, status and latest event. |
| `showCoordinates` | Lists the bounding box of each resolved path. |
| `panelAlignment` | Sets the preferred panel position. |

Colors and stroke width are configurable too.

## Reading the overlay

* **Coordinates** are host-local logical pixels, whichever coordinate space defined the target.
* **Touch areas** apply when a pointer goes down. A drag that starts in a blue area can continue across a red one.
* **Explicit input regions** can make the blue area differ from the green outline.
* **Tutorial controls** take priority over the game, so a tooltip can receive a touch over a blue area.
* **Step index** starts at zero and follows the declared step list. Branching can jump between numbers.
* **Routes** appear for built-in drags and swipes. Taps, holds and custom gesture builders have no route. Reduced motion and a hidden pointer also hide it.
* **Unresolved targets** are reported in the panel instead of being drawn at zero.

The overlay appears while a tutorial is active and unpaused.

## Fixing common problems

| What you see | What to do |
| --- | --- |
| The outline is offset | Check key placement, margins and the target's coordinate space. |
| The outline is stale after scrolling | Call `refreshTargets()` after the layout changes. |
| The outline trails a moving object | Enable `followTarget` for keyed or custom-path targets. Dynamic rectangles are tracked automatically. |
| A Flame component is misplaced | Apply its camera and viewport transforms before converting to Flutter coordinates. |
| The panel covers a full-screen board | Turn off `showStepInfo` and `showCoordinates` to inspect the geometry alone. |

## How it works

The overlay uses the same resolved paths, input mask and gesture endpoints as the tutorial. It ignores pointer input, focus and accessibility semantics, and adds no animation controller or target tracker. When `debugMode` is off, the debug layer is not built.

The layout measures the tooltip first, then places the panel in the free space around the targets, touch area and route. It favors `panelAlignment` and scales down in smaller hosts. Repeated identical events do not trigger updates, and event changes refresh the panel without rebuilding the game or tooltip.
