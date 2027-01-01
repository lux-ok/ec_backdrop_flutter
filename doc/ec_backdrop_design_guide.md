# EcBackdrop Design Guide

> Language: English | [繁體中文](ec_backdrop_design_guide.zh-Hant.md)

Every new or refactored `EcBackdrop` effect must comply with all rules below. PRs that violate hot-path allocation, idle disposal, or dependency boundaries will not be accepted.

## 1. Animation Driving & Layer Isolation

- **No per-frame `setState()`**:
  - Pure time-driven effects: pass a `ValueNotifier<double>` to `CustomPainter(repaint: _time)`.
  - Stateful simulations: subclass `ChangeNotifier`, step via `Ticker` calling `step(dt)`, and invoke `notifyListeners()`.
- **Mandatory repaint isolation**: Wrap every animated backdrop in `RepaintBoundary(child: ClipRect(child: CustomPaint(...)))`.

## 2. Idle Power Saving (Idle Mode)

- Dispose the `Ticker` (`_ticker?.dispose(); _ticker = null;`) whenever all rate parameters are `0.0`, `autoStart` is `false`, or `pause()` / `stop()` is called via `EcBackdropController`.
- `stopped` (`stop()` or `autoStart: false`) hides the backdrop (returns `const SizedBox.expand()`, skipping `RepaintBoundary` and `CustomPaint`), disposes the `Ticker`, and resets to frame 0 once any `fadeOutDuration` completes.
- `paused` keeps the current frame visible with no active `Ticker`; `speed == 0.0` (while not stopped) renders static frame 0.
- `tester.pumpAndSettle()` in widget tests must settle immediately when idle (or after fade-out completes).

## 3. Memory Layout & Zero-Allocation Hot Paths

- **SoA typed-data layout**: Store particle and grid state in pre-allocated typed arrays (`Float64List`, `Float32List`, `Uint8List`, `Uint16List`, `Int32List`), reallocating only when particle count or resolution changes.
- **Reuse drawing objects**: Declare `Path` and `Paint` as `final` fields on `CustomPainter` and reuse them via `_path.reset()`. Never allocate `Path`, `Paint`, `List`, `Map`, or `Random` inside per-frame or per-particle loops.
- **Avoid short-lived objects**: Do not allocate `Offset`, `Rect`, or Records inside `O(N²)` inner loops. Compare squared distance (`distSq`) before calling `math.sqrt`.

## 4. Algorithms & GPU Rendering

- **Neighbor queries**: When particle interactions or connections exceed a threshold (e.g., `N > 48`), use a zero-allocation Spatial Hash Grid (fixed-length `Int32List` linked lists reset with `fillRange(..., -1)` each frame) to keep complexity near `O(N)`.
- **Batched drawing**:
  - Triangle meshes / continuous fields: prefer `canvas.drawVertices(ui.Vertices.raw(...))`.
  - Uniform point clouds: use `canvas.drawRawPoints(ui.PointMode.points, float32Buffer, paint)`.
  - Large same-colored vector batches: merge geometry into a single `Path` per color and call `canvas.drawPath` once per color per frame.
- **Avoid matrix stacks**: For rotation and scaling, prefer 2D basis projection using unit forward `(fx, fy)` and perpendicular `(-fy, fx)` vectors instead of per-particle `canvas.save/translate/rotate/restore` and `math.atan2`.
- **No per-particle blur**: Except for the dedicated `EcBackdrop.blur`, never use `MaskFilter.blur` or `canvas.saveLayer` inside particle loops. Simulate glow with 2–3 concentric low-opacity circles or dual-pass strokes.

## 5. Time Stepping & Viewport Resizing

- Clamp stateful simulation `dt` (`dt > 0.05 ? 0.05 : dt`, handled automatically by `EcBackdropTickerMixin`) to prevent physics explosions when returning from background.
- Rescale existing coordinates proportionally inside `ensureSize(size)` on resize, and never call `notifyListeners()` during `paint()`.

## 6. API, Dependency Boundaries, Demo, Docs & Testing

