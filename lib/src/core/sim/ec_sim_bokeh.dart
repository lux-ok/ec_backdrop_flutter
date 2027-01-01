// ec_sim_bokeh.dart

/// Pure-Dart defaults, aperture shape enum, and zero-allocation bokeh disc
/// drift simulation.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';

/// Lens aperture shape rendered by [EcSimBokeh].
enum EcBokehShape {
  /// Soft circular lens bokeh disc with delicate rim highlight.
  circle,

  /// Six-blade hexagonal camera-aperture bokeh polygon.
  hexagon,
}

/// Canonical default parameter values for [EcSimBokeh].
abstract final class EcSimBokehDefaults {
  /// Default number of bokeh light discs.
  static const int count = 24;

  /// First default bokeh palette color ARGB integer.
  static const int color0 = 0x3838BDF8;

  /// Second default bokeh palette color ARGB integer.
  static const int color1 = 0x33F472B6;

  /// Third default bokeh palette color ARGB integer.
  static const int color2 = 0x33FBBF24;

  /// Fourth default bokeh palette color ARGB integer.
  static const int color3 = 0x33A78BFA;

  /// Default lens aperture shape.
  static const EcBokehShape shape = .circle;

  /// Default minimum disc radius in logical pixels.
  static const double minRadius = 18.0;

  /// Default maximum disc radius in logical pixels.
  static const double maxRadius = 56.0;

  /// Default drift and breathing speed multiplier.
  static const double speed = 0.6;

  /// Default deterministic random seed.
  static const int seed = 101;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;
}

/// Zero-allocation drifting bokeh disc simulation backed by flat [Float64List]
/// buffers.
class EcSimBokeh {
  /// Creates a bokeh simulation for [count] discs seeded with [seed].
  EcSimBokeh({
    required int count,
    required int colorCount,
    required double minRadius,
    required double maxRadius,
    required int seed,
  }) {
    _initBuffers(count, colorCount, minRadius, maxRadius, seed);
  }

  /// Number of bokeh light discs.
  late int count;

  /// Disc X positions in logical pixels (normalized `[0, 1)` before first
  /// [ensureSize]).
  late Float64List x;

  /// Disc Y positions in logical pixels (normalized `[0, 1)` before first
  /// [ensureSize]).
  late Float64List y;

  /// Disc X velocities in logical pixels per second.
  late Float64List vx;

  /// Disc Y velocities in logical pixels per second.
  late Float64List vy;

  /// Base disc radii in logical pixels.
  late Float64List radius;

  /// Per-disc breathing phase angles in radians.
  late Float64List phase;

  /// Per-disc aperture rotation angles in radians (used for hexagonal bokeh).
  late Float64List rotation;

  /// Assigned palette color indices.
  late Uint16List colorIndex;

  double _width = 0.0;
  double _height = 0.0;
  bool _initialized = false;

  void _initBuffers(int n, int colorCount, double minR, double maxR, int seed) {
    count = n;
    x = Float64List(n);
    y = Float64List(n);
    vx = Float64List(n);
    vy = Float64List(n);
    radius = Float64List(n);
    phase = Float64List(n);
    rotation = Float64List(n);
    colorIndex = Uint16List(n);

    final rng = math.Random(seed);
    for (var i = 0; i < n; i++) {
      x[i] = rng.nextDouble();
      y[i] = rng.nextDouble();
      final angle = rng.nextDouble() * math.pi * 2.0;
      final spd = 6.0 + rng.nextDouble() * 14.0;
      vx[i] = math.cos(angle) * spd;
      vy[i] = math.sin(angle) * spd;
      radius[i] = minR + rng.nextDouble() * (maxR - minR);
      phase[i] = rng.nextDouble() * math.pi * 2.0;
      rotation[i] = rng.nextDouble() * math.pi;
      colorIndex[i] = colorCount > 0 ? rng.nextInt(colorCount) : 0;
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

  /// Rebuilds all disc buffers deterministically for the given parameters.
  void reallocate({
    required int count,
    required int colorCount,
    required double minRadius,
    required double maxRadius,
    required int seed,
  }) {
    _initBuffers(count, colorCount, minRadius, maxRadius, seed);
  }

  /// Reassigns palette indices deterministically without resetting positions.
  void reassignColors(int colorCount, int seed) {
    ecSimAssignColorIndices(
      colorIndex,
      count: count,
      colorCount: colorCount,
      seed: seed,
      salt: 0x45D9F3B,
    );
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

  /// Advances disc drift and breathing phases by [dt] seconds.
  void step({required double dt, required double speed}) {
    if (!_initialized || _width <= 0.0 || _height <= 0.0) return;

    final w = _width;
    final h = _height;
    for (var i = 0; i < count; i++) {
      final r = radius[i];
      var nx = x[i] + vx[i] * speed * dt;
      var ny = y[i] + vy[i] * speed * dt;
      if (nx < -r) {
        nx += w + r * 2.0;
      } else if (nx > w + r) {
        nx -= w + r * 2.0;
      }
      if (ny < -r) {
        ny += h + r * 2.0;
      } else if (ny > h + r) {
        ny -= h + r * 2.0;
      }
      x[i] = nx;
      y[i] = ny;
      phase[i] += dt * speed * 1.1;
    }
  }
}
