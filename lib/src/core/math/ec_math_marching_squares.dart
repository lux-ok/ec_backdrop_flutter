// ec_math_marching_squares.dart

/// Zero-allocation Marching Squares cell evaluators shared by iso-contour and
/// scalar-field renderers.
library;

import 'dart:typed_data';

import 'ec_math_common.dart';

/// Linearly interpolates the iso-surface crossing position between endpoints
/// [a] (field value [va]) and [b] (field value [vb]) for [threshold].
///
/// Returns the midpoint when `|vb - va| < 1e-6` to avoid division instability.
double ecMathIsoInterpolate(
  double a,
  double b,
  double va,
  double vb,
  double threshold,
) {
  final denom = vb - va;
  if (denom.abs() < 1e-6) return (a + b) * 0.5;
  final t = ecMathClamp((threshold - va) / denom, 0.0, 1.0);
  return a + (b - a) * t;
}

/// Computes contour line-segment endpoints for a single Marching Squares cell.
///
/// Corner values are ordered clockwise starting from top-left: [v00] (top-left),
/// [v10] (top-right), [v11] (bottom-right), and [v01] (bottom-left). Writes
/// `0`, `2`, or `4` endpoint pairs into [outX] and [outY] (each must have
/// length `>= 4`) and returns the vertex count.
///
/// When `4` vertices are returned, `(0, 1)` forms the first segment and
/// `(2, 3)` forms the second segment.
int ecMathMarchingCellSegments({
  required double x0,
  required double y0,
  required double x1,
  required double y1,
  required double v00,
  required double v10,
  required double v11,
  required double v01,
  required double threshold,
  required Float64List outX,
  required Float64List outY,
}) {
  final b0 = v00 >= threshold;
  final b1 = v10 >= threshold;
  final b2 = v11 >= threshold;
  final b3 = v01 >= threshold;
  if (b0 == b1 && b1 == b2 && b2 == b3) return 0;

  var count = 0;
  if (b0 != b1) {
    outX[count] = ecMathIsoInterpolate(x0, x1, v00, v10, threshold);
    outY[count++] = y0;
  }
  if (b1 != b2) {
    outX[count] = x1;
    outY[count++] = ecMathIsoInterpolate(y0, y1, v10, v11, threshold);
  }
  if (b2 != b3) {
    outX[count] = ecMathIsoInterpolate(x1, x0, v11, v01, threshold);
    outY[count++] = y1;
  }
  if (b3 != b0) {
    outX[count] = x0;
    outY[count++] = ecMathIsoInterpolate(y1, y0, v01, v00, threshold);
  }
  return count;
}

/// Computes the filled clockwise polygon for a single Marching Squares cell.
///
/// Corner values are ordered clockwise starting from top-left: [v00] (top-left),
/// [v10] (top-right), [v11] (bottom-right), and [v01] (bottom-left). Writes
/// `0` (empty), `4` (full cell), or `3..8` clipped vertices into [outX] and
/// [outY] (each must have length `>= 8`) and returns the vertex count.
int ecMathMarchingCellPolygon({
  required double x0,
  required double y0,
  required double x1,
  required double y1,
  required double v00,
  required double v10,
  required double v11,
  required double v01,
  required double threshold,
  required Float64List outX,
  required Float64List outY,
}) {
  final b0 = v00 >= threshold;
  final b1 = v10 >= threshold;
  final b2 = v11 >= threshold;
  final b3 = v01 >= threshold;

  final mask = (b0 ? 1 : 0) | (b1 ? 2 : 0) | (b2 ? 4 : 0) | (b3 ? 8 : 0);
  if (mask == 0) return 0;
  if (mask == 15) {
    outX[0] = x0;
    outY[0] = y0;
    outX[1] = x1;
    outY[1] = y0;
    outX[2] = x1;
    outY[2] = y1;
    outX[3] = x0;
    outY[3] = y1;
    return 4;
  }

  var count = 0;
  if (b0) {
    outX[count] = x0;
    outY[count++] = y0;
  }
  if (b0 != b1) {
    outX[count] = ecMathIsoInterpolate(x0, x1, v00, v10, threshold);
    outY[count++] = y0;
  }
  if (b1) {
    outX[count] = x1;
    outY[count++] = y0;
  }
  if (b1 != b2) {
    outX[count] = x1;
    outY[count++] = ecMathIsoInterpolate(y0, y1, v10, v11, threshold);
  }
  if (b2) {
    outX[count] = x1;
    outY[count++] = y1;
  }
  if (b2 != b3) {
    outX[count] = ecMathIsoInterpolate(x1, x0, v11, v01, threshold);
    outY[count++] = y1;
  }
  if (b3) {
    outX[count] = x0;
    outY[count++] = y1;
  }
  if (b3 != b0) {
    outX[count] = x0;
    outY[count++] = ecMathIsoInterpolate(y1, y0, v01, v00, threshold);
  }
  return count;
}
