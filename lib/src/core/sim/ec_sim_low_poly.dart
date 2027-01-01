// ec_sim_low_poly.dart

/// Pure-Dart defaults and faceted low-poly triangular mesh simulation.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';
import '../math/ec_math_common.dart';

/// Canonical default parameter values for [EcSimLowPoly].
abstract final class EcSimLowPolyDefaults {
  /// First default diagonal gradient stop color.
  static const EcSimArgb color0 = EcSimArgb(0xFF0F172A);

  /// Second default diagonal gradient stop color.
  static const EcSimArgb color1 = EcSimArgb(0xFF1E3A8A);

  /// Third default diagonal gradient stop color.
  static const EcSimArgb color2 = EcSimArgb(0xFF0284C7);

  /// Default diagonal gradient color palette.
  static const List<EcSimArgb> colors = <EcSimArgb>[color0, color1, color2];

  /// Default grid cell size in logical pixels.
  static const double cellSize = 72.0;

  /// Default vertex jitter factor relative to [cellSize].
  static const double jitter = 0.4;

  /// Default vertex oscillation speed multiplier.
  static const double speed = 0.6;

  /// Default directional facet lighting contrast.
  static const double lightIntensity = 0.18;

  /// Default deterministic random seed.
  static const int seed = 53;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;
}

/// Zero-allocation jittered grid triangulation with animated vertex oscillation
/// and per-facet directional shading.
class EcSimLowPoly {
  /// Creates a low-poly mesh simulation seeded with [seed].
  EcSimLowPoly({required this._seed});

  int _seed;

  /// Accumulated simulation time in seconds.
  double time = 0.0;

  double _width = 0.0;
  double _height = 0.0;
  double _cellSize = 0.0;
  double _jitter = 0.0;

  /// Column count of the cached cell grid (includes 1-cell bleed).
  int cols = 0;

  /// Row count of the cached cell grid (includes 1-cell bleed).
  int rows = 0;

  /// Rest X coordinates of grid vertices in logical pixels.
  Float32List baseX = Float32List(0);

  /// Rest Y coordinates of grid vertices in logical pixels.
  Float32List baseY = Float32List(0);

  /// Oscillation phase offsets in radians.
  Float32List phase = Float32List(0);

  /// Horizontal oscillation amplitudes in logical pixels.
  Float32List ampX = Float32List(0);

  /// Vertical oscillation amplitudes in logical pixels.
  Float32List ampY = Float32List(0);

  /// Displaced X coordinates computed during [computeFrame].
  Float32List curX = Float32List(0);

  /// Displaced Y coordinates computed during [computeFrame].
  Float32List curY = Float32List(0);

  /// Triangle-soup interleaved `(x, y)` vertex coordinates.
  Float32List triPositions = Float32List(0);

  /// Packed `0xAARRGGBB` per-vertex facet colors matching [triPositions].
  Int32List triColors = Int32List(0);

  /// Invalidates cached grid buffers so the next [ensureGrid] rebuilds with
  /// [seed], preserving [time].
  void reallocate({required int seed}) {
    _seed = seed;
    _width = 0.0;
    _height = 0.0;
  }

  /// Resets [time] to `0.0` and invalidates cached grid buffers for [seed].
  void reset({required int seed}) {
    time = 0.0;
    _seed = seed;
    _width = 0.0;
    _height = 0.0;
  }

  /// Advances simulation [time] by [dt] scaled by [speed].
  void step(double dt, {required double speed}) {
    time += dt * speed;
  }

  /// Ensures jittered grid buffers match [width], [height], [cellSize], and
  /// [jitter].
  void ensureGrid(double width, double height, double cellSize, double jitter) {
    if (width <= 0.0 || height <= 0.0) {
      _width = 0.0;
      _height = 0.0;
      cols = 0;
      rows = 0;
      return;
    }
    if (width == _width &&
        height == _height &&
        cellSize == _cellSize &&
        jitter == _jitter) {
      return;
    }

    _width = width;
    _height = height;
    _cellSize = cellSize;
    _jitter = jitter;

    // Extra 1-cell bleed around edges so oscillating vertices never leave gaps.
    cols = math.max(2, (_width / cellSize).ceil() + 2);
    rows = math.max(2, (_height / cellSize).ceil() + 2);
    final vCount = (cols + 1) * (rows + 1);
    final triCount = cols * rows * 2;

    baseX = Float32List(vCount);
    baseY = Float32List(vCount);
    phase = Float32List(vCount);
    ampX = Float32List(vCount);
    ampY = Float32List(vCount);
    curX = Float32List(vCount);
    curY = Float32List(vCount);
    triPositions = Float32List(triCount * 6);
    triColors = Int32List(triCount * 3);

    final rng = math.Random(_seed);
    final startX = -cellSize;
    final startY = -cellSize;
    final maxJitter = cellSize * jitter;

    var idx = 0;
    for (var r = 0; r <= rows; r++) {
      for (var c = 0; c <= cols; c++) {
        final isBorder = r == 0 || r == rows || c == 0 || c == cols;
        final jx = isBorder ? 0.0 : (rng.nextDouble() * 2.0 - 1.0) * maxJitter;
        final jy = isBorder ? 0.0 : (rng.nextDouble() * 2.0 - 1.0) * maxJitter;
        baseX[idx] = startX + c * cellSize + jx;
        baseY[idx] = startY + r * cellSize + jy;
        phase[idx] = rng.nextDouble() * math.pi * 2.0;
        ampX[idx] = isBorder ? 0.0 : cellSize * (0.08 + rng.nextDouble() * 0.1);
        ampY[idx] = isBorder ? 0.0 : cellSize * (0.08 + rng.nextDouble() * 0.1);
        idx++;
      }
    }
  }

