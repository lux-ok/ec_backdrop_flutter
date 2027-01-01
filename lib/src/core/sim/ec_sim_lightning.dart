// ec_sim_lightning.dart

/// Pure-Dart defaults and midpoint-displacement fractal lightning bolt
/// simulation.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';
import '../math/ec_math_buffers.dart';
import '../math/ec_math_common.dart';

/// Canonical default parameter values for [EcSimLightning].
abstract final class EcSimLightningDefaults {
  /// Default outer plasma glow color.
  static const EcSimArgb color = EcSimArgb(0xFF38BDF8);

  /// Default bright electric core color.
  static const EcSimArgb coreColor = EcSimArgb(0xF2F8FAFC);

  /// Default maximum number of concurrent bolt slots.
  static const int boltCount = 2;

  /// Default average strikes per second per bolt slot.
  static const double frequency = 0.65;

  /// Default core stroke width in logical pixels.
  static const double strokeWidth = 2.0;

  /// Default simulation speed multiplier.
  static const double speed = 1.0;

  /// Default deterministic random seed.
  static const int seed = 113;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;
}

/// Pre-allocated geometry and lifecycle buffers for a single lightning bolt.
class EcSimLightningBolt {
  /// Number of vertices in the main bolt polyline (`2^4 + 1`).
  static const int mainPointCount = 17;

  /// Number of vertices in each secondary branch polyline.
  static const int branchPointCount = 5;

  /// Main bolt X coordinates in logical pixels.
  final Float64List mx = Float64List(mainPointCount);

  /// Main bolt Y coordinates in logical pixels.
  final Float64List my = Float64List(mainPointCount);

  /// First branch X coordinates in logical pixels.
  final Float64List b1x = Float64List(branchPointCount);

  /// First branch Y coordinates in logical pixels.
  final Float64List b1y = Float64List(branchPointCount);

  /// Second branch X coordinates in logical pixels.
  final Float64List b2x = Float64List(branchPointCount);

  /// Second branch Y coordinates in logical pixels.
  final Float64List b2y = Float64List(branchPointCount);

  /// Normalized remaining fade life (`1.0` -> `0.0`).
  double life = 0.0;

  /// Seconds remaining before the next strike in this slot.
  double cooldown = 0.0;
}

/// Zero-allocation midpoint-displacement fractal lightning simulation.
class EcSimLightning {
  /// Creates a lightning simulation with [boltCount] slots seeded with [seed].
  EcSimLightning({required int boltCount, required int seed}) {
    _init(boltCount, seed);
  }

  /// Fixed-length list of active/cooling bolt slots.
  late List<EcSimLightningBolt> bolts;

  late math.Random _rng;
  double _width = 0.0;
  double _height = 0.0;
  bool _initialized = false;

  void _init(int count, int seed) {
    _rng = math.Random(seed);
    bolts = List<EcSimLightningBolt>.generate(
      count,
      (_) => EcSimLightningBolt(),
      growable: false,
    );
    if (_width > 0.0 && _height > 0.0) {
      _seedInitialBolts();
      _initialized = true;
    } else {
      _initialized = false;
    }
  }

  void _seedInitialBolts() {
    for (var i = 0; i < bolts.length; i++) {
      if (i == 0) {
        _generateBolt(bolts[i]);
        bolts[i].life = 0.85;
      } else {
        bolts[i].life = 0.0;
        bolts[i].cooldown = 0.4 + _rng.nextDouble() * 1.2;
      }
    }
  }

  /// Computes the double-flash strike flicker multiplier in `[0.0, 1.0]` for a
  /// bolt's remaining [life].
  static double flickerFactor(double life) {
    if (life <= 0.01) return 0.0;
    return life > 0.72
        ? (0.65 + 0.35 * math.sin(life * 55.0).abs())
        : life * life;
  }

  /// Rebuilds bolt slots deterministically for [boltCount] and [seed].
  void reallocate({required int boltCount, required int seed}) {
    _init(boltCount, seed);
  }

  /// Resets all bolt slots deterministically.
  void reset({required int boltCount, required int seed}) {
    reallocate(boltCount: boltCount, seed: seed);
  }

