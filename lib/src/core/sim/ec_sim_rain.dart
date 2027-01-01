// ec_sim_rain.dart

/// Pure-Dart defaults and zero-allocation slanted parallax rainfall and
/// ground-splash pool simulation.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../math/ec_math_common.dart';

/// Canonical default parameter values for [EcSimRain].
abstract final class EcSimRainDefaults {
  /// Default number of falling raindrop streaks.
  static const int dropCount = 95;

  /// Default base rain streak ARGB integer.
  static const int color = 0x9993C5FD;

  /// Default ground splash ripple ARGB integer.
  static const int splashColor = 0x66BAE6FD;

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

  double _width = 0.0;
  double _height = 0.0;
  bool _initialized = false;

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

    if (_width > 0.0 && _height > 0.0) {
      for (var i = 0; i < n; i++) {
        x[i] *= _width;
        y[i] *= _height;
      }
      _initialized = true;
    } else {
      _initialized = false;
    }
  }

  /// Rebuilds drop buffers and clears active splashes deterministically.
  void reallocate({required int count, required int seed}) {
    _initBuffers(count, seed);
  }

  /// Syncs simulation bounds with logical viewport dimensions [width] by
  /// [height].
  void ensureSize(double width, double height) {
    if (width <= 0.0 || height <= 0.0) return;
    if (!_initialized) {
      for (var i = 0; i < count; i++) {
        x[i] *= width;
        y[i] *= height;
      }
      _width = width;
      _height = height;
      _initialized = true;
      return;
    }
    if (width == _width && height == _height) return;
    final sx = width / _width;
    final sy = height / _height;
    for (var i = 0; i < count; i++) {
      x[i] *= sx;
      y[i] *= sy;
    }
    _width = width;
    _height = height;
  }

  /// Advances falling raindrops and active ground splash rings by [dt] seconds.
  void step({
    required double dt,
    required double speed,
    required double angle,
    required bool showSplashes,
  }) {
    if (!_initialized || _width <= 0.0 || _height <= 0.0) return;

    final w = _width;
    final h = _height;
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
}
