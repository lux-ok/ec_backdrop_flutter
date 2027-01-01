// ec_sim_plexus.dart

/// Pure-Dart defaults and spatial-hash constellation network simulation.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';
import '../math/ec_math_buffers.dart';
import '../math/ec_math_spatial_hash.dart';

/// Canonical default parameter values for [EcSimPlexus].
abstract final class EcSimPlexusDefaults {
  /// Default number of network nodes.
  static const int nodeCount = 55;

  /// Default maximum edge connection distance in logical pixels.
  static const double maxDistance = 110.0;

  /// Default node dot color.
  static const EcSimArgb nodeColor = EcSimArgb(0xCC93C5FD);

  /// Default connecting edge color.
  static const EcSimArgb lineColor = EcSimArgb(0x8838BDF8);

  /// Default node dot radius in logical pixels.
  static const double nodeRadius = 2.2;

  /// Default edge stroke width in logical pixels.
  static const double strokeWidth = 1.0;

  /// Default node drift speed multiplier.
  static const double speed = 1.0;

  /// Default deterministic random seed.
  static const int seed = 41;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;

  /// Number of distance-alpha buckets used for batched edge drawing.
  static const int bucketCount = 4;
}

/// Zero-allocation drifting node-and-edge plexus network simulation.
class EcSimPlexus {
  /// Creates a plexus network simulation for [count] nodes seeded by [seed].
  EcSimPlexus({required int count, required int seed}) {
    _initBuffers(count, seed);
  }

  /// Number of distance-alpha edge buckets.
  static const int bucketCount = EcSimPlexusDefaults.bucketCount;

  /// Representative edge alpha multiplier in `(0, 1]` for [bucket].
  static double bucketAlphaFactor(int bucket) => (bucket + 0.65) / bucketCount;

  /// Number of network nodes.
  late int count;

  /// Node X coordinates in logical pixels (normalized `[0, 1)` before first
  /// [ensureSize]).
  late Float64List x;

  /// Node Y coordinates in logical pixels (normalized `[0, 1)` before first
  /// [ensureSize]).
  late Float64List y;

  /// Node X velocities in logical pixels per second.
  late Float64List vx;

  /// Node Y velocities in logical pixels per second.
  late Float64List vy;

  /// Interleaved `(x, y)` node coordinates populated by [computeFrame].
  late Float32List pointBuffer;

  /// Per-bucket interleaved `(x0, y0, x1, y1)` edge segment buffers.
  final List<EcMathSegmentBuffer> bucketEdges =
      List<EcMathSegmentBuffer>.generate(
        bucketCount,
        (_) => EcMathSegmentBuffer(64),
        growable: false,
      );

  final EcMathSpatialHashGrid _grid = EcMathSpatialHashGrid();
  final EcMathViewport2D _viewport = EcMathViewport2D();

  void _initBuffers(int n, int seed) {
    count = n;
    x = Float64List(n);
    y = Float64List(n);
    vx = Float64List(n);
    vy = Float64List(n);
    pointBuffer = Float32List(n * 2);

    final rng = math.Random(seed);
    for (var i = 0; i < n; i++) {
      x[i] = rng.nextDouble();
      y[i] = rng.nextDouble();
      final angle = rng.nextDouble() * math.pi * 2.0;
      final spd = 14.0 + rng.nextDouble() * 24.0;
      vx[i] = math.cos(angle) * spd;
      vy[i] = math.sin(angle) * spd;
    }

    _viewport.applyInitialScale(x, y, n);
  }

  /// Rebuilds node buffers deterministically for [count] and [seed].
  void reallocate({required int count, required int seed}) {
    _initBuffers(count, seed);
  }

  /// Resets node buffers deterministically.
  void reset({required int count, required int seed}) {
    reallocate(count: count, seed: seed);
  }

  /// Syncs simulation bounds with logical viewport dimensions [width] by
  /// [height].
  void ensureSize(double width, double height) {
    _viewport.ensureSize(width, height, x, y, count);
  }

  /// Advances node positions with wall reflection by [dt] seconds.
  void step(double dt, {required double speed}) {
    if (!_viewport.isReady) return;

    final w = _viewport.width;
    final h = _viewport.height;
    for (var i = 0; i < count; i++) {
      var nx = x[i] + vx[i] * speed * dt;
      var ny = y[i] + vy[i] * speed * dt;
      if (nx < 0.0) {
        nx = 0.0;
        vx[i] = vx[i].abs();
      } else if (nx > w) {
        nx = w;
        vx[i] = -vx[i].abs();
      }
      if (ny < 0.0) {
        ny = 0.0;
        vy[i] = vy[i].abs();
      } else if (ny > h) {
        ny = h;
        vy[i] = -vy[i].abs();
      }
      x[i] = nx;
      y[i] = ny;
    }
  }

  /// Populates [pointBuffer] and [bucketEdges] using [EcMathSpatialHashGrid].
  void computeFrame({
    required double width,
    required double height,
    required double maxDistance,
  }) {
    for (var b = 0; b < bucketCount; b++) {
      bucketEdges[b].clear();
    }
    if (width <= 0.0 || height <= 0.0 || maxDistance <= 0.0) return;

    ensureSize(width, height);

    final n = count;
    final pts = pointBuffer;
    for (var i = 0; i < n; i++) {
      pts[i * 2] = x[i];
      pts[i * 2 + 1] = y[i];
    }

    _grid.rebuild(
      width: width,
      height: height,
      cellSize: maxDistance,
      xs: x,
      ys: y,
      count: n,
    );

    final cellHead = _grid.cellHead;
    final nextItem = _grid.nextItem;
    final cols = _grid.cols;
    final rows = _grid.rows;
    final maxDistSq = maxDistance * maxDistance;
    final invMaxDist = 1.0 / maxDistance;

    for (var i = 0; i < n; i++) {
      final xi = x[i];
      final yi = y[i];
      final cx = _grid.cellX(xi);
      final cy = _grid.cellY(yi);

      final minY = cy > 0 ? cy - 1 : 0;
      final maxY = cy < rows - 1 ? cy + 1 : rows - 1;
      final minX = cx > 0 ? cx - 1 : 0;
      final maxX = cx < cols - 1 ? cx + 1 : cols - 1;

      for (var ny = minY; ny <= maxY; ny++) {
        final rowOffset = ny * cols;
        for (var nx = minX; nx <= maxX; nx++) {
          var j = cellHead[rowOffset + nx];
          while (j != -1) {
            if (j > i) {
              final dx = x[j] - xi;
              final dy = y[j] - yi;
              final distSq = dx * dx + dy * dy;
              if (distSq < maxDistSq) {
                final t = 1.0 - math.sqrt(distSq) * invMaxDist;
                var bucket = (t * bucketCount).floor();
                if (bucket >= bucketCount) bucket = bucketCount - 1;
                if (bucket < 0) bucket = 0;
                bucketEdges[bucket].add(xi, yi, x[j], y[j]);
              }
            }
            j = nextItem[j];
          }
        }
      }
    }
  }
}
