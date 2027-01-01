// ec_sim_warp.dart

/// Pure-Dart defaults and zero-allocation 3D hyperspace warp star-tunnel
/// simulation.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';
import '../math/ec_math_common.dart';

/// Canonical default parameter values for [EcSimWarp].
abstract final class EcSimWarpDefaults {
  /// Default number of 3D warp stars.
  static const int starCount = 110;

  /// First default star streak palette color.
  static const EcSimArgb color0 = EcSimArgb(0xE6FFFFFF);

  /// Second default star streak palette color.
  static const EcSimArgb color1 = EcSimArgb(0xCC93C5FD);

  /// Third default star streak palette color.
  static const EcSimArgb color2 = EcSimArgb(0xB3C4B5FD);

  /// Default star streak color palette.
  static const List<EcSimArgb> colors = <EcSimArgb>[color0, color1, color2];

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

  /// Projected streak head X coordinates populated by [computeFrame].
  late Float64List headX;

  /// Projected streak head Y coordinates populated by [computeFrame].
  late Float64List headY;

  /// Projected streak tail X coordinates populated by [computeFrame].
  late Float64List tailX;

  /// Projected streak tail Y coordinates populated by [computeFrame].
  late Float64List tailY;

  /// Per-star visibility flag (`1` visible, `0` culled) populated by
  /// [computeFrame].
  late Uint8List visible;

  void _initBuffers(int n, int colorCount, int seed) {
    count = n;
    _rng = math.Random(seed);
    x = Float64List(n);
    y = Float64List(n);
    z = Float64List(n);
    colorIndex = Uint16List(n);
    headX = Float64List(n);
    headY = Float64List(n);
    tailX = Float64List(n);
    tailY = Float64List(n);
    visible = Uint8List(n);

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

  /// Resets all star buffers deterministically.
  void reset({required int count, required int colorCount, required int seed}) {
    reallocate(count: count, colorCount: colorCount, seed: seed);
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
  void step(double dt, {required double speed}) {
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

  /// Projects all 3D star positions into 2D streak segments and visibility
  /// flags for a [width] by [height] viewport.
  void computeFrame({
    required double width,
    required double height,
    required double streakLength,
  }) {
    if (width <= 0.0 || height <= 0.0) {
      visible.fillRange(0, count, 0);
      return;
    }

    final cx = width * 0.5;
    final cy = height * 0.5;
    final focal = math.min(width, height) * 0.52;
    final tailOffset = 0.065 * streakLength;
    final maxX = width + 40.0;
    final maxY = height + 40.0;

    for (var i = 0; i < count; i++) {
      final zi = z[i];
      final prevZ = ecMathClamp(zi + tailOffset, 0.05, 1.2);
      final hx = cx + (x[i] / zi) * focal;
      final hy = cy + (y[i] / zi) * focal;
      if (hx < -40.0 || hx > maxX || hy < -40.0 || hy > maxY) {
        visible[i] = 0;
        continue;
      }
      headX[i] = hx;
      headY[i] = hy;
      tailX[i] = cx + (x[i] / prevZ) * focal;
      tailY[i] = cy + (y[i] / prevZ) * focal;
      visible[i] = 1;
    }
  }
}
