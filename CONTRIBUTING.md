# Contributing to `flutter_ec_backdrop`

Thank you for contributing. This package prioritizes low runtime overhead and strict architectural consistency, so please review the requirements below before opening a Pull Request.

## Branching & PR Workflow

- **Direct commits to `main` are blocked** by branch protection.
- Create feature branches from **`dev`** and open all Pull Requests targeting **`dev`**.
- Keep PRs focused and ensure CI (`Format, Analyze & Test`) passes.

## Design Standards (Required)

Every new or refactored backdrop **must** comply with the [EcBackdrop Design Guide](doc/ec_backdrop_design_guide.md) (also available in [繁體中文](doc/ec_backdrop_design_guide.zh-Hant.md)).

Key non-negotiables:

- No per-frame `setState()`; drive animation via `ValueNotifier` or `ChangeNotifier` with `Ticker`.
- Wrap animated backdrops in `RepaintBoundary(child: ClipRect(child: CustomPaint(...)))`.
- Dispose the `Ticker` completely in idle mode (`speed == 0.0`, `autoStart: false`, `pause()`, or `stop()`).
- Zero allocations in `paint()` and particle hot loops (typed-data SoA buffers, reused `Path`/`Paint`, no `MaskFilter.blur` or `saveLayer` per particle).
- Core library (`lib/flutter_ec_backdrop.dart`, `lib/src/backdrop/ec_*.dart`) must not import `material_ui`, `flutter/material.dart`, or any third-party package.
- Animated effects accept `EcBackdropController? controller` and `bool autoStart = true` and use `EcBackdropTickerMixin`.
- Complete `///` Dartdoc with zero warnings, plus widget and lifecycle tests.

## New Backdrop Integration Checklist

1. Add the core widget in `lib/src/backdrop/ec_<name>_backdrop.dart` using a Dart 3 `class const` primary constructor.
2. Add an alphabetical `const factory EcBackdrop.<name>(...) = Ec<Name>Backdrop;` in `lib/src/backdrop/ec_backdrop.dart` and export the file alphabetically in `lib/flutter_ec_backdrop.dart`.
3. Add an interactive demo in `lib/src/demo/widgets/ec_<name>_demo.dart`, export it in `lib/demo.dart`, and register it in `kEcBackdropDemos` (`lib/src/demo/ec_backdrop_demo_catalog.dart`).
4. Add tests in `test/` covering multi-frame rendering, dynamic parameter/size updates, `speed: 0.0` `pumpAndSettle()`, and (for animated effects) `autoStart: false` + `EcBackdropController` lifecycle.
5. Update the backdrop table in `README.md`.

## Pre-PR Verification Commands

Run these locally before opening a PR (matches `.github/workflows/ci.yml`):

```bash
dart format --output=none --set-exit-if-changed lib/ test/ example/lib/ example/test/ demo/lib/ demo/test/
flutter analyze
flutter test
(cd example && flutter analyze && flutter test)
(cd demo && flutter analyze && flutter test)
dart doc
```
