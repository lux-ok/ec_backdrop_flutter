// ec_sim_petals.dart

/// Pure-Dart defaults, silhouette shape enum, and zero-allocation 3D tumbling
/// falling petals simulation.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';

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

  /// First default petal palette color ARGB integer.
  static const int color0 = 0xE6FBCFE8;

  /// Second default petal palette color ARGB integer.
  static const int color1 = 0xD9F9A8D4;

  /// Third default petal palette color ARGB integer.
  static const int color2 = 0xCCF472B6;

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
    _initBuffers(count, colorCount, seed);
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

  double _time = 0.0;
  double _width = 0.0;
  double _height = 0.0;
  bool _initialized = false;

  void _initBuffers(int n, int colorCount, int seed) {
    count = n;
    _time = 0.0;
    x = Float64List(n);
    y = Float64List(n);
    depth = Float64List(n);
    yaw = Float64List(n);
    yawSpeed = Float64List(n);
    pitch = Float64List(n);
    pitchSpeed = Float64List(n);
    swayPhase = Float64List(n);
    colorIndex = Uint16List(n);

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

  /// Rebuilds all petal buffers deterministically.
  void reallocate({
    required int count,
    required int colorCount,
    required int seed,
  }) {
    _initBuffers(count, colorCount, seed);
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

  /// Advances petal fall, lateral wind gust drift, and 3D tumble angles by
  /// [dt] seconds.
  void step({required double dt, required double speed, required double wind}) {
    if (!_initialized || _width <= 0.0 || _height <= 0.0) return;

    _time += dt * speed;
    final w = _width;
    final h = _height;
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
}
