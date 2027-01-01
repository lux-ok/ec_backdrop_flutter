// ec_math_buffers.dart

/// Pure-Dart zero-allocation 2D viewport scaling and growable float segment
/// buffer helpers.
library;

import 'dart:typed_data';

/// Multiplies `xs[0..count - 1]` by [sx] and `ys[0..count - 1]` by [sy]
/// in place.
void ecMathScalePoints2D(
  Float64List xs,
  Float64List ys,
  int count,
  double sx,
  double sy,
) {
  for (var i = 0; i < count; i++) {
    xs[i] *= sx;
    ys[i] *= sy;
  }
}

/// Tracks 2D logical viewport dimensions and rescales flat particle coordinate
/// arrays without allocation.
class EcMathViewport2D {
  double _width = 0.0;
  double _height = 0.0;
  bool _initialized = false;

  /// Current viewport width in logical pixels (`0.0` before initialization).
  double get width => _width;

  /// Current viewport height in logical pixels (`0.0` before initialization).
  double get height => _height;

  /// Whether normalized initial coordinates have been scaled to viewport size.
  bool get isInitialized => _initialized;

  /// Whether the viewport is initialized with strictly positive dimensions.
  bool get isReady => _initialized && _width > 0.0 && _height > 0.0;

  /// Scales freshly initialized normalized `[0, 1)` coordinates to the stored
  /// viewport size if one is already known.
  ///
  /// Returns `true` when scaled and marked initialized, or `false` if waiting
  /// for the first positive [ensureSize] call.
  bool applyInitialScale(Float64List xs, Float64List ys, int count) {
    if (_width > 0.0 && _height > 0.0) {
      ecMathScalePoints2D(xs, ys, count, _width, _height);
      _initialized = true;
      return true;
    }
    _initialized = false;
    return false;
  }

  /// Ensures viewport dimensions match [width] by [height], scaling `xs`/`ys`
  /// from normalized coordinates on first call or proportionally on resize.
  ///
  /// Returns `true` on initial activation, or `false` otherwise.
  bool ensureSize(
    double width,
    double height,
    Float64List xs,
    Float64List ys,
    int count,
  ) {
    if (width <= 0.0 || height <= 0.0) return false;
    if (!_initialized) {
      ecMathScalePoints2D(xs, ys, count, width, height);
      _width = width;
      _height = height;
      _initialized = true;
      return true;
    }
    if (width == _width && height == _height) return false;
    ecMathScalePoints2D(xs, ys, count, width / _width, height / _height);
    _width = width;
    _height = height;
    return false;
  }
}

/// Reusable flat `Float32List` buffer storing interleaved `(x0, y0, x1, y1)`
/// 2D line segments with doubling growth only when capacity is exceeded.
class EcMathSegmentBuffer {
  /// Creates a segment buffer with at least [initialCapacity] float slots.
  EcMathSegmentBuffer([int initialCapacity = 64])
    : assert(initialCapacity >= 4, 'initialCapacity must be at least 4.'),
      data = Float32List(initialCapacity);

  /// Backing interleaved `(x0, y0, x1, y1)` segment coordinate buffer.
  Float32List data;

  /// Number of valid floats (`4 * segmentCount`) stored in [data].
  int floatCount = 0;

  /// Resets the write cursor to `0` without releasing [data].
  void clear() {
    floatCount = 0;
  }

  /// Appends a single line segment `(x0, y0) -> (x1, y1)` into [data].
  void add(double x0, double y0, double x1, double y1) {
    final idx = floatCount;
    var buf = data;
    if (idx + 4 > buf.length) {
      final grown = Float32List(buf.length * 2);
      grown.setRange(0, idx, buf);
      buf = grown;
      data = grown;
    }
    buf[idx] = x0;
    buf[idx + 1] = y0;
    buf[idx + 2] = x1;
    buf[idx + 3] = y1;
    floatCount = idx + 4;
  }
}
