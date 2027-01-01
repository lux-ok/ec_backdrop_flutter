// ec_sim_fireflies.dart

/// Pure-Dart defaults and zero-allocation Ornstein-Uhlenbeck fireflies
/// simulation.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';
import '../math/ec_math_buffers.dart';

/// Canonical default parameter values for [EcSimFireflies].
abstract final class EcSimFirefliesDefaults {
  /// Default number of fireflies.
  static const int count = 36;

  /// First default firefly palette color.
  static const EcSimArgb color0 = EcSimArgb(0xFFFDE047);

  /// Second default firefly palette color.
  static const EcSimArgb color1 = EcSimArgb(0xFFBEF264);

  /// Third default firefly palette color.
  static const EcSimArgb color2 = EcSimArgb(0xFFFEF08A);

  /// Default firefly color palette.
  static const List<EcSimArgb> colors = <EcSimArgb>[color0, color1, color2];

  /// Default maximum core radius in logical pixels.
  static const double maxRadius = 3.2;

  /// Default outer halo scale factor relative to core radius.
  static const double glowScale = 4.2;

  /// Default drift speed multiplier.
  static const double speed = 1.0;

  /// Default breathing luminescence frequency multiplier.
  static const double pulseSpeed = 1.6;

  /// Default deterministic random seed.
  static const int seed = 29;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;
}

/// Zero-allocation bioluminescent fireflies simulation with Brownian drift and
/// per-particle breathing pulse phases.
class EcSimFireflies {
  /// Creates a fireflies simulation for [count] particles seeded with [seed].
  EcSimFireflies({
    required int count,
    required int colorCount,
    required int seed,
  }) {
    _initBuffers(count, colorCount, seed);
  }

  /// Number of fireflies.
  late int count;

  late math.Random _rng;

  /// Firefly X positions in logical pixels (normalized `[0, 1)` before first
  /// [ensureSize]).
  late Float64List x;

  /// Firefly Y positions in logical pixels (normalized `[0, 1)` before first
  /// [ensureSize]).
  late Float64List y;

  /// Firefly X velocities in logical pixels per second.
  late Float64List vx;

  /// Firefly Y velocities in logical pixels per second.
  late Float64List vy;

  /// Parallax depth factors in `[0.35, 1.0)`.
  late Float64List depth;

  /// Current breathing pulse phase angles in radians.
  late Float64List pulsePhase;

  /// Per-firefly breathing frequency multipliers.
  late Float64List pulseRate;

  /// Assigned palette color indices.
  late Uint16List colorIndex;

  /// Rendered core radii computed by [computeFrame].
  late Float64List renderRadius;

  /// Rendered middle glow radii computed by [computeFrame].
  late Float64List renderMidRadius;

  /// Rendered outer halo radii computed by [computeFrame].
  late Float64List renderHaloRadius;

  /// Rendered alpha multipliers computed by [computeFrame].
  late Float64List renderAlphaFactor;

  final EcMathViewport2D _viewport = EcMathViewport2D();

  void _initBuffers(int n, int colorCount, int seed) {
    count = n;
    _rng = math.Random(seed);

    x = Float64List(n);
    y = Float64List(n);
    vx = Float64List(n);
    vy = Float64List(n);
    depth = Float64List(n);
    pulsePhase = Float64List(n);
    pulseRate = Float64List(n);
    colorIndex = Uint16List(n);
    renderRadius = Float64List(n);
    renderMidRadius = Float64List(n);
    renderHaloRadius = Float64List(n);
    renderAlphaFactor = Float64List(n);

    for (var i = 0; i < n; i++) {
      x[i] = _rng.nextDouble();
      y[i] = _rng.nextDouble();
      final angle = _rng.nextDouble() * math.pi * 2.0;
      final spd = 8.0 + _rng.nextDouble() * 18.0;
      vx[i] = math.cos(angle) * spd;
      vy[i] = math.sin(angle) * spd;
      depth[i] = 0.35 + _rng.nextDouble() * 0.65;
      pulsePhase[i] = _rng.nextDouble() * math.pi * 2.0;
      pulseRate[i] = 0.6 + _rng.nextDouble() * 1.1;
      colorIndex[i] = colorCount > 0 ? _rng.nextInt(colorCount) : 0;
    }

    _viewport.applyInitialScale(x, y, n);
  }

  /// Rebuilds all particle buffers deterministically.
  void reallocate({
    required int count,
    required int colorCount,
    required int seed,
  }) {
    _initBuffers(count, colorCount, seed);
  }

  /// Resets all particle buffers deterministically.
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
      salt: 0x9E3779B9,
    );
  }

  /// Syncs simulation bounds with logical viewport dimensions [width] by
  /// [height].
  void ensureSize(double width, double height) {
    _viewport.ensureSize(width, height, x, y, count);
  }

  /// Advances breathing phases and Ornstein-Uhlenbeck drift by [dt] seconds.
  void step(double dt, {required double speed, required double pulseSpeed}) {
    if (!_viewport.isReady) return;

    final w = _viewport.width;
    final h = _viewport.height;
    final drag = math.exp(-1.1 * dt);
    final jitter = 42.0 * speed * math.sqrt(dt);
    final maxSpd = 32.0 * speed;
    final maxSpdSq = maxSpd * maxSpd;

    for (var i = 0; i < count; i++) {
      pulsePhase[i] += dt * pulseSpeed * pulseRate[i];
      if (speed == 0.0) continue;

      // Ornstein-Uhlenbeck smooth random acceleration.
      var nvx = vx[i] * drag + (_rng.nextDouble() * 2.0 - 1.0) * jitter;
      var nvy = vy[i] * drag + (_rng.nextDouble() * 2.0 - 1.0) * jitter;

      final spdSq = nvx * nvx + nvy * nvy;
      if (spdSq > maxSpdSq && spdSq > 1e-6) {
        final inv = maxSpd / math.sqrt(spdSq);
        nvx *= inv;
        nvy *= inv;
      }

      vx[i] = nvx;
      vy[i] = nvy;

      var nx = x[i] + nvx * dt * (0.55 + 0.45 * depth[i]);
      var ny = y[i] + nvy * dt * (0.55 + 0.45 * depth[i]);

      if (nx < -20.0) {
        nx += w + 40.0;
      } else if (nx > w + 20.0) {
        nx -= w + 40.0;
      }
      if (ny < -20.0) {
        ny += h + 40.0;
      } else if (ny > h + 20.0) {
        ny -= h + 40.0;
      }

      x[i] = nx;
      y[i] = ny;
    }
  }

  /// Syncs viewport size and populates core/mid/halo radii and alpha factors.
  void computeFrame({
    required double width,
    required double height,
    required double maxRadius,
    required double glowScale,
  }) {
    if (width <= 0.0 || height <= 0.0) return;
    ensureSize(width, height);
    final midFactor = 1.0 + (glowScale - 1.0) * 0.42;
    for (var i = 0; i < count; i++) {
      // Asymmetric breathing curve (longer dim rest, bright warm flash).
      final raw = 0.5 + 0.5 * math.sin(pulsePhase[i]);
      final glow = 0.15 + 0.85 * raw * raw;
      final d = depth[i];
      final r = maxRadius * (0.45 + 0.55 * d) * (0.8 + 0.25 * glow);
      renderRadius[i] = r;
      renderMidRadius[i] = r * midFactor;
      renderHaloRadius[i] = r * glowScale;
      renderAlphaFactor[i] = glow * (0.45 + 0.55 * d);
    }
  }
}
