// ec_sim_tv_noise.dart

/// Pure-Dart defaults and zero-allocation xorshift32 static-noise generator.
library;

import 'dart:typed_data';

import '../ec_sim_argb.dart';

/// Canonical default parameter values for [EcSimTvNoise].
abstract final class EcSimTvNoiseDefaults {
  /// Default target refresh rate in frames per second.
  static const double fps = 20.0;

  /// Default noise point density multiplier.
  static const double density = 1.0;

  /// Default speck diameter in logical pixels.
  static const double pointSize = 1.6;

  /// Default bright static speckle color.
  static const EcSimArgb brightColor = EcSimArgb(0x40FFFFFF);

  /// Default dark static speckle color.
  static const EcSimArgb dimColor = EcSimArgb(0x38000000);

  /// Default horizontal CRT scanline color.
  static const EcSimArgb scanlineColor = EcSimArgb(0x18000000);

  /// Default vertical spacing between scanlines in logical pixels.
  static const double scanlineSpacing = 3.0;

  /// Whether horizontal scanlines are shown by default.
  static const bool showScanlines = true;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;
}

/// Zero-allocation CRT television static-noise point generator.
class EcSimTvNoise {
  double _accum = 0.0;

  /// Current discrete noise frame seed incremented at the configured `fps`.
  int seed = 0;

  /// Interleaved `(x, y)` coordinates for bright static speckles.
  Float32List brightPoints = Float32List(0);

  /// Interleaved `(x, y)` coordinates for dark static speckles.
  Float32List dimPoints = Float32List(0);

  /// Number of valid floats (`2 * speckCount`) in [brightPoints] and
  /// [dimPoints].
  int pointFloatCount = 0;

  /// Advances the frame accumulator by [dt] seconds at target [fps].
  ///
  /// Returns `true` when [seed] incremented and a new static frame is ready.
  bool step(double dt, {required double fps}) {
    if (fps <= 0.0) return false;
    final interval = 1.0 / fps;
    _accum += dt;
    if (_accum < interval) return false;
    _accum %= interval;
    seed++;
    return true;
  }

  /// Resets the frame accumulator and discrete [seed] back to `0`.
  void reset() {
    _accum = 0.0;
    seed = 0;
  }

  /// Fills [brightPoints] and [dimPoints] deterministically for the current
  /// [seed], viewport dimensions, and [density].
  void computeFrame({
    required double width,
    required double height,
    required double density,
  }) {
    if (width <= 0.0 || height <= 0.0) {
      pointFloatCount = 0;
      return;
    }

    final count = ((width * height) / 140 * density).clamp(200, 6000).toInt();
    final len = count * 2;
    if (brightPoints.length != len) {
      brightPoints = Float32List(len);
      dimPoints = Float32List(len);
    }
    pointFloatCount = len;

    var rng = (seed ^ 0x6D2B79F5) & 0xFFFFFFFF;
    if (rng == 0) rng = 0x9E3779B9;
    for (var w = 0; w < 2; w++) {
      rng ^= (rng << 13) & 0xFFFFFFFF;
      rng ^= rng >>> 17;
      rng ^= (rng << 5) & 0xFFFFFFFF;
    }

    const inv24 = 1.0 / 16777216.0;
    final scaleW = width * inv24;
    final scaleH = height * inv24;

    for (var i = 0; i < len; i += 2) {
      rng ^= (rng << 13) & 0xFFFFFFFF;
      rng ^= rng >>> 17;
      rng ^= (rng << 5) & 0xFFFFFFFF;
      brightPoints[i] = (rng >>> 8) * scaleW;

      rng ^= (rng << 13) & 0xFFFFFFFF;
      rng ^= rng >>> 17;
      rng ^= (rng << 5) & 0xFFFFFFFF;
      brightPoints[i + 1] = (rng >>> 8) * scaleH;

      rng ^= (rng << 13) & 0xFFFFFFFF;
      rng ^= rng >>> 17;
      rng ^= (rng << 5) & 0xFFFFFFFF;
      dimPoints[i] = (rng >>> 8) * scaleW;

      rng ^= (rng << 13) & 0xFFFFFFFF;
      rng ^= rng >>> 17;
      rng ^= (rng << 5) & 0xFFFFFFFF;
      dimPoints[i + 1] = (rng >>> 8) * scaleH;
    }
  }
}
