// ec_sim_ripple.dart

/// Pure-Dart defaults and concentric expansion simulation for sonar / water
/// ripples.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_alignment.dart';
import '../ec_sim_argb.dart';
import '../math/ec_math_common.dart';

/// Canonical default parameter values for [EcSimRipple].
abstract final class EcSimRippleDefaults {
  /// Default translucent white ring color.
  static const EcSimArgb color = EcSimArgb(0x55FFFFFF);

  /// Default normalized origin point.
  static const EcSimAlignment center = .center;

  /// Default number of simultaneous concentric rings.
  static const int ringCount = 4;

  /// Default ring stroke width in logical pixels.
  static const double strokeWidth = 1.5;

  /// Default cycle expansion speed in full cycles per second.
  static const double speed = 0.35;

  /// Whether rings are softly filled by default.
  static const bool fill = false;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;
}

/// Zero-allocation concentric sonar / water-ripple expansion simulation.
class EcSimRipple {
  /// Current normalized expansion phase in `[0.0, 1.0)`.
  double phase = 0.0;

  /// Resolved origin X coordinate in logical pixels.
  double originX = 0.0;

  /// Resolved origin Y coordinate in logical pixels.
  double originY = 0.0;

  /// Number of rings computed in the last [computeFrame].
  int ringCount = 0;

  /// Expanded radius of each ring in logical pixels.
  Float64List ringRadii = Float64List(0);

  /// Alpha envelope multiplier in `[0.0, 1.0]` for each ring.
  Float64List ringAlphaFactors = Float64List(0);

  /// Advances cycle phase by [dt] scaled by [speed], wrapped to `[0.0, 1.0)`.
  void step(double dt, {required double speed}) {
    phase = (phase + dt * speed) % 1.0;
  }

  /// Resets cycle phase back to `0.0`.
  void reset() {
    phase = 0.0;
  }

  /// Computes ring origin, radii, and opacity envelopes using [ecMathEaseOut].
  void computeFrame({
    required double width,
    required double height,
    required EcSimAlignment center,
    required int ringCount,
  }) {
    if (width <= 0.0 || height <= 0.0 || ringCount <= 0) {
      this.ringCount = 0;
      return;
    }

    if (ringRadii.length < ringCount) {
      ringRadii = Float64List(ringCount);
      ringAlphaFactors = Float64List(ringCount);
    }

    this.ringCount = ringCount;
    final (ox, oy) = center.alongSize(width, height);
    originX = ox;
    originY = oy;

    final maxRadius = math.sqrt(width * width + height * height) * 0.65;
    final p = phase;
    final invRings = 1.0 / ringCount;

    for (var i = 0; i < ringCount; i++) {
      final t = (p + i * invRings) % 1.0;
      ringRadii[i] = ecMathEaseOut(t) * maxRadius;
      ringAlphaFactors[i] = ecMathClamp(math.sin(t * math.pi), 0.0, 1.0);
    }
  }
}
