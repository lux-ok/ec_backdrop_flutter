// ec_sim_petals.dart

/// Pure-Dart defaults, silhouette shape enum, and zero-allocation 3D tumbling
/// falling petals simulation.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';
import '../math/ec_math_buffers.dart';

/// Built-in petal / leaf shapes rendered by [EcSimPetals].
enum EcPetalShape {
  /// Soft notched sakura cherry-blossom petal.
  sakura,

  /// Tapered organic autumn leaf.
  leaf,

  /// Crisp geometric diamond confetti petal.
  diamond,
}

/// Canonical default parameter values for [EcSimPetals].
abstract final class EcSimPetalsDefaults {
  /// Default number of falling petals.
  static const int petalCount = 42;

  /// First default petal palette color.
  static const EcSimArgb color0 = EcSimArgb(0xE6FBCFE8);

  /// Second default petal palette color.
  static const EcSimArgb color1 = EcSimArgb(0xD9F9A8D4);

  /// Third default petal palette color.
  static const EcSimArgb color2 = EcSimArgb(0xCCF472B6);

  /// Default petal color palette.
  static const List<EcSimArgb> colors = <EcSimArgb>[color0, color1, color2];

  /// Default petal silhouette shape.
  static const EcPetalShape shape = .sakura;

  /// Default base petal length in logical pixels.
  static const double petalSize = 9.0;

  /// Default fall and tumble speed multiplier.
  static const double speed = 1.0;

  /// Default horizontal wind strength.
  static const double wind = 0.45;

  /// Default deterministic random seed.
  static const int seed = 37;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;
}

/// Zero-allocation 3D tumbling petal / leaf particle simulation with periodic
/// wind gusts.
class EcSimPetals {
  /// Creates a falling petals simulation for [count] petals seeded with [seed].
  EcSimPetals({
    required int count,
    required int colorCount,
    required int seed,
  }) {
    _initBuffers(count, colorCount, seed, resetTime: true);
  }

  /// Number of falling petals.
  late int count;

  /// Petal X positions in logical pixels (normalized `[0, 1)` before first
  /// [ensureSize]).
  late Float64List x;

  /// Petal Y positions in logical pixels (normalized `[0, 1)` before first
  /// [ensureSize]).
  late Float64List y;

  /// Parallax depth factors in `[0.4, 1.0)`.
  late Float64List depth;

  /// Petal yaw angles in radians.
  late Float64List yaw;

  /// Per-petal yaw angular velocities in radians per second.
  late Float64List yawSpeed;

  /// Petal pitch angles in radians (used for 3D foreshortening).
  late Float64List pitch;

  /// Per-petal pitch angular velocities in radians per second.
  late Float64List pitchSpeed;

  /// Per-petal lateral sway phase offsets in radians.
  late Float64List swayPhase;

  /// Assigned palette color indices.
  late Uint16List colorIndex;

  /// Depth-scaled petal lengths computed by [computeFrame].
  late Float64List renderSize;

  /// Forward basis X components computed by [computeFrame].
  late Float64List basisFx;

  /// Forward basis Y components computed by [computeFrame].
  late Float64List basisFy;

  /// Foreshortened right basis X components computed by [computeFrame].
  late Float64List basisRx;

  /// Foreshortened right basis Y components computed by [computeFrame].
  late Float64List basisRy;

  double _time = 0.0;
  final EcMathViewport2D _viewport = EcMathViewport2D();

