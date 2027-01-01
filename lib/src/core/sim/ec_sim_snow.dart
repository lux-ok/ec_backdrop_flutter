// ec_sim_snow.dart

/// Pure-Dart defaults and parallax snowfall simulation.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';

/// Canonical default parameter values for [EcSimSnow].
abstract final class EcSimSnowDefaults {
  /// Default number of snowflakes.
  static const int flakeCount = 80;

  /// Default translucent white flake color.
  static const EcSimArgb color = EcSimArgb(0xD9FFFFFF);

  /// Default fall speed multiplier.
  static const double speed = 0.6;

  /// Default horizontal wind drift multiplier.
  static const double wind = 0.25;

  /// Default maximum flake radius in logical pixels.
  static const double maxRadius = 3.2;

  /// Default deterministic random seed.
  static const int seed = 13;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;

  /// Number of depth buckets used for batched point rendering.
  static const int bucketCount = 6;
}

/// Zero-allocation depth-bucketed parallax snowfall simulation.
class EcSimSnow {
  /// Creates a snowfall simulation for [count] flakes seeded with [seed].
  EcSimSnow({required int count, required int seed}) {
    reallocate(count: count, seed: seed);
  }

  /// Number of depth buckets.
  static const int bucketCount = EcSimSnowDefaults.bucketCount;

  /// Accumulated simulation time scaled by speed.
  double time = 0.0;

  /// Number of snowflakes.
  late int count;

  /// Normalized base X coordinates in `[0, 1)`.
  late Float64List x;

  /// Normalized base Y coordinates in `[0, 1)`.
  late Float64List y;

  /// Depth parallax factor in `[0.25, 1.0]`.
  late Float64List depth;

  /// Sinusoidal sway phase offsets in radians.
  late Float64List phase;

  /// Depth-scaled horizontal sway amplitudes.
  late Float64List swayScale;

  /// Horizontal sway frequencies in radians per second.
  late Float64List swayFreq;

  /// Normalized vertical fall velocities.
  late Float64List fallSpeed;

  /// Depth bucket index per snowflake.
  late Uint8List bucket;

  /// Contiguous `(x, y)` coordinates grouped by depth bucket.
  late List<Float32List> bucketPoints;

  /// Scratch write cursors for [bucketPoints].
  final Int32List bucketCursors = Int32List(bucketCount);

  /// Representative normalized depth in `[0.25, 1.0]` for [bucket].
  static double bucketDepth(int bucket) =>
      0.25 + ((bucket + 0.5) / bucketCount) * 0.75;

  /// Representative flake diameter in logical pixels for [bucket].
  static double bucketDiameter(int bucket, double maxRadius) =>
      maxRadius * (0.3 + 0.7 * bucketDepth(bucket)) * 2.0;

  /// Whether [bucket] qualifies for soft concentric foreground halos.
  static bool isForegroundBucket(int bucket) => bucketDepth(bucket) > 0.72;

  /// Rebuilds all snowflake buffers deterministically for [count] and [seed].
  void reallocate({required int count, required int seed}) {
    this.count = count;
    x = Float64List(count);
    y = Float64List(count);
    depth = Float64List(count);
    phase = Float64List(count);
    swayScale = Float64List(count);
    swayFreq = Float64List(count);
    fallSpeed = Float64List(count);
    bucket = Uint8List(count);

    final rng = math.Random(seed);
    final totals = Int32List(bucketCount);

    for (var i = 0; i < count; i++) {
      final d = 0.25 + rng.nextDouble() * 0.75;
      x[i] = rng.nextDouble();
      y[i] = rng.nextDouble();
      depth[i] = d;
      phase[i] = rng.nextDouble() * math.pi * 2.0;
      final swayAmp = 0.012 + rng.nextDouble() * 0.025;
      swayScale[i] = swayAmp * d;
      swayFreq[i] = 0.7 + rng.nextDouble() * 1.1;
      fallSpeed[i] = 0.08 + 0.16 * d;

      final b = (((d - 0.25) / 0.75) * bucketCount).floor().clamp(
        0,
        bucketCount - 1,
      );
      bucket[i] = b;
      totals[b]++;
    }

    bucketPoints = List<Float32List>.generate(
      bucketCount,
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

  /// Computes screen-space flake positions into [bucketPoints].
  void computeFrame({
    required double width,
    required double height,
    required double wind,
  }) {
    if (width <= 0.0 || height <= 0.0 || count <= 0) return;

    final t = time;
    final windFactor = wind * 0.05;
    final cursors = bucketCursors;
    cursors.fillRange(0, bucketCount, 0);

    for (var i = 0; i < count; i++) {
      final ny = (y[i] + t * fallSpeed[i]) % 1.0;
      final sway = math.sin(t * swayFreq[i] + phase[i]) * swayScale[i];
      var nx = (x[i] + t * windFactor * depth[i] + sway) % 1.0;
      if (nx < 0.0) nx += 1.0;

      final b = bucket[i];
      final idx = cursors[b];
      final buf = bucketPoints[b];
      buf[idx] = nx * width;
      buf[idx + 1] = ny * height;
      cursors[b] = idx + 2;
    }
  }
}
