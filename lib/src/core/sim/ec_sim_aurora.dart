// ec_sim_aurora.dart

/// Pure-Dart defaults and orbital simulation for drifting aurora glow orbs.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';
import '../math/ec_math_common.dart';

/// Canonical default parameter values for [EcSimAurora].
abstract final class EcSimAuroraDefaults {
  /// First default orb color ARGB integer.
  static const int color0 = 0xFF38BDF8;

  /// Second default orb color ARGB integer.
  static const int color1 = 0xFFA855F7;

  /// Third default orb color ARGB integer.
  static const int color2 = 0xFFF472B6;

  /// Default orb color palette.
  static const List<EcSimArgb> colors = <EcSimArgb>[
    EcSimArgb(color0),
    EcSimArgb(color1),
    EcSimArgb(color2),
  ];

  /// Default global opacity multiplier.
  static const double opacity = 0.35;

  /// Default orbital drift speed multiplier.
  static const double speed = 0.6;

  /// Default soft radial feather radius.
  static const double blurSigma = 56.0;

  /// Alpha multipliers at the five radial gradient stops.
  static const List<double> gradientAlphaMultipliers = <double>[
    1.0,
    0.88,
    0.45,
    0.12,
    0.0,
  ];
}

/// Pure-Dart orbital position generator for drifting aurora glow orbs.
class EcSimAurora {
  /// Accumulated simulation time scaled by speed.
  double time = 0.0;

  /// Orb center X positions in logical pixels.
  Float64List orbX = Float64List(0);

  /// Orb center Y positions in logical pixels.
  Float64List orbY = Float64List(0);

  /// Number of active orbs written in the last [computeFrame] call.
  int orbCount = 0;

  /// Core orb radius in logical pixels from the last [computeFrame] call.
  double orbRadius = 0.0;

  /// Computes the base orb radius for a [width] by [height] viewport.
  static double orbRadiusFor(double width, double height) =>
      math.min(width, height) * 0.42;

  /// Computes the outer radial-gradient feather radius.
  static double glowRadiusFor(double orbRadius, double blurSigma) =>
      orbRadius + blurSigma * 2.2;

  /// Computes the five radial-gradient stop positions matching the feathered
  /// orb falloff.
  static List<double> gradientStops(double orbRadius, double blurSigma) {
    final glowRadius = glowRadiusFor(orbRadius, blurSigma);
    if (glowRadius <= 0.0) return const <double>[0.0, 0.0, 0.0, 0.5, 1.0];
    final edgeStop = ecMathClamp(orbRadius / glowRadius, 0.05, 0.98);
    final coreStop = ecMathClamp(
      (orbRadius - blurSigma * 0.8) / glowRadius,
      0.0,
      edgeStop,
    );
    final featherStop = edgeStop + (1.0 - edgeStop) * 0.48;
    return <double>[0.0, coreStop, edgeStop, featherStop, 1.0];
  }

  /// Advances orbital time by [dt] scaled by [speed].
  void step(double dt, {required double speed}) {
    time += dt * speed;
  }

  /// Resets orbital time back to `0.0`.
  void reset() {
    time = 0.0;
  }

  /// Populates [orbX], [orbY], [orbCount], and [orbRadius] for the current
  /// [time] and viewport dimensions.
  void computeFrame({
    required double width,
    required double height,
    required int count,
  }) {
    if (width <= 0.0 || height <= 0.0 || count <= 0) {
      orbCount = 0;
      orbRadius = 0.0;
      return;
    }
    if (orbX.length < count) {
      orbX = Float64List(count);
      orbY = Float64List(count);
    }
    orbCount = count;
    orbRadius = orbRadiusFor(width, height);
    final phaseStep = (2.0 * math.pi) / count;
    final t = time;
    for (var i = 0; i < count; i++) {
      final phase = i * phaseStep;
      orbX[i] = width * (0.5 + 0.32 * math.cos(t * (0.7 + i * 0.17) + phase));
      orbY[i] =
          height * (0.5 + 0.30 * math.sin(t * (0.55 + i * 0.13) + phase * 1.3));
    }
  }
}
