// ec_sim_flow_field.dart

/// Pure-Dart defaults and 2D smooth-noise vector flow-field ribbon simulation.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';
import '../math/ec_math_buffers.dart';
import '../math/ec_math_noise.dart';

/// Canonical default parameter values for [EcSimFlowField].
abstract final class EcSimFlowFieldDefaults {
  /// Default number of flowing ribbon particles.
  static const int particleCount = 90;

  /// Default number of stored trail points per particle.
  static const int trailLength = 12;

  /// First default ribbon color.
  static const EcSimArgb color0 = EcSimArgb(0x7A38BDF8);

  /// Second default ribbon color.
  static const EcSimArgb color1 = EcSimArgb(0x70818CF8);

  /// Third default ribbon color.
  static const EcSimArgb color2 = EcSimArgb(0x66C084FC);

  /// Default ribbon color palette.
  static const List<EcSimArgb> colors = <EcSimArgb>[color0, color1, color2];

  /// Default stroke width in logical pixels.
  static const double strokeWidth = 1.6;

  /// Default flow velocity multiplier.
  static const double speed = 1.0;

  /// Default spatial frequency of the 2D noise field.
  static const double noiseScale = 0.0035;

  /// Default deterministic random seed.
  static const int seed = 19;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;
}

/// Zero-allocation circular-trail particle simulation driven by
/// [ecMathValueNoise2D].
class EcSimFlowField {
  /// Creates a flow-field simulation seeded with [seed].
  EcSimFlowField({
    required int particleCount,
    required int trailLength,
    required int colorCount,
    required int seed,
    double noiseScale = EcSimFlowFieldDefaults.noiseScale,
  }) {
    _initBuffers(
      particleCount,
      trailLength,
      colorCount,
      seed,
      resetTime: true,
      noiseScale: noiseScale,
    );
  }

  /// Number of flowing ribbon particles.
  late int particleCount;

  /// Number of stored trail points per particle.
  late int trailLength;

  late int _seed;
  late math.Random _rng;

  /// Flat circular-buffer trail X positions (`particleCount * trailLength`).
  late Float64List trailX;

  /// Flat circular-buffer trail Y positions (`particleCount * trailLength`).
  late Float64List trailY;

  /// Current head slot index for each particle trail.
  late Int32List trailHead;

  /// Current valid vertex count for each particle trail.
  late Int32List trailCount;

  /// Current age in seconds for each particle.
  late Float64List age;

  /// Maximum lifetime in seconds for each particle.
  late Float64List maxAge;

  /// Per-particle velocity multiplier.
  late Float64List speedMul;

  /// Assigned palette color index for each particle.
  late Uint16List colorIndex;

  double _time = 0.0;
  double _width = 0.0;
  double _height = 0.0;
  bool _initialized = false;

  void _initBuffers(
    int pCount,
    int tLen,
    int colorCount,
    int seed, {
    required bool resetTime,
    required double noiseScale,
  }) {
    particleCount = pCount;
    trailLength = tLen;
    _seed = seed;
    if (resetTime) {
      _time = 0.0;
    }
    _rng = math.Random(seed);

    trailX = Float64List(pCount * tLen);
    trailY = Float64List(pCount * tLen);
    trailHead = Int32List(pCount);
    trailCount = Int32List(pCount);
    age = Float64List(pCount);
    maxAge = Float64List(pCount);
    speedMul = Float64List(pCount);
    colorIndex = Uint16List(pCount);

    for (var i = 0; i < pCount; i++) {
      final px = _rng.nextDouble();
      final py = _rng.nextDouble();
      final base = i * tLen;
      trailX[base] = px;
      trailY[base] = py;
      trailHead[i] = 0;
      trailCount[i] = 1;
      maxAge[i] = 2.2 + _rng.nextDouble() * 3.8;
      age[i] = _rng.nextDouble() * maxAge[i];
      speedMul[i] = 0.72 + _rng.nextDouble() * 0.56;
      colorIndex[i] = colorCount > 0 ? _rng.nextInt(colorCount) : 0;
    }

    if (_width > 0.0 && _height > 0.0) {
      for (var i = 0; i < pCount; i++) {
        final base = i * tLen;
        trailX[base] *= _width;
        trailY[base] *= _height;
      }
      _initialized = true;
      _warmup(noiseScale);
    } else {
      _initialized = false;
    }
  }