- **Dependency boundaries**: Core files (`lib/flutter_ec_backdrop.dart`, `lib/src/backdrop/ec_*.dart`) may only import Dart SDK libraries and Flutter `widgets` / `foundation` / `scheduler` / `rendering` layers — never third-party packages, `package:material_ui/material_ui.dart`, or `package:flutter/material.dart`. Only `lib/demo.dart` and `lib/src/demo/` may import `package:material_ui/material_ui.dart`.
- **Constructors & exports**: Use Dart 3 primary constructors (`class const EcXxxBackdrop(...) extends StatefulWidget implements EcAnimatedBackdrop`, or `extends StatelessWidget implements EcBackdrop` for static effects), add an alphabetical `const factory EcBackdrop.xxx(...) = EcXxxBackdrop;` in `lib/src/backdrop/ec_backdrop.dart`, and export the file alphabetically in `lib/flutter_ec_backdrop.dart`.
- **Two-tier interface & uniform `opacity`**: Every backdrop implements `EcBackdrop` (`double get opacity`, default `1.0`, range `[0.0, 1.0]`). Pre-multiply color alpha inside the `CustomPainter` constructor via `ecScaleColorOpacity` / `ecScaleColorsOpacity` (zero `saveLayer`, zero hot-path allocation). For `EcBlurBackdrop`, scale `sigmaX`/`sigmaY` and tint alpha directly. At `opacity == 0.0`, skip painting completely and (for animated backdrops) dispose the internal `Ticker`. Every animated backdrop implements `EcAnimatedBackdrop` (`controller`, `autoStart`, `fadeInDuration`, `fadeOutDuration`) without forcing a generic `speed` getter so rate-less or multi-rate effects remain welcome.
- **Playback control & optional fades**: Animated effects must accept optional `EcBackdropController? controller` and `bool autoStart = true`, mix in `TickerProviderStateMixin, EcBackdropTickerMixin` (from `lib/src/backdrop/ec_backdrop_controller.dart`), and wrap their layer in `buildBackdropLayer(() => ...)` so `stopped` skips building `RepaintBoundary` and `CustomPaint`. Compatible `CustomPainter` effects expose `fadeInDuration` and `fadeOutDuration` (default `Duration(milliseconds: 300)`) backed by a lazily created `AnimationController` (zero allocation on mount and when durations are `Duration.zero`). Fade support is **not mandatory** for future effects that use `BackdropFilter` or background-interacting `BlendMode`.
- **Transparent by default**: Default to a transparent background (except full-cover meshes such as `lowPoly`) so backdrops layer cleanly over any surface.
- **Pointer hit-test passthrough**: Non-interactive decorative backdrops must ignore pointer events so touches pass through to underlying widgets (`EcBackdropBox.background`, `EcBackdropContainer.background`, or `Stack` siblings). Animated backdrops get this automatically via `EcBackdropTickerMixin.buildBackdropLayer` (`backdropIgnoresPointer` defaults to `true`); static backdrops wrap their root in `IgnorePointer`. Future interactive backdrops may override `backdropIgnoresPointer => false` (preferring `HitTestBehavior.translucent` when underlying widgets should still receive pointer events).
- **Const-safe assertions**: Never call non-const getters (such as `colors.isNotEmpty`) inside `const` constructor `assert` clauses; handle empty palettes safely at runtime by skipping painting.
- **Interactive demo**: Add `lib/src/demo/widgets/ec_<name>_demo.dart` (settings widget, `EcBackdropDemoModel`, and standalone `Ec<Name>Demo`), export it in `lib/demo.dart`, and register it in `kEcBackdropDemos` (`lib/src/demo/ec_backdrop_demo_catalog.dart`).
- **Dartdoc**: Document every public class, enum, typedef, factory, and parameter with `///` comments (including defaults, valid ranges, and usage examples) with zero `dart doc` warnings.
- **Required tests**: Every effect must include widget tests covering multi-frame rendering + dynamic parameter/size updates, immediate `pumpAndSettle()` completion at `speed: 0.0`, and (for animated effects) `autoStart: false` + `EcBackdropController` lifecycle (`start`, `pause`, `stop`, `restart`).
