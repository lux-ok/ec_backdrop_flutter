// ec_sim_caustics.dart

/// Pure-Dart defaults and Voronoi caustic ridge mesh evaluator.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';
import '../math/ec_math_common.dart';

/// Canonical default parameter values for [EcSimCaustics].
abstract final class EcSimCausticsDefaults {
  /// Default number of orbiting Voronoi caustic cells.
  static const int cellCount = 18;

  /// Default mid-tone caustic filament tint.
  static const EcSimArgb color = EcSimArgb(0xB338BDF8);

  /// Default peak caustic ridge highlight color.
  static const EcSimArgb highlightColor = EcSimArgb(0xE6E0F2FE);

  /// Default mesh sampling spacing in logical pixels.
  static const double resolution = 22.0;

  /// Default caustic shimmer speed multiplier.
  static const double speed = 0.7;

  /// Default ridge brightness / contrast multiplier.
  static const double intensity = 1.0;

  /// Default deterministic random seed.
  static const int seed = 83;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;
}

/// Zero-allocation Voronoi caustic light-web simulation and vertex-color mesh
/// generator.
class EcSimCaustics {
  /// Creates a Voronoi caustics simulation for [cellCount] orbiting cells
  /// seeded with [seed].
  EcSimCaustics({required int cellCount, required int seed}) {
    _initSeeds(cellCount, seed);
  }

  /// Number of orbiting Voronoi caustic cells.
  late int cellCount;

  /// Normalized cell anchor X coordinates in `[0, 1)`.
  late Float64List anchorX;

  /// Normalized cell anchor Y coordinates in `[0, 1)`.
  late Float64List anchorY;

  /// Normalized horizontal orbit radii.
  late Float64List orbitRx;

  /// Normalized vertical orbit radii.
  late Float64List orbitRy;

  /// Initial orbit phase angles in radians.
  late Float64List phase;

  /// Per-cell orbit angular frequency multipliers.
  late Float64List freq;

  /// Current cell seed X positions in logical pixels.
  late Float64List seedX;

  /// Current cell seed Y positions in logical pixels.
  late Float64List seedY;

  /// Accumulated simulation time in seconds.
  double time = 0.0;

  // Cached mesh buffers (reallocated only when viewport size/resolution change).
  double _width = 0.0;
  double _height = 0.0;
  double _resolution = 0.0;

  /// Column count of the cached triangular mesh.
  int cols = 0;

  /// Row count of the cached triangular mesh.
  int rows = 0;

  /// Interleaved `(x, y)` vertex coordinates in logical pixels.
  Float32List positions = Float32List(0);

  /// Packed `0xAARRGGBB` per-vertex colors populated by [computeFrame].
  Int32List colors = Int32List(0);

  /// Triangle vertex index buffer compatible with `Uint16List` vertex draws.
  Uint16List indices = Uint16List(0);

  void _initSeeds(int n, int seed) {
    cellCount = n;
    anchorX = Float64List(n);
    anchorY = Float64List(n);
    orbitRx = Float64List(n);
    orbitRy = Float64List(n);
    phase = Float64List(n);
    freq = Float64List(n);
    seedX = Float64List(n);
    seedY = Float64List(n);

    final rng = math.Random(seed);
    for (var i = 0; i < n; i++) {
      anchorX[i] = rng.nextDouble();
      anchorY[i] = rng.nextDouble();
      orbitRx[i] = 0.05 + rng.nextDouble() * 0.09;
      orbitRy[i] = 0.05 + rng.nextDouble() * 0.09;
      phase[i] = rng.nextDouble() * math.pi * 2.0;
      freq[i] = 0.7 + rng.nextDouble() * 0.8;
    }
  }

  /// Rebuilds cell orbit parameters deterministically without resetting [time].
  void reallocate({required int cellCount, required int seed}) {
    _initSeeds(cellCount, seed);
  }

  /// Resets [time] to `0.0` and rebuilds cell orbit parameters.
  void reset({required int cellCount, required int seed}) {
    time = 0.0;
    _initSeeds(cellCount, seed);
  }

  /// Advances simulation [time] by [dt] scaled by [speed].
  void step(double dt, {required double speed}) {
    time += dt * speed;
  }