  void _warmup(double noiseScale) {
    for (var s = 0; s < math.min(trailLength - 1, 6); s++) {
      _advance(1.0 / 60.0, 1.0, noiseScale);
    }
  }

  /// Rebuilds all particle and trail buffers deterministically without
  /// resetting elapsed time.
  void reallocate({
    required int particleCount,
    required int trailLength,
    required int colorCount,
    required int seed,
    double noiseScale = EcSimFlowFieldDefaults.noiseScale,
  }) {
    _initBuffers(
      particleCount,
      trailLength,
      colorCount,
      seed,
      resetTime: false,
      noiseScale: noiseScale,
    );
  }

  /// Resets elapsed time to `0.0` and rebuilds all particle and trail buffers.
  void reset({
    required int particleCount,
    required int trailLength,
    required int colorCount,
    required int seed,
    double noiseScale = EcSimFlowFieldDefaults.noiseScale,
  }) {
    _initBuffers(
      particleCount,
      trailLength,
      colorCount,
      seed,
      resetTime: true,
      noiseScale: noiseScale,
    );
  }

  /// Reassigns palette indices deterministically without resetting trails.
  void reassignColors(int colorCount, int seed) {
    ecSimAssignColorIndices(
      colorIndex,
      count: particleCount,
      colorCount: colorCount,
      seed: seed,
      salt: 0x1B873593,
    );
  }

  /// Syncs simulation bounds with logical viewport dimensions [width] by
  /// [height].
  void ensureSize(
    double width,
    double height, {
    double noiseScale = EcSimFlowFieldDefaults.noiseScale,
  }) {
    if (width <= 0.0 || height <= 0.0) return;
    if (!_initialized) {
      for (var i = 0; i < particleCount; i++) {
        final base = i * trailLength;
        trailX[base] *= width;
        trailY[base] *= height;
      }
      _width = width;
      _height = height;
      _initialized = true;
      _warmup(noiseScale);
      return;
    }
    if (width == _width && height == _height) return;
    ecMathScalePoints2D(
      trailX,
      trailY,
      particleCount * trailLength,
      width / _width,
      height / _height,
    );
    _width = width;
    _height = height;
  }

  /// Advances all particle trails along the animated noise field by [dt]
  /// seconds.
  void step(double dt, {required double speed, required double noiseScale}) {
    if (!_initialized || _width <= 0.0 || _height <= 0.0) return;
    _advance(dt, speed, noiseScale);
  }

  void _advance(double dt, double speed, double noiseScale) {
    _time += dt * 0.16 * speed;
    final w = _width;
    final h = _height;
    final tLen = trailLength;
    final baseVelocity = 68.0 * speed;
    final timeShiftX = _time * 0.8 + (_seed & 0xFF) * 0.13;
    final timeShiftY = _time * 0.55 + ((_seed >> 8) & 0xFF) * 0.17;

    for (var i = 0; i < particleCount; i++) {
      age[i] += dt;
      final base = i * tLen;
      final head = trailHead[i];
      var px = trailX[base + head];
      var py = trailY[base + head];

      if (age[i] >= maxAge[i] ||
          px < -16.0 ||
          px > w + 16.0 ||
          py < -16.0 ||
          py > h + 16.0) {
        px = _rng.nextDouble() * w;
        py = _rng.nextDouble() * h;
        trailHead[i] = 0;
        trailCount[i] = 1;
        trailX[base] = px;
        trailY[base] = py;
        age[i] = 0.0;
        continue;
      }

      final angle =
          ecMathValueNoise2D(
            px * noiseScale + timeShiftX,
            py * noiseScale + timeShiftY,
          ) *
          math.pi *
          4.0;
      final dist = baseVelocity * speedMul[i] * dt;
      final nx = px + math.cos(angle) * dist;
      final ny = py + math.sin(angle) * dist;

      final nextHead = (head + 1) % tLen;
      trailHead[i] = nextHead;
      trailX[base + nextHead] = nx;
      trailY[base + nextHead] = ny;
      if (trailCount[i] < tLen) {
        trailCount[i]++;
      }
    }
  }
}
