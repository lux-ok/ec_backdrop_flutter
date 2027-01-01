// ec_sim_matrix_rain.dart

/// Pure-Dart defaults and typed-data simulation for falling digital rain
/// streaks.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';

/// Canonical default parameter values for [EcSimMatrixRain].
abstract final class EcSimMatrixRainDefaults {
  /// Default neon streak color.
  static const EcSimArgb color = EcSimArgb(0xFF34D399);

  /// Default global opacity multiplier.
  static const double opacity = 0.65;

  /// Default number of falling rain columns.
  static const int columnCount = 28;

  /// Default fall speed multiplier.
  static const double speed = 1.0;

  /// Default stroke width in logical pixels.
  static const double strokeWidth = 2.0;

  /// Default deterministic random seed.
  static const int seed = 7;

  /// Number of brightness buckets used to batch leading head dots.
  static const int headBucketCount = 4;
}

/// Zero-allocation typed-data simulation for vertical digital rain streaks.
class EcSimMatrixRain {
  /// Creates a simulation for [count] columns seeded with [seed].
  EcSimMatrixRain({required int count, required int seed}) {
    reallocate(count: count, seed: seed);
  }

  /// Number of brightness buckets for head dots.
  static const int headBucketCount = EcSimMatrixRainDefaults.headBucketCount;

  /// Accumulated simulation time scaled by speed.
  double time = 0.0;

  /// Current number of rain columns.
  late int count;

  /// Normalized horizontal column positions in `[0.01, 0.99]`.
  late Float64List xRatio;

  /// Initial cycle phase offsets in `[0, 1)`.
  late Float64List phase;

  /// Per-column normalized fall velocities.
  late Float64List velocity;

  /// Per-column trail length ratios relative to viewport height.
  late Float64List lengthRatio;

  /// Per-column brightness multipliers in `[0.45, 1.0]`.
  late Float64List brightness;

  /// Assigned brightness bucket index for each column head.
  late Uint8List headBucket;

  /// Packed triangle vertex positions (`count * 24` floats) for triangle-batch
  /// rendering.
  late Float32List trailPositions;

  /// Per-column logical X coordinate populated by [computeFrame].
  late Float32List colX;

  /// Per-column tail Y coordinate populated by [computeFrame].
  late Float32List colTailY;

  /// Per-column mid-gradient Y coordinate populated by [computeFrame].
  late Float32List colMidY;

  /// Per-column head Y coordinate populated by [computeFrame].
  late Float32List colHeadY;

  /// Contiguous `(x, y)` head dot coordinates grouped by brightness bucket.
  late List<Float32List> headBucketPoints;

  /// Scratch write cursors for [headBucketPoints].
  final Int32List headBucketCursors = Int32List(headBucketCount);

  /// Rebuilds all column buffers deterministically for [count] and [seed].
  void reallocate({required int count, required int seed}) {
    this.count = count;
    xRatio = Float64List(count);
    phase = Float64List(count);
    velocity = Float64List(count);
    lengthRatio = Float64List(count);
    brightness = Float64List(count);
    headBucket = Uint8List(count);
    trailPositions = Float32List(count * 24);
    colX = Float32List(count);
    colTailY = Float32List(count);
    colMidY = Float32List(count);
    colHeadY = Float32List(count);

    final rng = math.Random(seed);
    final totals = Int32List(headBucketCount);

    for (var i = 0; i < count; i++) {
      final baseX = (i + 0.5) / count;
      final jitter = (rng.nextDouble() - 0.5) * (0.45 / count);
      final bright = 0.45 + rng.nextDouble() * 0.55;
      xRatio[i] = (baseX + jitter).clamp(0.01, 0.99);
      phase[i] = rng.nextDouble();
      velocity[i] = 0.22 + rng.nextDouble() * 0.42;
      lengthRatio[i] = 0.14 + rng.nextDouble() * 0.26;
      brightness[i] = bright;

      final b = (((bright - 0.45) / 0.55) * headBucketCount).floor().clamp(
        0,
        headBucketCount - 1,
      );
      headBucket[i] = b;
      totals[b]++;
    }

    headBucketPoints = List<Float32List>.generate(
      headBucketCount,
      (b) => Float32List(totals[b] * 2),
      growable: false,
    );
  }

  /// Advances simulation time by [dt] scaled by [speed].
  void step(double dt, {required double speed}) {
    time += dt * speed;
  }

  /// Resets simulation time back to `0.0`.
  void reset() {
    time = 0.0;
  }

  /// Updates [colX], [colTailY], [colMidY], [colHeadY], [trailPositions], and
  /// [headBucketPoints] for the current [time] and viewport dimensions.
  void computeFrame({
    required double width,
    required double height,
    required double strokeWidth,
  }) {
    if (width <= 0.0 || height <= 0.0 || count <= 0) return;

    final t = time;
    final hw = strokeWidth * 0.5;
    final n = count;
    final pos = trailPositions;
    final cursors = headBucketCursors;

    cursors.fillRange(0, headBucketCount, 0);

    var p = 0;
    for (var i = 0; i < n; i++) {
      final length = height * lengthRatio[i];
      final totalTravel = height + length;
      final headY = ((phase[i] + t * velocity[i]) % 1.0) * totalTravel;
      final tailY = headY - length;
      final midY = tailY + length * 0.72;
      final x = xRatio[i] * width;
      final xL = x - hw;
      final xR = x + hw;

      colX[i] = x;
      colTailY[i] = tailY;
      colMidY[i] = midY;
      colHeadY[i] = headY;

      // Tri 1: (xL, tailY), (xR, tailY), (xR, midY)
      pos[p++] = xL;
      pos[p++] = tailY;
      pos[p++] = xR;
      pos[p++] = tailY;
      pos[p++] = xR;
      pos[p++] = midY;

      // Tri 2: (xL, tailY), (xR, midY), (xL, midY)
      pos[p++] = xL;
      pos[p++] = tailY;
      pos[p++] = xR;
      pos[p++] = midY;
      pos[p++] = xL;
      pos[p++] = midY;

      // Tri 3: (xL, midY), (xR, midY), (xR, headY)
      pos[p++] = xL;
      pos[p++] = midY;
      pos[p++] = xR;
      pos[p++] = midY;
      pos[p++] = xR;
      pos[p++] = headY;

      // Tri 4: (xL, midY), (xR, headY), (xL, headY)
      pos[p++] = xL;
      pos[p++] = midY;
      pos[p++] = xR;
      pos[p++] = headY;
      pos[p++] = xL;
      pos[p++] = headY;

      final b = headBucket[i];
      final idx = cursors[b];
      final buf = headBucketPoints[b];
      buf[idx] = x;
      buf[idx + 1] = headY;
      cursors[b] = idx + 2;
    }
  }
}
