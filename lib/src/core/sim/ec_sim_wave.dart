// ec_sim_wave.dart

/// Pure-Dart defaults and layered sine-wave sampling.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';

/// Canonical default parameter values for [EcSimWave].
abstract final class EcSimWaveDefaults {
  /// First default wave layer color.
  static const EcSimArgb color0 = EcSimArgb(0x4538BDF8);

  /// Second default wave layer color.
  static const EcSimArgb color1 = EcSimArgb(0x38818CF8);

  /// Third default wave layer color.
  static const EcSimArgb color2 = EcSimArgb(0x30C084FC);

  /// Default wave layer color palette.
  static const List<EcSimArgb> colors = <EcSimArgb>[color0, color1, color2];

  /// Default horizontal wave phase speed multiplier.
  static const double speed = 0.8;

  /// Default vertical crest amplitude in logical pixels.
  static const double amplitude = 26.0;

  /// Default baseline height factor in `[0.0, 1.0]`.
  static const double heightFactor = 0.45;

  /// Default number of primary cycles spanning the viewport width.
  static const double frequency = 1.5;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;
}

/// Zero-allocation layered sine-wave vertex sampler.
class EcSimWave {
  /// Accumulated simulation time scaled by speed.
  double time = 0.0;

  /// Number of layers computed during the last [computeFrame].
  int layerCount = 0;

  /// Number of sampled points per layer from the last [computeFrame].
  int sampleCount = 0;

  /// Flat X coordinates laid out as `[layer * sampleCount + sample]`.
  Float64List waveX = Float64List(0);

  /// Flat Y coordinates laid out as `[layer * sampleCount + sample]`.
  Float64List waveY = Float64List(0);

  /// Computes the baseline Y coordinate for wave layer [layerIndex].
  static double layerBaselineY({
    required double height,
    required double heightFactor,
    required double amplitude,
    required int layerIndex,
    required int layerCount,
  }) {
    final baseY = height * (1.0 - heightFactor);
    final layerRatio = layerCount > 1 ? layerIndex / (layerCount - 1) : 0.0;
    return baseY + layerRatio * amplitude * 1.1;
  }

  /// Computes the effective crest amplitude for wave layer [layerIndex].
  static double layerAmplitude({
    required double amplitude,
    required int layerIndex,
    required int layerCount,
  }) {
    final layerRatio = layerCount > 1 ? layerIndex / (layerCount - 1) : 0.0;
    return amplitude * (0.75 + 0.35 * (1.0 - layerRatio));
  }

  /// Advances wave phase time by [dt] scaled by [speed].
  void step(double dt, {required double speed}) {
    time += dt * speed;
  }

  /// Resets wave phase time back to `0.0`.
  void reset() {
    time = 0.0;
  }

  /// Samples all wave layers into [waveX] and [waveY] for the current [time]
  /// and viewport dimensions.
  void computeFrame({
    required double width,
    required double height,
    required int layerCount,
    required double amplitude,
    required double heightFactor,
    required double frequency,
  }) {
    if (width <= 0.0 || height <= 0.0 || layerCount <= 0) {
      this.layerCount = 0;
      sampleCount = 0;
      return;
    }

    final stepX = math.max(6.0, width / 80.0);
    var samples = 0;
    for (var x = 0.0; x <= width + stepX; x += stepX) {
      samples++;
    }

    final needed = layerCount * samples;
    if (waveX.length < needed) {
      waveX = Float64List(needed);
      waveY = Float64List(needed);
    }

    this.layerCount = layerCount;
    sampleCount = samples;

    final invWidth = 1.0 / width;
    final t = time;

    for (var i = 0; i < layerCount; i++) {
      final layerY = layerBaselineY(
        height: height,
        heightFactor: heightFactor,
        amplitude: amplitude,
        layerIndex: i,
        layerCount: layerCount,
      );
      final layerAmp = layerAmplitude(
        amplitude: amplitude,
        layerIndex: i,
        layerCount: layerCount,
      );
      final layerFreq = frequency * (0.85 + i * 0.22);
      final layerSpeed = (i.isEven ? 1.0 : -0.8) * (1.0 + i * 0.25);
      final phase = t * layerSpeed + i * 1.4;
      final omega = math.pi * 2.0 * layerFreq;
      final base = i * samples;

      var s = 0;
      for (var x = 0.0; x <= width + stepX; x += stepX) {
        final nx = x * invWidth;
        final wave1 = math.sin(nx * omega + phase);
        final wave2 = math.sin(nx * omega * 0.5 - phase * 0.7) * 0.4;
        waveX[base + s] = x;
        waveY[base + s] = layerY + (wave1 + wave2) * layerAmp;
        s++;
      }
    }
  }
}
