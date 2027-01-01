# EcBackdrop TODO

## Pre-1.0 Milestone: `ec_sim_dart` Extraction & `ec_backdrop_jaspr` Parity

Goal: Complete the full pure-Dart `ec_sim_dart` extraction in a pre-1.0 release (`ec_backdrop_flutter` `0.11.0`), then build `ec_backdrop_jaspr` `v0.0.1` against it to test both packages side-by-side and resolve any API friction before locking `1.0.0`.

### Phase 1: Full `ec_sim_dart` Extraction (`ec_sim_dart` `0.1.0` + `ec_backdrop_flutter` `0.11.0`)

- [x] **Cross-platform API boundary audit across all 28 backdrops**:
  - [x] Finalize conversion boundaries for the 5 Flutter-only parameter types while keeping ergonomic native types in each framework:
    - `Color` / `List<Color>` → zero-cost `EcSimArgb` (`extension type const EcSimArgb(int value) implements int`) in core; native `Color` kept in Flutter & Jaspr.
    - `Axis` (`EcDnaHelixBackdrop.axis`) → `EcSimAxis` enum in core, mapped from Flutter `Axis`.
    - `AlignmentGeometry` (`EcRippleBackdrop.center`, `EcVignetteBackdrop.center`) → `EcSimAlignment` normalized `(x, y)` coordinates in `[-1.0, 1.0]` inside core.
    - `ui.TileMode` (`EcBlurBackdrop.tileMode`) → documented as Flutter-only (HTML/CSS `backdrop-filter` has no `TileMode`).
    - `EcBirdPainter` (`EcBirdsBackdrop.birdPainter`) → documented as platform-specific custom draw hook (`Canvas` in Flutter vs `CanvasRenderingContext2D` in Jaspr).
  - [x] Audit `lib/demo.dart` public export surface: moved `lib/demo.dart`, `lib/src/demo/`, and `test/ec_backdrop_demo_test.dart` into the standalone `demo/` app and removed `material_ui` from root `pubspec.yaml`.
  - [x] Clean up external-package references in `EcBackdrop` Dartdoc (`EcDrawerScrim`, `EcDrawer`, `EcFlexItem`).
- [x] **Scaffold pure-Dart `ec_sim_dart` core (zero `flutter` / `dart:ui` / `package:web` imports)**:
  - [x] Decide standalone package layout (standalone repo `ec_sim_dart`) and configure CI (`dart analyze`, `dart test`, `dart doc`). *(Migrated to `/home/admin/Projects/Dart/ec_sim_dart` with `test/core_purity_test.dart` layer guards.)*
  - [x] Move shared simulation enums into core and re-export from `ec_backdrop_flutter` without breaking existing imports:
    - In `ec_sim_dart`: `EcSimAxis`, `EcSimMotionStatus`, `EcBirdShape`, `EcBirdsBoundary`, `EcBokehShape`, `EcGridPattern`, `EcPetalShape`.
    - Kept in Flutter UI layer: `EcBackdropStatus` (bridged in `ec_backdrop_controller.dart`) and `EcBackdropSizeBehavior` (layout concept in `lib/src/widget/`).
  - [x] Extract pure-Dart color/opacity math (`EcSimArgb`, `ecSimScaleArgbOpacity`, `ecSimScaleArgbsOpacity`, `ecSimAssignColorIndices`) and canonical `EcSim*Defaults` constants & `EcSimArgb` palettes for all 28 simulations.
  - [x] Extract pure-Dart motion state machine (`EcSimMotionState`: `start`, `pause`, `stop`, `restart`, `toggle`, `resetRevision`, listener callbacks) with zero Flutter `ChangeNotifier`/`SchedulerBinding` dependency; adapt `EcBackdropController` in `ec_backdrop_flutter` on top of it.
- [x] **Extract all 28 backdrop algorithms, simulation engines, and defaults into `ec_sim_dart`**:
  - [x] Extract all 25 animated `EcSim*` engines (`step(double dt, ...)`, `computeFrame(...)`, `reset(...)`/`reallocate(...)`, SoA `Float64List`/`Float32List`/`Int32List` buffers, spatial hash, Marching Squares, noise, PRNG, viewport/segment helpers) and all 3 static models (`blur`, `grid`, `vignette`) into `ec_sim_dart/lib/src/sim/`.
  - [x] Do **not** abstract a generic Canvas wrapper; keep platform rendering thin and idiomatic (`Canvas` in Flutter, `CanvasRenderingContext2D` / CSS in Jaspr) while reading flat buffers directly from core.
  - [x] Add comprehensive pure-Dart `dart test` coverage in `ec_sim_dart/test/` (determinism via `seed`, `ensureSize`, `step(dt)`, `computeFrame`, `reset`, edge dimensions `0×0` & resize).
