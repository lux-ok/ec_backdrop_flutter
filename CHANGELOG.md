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
