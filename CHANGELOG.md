## 0.11.0

* **Breaking changes**:
  * Renamed package from `flutter_ec_backdrop` to `ec_backdrop_flutter` (`package:ec_backdrop_flutter/ec_backdrop_flutter.dart`).
  * Removed the `package:ec_backdrop_flutter/demo.dart` barrel export and `material_ui` dependency from the root package. All 28 interactive demo widgets, `EcBackdropDemoFrame`, and playback demo controls have moved into the standalone `demo/` gallery app so the published package depends strictly on Flutter's `widgets` layer and `ec_sim_dart`.
* **Pure-Dart simulation core (`ec_sim_dart`)**:
  * Extracted all 28 procedural simulation engines, math utilities (noise, Marching Squares, spatial hash grid, easing, viewport/segment buffers), `EcSimArgb`, `EcSimMotionState`, and canonical `EcSim*Defaults` into the standalone pure-Dart `ec_sim_dart` (`^0.1.0`) package.
* **Dart 3.14 modernization**:
  * Migrated widget, painter, and helper classes to Dart primary constructors (`sdk: ^3.14.0`, `flutter: ">=3.50.0"`).

## 0.10.0

* **Breaking changes**:
  * Removed `EcBlurBackdrop.child` and `EcBackdrop.blur(child: ...)`. Compose `EcBlurBackdrop` as a pure frosted-glass backdrop layer inside `EcBackdropBox`, `EcBackdropContainer`, or `Stack`.
  * Added `double get opacity` to the `EcBackdrop` interface contract (any external class implementing `EcBackdrop` must expose `opacity`).
  * Refactored `demo.dart` frame and settings APIs: `EcBackdropDemoModel` now manages a shared `opacity` slider across all 28 demos (removing duplicate `opacity` controls on `EcAuroraSettings` and `EcMatrixRainSettings`), and `EcBackdropDemoFrame` separates Day/Night brightness, 10-role `ColorScheme` background colors, and an independent transparent auto-contrast background pattern toggle.
* **Single-`RenderBox` host containers**: Added `EcBackdropBox` (aligned with `SizedBox`, plus `.expand`, `.shrink`, `.square`, `.fromSize`), `EcBackdropContainer` (aligned with `Container`), and `EcBackdropSizeBehavior` (`.fallback`, `.child`, `.background`) to layer `color`/`decoration`, `background`, `backdrop`, and `child` without `Stack` boilerplate while preserving `RepaintBoundary` isolation.
* **Uniform zero-`saveLayer` `opacity` & `EcAnimatedBackdrop` interface**: Formalized the two-tier `EcBackdrop` / `EcAnimatedBackdrop` interface contract and added zero-`saveLayer` `opacity` (`0.0`–`1.0`) across all 28 backdrops via painter color pre-multiplication (`EcBlurBackdrop` scales blur sigma and tint alpha). At `opacity == 0.0`, painting is skipped completely and animated backdrops dispose their `Ticker`.
* **Unified hit-test passthrough**: Wrapped all 28 decorative backdrops in `IgnorePointer` so pointer events pass cleanly through to `background` widgets or underlying `Stack` siblings.
* **Interactive demo upgrade (`demo.dart` & `demo/`)**: Rebuilt `EcBackdropDemoFrame` on `EcBackdropBox` / `EcBackdropContainer` with a Day/Night toggle, 10-role vibrant `ColorScheme` palette, independent auto-contrast background grid pattern, top-left background tap passthrough counter, and shared `opacity` slider.

## 0.9.2

* Fixed the live demo link formatting in `README.md` so it renders cleanly on pub.dev's Markdown parser.

## 0.9.1

* **Transparent `stop()` & optional fades**: `EcBackdropController.stop()` now unmounts the backdrop layer cleanly (fully transparent, zero `RepaintBoundary`/`CustomPaint` cost) and resets to frame 0 after an optional fade-out; added `fadeInDuration` and `fadeOutDuration` (default `300 ms`, lazily allocated only when needed) to all 25 animated backdrops.
* **Fine-grained `EcBackdropController`**: Replaced monolithic `ChangeNotifier` inheritance with a read-only `ValueListenable<EcBackdropStatus> get statusListenable` (no spurious notifications when `restart()` is called while already `running`).
* **Modular playback controls (`demo.dart`)**: Split `EcBackdropControllerBar` into standalone widgets (`EcBackdropPlayPauseButton` with 3-state `Pause` / custom `▶||` `Resume` / `Play` icons, `EcBackdropStopButton`, `EcBackdropRestartButton`, `EcBackdropStatusIndicator`) with automatic disabled states when `stopped`.
* **Game of Life & Metaballs polish**: Added `autoReseed` toggle (default `true`) with zero-allocation period-2 stagnation detection and colliding Conway Gliders to `EcGameOfLifeBackdrop`; lowered default `EcMetaballsBackdrop.resolution` from `18.0` to `10.0` for smoother silhouettes.
* **Package & repo structure**: Organized core backdrop files under `lib/src/backdrop/`, split the full 6-platform gallery into `demo/` (excluded from pub.dev) with a minimal `example/` for pub.dev, optimized screenshots to WebP, and added English/Traditional Chinese design guides and `CONTRIBUTING.md`.

## 0.9.0

* Initial open-source release with 28 procedural backdrops (25 animated + 3 static).
* Zero-allocation `CustomPainter` hot paths, `RepaintBoundary` isolation, and automatic `Ticker` pause when idle or zero-speed.
* Unified playback control via `EcBackdropController`, `EcBackdropStatus`, and `autoStart` across all 25 animated backdrops.
* Interactive `package:flutter_ec_backdrop/demo.dart` widgets and `example/` gallery app.
