// ec_sim_starfield.dart

/// Pure-Dart defaults and parallax twinkling starfield simulation.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';
import '../math/ec_math_common.dart';

/// Canonical default parameter values for [EcSimStarfield].
abstract final class EcSimStarfieldDefaults {
  /// Default number of stars.
  static const int starCount = 90;

  /// Default translucent white star color.
  static const EcSimArgb color = EcSimArgb(0xCCFFFFFF);

  /// Default parallax drift speed multiplier.
  static const double speed = 0.35;

  /// Default twinkling frequency multiplier.
  static const double twinkleSpeed = 1.4;

  /// Default maximum star radius in logical pixels.
  static const double maxRadius = 2.0;

  /// Whether bright foreground stars show cross glints by default.
  static const bool showGlint = true;

  /// Default deterministic random seed.
  static const int seed = 42;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;

  /// Number of intensity buckets used to batch cross-glint lines.
  static const int glintBucketCount = 3;
}

/// Zero-allocation parallax twinkling starfield simulation.
class EcSimStarfield {
  /// Creates a starfield simulation for [count] stars seeded with [seed].
  EcSimStarfield({required int count, required int seed}) {
    reallocate(count: count, seed: seed);
  }

  /// Number of cross-glint intensity buckets.
  static const int glintBucketCount = EcSimStarfieldDefaults.glintBucketCount;

  /// Unscaled elapsed simulation time in seconds so `speed` and `twinkleSpeed`
  /// remain independent.
  double time = 0.0;

  /// Number of stars.
  late int count;

  /// Normalized base X coordinates in `[0, 1)`.
  late Float64List x;

  /// Normalized base Y coordinates in `[0, 1)`.
  late Float64List y;

  /// Depth parallax factor in `[0.25, 1.0]`.
  late Float64List depth;

  /// Twinkle phase offsets in radians.
  late Float64List phase;

  /// Per-star twinkle frequency multipliers.
  late Float64List twinkleRate;

  /// Screen-space star X coordinates populated by [computeFrame].
  late Float64List starX;

  /// Screen-space star Y coordinates populated by [computeFrame].
  late Float64List starY;

  /// Screen-space star radii populated by [computeFrame].
  late Float64List starRadius;

  /// Per-star alpha multipliers in `[0.0, 1.0]` populated by [computeFrame].
  late Float64List starAlphaFactor;

  /// Cross-glint arm length populated by [computeFrame].
  late Float64List starGlintArm;

  /// Cross-glint bucket index (`255` indicates no glint for this star).
  late Uint8List starGlintBucket;

  /// Rebuilds all star buffers deterministically for [count] and [seed].
  void reallocate({required int count, required int seed}) {
    this.count = count;
    x = Float64List(count);
    y = Float64List(count);
    depth = Float64List(count);
    phase = Float64List(count);
    twinkleRate = Float64List(count);
    starX = Float64List(count);
    starY = Float64List(count);
    starRadius = Float64List(count);
    starAlphaFactor = Float64List(count);
    starGlintArm = Float64List(count);
    starGlintBucket = Uint8List(count);

    final rng = math.Random(seed);
    for (var i = 0; i < count; i++) {
      x[i] = rng.nextDouble();
      y[i] = rng.nextDouble();
      depth[i] = 0.25 + rng.nextDouble() * 0.75;
      phase[i] = rng.nextDouble() * math.pi * 2.0;
      twinkleRate[i] = 0.6 + rng.nextDouble() * 1.4;
    }
  }

  /// Advances unscaled elapsed time by [dt].
  void step(double dt) {
    time += dt;
  }

  /// Resets elapsed time back to `0.0`.
  void reset() {
    time = 0.0;
  }

  /// Computes positions, radii, alpha factors, and glint metadata for all
  /// stars.
  void computeFrame({
    required double width,
    required double height,
    required double speed,
    required double twinkleSpeed,
    required double maxRadius,
    required bool showGlint,
  }) {
    if (width <= 0.0 || height <= 0.0 || count <= 0) return;

    final t = time;
    final driftBase = t * speed * 0.04;
    final canTwinkle = twinkleSpeed > 0.0;

    for (var i = 0; i < count; i++) {
      final d = depth[i];
      final drift = driftBase * d;
      final nx = (x[i] + drift * 0.35) % 1.0;
      final ny = (y[i] - drift) % 1.0;
      starX[i] = nx * width;
      starY[i] = (ny < 0.0 ? ny + 1.0 : ny) * height;

      final twinkle = canTwinkle
          ? 0.4 +
                0.6 *
                    (0.5 +
                        0.5 *
                            math.sin(
                              t * twinkleSpeed * twinkleRate[i] + phase[i],
                            ))
          : 1.0;

      starAlphaFactor[i] = ecMathClamp(d * twinkle, 0.0, 1.0);
      final radius = maxRadius * (0.35 + 0.65 * d);
      starRadius[i] = radius;

      if (showGlint && d > 0.82 && twinkle > 0.72) {
        starGlintArm[i] = radius * 3.2 * twinkle;
        starGlintBucket[i] = (((twinkle - 0.72) / 0.28) * glintBucketCount)
            .floor()
            .clamp(0, glintBucketCount - 1);
      } else {
        starGlintArm[i] = 0.0;
        starGlintBucket[i] = 255;
      }
    }
  }
}
