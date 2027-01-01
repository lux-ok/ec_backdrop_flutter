// ec_sim_lissajous.dart

/// Pure-Dart defaults and analytical curve sampling for Lissajous ribbons.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';

/// Canonical default parameter values for [EcSimLissajous].
abstract final class EcSimLissajousDefaults {
  /// First default ribbon color.
  static const EcSimArgb color0 = EcSimArgb(0x8838BDF8);

  /// Second default ribbon color.
  static const EcSimArgb color1 = EcSimArgb(0x7A818CF8);

  /// Third default ribbon color.
  static const EcSimArgb color2 = EcSimArgb(0x6EC084FC);

  /// Default ribbon color palette.
  static const List<EcSimArgb> colors = <EcSimArgb>[color0, color1, color2];

  /// Default number of layered ribbons.
  static const int ribbonCount = 4;

  /// Default horizontal harmonic frequency multiplier.
  static const double freqX = 3.0;

  /// Default vertical harmonic frequency multiplier.
  static const double freqY = 2.0;

  /// Default stroke width in logical pixels.
  static const double strokeWidth = 1.6;

  /// Default phase drift speed multiplier.
  static const double speed = 0.45;

  /// Default curve sample count per ribbon.
  static const int samples = 180;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;
}

/// Zero-allocation parametric Lissajous curve sampler.
class EcSimLissajous {
  /// Accumulated simulation time scaled by speed.
  double time = 0.0;

  /// Number of ribbons written during the last [computeFrame].
  int ribbonCount = 0;

  /// Number of vertices per ribbon (`samples + 1`).
  int pointsPerRibbon = 0;

  /// Flat X coordinates laid out as `[ribbon * pointsPerRibbon + sample]`.
  Float64List ribbonX = Float64List(0);

  /// Flat Y coordinates laid out as `[ribbon * pointsPerRibbon + sample]`.
  Float64List ribbonY = Float64List(0);

  /// Advances simulation time by [dt] scaled by [speed].
  void step(double dt, {required double speed}) {
    time += dt * speed;
  }

  /// Resets simulation time back to `0.0`.
  void reset() {
    time = 0.0;
  }

  /// Evaluates all ribbons into [ribbonX] and [ribbonY] for the current [time]
  /// and viewport dimensions.
  void computeFrame({
    required double width,
    required double height,
    required int ribbonCount,
    required double freqX,
    required double freqY,
    required int samples,
  }) {
    if (width <= 0.0 || height <= 0.0 || ribbonCount <= 0 || samples <= 0) {
      this.ribbonCount = 0;
      pointsPerRibbon = 0;
      return;
    }

    final pts = samples + 1;
    final needed = ribbonCount * pts;
    if (ribbonX.length < needed) {
      ribbonX = Float64List(needed);
      ribbonY = Float64List(needed);
    }

    this.ribbonCount = ribbonCount;
    pointsPerRibbon = pts;

    final cx = width * 0.5;
    final cy = height * 0.5;
    final rx = width * 0.42;
    final ry = height * 0.42;
    final t = time;
    final stepAngle = (math.pi * 2.0) / samples;

    for (var r = 0; r < ribbonCount; r++) {
      final frac = ribbonCount == 1 ? 0.0 : r / (ribbonCount - 1);
      final phaseX = t * (0.7 + 0.15 * r) + r * 0.55;
      final phaseY = t * (0.5 + 0.12 * r) + r * 0.9 + math.pi * 0.25;
      final scale = 0.72 + 0.28 * (1.0 - frac * 0.5);
      final ax = rx * scale;
      final ay = ry * scale;
      final base = r * pts;

      for (var i = 0; i <= samples; i++) {
        final theta = i * stepAngle;
        ribbonX[base + i] = cx + math.sin(freqX * theta + phaseX) * ax;
        ribbonY[base + i] = cy + math.sin(freqY * theta + phaseY) * ay;
      }
    }
  }
}
