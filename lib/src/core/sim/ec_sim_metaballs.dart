// ec_sim_metaballs.dart

/// Pure-Dart defaults and scalar potential field simulation for organic
/// metaballs.
library;

import 'dart:math' as math;
import 'dart:typed_data';

/// Canonical default parameter values for [EcSimMetaballs].
abstract final class EcSimMetaballsDefaults {
  /// Default number of metaball blobs.
  static const int ballCount = 7;

  /// First default blob gradient color ARGB integer.
  static const int color0 = 0x9938BDF8;

  /// Second default blob gradient color ARGB integer.
  static const int color1 = 0x99818CF8;

  /// Third default blob gradient color ARGB integer.
  static const int color2 = 0x99F472B6;

  /// Default minimum blob influence radius in logical pixels.
  static const double minRadius = 34.0;

  /// Default maximum blob influence radius in logical pixels.
  static const double maxRadius = 66.0;

  /// Default Marching Squares sampling cell size in logical pixels.
  static const double resolution = 10.0;

  /// Default iso-surface potential threshold.
  static const double threshold = 1.0;

  /// Whether blobs are filled by default.
  static const bool filled = true;

  /// Default contour stroke width when unfilled.
  static const double strokeWidth = 2.0;

  /// Default blob drift speed multiplier.
  static const double speed = 1.0;

  /// Default deterministic random seed.
  static const int seed = 71;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;
}

/// Zero-allocation metaball drift and scalar potential field evaluator.
class EcSimMetaballs {
  /// Creates a metaball simulation seeded with [seed].
  EcSimMetaballs({
    required int count,
    required double minRadius,
    required double maxRadius,
    required int seed,
  }) {
    _initBuffers(count, minRadius, maxRadius, seed);
  }

  /// Number of metaball blobs.
  late int count;

  /// Blob X coordinates in logical pixels (normalized `[0.15, 0.85]` before
  /// first [ensureSize]).
  late Float64List x;

  /// Blob Y coordinates in logical pixels (normalized `[0.15, 0.85]` before
  /// first [ensureSize]).
  late Float64List y;

  /// Blob X velocities in logical pixels per second.
  late Float64List vx;

  /// Blob Y velocities in logical pixels per second.
  late Float64List vy;

  /// Squared influence radii for each blob.
  late Float64List rSq;

  /// Flattened scalar field grid populated by [evaluateField].
  Float32List field = Float32List(0);

  /// Column count from the last [evaluateField].
  int cols = 0;

  /// Row count from the last [evaluateField].
  int rows = 0;

  /// Row stride (`cols + 1`) from the last [evaluateField].
  int stride = 0;

  /// Cell width in logical pixels from the last [evaluateField].
  double stepX = 0.0;

  /// Cell height in logical pixels from the last [evaluateField].
  double stepY = 0.0;

  /// Reusable scratch polygon X buffer for Marching Squares cell clipping.
  final Float64List polyX = Float64List(8);

  /// Reusable scratch polygon Y buffer for Marching Squares cell clipping.
  final Float64List polyY = Float64List(8);

  double _width = 0.0;
  double _height = 0.0;
  bool _initialized = false;

  void _initBuffers(int n, double minR, double maxR, int seed) {
    count = n;
    x = Float64List(n);
    y = Float64List(n);
    vx = Float64List(n);
    vy = Float64List(n);
    rSq = Float64List(n);

    final rng = math.Random(seed);
    for (var i = 0; i < n; i++) {
      x[i] = 0.15 + rng.nextDouble() * 0.7;
      y[i] = 0.15 + rng.nextDouble() * 0.7;
      final angle = rng.nextDouble() * math.pi * 2.0;
      final spd = 28.0 + rng.nextDouble() * 36.0;
      vx[i] = math.cos(angle) * spd;
      vy[i] = math.sin(angle) * spd;
      final r = minR + rng.nextDouble() * (maxR - minR);
      rSq[i] = r * r;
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

  /// Rebuilds all blob buffers deterministically.
  void reallocate({
    required int count,
    required double minRadius,
    required double maxRadius,
    required int seed,
  }) {
    _initBuffers(count, minRadius, maxRadius, seed);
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

  /// Advances blob positions with padded wall bounces by [dt] seconds.
  void step({required double dt, required double speed}) {
    if (!_initialized || _width <= 0.0 || _height <= 0.0) return;

    final w = _width;
    final h = _height;
    for (var i = 0; i < count; i++) {
      final pad = math.sqrt(rSq[i]) * 0.55;
      final minX = math.min(pad, w * 0.45);
      final maxX = math.max(w - pad, w * 0.55);
      final minY = math.min(pad, h * 0.45);
      final maxY = math.max(h - pad, h * 0.55);

      var nx = x[i] + vx[i] * speed * dt;
      var ny = y[i] + vy[i] * speed * dt;
      if (nx < minX) {
        nx = minX;
        vx[i] = vx[i].abs();
      } else if (nx > maxX) {
        nx = maxX;
        vx[i] = -vx[i].abs();
      }
      if (ny < minY) {
        ny = minY;
        vy[i] = vy[i].abs();
      } else if (ny > maxY) {
        ny = maxY;
        vy[i] = -vy[i].abs();
      }
      x[i] = nx;
      y[i] = ny;
    }
  }

  /// Samples the summed inverse-square potential field into [field].
  void evaluateField({
    required double width,
    required double height,
    required double resolution,
  }) {
    if (width <= 0.0 || height <= 0.0) {
      cols = 0;
      rows = 0;
      stride = 0;
      stepX = 0.0;
      stepY = 0.0;
      return;
    }

    ensureSize(width, height);

    cols = math.max(4, (width / resolution).ceil());
    rows = math.max(4, (height / resolution).ceil());
    stepX = width / cols;
    stepY = height / rows;
    stride = cols + 1;
    final totalPts = stride * (rows + 1);

    if (field.length < totalPts) {
      field = Float32List(totalPts);
    }

    final n = count;
    var fIdx = 0;
    for (var r = 0; r <= rows; r++) {
      final py = r * stepY;
      for (var c = 0; c <= cols; c++) {
        final px = c * stepX;
        var sum = 0.0;
        for (var i = 0; i < n; i++) {
          final dx = px - x[i];
          final dy = py - y[i];
          sum += rSq[i] / (dx * dx + dy * dy + 1.0);
        }
        field[fIdx++] = sum;
      }
    }
  }
}
