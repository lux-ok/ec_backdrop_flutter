// ec_sim_rain.dart

/// Pure-Dart defaults and zero-allocation slanted parallax rainfall and
/// ground-splash pool simulation.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';
import '../math/ec_math_buffers.dart';
import '../math/ec_math_common.dart';

/// Canonical default parameter values for [EcSimRain].
abstract final class EcSimRainDefaults {
  /// Default number of falling raindrop streaks.
  static const int dropCount = 95;

  /// Default base rain streak color.
  static const EcSimArgb color = EcSimArgb(0x9993C5FD);

  /// Default ground splash ripple color.
  static const EcSimArgb splashColor = EcSimArgb(0x66BAE6FD);

  /// Default rainfall speed multiplier.
  static const double speed = 1.0;

  /// Default wind slant angle in radians.
  static const double angle = 0.18;

  /// Default foreground streak stroke width in logical pixels.
  static const double strokeWidth = 1.2;

  /// Whether elliptical ground splashes are enabled by default.
  static const bool showSplashes = true;

  /// Default deterministic random seed.
  static const int seed = 109;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;
}

/// Zero-allocation parallax rainfall simulation with a fixed ring-buffer pool
/// for ground-impact splash ripples.
class EcSimRain {
  /// Creates a rainfall simulation for [count] drops seeded with [seed].
  EcSimRain({required int count, required int seed}) {
    _initBuffers(count, seed);
  }

  /// Fixed capacity of the splash ripple ring buffer.
  static const int splashPoolSize = 24;

  /// Depth threshold separating foreground (`>`) and background streaks.
  static const double nearLayerThreshold = 0.62;

  /// Horizontal splash ellipse radius in logical pixels at normalized [age].
  static double splashRadiusX(double age) => 2.0 + age * 11.0;

  /// Vertical splash ellipse radius in logical pixels at normalized [age].
  static double splashRadiusY(double age) => 0.8 + age * 3.2;

  /// Normalized splash alpha multiplier in `[0.0, 1.0]` at normalized [age].
  static double splashAlphaFactor(double age) =>
      ecMathClamp(1.0 - age, 0.0, 1.0);

  /// Number of falling raindrop streaks.
  late int count;

  late math.Random _rng;

  /// Raindrop X positions in logical pixels (normalized `[0, 1)` before first
  /// [ensureSize]).
  late Float64List x;

  /// Raindrop Y positions in logical pixels (normalized `[0, 1)` before first
  /// [ensureSize]).
  late Float64List y;

  /// Parallax depth factors in `[0.3, 1.0)`.
  late Float64List depth;

  /// Streak lengths in logical pixels.
  late Float64List length;

  /// Ring-buffer splash center X coordinates in logical pixels.
  final Float64List splashX = Float64List(splashPoolSize);

  /// Ring-buffer splash center Y coordinates in logical pixels.
  final Float64List splashY = Float64List(splashPoolSize);

  /// Ring-buffer normalized splash ages (`>= 1.0` marks an inactive slot).
  final Float64List splashAge = Float64List(splashPoolSize);
  int _splashCursor = 0;

  /// Horizontal unit vector component for streak slant from [computeFrame].
  double streakDx = 0.0;

  /// Vertical unit vector component for streak slant from [computeFrame].
  double streakDy = 1.0;

  final EcMathViewport2D _viewport = EcMathViewport2D();

  void _initBuffers(int n, int seed) {
    count = n;
    _splashCursor = 0;
    _rng = math.Random(seed);
    x = Float64List(n);
    y = Float64List(n);
    depth = Float64List(n);
    length = Float64List(n);

    for (var i = 0; i < n; i++) {
      x[i] = _rng.nextDouble();
      y[i] = _rng.nextDouble();
      final d = 0.3 + _rng.nextDouble() * 0.7;
      depth[i] = d;
      length[i] = 10.0 + d * 18.0;
    }
    for (var s = 0; s < splashPoolSize; s++) {
      splashAge[s] = 1.0; // Inactive
    }

    _viewport.applyInitialScale(x, y, n);
  }

  /// Rebuilds drop buffers and clears active splashes deterministically.
  void reallocate({required int count, required int seed}) {
    _initBuffers(count, seed);
  }

  /// Resets drop buffers and clears active splashes deterministically.
  void reset({required int count, required int seed}) {
    reallocate(count: count, seed: seed);
  }

  /// Syncs simulation bounds with logical viewport dimensions [width] by
  /// [height].
  void ensureSize(double width, double height) {
    _viewport.ensureSize(width, height, x, y, count);
  }

  /// Advances falling raindrops and active ground splash rings by [dt] seconds.
  void step(
    double dt, {
    required double speed,
    required double angle,
    required bool showSplashes,
  }) {
    if (!_viewport.isReady) return;

    final w = _viewport.width;
    final h = _viewport.height;
    final dxFactor = math.sin(angle);
    final dyFactor = math.cos(angle);

    for (var i = 0; i < count; i++) {
      final d = depth[i];
      final v = (360.0 + 420.0 * d) * speed;
      var nx = x[i] + dxFactor * v * dt;
      var ny = y[i] + dyFactor * v * dt;

      if (ny > h + length[i]) {
        if (showSplashes && d > 0.55) {
          splashX[_splashCursor] = ecMathClamp(nx, 0.0, w);
          splashY[_splashCursor] = h - 4.0 - _rng.nextDouble() * 14.0;
          splashAge[_splashCursor] = 0.0;
          _splashCursor = (_splashCursor + 1) % splashPoolSize;
        }
        ny = -length[i] - _rng.nextDouble() * 30.0;
        nx = _rng.nextDouble() * (w + 120.0) - 60.0;
      } else if (nx < -60.0) {
        nx += w + 120.0;
      } else if (nx > w + 60.0) {
        nx -= w + 120.0;
      }

      x[i] = nx;
      y[i] = ny;
    }

    if (showSplashes) {
      for (var s = 0; s < splashPoolSize; s++) {
        if (splashAge[s] < 1.0) {
          splashAge[s] += dt * (2.6 * speed);
        }
      }
    }
  }

  /// Syncs viewport size and updates [streakDx]/[streakDy] for [angle].
  void computeFrame({
    required double width,
    required double height,
    required double angle,
  }) {
    if (width <= 0.0 || height <= 0.0) return;
    ensureSize(width, height);
    streakDx = math.sin(angle);
    streakDy = math.cos(angle);
  }
}
