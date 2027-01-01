// ec_sim_bokeh.dart

/// Pure-Dart defaults, aperture shape enum, and zero-allocation bokeh disc
/// drift simulation.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';
import '../math/ec_math_buffers.dart';
import '../math/ec_math_common.dart';

/// Lens aperture shape rendered by [EcSimBokeh].
enum EcBokehShape {
  /// Soft circular lens bokeh disc with delicate rim highlight.
  circle,

  /// Six-blade hexagonal camera-aperture bokeh polygon.
  hexagon,
}

/// Canonical default parameter values for [EcSimBokeh].
abstract final class EcSimBokehDefaults {
  /// Default number of bokeh light discs.
  static const int count = 24;

  /// First default bokeh palette color.
  static const EcSimArgb color0 = EcSimArgb(0x3838BDF8);

  /// Second default bokeh palette color.
  static const EcSimArgb color1 = EcSimArgb(0x33F472B6);

  /// Third default bokeh palette color.
  static const EcSimArgb color2 = EcSimArgb(0x33FBBF24);

  /// Fourth default bokeh palette color.
  static const EcSimArgb color3 = EcSimArgb(0x33A78BFA);

  /// Default bokeh color palette.
  static const List<EcSimArgb> colors = <EcSimArgb>[
    color0,
    color1,
    color2,
    color3,
  ];

  /// Default lens aperture shape.
  static const EcBokehShape shape = .circle;

  /// Default minimum disc radius in logical pixels.
  static const double minRadius = 18.0;

  /// Default maximum disc radius in logical pixels.
  static const double maxRadius = 56.0;

  /// Default drift and breathing speed multiplier.
  static const double speed = 0.6;

  /// Default deterministic random seed.
  static const int seed = 101;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;
}

/// Zero-allocation drifting bokeh disc simulation backed by flat [Float64List]
/// buffers.
class EcSimBokeh {
  /// Creates a bokeh simulation for [count] discs seeded with [seed].
  EcSimBokeh({
    required int count,
    required int colorCount,
    required double minRadius,
    required double maxRadius,
    required int seed,
  }) {
    _initBuffers(count, colorCount, minRadius, maxRadius, seed);
  }

  /// Number of bokeh light discs.
  late int count;

  /// Disc X positions in logical pixels (normalized `[0, 1)` before first
  /// [ensureSize]).
  late Float64List x;

  /// Disc Y positions in logical pixels (normalized `[0, 1)` before first
  /// [ensureSize]).
  late Float64List y;

  /// Disc X velocities in logical pixels per second.
  late Float64List vx;

  /// Disc Y velocities in logical pixels per second.
  late Float64List vy;

  /// Base disc radii in logical pixels.
  late Float64List radius;

  /// Per-disc breathing phase angles in radians.
  late Float64List phase;

  /// Per-disc aperture rotation angles in radians (used for hexagonal bokeh).
  late Float64List rotation;

  /// Assigned palette color indices.
  late Uint16List colorIndex;

  /// Breathing-modulated radii computed by [computeFrame].
  late Float64List renderRadius;

  /// Breathing alpha multipliers computed by [computeFrame].
  late Float64List renderAlphaFactor;

  /// Rim stroke widths computed by [computeFrame].
  late Float64List renderRimStrokeWidth;

  /// Reusable scratch buffer for hexagonal aperture X vertices.
  final Float64List hexX = Float64List(6);

  /// Reusable scratch buffer for hexagonal aperture Y vertices.
  final Float64List hexY = Float64List(6);

  final EcMathViewport2D _viewport = EcMathViewport2D();

  /// Computes the breathing radius scale multiplier for [phase].
  static double breatheScale(double phase) => 0.88 + 0.16 * math.sin(phase);

  /// Computes the breathing alpha multiplier for [phase].
  static double alphaFactor(double phase) =>
      0.72 + 0.28 * math.sin(phase * 0.8 + 1.0);

  /// Computes the rim stroke width for an effective disc [radius].
  static double rimStrokeWidth(double radius) =>
      ecMathClamp(radius * 0.06, 1.0, 2.5);

