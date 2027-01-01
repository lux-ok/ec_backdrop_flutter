# flutter_ec_backdrop

[![pub package](https://img.shields.io/pub/v/flutter_ec_backdrop.svg)](https://pub.dev/packages/flutter_ec_backdrop)
[![CI](https://github.com/lux-ok/flutter_ec_backdrop/actions/workflows/ci.yml/badge.svg)](https://github.com/lux-ok/flutter_ec_backdrop/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/lux-ok/flutter_ec_backdrop/blob/main/LICENSE)

High-performance, zero-allocation procedural animated and static backdrops for Flutter — 28 ready-to-use visual effects built with pure `CustomPainter`, `RepaintBoundary` isolation, and unified playback control.

### Live Interactive Demo → [lux-ok.github.io/flutter_ec_backdrop](https://lux-ok.github.io/flutter_ec_backdrop/)

| Aurora | Birds |
| :---: | :---: |
| ![Aurora](https://raw.githubusercontent.com/lux-ok/flutter_ec_backdrop/main/doc/screenshots/aurora.webp) | ![Birds](https://raw.githubusercontent.com/lux-ok/flutter_ec_backdrop/main/doc/screenshots/birds.webp) |

| Metaballs | Interactive Demo Frame |
| :---: | :---: |
| ![Metaballs](https://raw.githubusercontent.com/lux-ok/flutter_ec_backdrop/main/doc/screenshots/metaballs.webp) | ![Interactive Demo Frame](https://raw.githubusercontent.com/lux-ok/flutter_ec_backdrop/main/doc/screenshots/demo_panel.webp) |

---

## Why `flutter_ec_backdrop`?

- **Low overhead & 120Hz-ready**: Hot-path `paint()` avoids per-frame allocations (`Paint`, `Path`, `List`, `Random` are pre-allocated or pooled in typed arrays).
- **Automatic `RepaintBoundary` isolation**: Backdrop repaints never trigger rebuilds or repaints of your foreground UI.
- **Zero idle cost**: Setting `speed: 0` (or calling `pause()` / `stop()`) disposes the `Ticker` completely — 0% CPU when paused.
- **Unified playback & opacity contract**: Every backdrop implements `EcBackdrop` with zero-`saveLayer` `opacity` (`0.0` skips painting and disposes tickers), and all 25 animated backdrops implement `EcAnimatedBackdrop` with optional `EcBackdropController` (`start`, `pause`, `stop`, `restart`), `autoStart`, and fade durations.
- **Single-`RenderBox` host widgets**: Built-in `EcBackdropBox` (aligned with `SizedBox`) and `EcBackdropContainer` (aligned with `Container`) layer `color`/`decoration`, `background`, `backdrop`, and `child` with configurable `EcBackdropSizeBehavior` without extra `Stack` boilerplate while preserving `RepaintBoundary` isolation.
- **Pointer hit-test passthrough**: All 28 decorative backdrops ignore pointer events by default so taps and gestures pass cleanly through to underlying widgets (`EcBackdropBox.background`, `EcBackdropContainer.background`, or `Stack` siblings), while host containers still allow future interactive backdrops to handle pointer events before falling through to `background`.
- **Zero third-party dependencies**: The core library (`package:flutter_ec_backdrop/flutter_ec_backdrop.dart`) depends strictly on Flutter's `widgets` layer — not even Material. Official `material_ui` is only pulled in if you explicitly import `demo.dart`.
- **Interactive demo widgets included**: Opt into `package:flutter_ec_backdrop/demo.dart` to embed live parameter-tuning previews and code generators in your own app or test screens.

---

## Available Backdrops (28)

### Animated Backdrops (25)

| Widget | Factory | Visual Effect |
| --- | --- | --- |
| `EcAuroraBackdrop` | `EcBackdrop.aurora` | Layered flowing aurora ribbons |
| `EcBirdsBackdrop` | `EcBackdrop.birds` | Flocking birds with wing-flap animation |
| `EcBokehBackdrop` | `EcBackdrop.bokeh` | Soft drifting out-of-focus light circles |
| `EcCausticsBackdrop` | `EcBackdrop.caustics` | Underwater light refraction caustics |
| `EcDnaHelixBackdrop` | `EcBackdrop.dnaHelix` | Rotating double-helix strands |
| `EcFirefliesBackdrop` | `EcBackdrop.fireflies` | Gently pulsing wandering fireflies |
| `EcFlowFieldBackdrop` | `EcBackdrop.flowField` | Curl/Perlin-inspired particle flow trails |
| `EcGameOfLifeBackdrop` | `EcBackdrop.gameOfLife` | Conway's Game of Life cellular automaton |
| `EcHalftoneBackdrop` | `EcBackdrop.halftone` | Animated dot-matrix halftone wave |
| `EcLightningBackdrop` | `EcBackdrop.lightning` | Procedural branching lightning bolts |
| `EcLissajousBackdrop` | `EcBackdrop.lissajous` | Harmonic Lissajous curve ribbons |
| `EcLowPolyBackdrop` | `EcBackdrop.lowPoly` | Shifting triangulated low-poly mesh |
| `EcMatrixRainBackdrop` | `EcBackdrop.matrixRain` | Falling digital character rain |
| `EcMetaballsBackdrop` | `EcBackdrop.metaballs` | Organic merging metaball contours |
| `EcPetalsBackdrop` | `EcBackdrop.petals` | Tumbling drifting petals |
| `EcPlexusBackdrop` | `EcBackdrop.plexus` | Connected node-and-edge constellation |
| `EcRadarBackdrop` | `EcBackdrop.radar` | Rotating radar sweep with blips |
| `EcRainBackdrop` | `EcBackdrop.rain` | Slanted rain streaks with ground splashes |
| `EcRippleBackdrop` | `EcBackdrop.ripple` | Expanding concentric water ripples |
| `EcSnowBackdrop` | `EcBackdrop.snow` | Layered drifting snowfall |
| `EcStarfieldBackdrop` | `EcBackdrop.starfield` | Parallax twinkling starfield |
| `EcTopographicBackdrop` | `EcBackdrop.topographic` | Animated elevation contour lines |
| `EcTvNoiseBackdrop` | `EcBackdrop.tvNoise` | Retro CRT static noise |
| `EcWarpBackdrop` | `EcBackdrop.warp` | Hyperspace radial star warp |
| `EcWaveBackdrop` | `EcBackdrop.wave` | Layered sinusoidal ocean waves |

### Static Backdrops (3)

| Widget | Factory | Visual Effect |
| --- | --- | --- |
| `EcBlurBackdrop` | `EcBackdrop.blur` | Frosted-glass `BackdropFilter` blur + optional tint scrim |
| `EcGridBackdrop` | `EcBackdrop.grid` | Crisp architectural / blueprint coordinate grid |
| `EcVignetteBackdrop` | `EcBackdrop.vignette` | Soft radial edge-darkening vignette scrim |

---

## Installation

### From pub.dev (Recommended)

```bash
flutter pub add flutter_ec_backdrop
```

Or add it to your `pubspec.yaml`:

```yaml
dependencies:
  flutter_ec_backdrop: ^0.10.0
```

### From Git (Fallback)

```yaml
dependencies:
  flutter_ec_backdrop:
    git:
      url: https://github.com/lux-ok/flutter_ec_backdrop.git
      ref: v0.10.0
```

Then import the core library:

```dart
import 'package:flutter_ec_backdrop/flutter_ec_backdrop.dart';
```

---

## Quick Usage

### 1. Basic backdrop behind your UI

```dart
Stack(
  fit: StackFit.expand,
  children: [
    const EcAuroraBackdrop(),
    Center(child: Text('Hello World')),
  ],
)
```

Or use the unified `EcBackdrop` factory:

```dart
EcBackdrop.starfield(
  starCount: 120,
  speed: 0.8,
)
```

### 2. Playback control (`EcBackdropController`, `autoStart`, & fades)

```dart
final controller = EcBackdropController();

// Start hidden until needed (300ms fade-in/fade-out by default):
EcSnowBackdrop(
  controller: controller,
  autoStart: false,
  fadeInDuration: const Duration(milliseconds: 400),
  fadeOutDuration: const Duration(milliseconds: 200),
);

// Control playback anytime:
controller.start();   // Mounts (fading in if stopped) and plays
controller.pause();   // Freezes at the current frame
controller.stop();    // Fades out to transparent, unmounts, and resets
controller.restart(); // Resets to frame 0 and starts playing

// Observe status with fine-grained ValueListenableBuilder:
ValueListenableBuilder<EcBackdropStatus>(
  valueListenable: controller.statusListenable,
  builder: (context, status, _) => Text(status.name),
);
```

To synchronize opacity with sibling widgets via an outer `AnimatedOpacity` or `FadeTransition`, pass `fadeInDuration: Duration.zero, fadeOutDuration: Duration.zero` so no internal `AnimationController` or `FadeTransition` is created. Call `controller.start()` when starting the outer fade-in, and call `controller.stop()` inside `onEnd` after the outer fade-out completes (optionally calling `controller.pause()` at fade-out start).

Remember to call `controller.dispose()` in your `State.dispose()`.

### 3. Static frosted blur over content

```dart
Stack(
  fit: StackFit.expand,
  children: [
    const EcAuroraBackdrop(),
    const EcBlurBackdrop(sigmaX: 12, sigmaY: 12),
  ],
)
```

---

## Layout Containers (`EcBackdropBox` & `EcBackdropContainer`)

Instead of manually composing `SizedBox`, `Padding`, `DecoratedBox`, `ClipRRect`, and `Stack`, use one of the two standalone single-`RenderBox` host widgets. Both preserve each backdrop's internal `RepaintBoundary` so backdrop animations never repaint your `color`, `decoration`, `background`, or `child`.

| Widget | Aligned With | Key Properties |
| --- | --- | --- |
| `EcBackdropBox` | `SizedBox` | `width`, `height`, `padding`, `color`, `sizeBehavior`, `background`, `backdrop`, `child` (plus `.expand`, `.shrink`, `.square`, `.fromSize`) |
| `EcBackdropContainer` | `Container` | All `Container` properties (`alignment`, `padding`, `color`, `decoration`, `foregroundDecoration`, `width`, `height`, `constraints`, `margin`, `transform`, `transformAlignment`, `clipBehavior`) plus `sizeBehavior`, `background`, `backdrop`, `child` |

- **Sizing behavior (`EcBackdropSizeBehavior`)**: Aside from `sizeBehavior` (and the `background` / `backdrop` slots), layout behavior matches native `SizedBox` / `Container`. `backdrop` is always sized passively to fill the resulting box, and `padding` / `alignment` apply **only to `child`** (never to `background` or `backdrop`).
  - `.fallback` *(default)*: uses `child` (plus `padding`) when non-null; falls back to `background` (full-bleed, without `padding`) when `child` is `null`; falls back to native empty `SizedBox` / `Container` sizing when both are `null`.
  - `.child`: strictly uses `child` for sizing (ignores `background` when `child` is `null`).
  - `.background`: strictly uses `background` (full-bleed, without `padding`) for sizing; `child` is laid out inside the padded interior (and aligned when `alignment` is set on `EcBackdropContainer`).
- **Empty backdrop tip**: Just like `SizedBox` and `Container`, when neither `child` nor `background` is provided (or the selected slot is `null`), provide explicit dimensions (`width` / `height` / `constraints`, or tight/bounded parent constraints) to guarantee `backdrop` does not collapse.
- **Paint order (bottom → top)**: `color` / `decoration` → *(optional `clipBehavior` clip)* → `background` → `backdrop` → `child` → `foregroundDecoration`.
- **Hit-test order (top → bottom)**: `child` → `backdrop` → `background` (respecting `clipBehavior` when set on `EcBackdropContainer`).
- **Controller friendly**: Stopping a backdrop via `EcBackdropController.stop()` only hides/unmounts the `backdrop` slot; your `color`, `decoration`, `background`, and `child` stay intact.

### `EcBackdropBox` (minimal `SizedBox`-aligned host)

```dart
const EcBackdropBox(
  height: 160,
  padding: EdgeInsets.all(24),
  color: Color(0xFF0B1120),
  backdrop: EcBackdrop.aurora(),
  child: Center(child: Text('Hello World')),
)
```

### `EcBackdropContainer` (rounded card / full `Container`-aligned host)

```dart
EcBackdropContainer(
  decoration: BoxDecoration(
    color: const Color(0xFF0B1120),
    borderRadius: BorderRadius.circular(16),
  ),
  foregroundDecoration: BoxDecoration(
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: const Color(0x33FFFFFF)),
  ),
  clipBehavior: Clip.antiAlias,
  padding: const EdgeInsets.all(20),
  backdrop: const EcBackdrop.starfield(starCount: 80),
  child: const Text('Card Content'),
)
```

### Full-bleed `background` with overlaid `child` (`sizeBehavior: .background`)

```dart
EcBackdropContainer(
  sizeBehavior: EcBackdropSizeBehavior.background,
  alignment: AlignmentDirectional.bottomStart,
  padding: const EdgeInsets.all(16),
  background: const AspectRatio(
    aspectRatio: 16 / 9,
    child: ColoredBox(color: Color(0xFF1E293B)),
  ),
  backdrop: const EcBackdrop.vignette(),
  child: const Text('Overlay Title'),
)
```

> **Tip**: When adding Material `InkWell` ripples inside an `EcBackdropContainer`, wrap the interactive `child` in `Material(type: MaterialType.transparency)` so the splash paints above the backdrop.

---

## Running the Interactive Demo Locally

The full 28-backdrop interactive gallery lives in `demo/` and is configured for all 6 Flutter platforms (Android, iOS, macOS, Windows, Linux, and Web):

```bash
cd demo
flutter pub get
flutter run          # or specify a target: -d chrome, -d linux, -d macos, -d windows
```

For a minimal pure-Dart `pub.dev` snippet (`EcBackdrop.birds` + optional `EcBackdropController` lifecycle management), see [`example/lib/main.dart`](example/lib/main.dart).

---

## Built-in Interactive Demo Widgets

If you want to preview or fine-tune backdrop parameters directly inside your own app or sandbox screens, you can opt into the separate demo barrel:

```dart
import 'package:flutter_ec_backdrop/demo.dart';

// Embed any of the 28 standalone interactive demos:
const EcAuroraDemo()

// Or host a single frame and swap models via kEcBackdropDemos / ValueNotifier:
// EcBackdropDemoFrame(demo: activeDemoNotifier)

// Or pick individual Material playback controls wired to your controller:
// EcBackdropControllerBar(controller: controller)
// EcBackdropPlayPauseButton(controller: controller)
// EcBackdropStopButton(controller: controller)
// EcBackdropRestartButton(controller: controller)
// EcBackdropStatusIndicator(controller: controller)
```

> **Note**: Importing `package:flutter_ec_backdrop/demo.dart` brings in `package:material_ui/material_ui.dart` for the interactive controls and settings panel. If you only import `package:flutter_ec_backdrop/flutter_ec_backdrop.dart`, your app stays completely free of Material UI.

---

## Contributing

- **Direct commits to `main` are prohibited** (enforced by branch protection).
- Please base all feature branches and Pull Requests on **`dev`**.
- All new or refactored backdrops **must strictly follow the [EcBackdrop Design Guide](doc/ec_backdrop_design_guide.md)** (zero-allocation hot paths, `RepaintBoundary` isolation, idle `Ticker` disposal, zero Material or third-party dependencies in core, unified playback control, Dartdoc, demo widget, and tests).
- See [CONTRIBUTING.md](CONTRIBUTING.md) for the full contribution workflow, new-backdrop checklist, and pre-PR verification commands.
- Before opening a PR, make sure `dart format`, `flutter analyze`, and `flutter test` pass with zero issues.

---

## License

MIT License — see [LICENSE](LICENSE) for details.
