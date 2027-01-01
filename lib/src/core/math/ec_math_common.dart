// ec_math_common.dart

/// Common pure-Dart interpolation, easing, and clamping helpers shared across
/// procedural simulations.
library;

/// Linearly interpolates between [a] and [b] by [t].
double ecMathLerp(double a, double b, double t) => a + (b - a) * t;

/// Clamps [value] to `[min, max]` without boxing overhead.
double ecMathClamp(double value, double min, double max) {
  if (value < min) return min;
  if (value > max) return max;
  return value;
}

/// Evaluates a C1-continuous cubic smoothstep curve on [t] clamped to
/// `[0.0, 1.0]`.
double ecMathSmoothstep(double t) {
  final c = ecMathClamp(t, 0.0, 1.0);
  return c * c * (3.0 - 2.0 * c);
}

/// Evaluates a C2-continuous quintic smoothstep curve on [t] clamped to
/// `[0.0, 1.0]`.
double ecMathQuinticSmoothstep(double t) {
  final c = ecMathClamp(t, 0.0, 1.0);
  return c * c * c * (c * (c * 6.0 - 15.0) + 10.0);
}

double _evaluateCubic(double p1, double p2, double m) {
  final inv = 1.0 - m;
  return 3.0 * p1 * inv * inv * m + 3.0 * p2 * inv * m * m + m * m * m;
}

/// Evaluates a 1D cubic Bézier easing curve matching Flutter's
/// `Cubic(a, b, c, d)` with zero heap allocations.
///
/// Uses binary search over `m` in `[0.0, 1.0]` until the horizontal estimate
/// converges within `1e-6`.
double ecMathCubicBezier(double a, double b, double c, double d, double t) {
  if (t <= 0.0) return 0.0;
  if (t >= 1.0) return 1.0;

  var start = 0.0;
  var end = 1.0;
  const errorBound = 0.000001;
  while (true) {
    final midpoint = (start + end) * 0.5;
    final estimate = _evaluateCubic(a, c, midpoint);
    if ((t - estimate).abs() < errorBound) {
      return _evaluateCubic(b, d, midpoint);
    }
    if (estimate < t) {
      start = midpoint;
    } else {
      end = midpoint;
    }
  }
}

/// Evaluates the standard ease-out curve equivalent to Flutter's
/// `Curves.easeOut` (`Cubic(0.0, 0.0, 0.58, 1.0)`).
double ecMathEaseOut(double t) => ecMathCubicBezier(0.0, 0.0, 0.58, 1.0, t);
