// ec_sim_dna_helix.dart

/// Pure-Dart defaults and 3D projection math for a rotating DNA double helix.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';
import '../ec_sim_axis.dart';
import '../math/ec_math_common.dart';

/// Canonical default parameter values for [EcSimDnaHelix].
abstract final class EcSimDnaHelixDefaults {
  /// Default first strand color.
  static const EcSimArgb strandColorA = EcSimArgb(0xCC38BDF8);

  /// Default second strand color.
  static const EcSimArgb strandColorB = EcSimArgb(0xCCF472B6);

  /// Default connecting base-pair rung color.
  static const EcSimArgb rungColor = EcSimArgb(0x55E2E8F0);

  /// Default number of base-pair rungs.
  static const int pairCount = 22;

  /// Default number of full 360-degree twists across the viewport.
  static const double turns = 2.2;

  /// Default helix half-width relative to cross-axis dimension.
  static const double amplitude = 0.18;

  /// Default base radius of each strand node.
  static const double nodeRadius = 4.2;

  /// Default rotation speed in radians per second.
  static const double speed = 1.2;

  /// Default primary axis along which the helix spans.
  static const EcSimAxis axis = .vertical;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;
}

/// Zero-allocation 3D double-helix projection simulation.
class EcSimDnaHelix {
  /// Accumulated rotation phase in radians.
  double phase = 0.0;

  /// Number of active pairs written during the last [computeFrame].
  int pairCount = 0;

  /// Stroke width for connecting rungs from the last [computeFrame].
  double rungStrokeWidth = 1.0;

  /// Strand A node X positions in logical pixels.
  Float64List ax = Float64List(0);

  /// Strand A node Y positions in logical pixels.
  Float64List ay = Float64List(0);

  /// Strand B node X positions in logical pixels.
  Float64List bx = Float64List(0);

  /// Strand B node Y positions in logical pixels.
  Float64List by = Float64List(0);

  /// Normalized Z-depth in `[0.0, 1.0]` for strand A nodes.
  Float64List depthA = Float64List(0);

  /// Normalized Z-depth in `[0.0, 1.0]` for strand B nodes.
  Float64List depthB = Float64List(0);

  /// Depth-scaled radii for strand A nodes.
  Float64List radA = Float64List(0);

  /// Depth-scaled radii for strand B nodes.
  Float64List radB = Float64List(0);

  /// Depth-scaled alpha multipliers for strand A nodes.
  Float64List alphaFactorA = Float64List(0);

  /// Depth-scaled alpha multipliers for strand B nodes.
  Float64List alphaFactorB = Float64List(0);

  /// Visibility alpha multipliers for connecting base-pair rungs.
  Float64List rungAlphaFactor = Float64List(0);

  /// Advances rotation phase by [dt] scaled by [speed].
  void step(double dt, {required double speed}) {
    phase += dt * speed;
  }

  /// Resets rotation phase back to `0.0`.
  void reset() {
    phase = 0.0;
  }

  /// Computes projected coordinates, radii, depth ordering, and alpha factors
  /// for the current [phase] and viewport dimensions.
  void computeFrame({
    required double width,
    required double height,
    required int pairCount,
    required double turns,
    required double amplitude,
    required double nodeRadius,
    required EcSimAxis axis,
  }) {
    if (width <= 0.0 || height <= 0.0 || pairCount <= 0) {
      this.pairCount = 0;
      return;
    }

    if (ax.length < pairCount) {
      ax = Float64List(pairCount);
      ay = Float64List(pairCount);
      bx = Float64List(pairCount);
      by = Float64List(pairCount);
      depthA = Float64List(pairCount);
      depthB = Float64List(pairCount);
      radA = Float64List(pairCount);
      radB = Float64List(pairCount);
      alphaFactorA = Float64List(pairCount);
      alphaFactorB = Float64List(pairCount);
      rungAlphaFactor = Float64List(pairCount);
    }

    this.pairCount = pairCount;
    rungStrokeWidth = ecMathClamp(nodeRadius * 0.36, 1.0, 2.4);

    final vertical = axis == .vertical;
    final mainLen = vertical ? height : width;
    final crossCenter = (vertical ? width : height) * 0.5;
    final amp = (vertical ? width : height) * amplitude;
    final p = phase;

    for (var i = 0; i < pairCount; i++) {
      final t = (i + 0.5) / pairCount;
      final mainPos = t * mainLen;
      final theta = t * turns * math.pi * 2.0 + p;

      final sinT = math.sin(theta);
      final cosT = math.cos(theta);
      final offsetA = sinT * amp;
      final offsetB = -offsetA;

      if (vertical) {
        ax[i] = crossCenter + offsetA;
        ay[i] = mainPos;
        bx[i] = crossCenter + offsetB;
        by[i] = mainPos;
      } else {
        ax[i] = mainPos;
        ay[i] = crossCenter + offsetA;
        bx[i] = mainPos;
        by[i] = crossCenter + offsetB;
      }

      rungAlphaFactor[i] = 0.25 + 0.75 * sinT.abs();

      final dA = 0.5 + 0.5 * cosT;
      final dB = 0.5 - 0.5 * cosT;
      depthA[i] = dA;
      depthB[i] = dB;
      radA[i] = nodeRadius * (0.55 + 0.7 * dA);
      radB[i] = nodeRadius * (0.55 + 0.7 * dB);
      alphaFactorA[i] = 0.38 + 0.62 * dA;
      alphaFactorB[i] = 0.38 + 0.62 * dB;
    }
  }
}
