// ec_math_noise.dart

/// Deterministic, JS/Wasm-safe 2D hashing, value noise, and fractal Brownian
/// motion helpers shared across procedural algorithms.
library;

import 'ec_math_common.dart';

/// Multiplies two integers with 32-bit wrapping arithmetic.
///
/// Splits the left operand into 16-bit halves so intermediate products stay
/// below `2^53`, ensuring identical results across Dart VM, Dart2JS, and
/// Dart2Wasm.
int _mul32(int a, int b) {
  final a32 = a & 0xFFFFFFFF;
  final b32 = b & 0xFFFFFFFF;
  final lo = (a32 & 0xFFFF) * b32;
  final hi = (((a32 >>> 16) * b32) & 0xFFFF) << 16;
  return (lo + hi) & 0xFFFFFFFF;
}

/// Deterministic 2D integer lattice hash returning a value in `[0.0, 1.0]`.
double ecMathHash2D(int ix, int iy) {
  var n = (_mul32(ix, 374761393) + _mul32(iy, 668265263)) & 0xFFFFFFFF;
  n = _mul32(n ^ (n >>> 13), 1274126177);
  return ((n ^ (n >>> 16)) & 0x7FFFFFFF) / 2147483647.0;
}

/// C2-continuous 2D value noise returning a value in `[0.0, 1.0]`.
double ecMathValueNoise2D(double x, double y) {
  final ix = x.floor();
  final iy = y.floor();
  final u = ecMathQuinticSmoothstep(x - ix);
  final v = ecMathQuinticSmoothstep(y - iy);

  final a = ecMathHash2D(ix, iy);
  final b = ecMathHash2D(ix + 1, iy);
  final c = ecMathHash2D(ix, iy + 1);
  final d = ecMathHash2D(ix + 1, iy + 1);

  final ab = a + (b - a) * u;
  final cd = c + (d - c) * u;
  return ab + (cd - ab) * v;
}

/// Multi-octave 2D fractal Brownian motion normalized to `[0.0, 1.0]`.
///
/// Returns `0.0` when [octaves] is `<= 0`.
double ecMathFbm2D(
  double x,
  double y, {
  int octaves = 2,
  double lacunarity = 2.0,
  double gain = 0.5,
}) {
  if (octaves <= 0) return 0.0;
  var sum = 0.0;
  var amplitude = 1.0;
  var amplitudeSum = 0.0;
  var frequency = 1.0;

  for (var i = 0; i < octaves; i++) {
    sum += ecMathValueNoise2D(x * frequency, y * frequency) * amplitude;
    amplitudeSum += amplitude;
    frequency *= lacunarity;
    amplitude *= gain;
  }
  return amplitudeSum > 0.0 ? sum / amplitudeSum : 0.0;
}