  static int _sampleAndShade(List<EcSimArgb> colors, double t, double shade) {
    final double baseA;
    final double baseR;
    final double baseG;
    final double baseB;

    if (colors.length == 1) {
      final c = colors[0];
      baseA = c.alpha.toDouble();
      baseR = c.red.toDouble();
      baseG = c.green.toDouble();
      baseB = c.blue.toDouble();
    } else {
      final clamped = ecMathClamp(t, 0.0, 1.0);
      final scaled = clamped * (colors.length - 1);
      final idx = scaled.floor().clamp(0, colors.length - 2);
      final frac = scaled - idx;
      final c0 = colors[idx];
      final c1 = colors[idx + 1];
      baseA = c0.alpha + (c1.alpha - c0.alpha) * frac;
      baseR = c0.red + (c1.red - c0.red) * frac;
      baseG = c0.green + (c1.green - c0.green) * frac;
      baseB = c0.blue + (c1.blue - c0.blue) * frac;
    }

    final factor = ecMathClamp(1.0 + shade, 0.0, 1.8);
    final a = baseA.round().clamp(0, 255);
    final r = (baseR * factor).round().clamp(0, 255);
    final g = (baseG * factor).round().clamp(0, 255);
    final b = (baseB * factor).round().clamp(0, 255);
    return (a << 24) | (r << 16) | (g << 8) | b;
  }

  /// Oscillates vertices and populates [triPositions] and [triColors] with
  /// diagonal gradient colors modulated by pseudo-normal facet lighting.
  void computeFrame({
    required double width,
    required double height,
    required double cellSize,
    required double jitter,
    required List<EcSimArgb> colors,
    required double lightIntensity,
  }) {
    if (colors.isEmpty) {
      if (width <= 0.0 || height <= 0.0) {
        _width = 0.0;
        _height = 0.0;
        cols = 0;
        rows = 0;
      }
      return;
    }
    ensureGrid(width, height, cellSize, jitter);
    if (cols == 0 || rows == 0) return;

    final cCount = cols;
    final rCount = rows;
    final stride = cCount + 1;
    final vCount = stride * (rCount + 1);
    final t = time;

    final bxArr = baseX;
    final byArr = baseY;
    final pArr = phase;
    final axArr = ampX;
    final ayArr = ampY;
    final cxArr = curX;
    final cyArr = curY;

    for (var i = 0; i < vCount; i++) {
      final p = pArr[i];
      cxArr[i] = bxArr[i] + math.sin(t * 1.15 + p) * axArr[i];
      cyArr[i] = byArr[i] + math.cos(t * 0.95 + p * 1.3) * ayArr[i];
    }

    final pos = triPositions;
    final colBuf = triColors;
    final invW = 1.0 / width;
    final invH = 1.0 / height;

    var pIdx = 0;
    var cIdx = 0;

    void writeTri(int a, int b, int c) {
      final ax = cxArr[a];
      final ay = cyArr[a];
      final bx = cxArr[b];
      final by = cyArr[b];
      final cx = cxArr[c];
      final cy = cyArr[c];

      pos[pIdx++] = ax;
      pos[pIdx++] = ay;
      pos[pIdx++] = bx;
      pos[pIdx++] = by;
      pos[pIdx++] = cx;
      pos[pIdx++] = cy;

      final midX = (ax + bx + cx) * (1.0 / 3.0);
      final midY = (ay + by + cy) * (1.0 / 3.0);
      final gradT = midX * invW * 0.55 + midY * invH * 0.45;

      // Pseudo-normal facet tilt from edge vector orientation for crisp crystal
      // shading without needing 3D Z buffers.
      final edgeAngle = math.atan2(by - ay, bx - ax);
      final shade =
          math.sin(edgeAngle * 2.0 + t * 0.5 + (a + c) * 0.17) * lightIntensity;
      final argb = _sampleAndShade(colors, gradT, shade);

      colBuf[cIdx++] = argb;
      colBuf[cIdx++] = argb;
      colBuf[cIdx++] = argb;
    }

    for (var r = 0; r < rCount; r++) {
      final rowStart = r * stride;
      final nextRow = (r + 1) * stride;
      for (var c = 0; c < cCount; c++) {
        final tl = rowStart + c;
        final tr = tl + 1;
        final bl = nextRow + c;
        final br = bl + 1;
        // Alternate diagonal orientation to avoid regular striping artifacts.
        if (((r + c) & 1) == 0) {
          writeTri(tl, tr, br);
          writeTri(tl, br, bl);
        } else {
          writeTri(tl, tr, bl);
          writeTri(tr, br, bl);
        }
      }
    }
  }
}