  void _initBuffers(
    int n,
    int colorCount,
    int seed, {
    required bool resetTime,
  }) {
    count = n;
    if (resetTime) {
      _time = 0.0;
    }
    x = Float64List(n);
    y = Float64List(n);
    depth = Float64List(n);
    yaw = Float64List(n);
    yawSpeed = Float64List(n);
    pitch = Float64List(n);
    pitchSpeed = Float64List(n);
    swayPhase = Float64List(n);
    colorIndex = Uint16List(n);
    renderSize = Float64List(n);
    basisFx = Float64List(n);
    basisFy = Float64List(n);
    basisRx = Float64List(n);
    basisRy = Float64List(n);

    final rng = math.Random(seed);
    for (var i = 0; i < n; i++) {
      x[i] = rng.nextDouble();
      y[i] = rng.nextDouble();
      depth[i] = 0.4 + rng.nextDouble() * 0.6;
      yaw[i] = rng.nextDouble() * math.pi * 2.0;
      yawSpeed[i] =
          (rng.nextBool() ? 1.0 : -1.0) * (0.8 + rng.nextDouble() * 1.4);
      pitch[i] = rng.nextDouble() * math.pi * 2.0;
      pitchSpeed[i] = 1.6 + rng.nextDouble() * 2.2;
      swayPhase[i] = rng.nextDouble() * math.pi * 2.0;
      colorIndex[i] = colorCount > 0 ? rng.nextInt(colorCount) : 0;
    }

    _viewport.applyInitialScale(x, y, n);
  }

  /// Rebuilds all petal buffers deterministically without resetting elapsed
  /// time.
  void reallocate({
    required int count,
    required int colorCount,
    required int seed,
  }) {
    _initBuffers(count, colorCount, seed, resetTime: false);
  }

  /// Resets elapsed time to `0.0` and rebuilds all petal buffers.
  void reset({required int count, required int colorCount, required int seed}) {
    _initBuffers(count, colorCount, seed, resetTime: true);
  }

  /// Reassigns palette indices deterministically without resetting positions.
  void reassignColors(int colorCount, int seed) {
    ecSimAssignColorIndices(
      colorIndex,
      count: count,
      colorCount: colorCount,
      seed: seed,
      salt: 0x517CC1B7,
    );
  }

  /// Syncs simulation bounds with logical viewport dimensions [width] by
  /// [height].
  void ensureSize(double width, double height) {
    _viewport.ensureSize(width, height, x, y, count);
  }

  /// Advances petal fall, lateral wind gust drift, and 3D tumble angles by
  /// [dt] seconds.
  void step(double dt, {required double speed, required double wind}) {
    if (!_viewport.isReady) return;

    _time += dt * speed;
    final w = _viewport.width;
    final h = _viewport.height;
    // Gentle periodic wind gust modulation.
    final gust = wind * (0.7 + 0.5 * math.sin(_time * 0.65));

    for (var i = 0; i < count; i++) {
      final d = depth[i];
      final fall = (28.0 + 36.0 * d) * speed;
      final flutter = math.sin(_time * 1.8 + swayPhase[i]) * 24.0 * d * speed;
      final driftX = gust * 52.0 * d * speed + flutter;

      var nx = x[i] + driftX * dt;
      var ny = y[i] + fall * dt;

      if (ny > h + 18.0) {
        ny = -18.0;
      } else if (ny < -18.0) {
        ny = h + 18.0;
      }
      if (nx > w + 18.0) {
        nx -= w + 36.0;
      } else if (nx < -18.0) {
        nx += w + 36.0;
      }

      x[i] = nx;
      y[i] = ny;
      yaw[i] += yawSpeed[i] * dt * speed;
      pitch[i] += pitchSpeed[i] * dt * speed;
    }
  }

  /// Syncs viewport size and computes depth-scaled sizes and 3D-foreshortened
  /// local basis vectors for every petal.
  void computeFrame({
    required double width,
    required double height,
    required double petalSize,
  }) {
    if (width <= 0.0 || height <= 0.0) return;
    ensureSize(width, height);
    for (var i = 0; i < count; i++) {
      renderSize[i] = petalSize * (0.55 + 0.65 * depth[i]);
      final cy = math.cos(yaw[i]);
      final sy = math.sin(yaw[i]);
      // 3D pitch foreshortening along the petal's width axis (clamped so it
      // never collapses to a zero-width degenerate sliver).
      final tilt = math.cos(pitch[i]);
      final widthScale = tilt >= 0.0
          ? (0.18 + 0.82 * tilt)
          : (-0.18 + 0.82 * tilt);
      basisFx[i] = cy;
      basisFy[i] = sy;
      basisRx[i] = -sy * widthScale;
      basisRy[i] = cy * widthScale;
    }
  }
}
