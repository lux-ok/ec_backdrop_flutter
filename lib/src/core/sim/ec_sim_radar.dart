// ec_sim_radar.dart

/// Pure-Dart defaults and polar sweep simulation for rotating radar displays.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';
import '../math/ec_math_common.dart';

/// Canonical default parameter values for [EcSimRadar].
abstract final class EcSimRadarDefaults {
  /// Default phosphor emerald radar color.
  static const EcSimArgb color = EcSimArgb(0xFF34D399);

  /// Default number of concentric range rings.
  static const int ringCount = 4;

  /// Default number of radar blips.
  static const int blipCount = 12;

  /// Default angular width of the trailing sweep wedge in radians.
  static const double sweepAngle = 0.85;

  /// Default angular rotation speed in radians per second.
  static const double speed = 1.1;

  /// Whether concentric crosshair reticles are shown by default.
  static const bool showCrosshair = true;

  /// Default deterministic random seed.
  static const int seed = 127;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;
}

/// Zero-allocation polar sweep and phosphor-blip persistence simulation.
class EcSimRadar {
  /// Creates a radar simulation with [blipCount] blips seeded by [seed].
  EcSimRadar({required int blipCount, required int seed}) {
    reallocate(blipCount: blipCount, seed: seed);
  }

  static const double _twoPi = math.pi * 2.0;

  /// Current leading sweep beam angle in `[0, 2 * pi)`.
  double angle = 0.0;

  /// Number of radar blips.
  late int blipCount;

  /// Normalized blip X offsets within the unit circle.
  late Float64List blipUnitX;

  /// Normalized blip Y offsets within the unit circle.
  late Float64List blipUnitY;

  /// Polar angles of each blip in `[0, 2 * pi)`.
  late Float64List blipAngle;

  /// Radar center X coordinate from the last [computeFrame].
  double centerX = 0.0;

  /// Radar center Y coordinate from the last [computeFrame].
  double centerY = 0.0;

  /// Outer radar radius from the last [computeFrame].
  double maxRadius = 0.0;

  /// Leading beam tip X coordinate from the last [computeFrame].
  double beamEndX = 0.0;

  /// Leading beam tip Y coordinate from the last [computeFrame].
  double beamEndY = 0.0;

  /// Logical blip X coordinates populated by [computeFrame].
  late Float64List blipX;

  /// Logical blip Y coordinates populated by [computeFrame].
  late Float64List blipY;

  /// Phosphor glow intensity in `[0.0, 1.0]` (`0.0` when faded out).
  late Float64List blipGlow;

  /// Outer halo radius for each visible blip populated by [computeFrame].
  late Float64List blipHaloRadius;

  /// Rebuilds blip positions deterministically for [blipCount] and [seed].
  void reallocate({required int blipCount, required int seed}) {
    this.blipCount = blipCount;
    blipUnitX = Float64List(blipCount);
    blipUnitY = Float64List(blipCount);
    blipAngle = Float64List(blipCount);
    blipX = Float64List(blipCount);
    blipY = Float64List(blipCount);
    blipGlow = Float64List(blipCount);
    blipHaloRadius = Float64List(blipCount);

    final rng = math.Random(seed);
    for (var i = 0; i < blipCount; i++) {
      final r = 0.16 + math.sqrt(rng.nextDouble()) * 0.78;
      final a = rng.nextDouble() * _twoPi;
      blipAngle[i] = a;
      blipUnitX[i] = r * math.cos(a);
      blipUnitY[i] = r * math.sin(a);
    }
  }

  /// Advances the sweep beam angle by [dt] scaled by [speed].
  void step(double dt, {required double speed}) {
    angle = (angle + dt * speed) % _twoPi;
  }

  /// Resets the sweep beam angle back to `0.0`.
  void reset() {
    angle = 0.0;
  }

  /// Computes radar geometry, beam endpoint, and blip persistence intensities
  /// for a [width] by [height] viewport.
  void computeFrame({required double width, required double height}) {
    if (width <= 0.0 || height <= 0.0) {
      maxRadius = 0.0;
      return;
    }

    centerX = width * 0.5;
    centerY = height * 0.5;
    maxRadius = math.min(width, height) * 0.46;
    beamEndX = centerX + math.cos(angle) * maxRadius;
    beamEndY = centerY + math.sin(angle) * maxRadius;

    final invFadeSpan = 1.0 / (_twoPi * 0.72);
    for (var i = 0; i < blipCount; i++) {
      var delta = (angle - blipAngle[i]) % _twoPi;
      if (delta < 0.0) delta += _twoPi;
      final persistence = ecMathClamp(1.0 - delta * invFadeSpan, 0.0, 1.0);
      if (persistence <= 0.02) {
        blipGlow[i] = 0.0;
        blipHaloRadius[i] = 0.0;
        continue;
      }
      final glow = persistence * persistence;
      blipGlow[i] = glow;
      blipHaloRadius[i] = 7.5 * (0.6 + 0.4 * glow);
      blipX[i] = centerX + blipUnitX[i] * maxRadius;
      blipY[i] = centerY + blipUnitY[i] * maxRadius;
    }
  }
}
