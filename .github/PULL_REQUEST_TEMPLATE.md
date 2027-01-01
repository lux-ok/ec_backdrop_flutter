## Summary

<!-- Describe what this PR changes and why. -->

## Checklist

- [ ] Target branch is `dev` (not `main`)
- [ ] Complies with [EcBackdrop Design Guide](doc/ec_backdrop_design_guide.md) (no per-frame `setState`, `RepaintBoundary` isolation, idle `Ticker` disposal, zero-allocation hot paths)
- [ ] Core library (`lib/src/backdrop/ec_*.dart`) introduces no Material or third-party imports
- [ ] Exported via `EcBackdrop` factory & `lib/ec_backdrop_flutter.dart`, with interactive demo added in `demo/lib/src/demo/` (if adding/changing a backdrop)
- [ ] Dartdoc comments updated (`dart doc` has 0 warnings) and tests added (`speed: 0.0` `pumpAndSettle()`, `autoStart: false`, controller lifecycle)
- [ ] `dart format`, `flutter analyze`, and `flutter test` pass for root package, `example/`, and `demo/`
