// ec_sim_halftone.dart

/// Pure-Dart defaults and tiered wave-field simulation for halftone dot
/// matrices.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';

/// Canonical default parameter values for [EcSimHalftone].
abstract final class EcSimHalftoneDefaults {
  /// Default center-to-center spacing in logical pixels.
  static const double spacing = 18.0;

  /// Default minimum dot radius at wave troughs.
  static const double minRadius = 1.0;

  /// Default maximum dot radius at wave crests.
  static const double maxRadius = 6.2;

  /// Default primary trough dot color.
  static const EcSimArgb color = EcSimArgb(0x7038BDF8);

  /// Default secondary crest dot color.
  static const EcSimArgb secondaryColor = EcSimArgb(0x99818CF8);

  /// Default wave propagation speed multiplier.
  static const double speed = 1.2;

  /// Default spatial frequency of the 2D interference wave.
  static const double frequency = 0.022;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;

  /// Number of quantization buckets used for batched rendering.
  static const int bucketCount = 16;
}

/// Zero-allocation halftone dot-matrix simulation with wave-tier bucketing.
class EcSimHalftone {
  /// Number of quantization buckets.
  static const int bucketCount = EcSimHalftoneDefaults.bucketCount;

  /// Accumulated simulation time scaled by speed.
  double time = 0.0;

  double _cachedWidth = -1.0;
  double _cachedHeight = -1.0;
  double _cachedSpacing = -1.0;
  int _total = 0;

  Float32List _dotX = Float32List(0);
  Float32List _dotY = Float32List(0);
  Uint8List _dotBucket = Uint8List(0);

  /// Packed `(x, y)` coordinates grouped contiguously by bucket.
  Float32List packedPoints = Float32List(0);

  /// Number of visible dots inside each bucket.
  final Int32List bucketCounts = Int32List(bucketCount);

  /// Starting float offset inside [packedPoints] for each bucket.
  final Int32List bucketOffsets = Int32List(bucketCount);

  final Int32List _bucketCursors = Int32List(bucketCount);

  /// Representative normalized wave value in `(0, 1)` for [bucket].
  static double bucketWave(int bucket) => (bucket + 0.5) / bucketCount;

  /// Representative rendered dot diameter for [bucket].
  static double bucketDiameter(
    int bucket, {
    required double minRadius,
    required double maxRadius,
  }) => math.max(
    0.3,
    (minRadius + (maxRadius - minRadius) * bucketWave(bucket)) * 2.0,
  );

  /// Advances simulation time by [dt] scaled by [speed].
  void step(double dt, {required double speed}) {
    time += dt * speed;
  }

  /// Resets simulation time back to `0.0`.
  void reset() {
    time = 0.0;
  }

  void _ensureGrid(double width, double height, double spacing) {
    if (_cachedWidth == width &&
        _cachedHeight == height &&
        _cachedSpacing == spacing) {
      return;
    }
    _cachedWidth = width;
    _cachedHeight = height;
    _cachedSpacing = spacing;

    final cols = (width / spacing).ceil();
    final rows = (height / spacing).ceil();
    final total = cols * rows;
    _total = total;

    if (_dotX.length != total) {
      _dotX = Float32List(total);
      _dotY = Float32List(total);
      _dotBucket = Uint8List(total);
      packedPoints = Float32List(total * 2);
    }

    final offsetX = (width - (cols - 1) * spacing) * 0.5;
    final offsetY = (height - (rows - 1) * spacing) * 0.5;
    var idx = 0;
    for (var row = 0; row < rows; row++) {
      final y = offsetY + row * spacing;
      for (var col = 0; col < cols; col++) {
        _dotX[idx] = offsetX + col * spacing;
        _dotY[idx] = y;
        idx++;
      }
    }
  }

  /// Evaluates the 2D interference wave and packs visible dots per bucket.
  void computeFrame({
    required double width,
    required double height,
    required double spacing,
    required double minRadius,
    required double maxRadius,
    required double frequency,
  }) {
    if (width <= 0.0 || height <= 0.0) {
      bucketCounts.fillRange(0, bucketCount, 0);
      return;
    }

    _ensureGrid(width, height, spacing);

    final t = time;
    final rRange = maxRadius - minRadius;
    final t1 = t * 2.1;
    final t2 = t * 1.6;
    final total = _total;

    bucketCounts.fillRange(0, bucketCount, 0);

    // Pass 1: assign each visible dot to a wave tier and count bucket sizes.
    for (var i = 0; i < total; i++) {
      final wx = _dotX[i] * frequency;
      final wy = _dotY[i] * frequency;
      final w1 = math.sin(wx * 0.9 + wy * 0.7 - t1);
      final w2 = math.cos(wx * 0.6 - wy * 1.05 + t2);
      final wave = 0.5 + 0.25 * (w1 + w2);
      final r = minRadius + rRange * wave;
      if (r <= 0.15) {
        _dotBucket[i] = 255;
        continue;
      }
      final b = (wave * bucketCount).floor().clamp(0, bucketCount - 1);
      _dotBucket[i] = b;
      bucketCounts[b]++;
    }

    // Prefix sum in float-element units (2 floats per point).
    var running = 0;
    for (var b = 0; b < bucketCount; b++) {
      bucketOffsets[b] = running;
      _bucketCursors[b] = running;
      running += bucketCounts[b] * 2;
    }

    // Pass 2: scatter coordinates into contiguous per-bucket slices.
    for (var i = 0; i < total; i++) {
      final b = _dotBucket[i];
      if (b == 255) continue;
      final dst = _bucketCursors[b];
      packedPoints[dst] = _dotX[i];
      packedPoints[dst + 1] = _dotY[i];
      _bucketCursors[b] = dst + 2;
    }
  }
}
