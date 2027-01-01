// ec_sim_warp.dart

/// Pure-Dart defaults and zero-allocation 3D hyperspace warp star-tunnel
/// simulation.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';

/// Canonical default parameter values for [EcSimWarp].
abstract final class EcSimWarpDefaults {
  /// Default number of 3D warp stars.
  static const int starCount = 110;

  /// First default star streak palette ARGB integer.
  static const int color0 = 0xE6FFFFFF;

  /// Second default star streak palette ARGB integer.
  static const int color1 = 0xCC93C5FD;

  /// Third default star streak palette ARGB integer.
  static const int color2 = 0xB3C4B5FD;

  /// Default forward travel speed multiplier.
  static const double speed = 1.0;

  /// Default radial tail length multiplier.
  static const double streakLength = 1.0;

  /// Default streak stroke width in logical pixels.
  static const double strokeWidth = 1.5;

  /// Default deterministic random seed.
  static const int seed = 131;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;
}

/// Zero-allocation 3D starfield projection buffer simulation in normalized
/// centered coordinates (`[-1, 1]` for [x]/[y] and `(0.04, 1.0]` for [z]).
class EcSimWarp {
  /// Creates a warp star-tunnel simulation for [count] stars seeded with
  /// [seed].
  EcSimWarp({required int count, required int colorCount, required int seed}) {
    _initBuffers(count, colorCount, seed);
  }

  /// Number of 3D warp stars.
  late int count;

  late math.Random _rng;

  /// Star X coordinates in normalized center-origin space (`[-1, 1]`).
  late Float64List x;

  /// Star Y coordinates in normalized center-origin space (`[-1, 1]`).
  late Float64List y;

  /// Star Z depth coordinates (`0.04` near plane to `1.0` far plane).
  late Float64List z;

  /// Assigned palette color indices.
  late Uint16List colorIndex;

  void _initBuffers(int n, int colorCount, int seed) {
    count = n;
    _rng = math.Random(seed);
    x = Float64List(n);
    y = Float64List(n);
    z = Float64List(n);
    colorIndex = Uint16List(n);

    for (var i = 0; i < n; i++) {
      _respawn(i, randomZ: true);
      colorIndex[i] = colorCount > 0 ? _rng.nextInt(colorCount) : 0;
    }
  }

  void _respawn(int i, {required bool randomZ}) {
    // Avoid dead center so stars always streak radially outward.
    var sx = _rng.nextDouble() * 2.0 - 1.0;
    var sy = _rng.nextDouble() * 2.0 - 1.0;
    if (sx.abs() < 0.05 && sy.abs() < 0.05) {
      sx = sx >= 0.0 ? 0.08 : -0.08;
    }
    x[i] = sx;
    y[i] = sy;
    z[i] = randomZ ? (0.08 + _rng.nextDouble() * 0.92) : 1.0;
  }

  /// Rebuilds all star buffers deterministically.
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
      salt: 0x27D4EB2D,
    );
  }

  /// Advances star depths toward the near plane and respawns passed stars.
  void step({required double dt, required double speed}) {
    final dz = dt * 0.55 * speed;
    for (var i = 0; i < count; i++) {
      final nz = z[i] - dz;
      if (nz <= 0.04) {
        _respawn(i, randomZ: false);
      } else {
        z[i] = nz;
      }
    }
  }
}
