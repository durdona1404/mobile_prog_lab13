# Motion Lab: Notes

## Asset sources and licences
- `assets/lottie/heart.json` ("Like Button")
  - Source: https://lottiefiles.com/illustratemotionstudio
  - Author: Bilal Naseer
  - Licence: Lottie Simple License
- `assets/rive/vehicles.riv`
  - Source: https://cdn.rive.app/animations/vehicles.riv
  - Author: Rive (official documentation sample)
  - Licence: Rive sample asset for learning/testing (MIT runtime / Rive community CC BY terms)

## Part 1: Setup
- **First question of the decision tree** ✔: Is my animation more like a drawing? Does my animation involve layout movement far beyond standard primitives like rows and columns?.
- **Rows that are really controller (explicit) uses:** 3 Pre-canned, 8 Shared element (Hero) and 10 Animated list. Each runs on a controller inside the framework or package.
- **Built-in animation that also slowed with `timeDilation = 5.0`** ✔: the page route transition (the push animation of `MaterialPageRoute`).

## Part 2: Implicit and tween
- **T4:** `Curves.easeOutBack` makes the widget overshoot its end value slightly, then settle back.
- **T5:** Without `ValueKey(count)`, `AnimatedSwitcher` sees the same widget type and doesn't animate the change.
- **Tapping the FAB twice while growing:** The box turns around smoothly from where it currently is. It doesn't jump or restart. An implicit animation starts from the value currently shown.
- **`begin: 0.5`:** `begin` is used only on the first build. After that, each new `end` animates from the current value, so `begin` is ignored.
- **Curve that overshoots:** `elasticOut` (`bounceOut` bounces at the end). It's still a tween between two values. The curve returns numbers outside 0–1, and the tween extrapolates.

## Part 3: Explicit, staggered and physics
- **Commenting out `dispose()`:** The error is "`_ExplicitDemoState` was disposed with an active Ticker". The missing `_controller.dispose();` line causes it.
- **Damping 12 → 30:** At 12 the card overshoots and wobbles. At 30 it glides back with no bounce and settles more slowly. Critical damping is 2·√(180·1) ≈ 26.8, so any damping ≥ 26.8 (like 30) gives no overshoot.
- **Parts running at the same time:** Width (0.25–0.6) and radius (0.5–0.8) overlap, and radius and colour (0.75–1.0) also overlap. A strictly sequential version uses 0–0.25, 0.25–0.5, 0.5–0.75 and 0.75–1.0.
- **`AnimatedBuilder` vs `setState` in a listener:** `AnimatedBuilder` rebuilds only its own subtree each frame. `setState` in a listener rebuilds the whole State's `build`, the entire screen.

## Part 4: Hero, motion and lists
- **Two Heroes with the same tag:** Flutter throws "There are multiple heroes that share the same tag within a subtree". It happens when the navigation starts (on push or pop).
- **Why `removeItem` needs a builder:** The item is already gone from `_items`, but it must still be drawn while it animates out.
- **FadeThrough vs SharedAxis:** `SharedAxisTransition` shows screens that are next to each other in space or sequence. I'd use it for onboarding steps. `FadeThroughTransition` is for unrelated screens, like bottom-navigation tabs.
- **T14 `AnimatedGrid` changes:** Use `GlobalKey<AnimatedGridState>` instead of the list state. Add a `gridDelegate` with 2 columns. Use the `AnimatedGrid` constructor and the same `insertItem` and `removeItem`. Scale the cards instead of using `SizeTransition`.

## Part 5: Custom and designer-made
- **Removing `super(repaint: progress)`:** The wave stops moving. `paint` is only called again when something asks for a repaint. `shouldRepaint` is only checked when a new painter object is given on a rebuild, and no rebuild happens, so `true` doesn't help.
- **Lottie timing:** `fr` = 30, `ip` = 0, `op` = 41, so the length is (41 − 0) / 30 ≈ 1.37 s. `composition.duration` matches ✔.
- **Rive can do what Lottie can't:** A state machine reacts to inputs (bool, number, trigger) and switches between animations at runtime. Lottie is a fixed timeline.
- **When CustomPainter is better:** For a tiny code-only size, for theme colours, and for drawing from live data (charts, progress).

## Checkpoint questions
1. **One frame of the explicit demo:** The screen refresh (vsync) calls `SchedulerBinding`. It fires the `Ticker`, created by `SingleTickerProviderStateMixin` in `explicit_demo.dart`. The ticker updates the `AnimationController` (`explicit_demo.dart`). The `CurvedAnimation` (`explicit_demo.dart`) turns the linear value into an eased one. `RotationTransition` (built in `build`, `explicit_demo.dart`) listens to it and rebuilds. Its `RenderTransform` render object rotates the logo on paint.
2. **Implicit vs explicit:**
   - Implicit: the Implicit demo (`AnimatedContainer`). A one-off change to a target value needs no controller.
   - Explicit: the Explicit demo (`AnimationController`). I need forward, reverse, repeat, stop and scrubbing.
   - Switch to explicit when I need control or several coordinated animations. Switch back to implicit when a plain `setState` to a new value is enough.
3. **Tween vs Curve:** The tween decides which values (begin → end). The curve decides how fast time maps to them. For `Tween(100, 200)` at half the duration, `Curves.linear` gives **150**. `Curves.easeIn` gives a smaller value (about 131), because it starts slowly.
4. **Hero and AnimatedList:**
   - A Hero needs the same unique tag on both routes. Without it, there's no flight, just a normal page transition. A duplicate tag throws an error.
   - `AnimatedList` needs a `GlobalKey` and `insertItem` / `removeItem` calls that match the data. Otherwise it shows the wrong item or throws a RangeError.
5. **Dispose and vsync:**
   - A controller owns a ticker. Without `dispose`, the ticker keeps running and causes the "disposed with an active Ticker" error and a leak.
   - `vsync` ties the ticker to the screen refresh and mutes it when the screen is hidden. Without it, hidden animations would keep running and waste battery.