  /// Syncs simulation bounds with logical viewport dimensions [width] by
  /// [height].
  void ensureSize(double width, double height) {
    if (width <= 0.0 || height <= 0.0) return;
    if (!_initialized) {
      _width = width;
      _height = height;
      _seedInitialBolts();
      _initialized = true;
      return;
    }
    if (width == _width && height == _height) return;
    final sx = width / _width;
    final sy = height / _height;
    for (final bolt in bolts) {
      ecMathScalePoints2D(
        bolt.mx,
        bolt.my,
        EcSimLightningBolt.mainPointCount,
        sx,
        sy,
      );
      ecMathScalePoints2D(
        bolt.b1x,
        bolt.b1y,
        EcSimLightningBolt.branchPointCount,
        sx,
        sy,
      );
      ecMathScalePoints2D(
        bolt.b2x,
        bolt.b2y,
        EcSimLightningBolt.branchPointCount,
        sx,
        sy,
      );
    }
    _width = width;
    _height = height;
  }

  void _subdivide(
    Float64List xs,
    Float64List ys,
    int start,
    int end,
    double disp,
  ) {
    if (end - start <= 1) return;
    final mid = (start + end) >> 1;
    final mx = (xs[start] + xs[end]) * 0.5;
    final my = (ys[start] + ys[end]) * 0.5;
    final dx = xs[end] - xs[start];
    final dy = ys[end] - ys[start];
    final len = math.sqrt(dx * dx + dy * dy);
    if (len > 1e-4) {
      final nx = -dy / len;
      final ny = dx / len;
      final offset = (_rng.nextDouble() * 2.0 - 1.0) * disp;
      xs[mid] = mx + nx * offset;
      ys[mid] = my + ny * offset;
    } else {
      xs[mid] = mx;
      ys[mid] = my;
    }
    _subdivide(xs, ys, start, mid, disp * 0.52);
    _subdivide(xs, ys, mid, end, disp * 0.52);
  }

  void _generateBolt(EcSimLightningBolt bolt) {
    final w = _width;
    final h = _height;
    final startX = w * (0.12 + _rng.nextDouble() * 0.76);
    final endX = ecMathClamp(
      startX + (_rng.nextDouble() * 2.0 - 1.0) * w * 0.32,
      w * 0.05,
      w * 0.95,
    );

    bolt.mx[0] = startX;
    bolt.my[0] = 0.0;
    bolt.mx[EcSimLightningBolt.mainPointCount - 1] = endX;
    bolt.my[EcSimLightningBolt.mainPointCount - 1] = h;
    _subdivide(
      bolt.mx,
      bolt.my,
      0,
      EcSimLightningBolt.mainPointCount - 1,
      w * 0.14,
    );

    // Branch 1 from upper-middle vertex.
    const idx1 = 5;
    final dir1 = _rng.nextBool() ? 1.0 : -1.0;
    bolt.b1x[0] = bolt.mx[idx1];
    bolt.b1y[0] = bolt.my[idx1];
    bolt.b1x[EcSimLightningBolt.branchPointCount - 1] =
        bolt.mx[idx1] + dir1 * w * (0.1 + _rng.nextDouble() * 0.14);
    bolt.b1y[EcSimLightningBolt.branchPointCount - 1] =
        bolt.my[idx1] + h * (0.18 + _rng.nextDouble() * 0.22);
    _subdivide(
      bolt.b1x,
      bolt.b1y,
      0,
      EcSimLightningBolt.branchPointCount - 1,
      w * 0.05,
    );

    // Branch 2 from lower-middle vertex.
    const idx2 = 10;
    final dir2 = -dir1;
    bolt.b2x[0] = bolt.mx[idx2];
    bolt.b2y[0] = bolt.my[idx2];
    bolt.b2x[EcSimLightningBolt.branchPointCount - 1] =
        bolt.mx[idx2] + dir2 * w * (0.08 + _rng.nextDouble() * 0.14);
    bolt.b2y[EcSimLightningBolt.branchPointCount - 1] =
        bolt.my[idx2] + h * (0.16 + _rng.nextDouble() * 0.2);
    _subdivide(
      bolt.b2x,
      bolt.b2y,
      0,
      EcSimLightningBolt.branchPointCount - 1,
      w * 0.045,
    );

    bolt.life = 1.0;
  }

  /// Advances bolt fade timers and triggers new strikes by [dt] seconds.
  void step(double dt, {required double speed, required double frequency}) {
    if (!_initialized || _width <= 0.0 || _height <= 0.0) return;

    final scaledDt = dt * speed;
    for (final bolt in bolts) {
      if (bolt.life > 0.0) {
        bolt.life -= scaledDt * 2.4;
        if (bolt.life <= 0.0) {
          bolt.life = 0.0;
          final avgGap = 1.0 / frequency;
          bolt.cooldown = avgGap * (0.45 + _rng.nextDouble() * 1.1);
        }
      } else {
        bolt.cooldown -= scaledDt;
        if (bolt.cooldown <= 0.0) {
          _generateBolt(bolt);
        }
      }
    }
  }
}
