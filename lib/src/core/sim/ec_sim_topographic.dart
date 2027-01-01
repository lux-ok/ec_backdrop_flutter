// ec_sim_topographic.dart

/// Pure-Dart defaults and multi-level Marching Squares contour generator for
/// topographic elevation maps.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';
import '../math/ec_math_buffers.dart';
import '../math/ec_math_marching_squares.dart';
import '../math/ec_math_noise.dart';

/// Canonical default parameter values for [EcSimTopographic].
abstract final class EcSimTopographicDefaults {
  /// Default standard minor contour line color.
  static const EcSimArgb color = EcSimArgb(0x6694A3B8);

  /// Default major index contour line color (every 3rd band).
  static const EcSimArgb indexColor = EcSimArgb(0x9938BDF8);

  /// Default number of elevation contour bands.
  static const int levelCount = 7;

  /// Default Marching Squares sampling cell size in logical pixels.
  static const double resolution = 18.0;

  /// Default spatial frequency of the 2D noise field.
  static const double noiseScale = 0.0045;

  /// Default stroke width for minor contour lines.
  static const double strokeWidth = 1.0;

  /// Default field drift speed multiplier.
  static const double speed = 0.35;

  /// Default deterministic random seed.
  static const int seed = 97;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;
}

/// Zero-allocation topographic contour-line generator powered by
/// [ecMathValueNoise2D] and [ecMathMarchingCellSegments].
class EcSimTopographic {
  /// Accumulated simulation time scaled by speed.
  double time = 0.0;

  Float32List _field = Float32List(0);
  final Float64List _ex = Float64List(4);
  final Float64List _ey = Float64List(4);

  /// Reusable segment buffer for minor contour lines.
  final EcMathSegmentBuffer minorBuffer = EcMathSegmentBuffer(128);

  /// Reusable segment buffer for major index contour lines.
  final EcMathSegmentBuffer indexBuffer = EcMathSegmentBuffer(128);

  /// Interleaved `(x0, y0, x1, y1)` minor contour line segments.
  Float32List get minorSegments => minorBuffer.data;

  /// Number of valid floats (`4 * segmentCount`) in [minorSegments].
  int get minorFloatCount => minorBuffer.floatCount;

  /// Interleaved `(x0, y0, x1, y1)` major index contour line segments.
  Float32List get indexSegments => indexBuffer.data;

  /// Number of valid floats (`4 * segmentCount`) in [indexSegments].
  int get indexFloatCount => indexBuffer.floatCount;

  /// Advances simulation time by [dt] scaled by [speed].
  void step(double dt, {required double speed}) {
    time += dt * speed;
  }

  /// Resets simulation time back to `0.0`.
  void reset() {
    time = 0.0;
  }

  /// Evaluates the animated 2-octave fBm height field and extracts minor and
  /// index contour line segments.
  void computeFrame({
    required double width,
    required double height,
    required int levelCount,
    required double resolution,
    required double noiseScale,
    required int seed,
  }) {
    minorBuffer.clear();
    indexBuffer.clear();
    if (width <= 0.0 || height <= 0.0 || levelCount <= 0) return;

    final cols = math.max(4, (width / resolution).ceil());
    final rows = math.max(4, (height / resolution).ceil());
    final stepX = width / cols;
    final stepY = height / rows;
    final stride = cols + 1;
    final total = stride * (rows + 1);
    if (_field.length < total) {
      _field = Float32List(total);
    }

    final t = time;
    final ox = (seed & 0xFF) * 0.37 + t * 0.22;
    final oy = ((seed >> 8) & 0xFF) * 0.41 + t * 0.16;

    var idx = 0;
    for (var r = 0; r <= rows; r++) {
      final ny = r * stepY * noiseScale + oy;
      for (var c = 0; c <= cols; c++) {
        final nx = c * stepX * noiseScale + ox;
        final n1 = ecMathValueNoise2D(nx, ny);
        final n2 = ecMathValueNoise2D(
          nx * 2.1 + 11.3 - t * 0.14,
          ny * 2.1 + 7.9,
        );
        _field[idx++] = n1 * 0.68 + n2 * 0.32;
      }
    }

    for (var l = 0; l < levelCount; l++) {
      final thr = 0.16 + (0.68 * (l + 0.5)) / levelCount;
      final target = l % 3 == 1 ? indexBuffer : minorBuffer;

      for (var r = 0; r < rows; r++) {
        final y0 = r * stepY;
        final y1 = y0 + stepY;
        final row0 = r * stride;
        final row1 = row0 + stride;

        for (var c = 0; c < cols; c++) {
          final x0 = c * stepX;
          final x1 = x0 + stepX;
          final eCount = ecMathMarchingCellSegments(
            x0: x0,
            y0: y0,
            x1: x1,
            y1: y1,
            v00: _field[row0 + c],
            v10: _field[row0 + c + 1],
            v11: _field[row1 + c + 1],
            v01: _field[row1 + c],
            threshold: thr,
            outX: _ex,
            outY: _ey,
          );
          if (eCount >= 2) {
            target.add(_ex[0], _ey[0], _ex[1], _ey[1]);
          }
          if (eCount == 4) {
            target.add(_ex[2], _ey[2], _ex[3], _ey[3]);
          }
        }
      }
    }
  }
}