- [x] **Re-wire `ec_backdrop_flutter` onto `ec_sim_dart` & release `0.11.0`**:
  - [x] Update all 28 Flutter backdrops and `EcBackdropController` to consume `package:ec_sim_dart/ec_sim_dart.dart` (`^0.1.0` from pub.dev).
  - [x] Audit and deduplicate simulation and renderer logic (`EcMathViewport2D`, `EcMathSegmentBuffer`, unified `step`/`computeFrame`/`reset`/`reallocate`, rendering math moved into core, aligned `EcSim*Defaults` as single source of truth).
  - [x] Publish `ec_backdrop_flutter` `0.11.0` (depends on published `ec_sim_dart` `0.1.0`; `flutter_ec_backdrop` marked discontinued and replaced by `ec_backdrop_flutter`).

### Phase 2: `ec_backdrop_jaspr` `v0.0.1` & Cross-Platform Friction Testing

- [ ] **Scaffold `ec_backdrop_jaspr` (`v0.0.1`) depending on `ec_sim_dart`**:
  - [ ] Keep server-side rendering (SSR) and static generation safe (gate all `package:web` / DOM / Canvas2D access behind client execution).
  - [ ] Build the shared client animation runtime: `<canvas>` + `CanvasRenderingContext2D` + `window.requestAnimationFrame` + `ResizeObserver` + DPR scaling + idle loop teardown (`speed == 0.0`, `opacity == 0.0`, `pause`, `stop`).
  - [ ] Implement `EcBackdropController` adapter backed by `ec_sim_dart`'s `EcSimMotionState`, plus CSS `transition: opacity` fade-in/fade-out and `pointer-events: none` hit-test passthrough.
  - [ ] Implement CSS-based `EcBackdropBox` and `EcBackdropContainer` equivalents supporting `EcBackdropSizeBehavior` (`.fallback`, `.child`, `.background`), `background`, `backdrop`, and `child` layering.
- [ ] **Implement initial backdrops in `ec_backdrop_jaspr` & test alongside `ec_backdrop_flutter`**:
  - [ ] Start with representative categories (static CSS `blur`/`vignette`, gradient/orbital `aurora`, heavy SoA simulations such as `birds` & `metaballs`) and expand through the catalog.
  - [ ] Side-by-side compare defaults, motion speed, DPR crispness, resize behavior, `opacity: 0.0` idle shutdown, hit-test passthrough, and controller lifecycle between `ec_backdrop_flutter` and `ec_backdrop_jaspr`.
  - [ ] Log every API, naming, default-value, or core-engine friction point discovered across both platforms.

### Phase 3: Friction Fixes, Pre-1.0 Polish & `1.0.0` Release

- [ ] **Feed cross-platform findings back into `ec_sim_dart` and `ec_backdrop_flutter`**:
  - [ ] Apply any required core interface, parameter, or default-value adjustments while still on `0.x` (`ec_sim_dart` `0.1.x` / `ec_backdrop_flutter` `0.11.x`).
  - [ ] Dogfood `ec_backdrop_flutter` in real apps and verify no remaining breaking changes are needed.
- [ ] **Final `1.0.0` polish & release**:
  - [ ] Refresh `doc/screenshots/demo_panel.webp` to reflect the updated demo UI and consider showcasing `EcBackdropBox` in `example/lib/main.dart`.
  - [ ] Publish `ec_sim_dart` `1.0.0` and `ec_backdrop_flutter` `1.0.0`.

## Future Roadmap (Post-1.0)

### `ec_backdrop_jaspr` Full Feature Parity

- [ ] Complete all 28 backdrops in `ec_backdrop_jaspr` on top of `ec_sim_dart` and publish an interactive Jaspr web demo toward `ec_backdrop_jaspr` `1.0.0`.

### Optional `enhance` Sub-Library (Separate Barrel Export)

An opt-in higher-level layer exported separately from the core library, integrating related backdrops driven by domain logic (e.g., weather, mood).

- [ ] **Weather preset system (initial concept)**: Define a unified configuration that switches curated backdrop presets by condition and intensity level (for example, rain levels `1`–`5`).
  - [ ] Explore a two-layer model combining orthogonal dimensions with named presets:
    - Orthogonal axes: sky/lighting, cloud cover (`0`–`5`), precipitation type & intensity (`0`–`5`), wind (rain/snow angle & speed), and lightning frequency (`0`–`5`).
    - High-level semantic presets layered on top (e.g., `clear`, `partlyCloudy`, `lightRain`, `storm`, `blizzard`) while still allowing fine-tuning individual axes.
  - [ ] Design additional weather backdrops needed before implementation (e.g., sunlight with variable cloud cover, storm/wind).
  - [ ] Clarify how abstract conditions (such as storm intensity or sunlight + cloud cover) should be modeled and mapped to parameters.
  - [ ] Break down detailed weather and mood presets into dedicated design TODOs once definitions are finalized.
