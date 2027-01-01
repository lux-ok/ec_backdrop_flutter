// ec_sim_grid.dart

/// Pure-Dart defaults and cached geometry buffers for geometric dot, line, and
/// crosshair grids.
library;

import 'dart:typed_data';

import '../ec_sim_argb.dart';

/// Pattern style rendered by [EcSimGrid].
enum EcGridPattern {
  /// Evenly spaced circular dot matrix.
  dots,

  /// Intersecting horizontal and vertical hairline grid lines.
  lines,

  /// Evenly spaced crosshair plus-marks centered across the viewport.
  crosses,
}

/// Canonical default parameter values for [EcSimGrid].
abstract final class EcSimGridDefaults {
  /// Default pattern style.
  static const EcGridPattern pattern = .dots;

  /// Default center-to-center spacing in logical pixels.
  static const double spacing = 24.0;

  /// Packed ARGB value for the default translucent white foreground color.
  static const int colorValue = 0x30FFFFFF;

  /// Default foreground color.
  static const EcSimArgb color = EcSimArgb(colorValue);

  /// Default global opacity multiplier.
  static const double opacity = 1.0;

  /// Default stroke width for lines and crosses.
  static const double strokeWidth = 1.0;

  /// Default dot radius for dot-matrix grids.
  static const double dotRadius = 1.5;

  /// Default full width/height of each crosshair mark.
  static const double crossSize = 5.0;
}

/// Cached pure-Dart geometry generator for dots, hairline lines, and crosses.
///
/// Reuses flat [Float32List] buffers and recomputes only when size or layout
/// parameters change.
class EcSimGrid {
  double _cachedWidth = -1.0;
  double _cachedHeight = -1.0;
  EcGridPattern? _cachedPattern;
  double _cachedSpacing = -1.0;
  double _cachedCrossSize = -1.0;

  Float32List _dotPoints = Float32List(0);
  int _pointFloatCount = 0;

  Float32List _segments = Float32List(0);
  int _segmentFloatCount = 0;

  /// Interleaved `(x, y)` coordinates for [EcGridPattern.dots].
  ///
  /// Only indices `0..pointFloatCount - 1` hold valid data.
  Float32List get dotPoints => _dotPoints;

  /// Number of valid floats in [dotPoints] (`2 * dotCount`).
  int get pointFloatCount => _pointFloatCount;

  /// Interleaved `(x0, y0, x1, y1)` line segments for [EcGridPattern.lines] and
  /// [EcGridPattern.crosses].
  ///
  /// Only indices `0..segmentFloatCount - 1` hold valid data.
  Float32List get segments => _segments;

  /// Number of valid floats in [segments] (`4 * segmentCount`).
  int get segmentFloatCount => _segmentFloatCount;

  /// Ensures cached geometry matches the provided viewport and pattern values.
  ///
  /// Returns `true` when buffers were rebuilt and `false` on a cache hit.
  bool ensureGeometry({
    required double width,
    required double height,
    required EcGridPattern pattern,
    required double spacing,
    required double crossSize,
  }) {
    if (width <= 0.0 || height <= 0.0) {
      final changed = _pointFloatCount != 0 || _segmentFloatCount != 0;
      _cachedWidth = width;
      _cachedHeight = height;
      _cachedPattern = pattern;
      _cachedSpacing = spacing;
      _cachedCrossSize = crossSize;
      _pointFloatCount = 0;
      _segmentFloatCount = 0;
      return changed;
    }

    if (_cachedWidth == width &&
        _cachedHeight == height &&
        _cachedPattern == pattern &&
        _cachedSpacing == spacing &&
        _cachedCrossSize == crossSize) {
      return false;
    }

    _cachedWidth = width;
    _cachedHeight = height;
    _cachedPattern = pattern;
    _cachedSpacing = spacing;
    _cachedCrossSize = crossSize;

    switch (pattern) {
      case .dots:
        _segmentFloatCount = 0;
        final cols = (width / spacing).ceil();
        final rows = (height / spacing).ceil();
        final len = cols * rows * 2;
        if (_dotPoints.length != len) {
          _dotPoints = Float32List(len);
        }
        _pointFloatCount = len;
        var idx = 0;
        final offsetX = (width % spacing) * 0.5;
        final offsetY = (height % spacing) * 0.5;
        for (var r = 0; r < rows; r++) {
          final y = offsetY + r * spacing;
          for (var c = 0; c < cols; c++) {
            _dotPoints[idx++] = offsetX + c * spacing;
            _dotPoints[idx++] = y;
          }
        }

      case .lines:
        _pointFloatCount = 0;
        final half = spacing * 0.5;
        var vCount = 0;
        for (var x = half; x < width; x += spacing) {
          vCount++;
        }
        var hCount = 0;
        for (var y = half; y < height; y += spacing) {
          hCount++;
        }
        final needed = (vCount + hCount) * 4;
        if (_segments.length < needed) {
          _segments = Float32List(needed);
        }
        var idx = 0;
        for (var x = half; x < width; x += spacing) {
          _segments[idx++] = x;
          _segments[idx++] = 0.0;
          _segments[idx++] = x;
          _segments[idx++] = height;
        }
        for (var y = half; y < height; y += spacing) {
          _segments[idx++] = 0.0;
          _segments[idx++] = y;
          _segments[idx++] = width;
          _segments[idx++] = y;
        }
        _segmentFloatCount = idx;

      case .crosses:
        _pointFloatCount = 0;
        final half = crossSize * 0.5;
        final offsetX = (width % spacing) * 0.5;
        final offsetY = (height % spacing) * 0.5;
        var crosses = 0;
        for (var y = offsetY; y <= height; y += spacing) {
          for (var x = offsetX; x <= width; x += spacing) {
            crosses++;
          }
        }
        final needed = crosses * 8;
        if (_segments.length < needed) {
          _segments = Float32List(needed);
        }
        var idx = 0;
        for (var y = offsetY; y <= height; y += spacing) {
          for (var x = offsetX; x <= width; x += spacing) {
            _segments[idx++] = x - half;
            _segments[idx++] = y;
            _segments[idx++] = x + half;
            _segments[idx++] = y;
            _segments[idx++] = x;
            _segments[idx++] = y - half;
            _segments[idx++] = x;
            _segments[idx++] = y + half;
          }
        }
        _segmentFloatCount = idx;
    }

    return true;
  }
}