  /// Ensures cached triangular mesh buffers match [width], [height], and
  /// [resolution].
  void ensureMesh(double width, double height, double resolution) {
    if (width <= 0.0 || height <= 0.0) {
      _width = 0.0;
      _height = 0.0;
      cols = 0;
      rows = 0;
      return;
    }
    if (width == _width && height == _height && resolution == _resolution) {
      return;
    }

    _width = width;
    _height = height;
    _resolution = resolution;

    // Keep vertex count within Uint16 index range (max 65535).
    cols = math.max(4, (_width / resolution).ceil().clamp(4, 180));
    rows = math.max(4, (_height / resolution).ceil().clamp(4, 180));
    final stride = cols + 1;
    final vCount = stride * (rows + 1);
    final stepX = _width / cols;
    final stepY = _height / rows;

    positions = Float32List(vCount * 2);
    colors = Int32List(vCount);
    indices = Uint16List(cols * rows * 6);

    var pIdx = 0;
    for (var r = 0; r <= rows; r++) {
      final y = r * stepY;
      for (var c = 0; c <= cols; c++) {
        positions[pIdx++] = c * stepX;
        positions[pIdx++] = y;
      }
    }

    var iIdx = 0;
    for (var r = 0; r < rows; r++) {
      final r0 = r * stride;
      final r1 = r0 + stride;
      for (var c = 0; c < cols; c++) {
        final tl = r0 + c;
        final tr = tl + 1;
        final bl = r1 + c;
        final br = bl + 1;
        indices[iIdx++] = tl;
        indices[iIdx++] = tr;
        indices[iIdx++] = br;
        indices[iIdx++] = tl;
        indices[iIdx++] = br;
        indices[iIdx++] = bl;
      }
    }
  }

  /// Updates orbiting Voronoi seed positions and writes packed `0xAARRGGBB`
  /// caustic ridge colors into [colors].
  void computeFrame({
    required double width,
    required double height,
    required double resolution,
    required EcSimArgb color,
    required EcSimArgb highlightColor,
    required double intensity,
  }) {
    ensureMesh(width, height, resolution);
    if (cols == 0 || rows == 0) return;

    final n = cellCount;
    final t = time;
    final sx = seedX;
    final sy = seedY;

    for (var i = 0; i < n; i++) {
      final a = t * freq[i] + phase[i];
      sx[i] = (anchorX[i] + math.cos(a) * orbitRx[i]) * width;
      sy[i] = (anchorY[i] + math.sin(a * 1.17) * orbitRy[i]) * height;
    }

    final pos = positions;
    final colBuf = colors;
    final vCount = (cols + 1) * (rows + 1);

    // Characteristic cell radius scales sharpness with canvas area & cellCount.
    final avgCellSpan = math.sqrt((width * height) / n);
    final invSharpness = 1.0 / (avgCellSpan * 0.24);

    final baseR = color.red.toDouble();
    final baseG = color.green.toDouble();
    final baseB = color.blue.toDouble();
    final baseA = color.alphaNormalized;

    final hiR = highlightColor.red.toDouble();
    final hiG = highlightColor.green.toDouble();
    final hiB = highlightColor.blue.toDouble();
    final hiA = highlightColor.alphaNormalized;

    for (var v = 0; v < vCount; v++) {
      final px = pos[v * 2];
      final py = pos[v * 2 + 1];

      var d1Sq = double.infinity;
      var d2Sq = double.infinity;

      for (var i = 0; i < n; i++) {
        final dx = px - sx[i];
        final dy = py - sy[i];
        final dSq = dx * dx + dy * dy;
        if (dSq < d1Sq) {
          d2Sq = d1Sq;
          d1Sq = dSq;
        } else if (dSq < d2Sq) {
          d2Sq = dSq;
        }
      }

      // Voronoi ridge proximity: 1.0 on exact cell border, 0.0 inside cells.
      final edgeDist = math.sqrt(d2Sq) - math.sqrt(d1Sq);
      final raw = ecMathClamp(1.0 - edgeDist * invSharpness, 0.0, 1.0);
      final ridge = ecMathClamp(raw * raw * intensity, 0.0, 1.0);

      // Blend from base water filament color to bright caustic highlight peak.
      final hiMix = ridge * ridge;
      final r = (baseR + (hiR - baseR) * hiMix).round().clamp(0, 255);
      final g = (baseG + (hiG - baseG) * hiMix).round().clamp(0, 255);
      final b = (baseB + (hiB - baseB) * hiMix).round().clamp(0, 255);
      final a = ((baseA + (hiA - baseA) * hiMix) * ridge * 255.0).round().clamp(
        0,
        255,
      );

      colBuf[v] = (a << 24) | (r << 16) | (g << 8) | b;
    }
  }
}