  /// Writes the 6 vertices of a rotated regular hexagon into [outX] and [outY].
  static void writeHexagonVertices(
    double cx,
    double cy,
    double radius,
    double rotation,
    Float64List outX,
    Float64List outY,
  ) {
    for (var k = 0; k < 6; k++) {
      final a = rotation + k * (math.pi / 3.0);
      outX[k] = cx + math.cos(a) * radius;
      outY[k] = cy + math.sin(a) * radius;
    }
  }

  void _initBuffers(int n, int colorCount, double minR, double maxR, int seed) {
    count = n;
    x = Float64List(n);
    y = Float64List(n);
    vx = Float64List(n);
    vy = Float64List(n);
    radius = Float64List(n);
    phase = Float64List(n);
    rotation = Float64List(n);
    colorIndex = Uint16List(n);
    renderRadius = Float64List(n);
    renderAlphaFactor = Float64List(n);
    renderRimStrokeWidth = Float64List(n);

    final rng = math.Random(seed);
    for (var i = 0; i < n; i++) {
      x[i] = rng.nextDouble();
      y[i] = rng.nextDouble();
      final angle = rng.nextDouble() * math.pi * 2.0;
      final spd = 6.0 + rng.nextDouble() * 14.0;
      vx[i] = math.cos(angle) * spd;
      vy[i] = math.sin(angle) * spd;
      radius[i] = minR + rng.nextDouble() * (maxR - minR);
      phase[i] = rng.nextDouble() * math.pi * 2.0;
      rotation[i] = rng.nextDouble() * math.pi;
      colorIndex[i] = colorCount > 0 ? rng.nextInt(colorCount) : 0;
    }

    _viewport.applyInitialScale(x, y, n);
  }

  /// Rebuilds all disc buffers deterministically for the given parameters.
  void reallocate({
    required int count,
    required int colorCount,
    required double minRadius,
    required double maxRadius,
    required int seed,
  }) {
    _initBuffers(count, colorCount, minRadius, maxRadius, seed);
  }

  /// Resets all disc buffers deterministically.
  void reset({
    required int count,
    required int colorCount,
    required double minRadius,
    required double maxRadius,
    required int seed,
  }) {
    reallocate(
      count: count,
      colorCount: colorCount,
      minRadius: minRadius,
      maxRadius: maxRadius,
      seed: seed,
    );
  }

  /// Reassigns palette indices deterministically without resetting positions.
  void reassignColors(int colorCount, int seed) {
    ecSimAssignColorIndices(
      colorIndex,
      count: count,
      colorCount: colorCount,
      seed: seed,
      salt: 0x45D9F3B,
    );
  }

  /// Syncs simulation bounds with logical viewport dimensions [width] by
  /// [height].
  void ensureSize(double width, double height) {
    _viewport.ensureSize(width, height, x, y, count);
  }

  /// Advances disc drift and breathing phases by [dt] seconds.
  void step(double dt, {required double speed}) {
    if (!_viewport.isReady) return;

    final w = _viewport.width;
    final h = _viewport.height;
    for (var i = 0; i < count; i++) {
      final r = radius[i];
      var nx = x[i] + vx[i] * speed * dt;
      var ny = y[i] + vy[i] * speed * dt;
      if (nx < -r) {
        nx += w + r * 2.0;
      } else if (nx > w + r) {
        nx -= w + r * 2.0;
      }
      if (ny < -r) {
        ny += h + r * 2.0;
      } else if (ny > h + r) {
        ny -= h + r * 2.0;
      }
      x[i] = nx;
      y[i] = ny;
      phase[i] += dt * speed * 1.1;
    }
  }

  /// Syncs viewport size and populates [renderRadius], [renderAlphaFactor], and
  /// [renderRimStrokeWidth] for all bokeh discs.
  void computeFrame({required double width, required double height}) {
    if (width <= 0.0 || height <= 0.0) return;
    ensureSize(width, height);
    for (var i = 0; i < count; i++) {
      final p = phase[i];
      final r = radius[i] * breatheScale(p);
      renderRadius[i] = r;
      renderAlphaFactor[i] = alphaFactor(p);
      renderRimStrokeWidth[i] = rimStrokeWidth(r);
    }
  }
}
