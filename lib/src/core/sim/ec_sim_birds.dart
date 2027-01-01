// ec_sim_birds.dart

/// Pure-Dart defaults, shape/boundary enums, and zero-allocation SoA Boids
/// flocking simulation.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';
import '../math/ec_math_common.dart';
import '../math/ec_math_spatial_hash.dart';

/// Built-in bird shapes rendered by [EcSimBirds].
enum EcBirdShape {
  /// Graceful curved gull/bird silhouette with animated flapping wings.
  silhouette,

  /// Sleek swept-wing swift with a forked swallow tail.
  swift,

  /// Crisp angular origami paper-bird polygon.
  origami,

  /// Minimalist chevron / paper-dart shape with subtle wing flex.
  dart,
}

/// Edge behavior for birds in [EcSimBirds].
enum EcBirdsBoundary {
  /// Birds steer smoothly inward as they approach simulation bounds.
  softTurn,

  /// Birds wrap seamlessly from one edge to the opposite edge.
  wrap,
}

/// Canonical default parameter values for [EcSimBirds].
abstract final class EcSimBirdsDefaults {
  /// Default number of birds in the flock.
  static const int birdCount = 48;

  /// First default bird color ARGB integer.
  static const int color0 = 0xD9FFFFFF;

  /// Second default bird color ARGB integer.
  static const int color1 = 0xB3E2E8F0;

  /// Third default bird color ARGB integer.
  static const int color2 = 0x8CCBD5E1;

  /// Default bird silhouette shape.
  static const EcBirdShape shape = .silhouette;

  /// Default boundary mode.
  static const EcBirdsBoundary boundary = .softTurn;

  /// Default base bird size in logical pixels.
  static const double birdSize = 10.0;

  /// Default flight speed multiplier.
  static const double speed = 1.0;

  /// Default wing-flapping frequency in radians per second.
  static const double flapSpeed = 8.0;

  /// Default neighbor perception radius in logical pixels.
  static const double perceptionRadius = 72.0;

  /// Default separation steering weight.
  static const double separationWeight = 1.4;

  /// Default alignment steering weight.
  static const double alignmentWeight = 1.0;

  /// Default cohesion steering weight.
  static const double cohesionWeight = 0.8;

  /// Default deterministic random seed.
  static const int seed = 7;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;
}

/// Zero-allocation Structure-of-Arrays (SoA) Boids flocking simulation.
///
/// Automatically switches to [EcMathSpatialHashGrid] for flocks larger than
/// 48 birds while keeping the neighbor query loop allocation-free.
class EcSimBirds {
  /// Creates a flocking simulation for [count] birds seeded with [seed].
  EcSimBirds({required int count, required int colorCount, required int seed}) {
    _initBuffers(count, colorCount, seed);
  }

  static const int _gridThreshold = 48;

  /// Number of birds in the flock.
  late int count;

  /// Bird X positions in logical pixels (normalized `[0, 1)` before first
  /// [ensureSize]).
  late Float64List x;

  /// Bird Y positions in logical pixels (normalized `[0, 1)` before first
  /// [ensureSize]).
  late Float64List y;

  /// Bird X velocities in logical pixels per second.
  late Float64List vx;

  /// Bird Y velocities in logical pixels per second.
  late Float64List vy;

  /// Wing-flap phase angles in radians.
  late Float64List flapPhase;

  /// Per-bird wing-flap frequency multipliers.
  late Float64List flapRate;

  /// Per-bird parallax size multipliers in `[0.68, 1.24]`.
  late Float64List scale;

  /// Assigned palette color indices.
  late Uint16List colorIndex;

  late Float64List _ax;
  late Float64List _ay;
  final EcMathSpatialHashGrid _grid = EcMathSpatialHashGrid();

  double _width = 0.0;
  double _height = 0.0;
  bool _initialized = false;

  void _initBuffers(int newCount, int colorCount, int seed) {
    count = newCount;
    x = Float64List(newCount);
    y = Float64List(newCount);
    vx = Float64List(newCount);
    vy = Float64List(newCount);
    flapPhase = Float64List(newCount);
    flapRate = Float64List(newCount);
    scale = Float64List(newCount);
    colorIndex = Uint16List(newCount);
    _ax = Float64List(newCount);
    _ay = Float64List(newCount);

    final rng = math.Random(seed);
    for (var i = 0; i < newCount; i++) {
      x[i] = rng.nextDouble();
      y[i] = rng.nextDouble();
      final angle = rng.nextDouble() * math.pi * 2.0;
      final spd = 65.0 + rng.nextDouble() * 45.0;
      vx[i] = math.cos(angle) * spd;
      vy[i] = math.sin(angle) * spd;
      flapPhase[i] = rng.nextDouble() * math.pi * 2.0;
      flapRate[i] = 0.85 + rng.nextDouble() * 0.35;
      scale[i] = 0.68 + rng.nextDouble() * 0.56;
      colorIndex[i] = colorCount > 0 ? rng.nextInt(colorCount) : 0;
    }

    if (_width > 0.0 && _height > 0.0) {
      for (var i = 0; i < newCount; i++) {
        x[i] *= _width;
        y[i] *= _height;
      }
      _initialized = true;
    } else {
      _initialized = false;
    }
  }

  /// Rebuilds all bird buffers deterministically for [count], [colorCount], and
  /// [seed].
  void reallocate({
    required int count,
    required int colorCount,
    required int seed,
  }) {
    _initBuffers(count, colorCount, seed);
  }

  /// Reassigns palette indices deterministically without resetting positions.
  void reassignColors(int colorCount, int seed) {
    ecSimAssignColorIndices(
      colorIndex,
      count: count,
      colorCount: colorCount,
      seed: seed,
      salt: 0x5F3759DF,
    );
  }

  /// Syncs simulation bounds with logical viewport dimensions [width] by
  /// [height].
  void ensureSize(double width, double height) {
    if (width <= 0.0 || height <= 0.0) return;
    if (!_initialized) {
      for (var i = 0; i < count; i++) {
        x[i] *= width;
        y[i] *= height;
      }
      _width = width;
      _height = height;
      _initialized = true;
      return;
    }
    if (width == _width && height == _height) return;
    final sx = width / _width;
    final sy = height / _height;
    for (var i = 0; i < count; i++) {
      x[i] *= sx;
      y[i] *= sy;
    }
    _width = width;
    _height = height;
  }

  /// Advances flocking physics and wing-flap phases by [dt] seconds.
  void step({
    required double dt,
    required EcBirdsBoundary boundary,
    required double birdSize,
    required double speed,
    required double flapSpeed,
    required double perceptionRadius,
    required double separationWeight,
    required double alignmentWeight,
    required double cohesionWeight,
  }) {
    if (!_initialized || _width <= 0.0 || _height <= 0.0) return;

    final n = count;
    if (speed == 0.0) {
      for (var i = 0; i < n; i++) {
        flapPhase[i] += dt * flapSpeed * flapRate[i];
      }
      return;
    }

    final w = _width;
    final h = _height;
    final halfW = w * 0.5;
    final halfH = h * 0.5;
    final wrap = boundary == .wrap;

    final maxSpeed = 115.0 * speed;
    final minSpeed = 48.0 * speed;
    final maxForce = 210.0 * speed;
    final maxForceSq = maxForce * maxForce;

    final percSq = perceptionRadius * perceptionRadius;
    final sepRadius = ecMathClamp(
      perceptionRadius * 0.42,
      birdSize * 1.6,
      perceptionRadius,
    );
    final sepSq = sepRadius * sepRadius;

    final useGrid = n > _gridThreshold;
    if (useGrid) {
      _grid.rebuild(
        width: w,
        height: h,
        cellSize: ecMathClamp(perceptionRadius, 16.0, 256.0),
        xs: x,
        ys: y,
        count: n,
      );
    }

    final cellHead = _grid.cellHead;
    final nextItem = _grid.nextItem;
    final gridCols = _grid.cols;
    final gridRows = _grid.rows;
    final margin = ecMathClamp(math.min(w, h) * 0.12, 24.0, 90.0);
    final turnFactor = 260.0 * speed;

    for (var i = 0; i < n; i++) {
      final xi = x[i];
      final yi = y[i];
      final vxi = vx[i];
      final vyi = vy[i];

      var sepX = 0.0;
      var sepY = 0.0;
      var aliX = 0.0;
      var aliY = 0.0;
      var cohX = 0.0;
      var cohY = 0.0;
      var neighbors = 0;
      var sepNeighbors = 0;

      if (useGrid) {
        final cx = _grid.cellX(xi);
        final cy = _grid.cellY(yi);

        final minDy = wrap ? -1 : (cy > 0 ? -1 : 0);
        final maxDy = wrap ? 1 : (cy < gridRows - 1 ? 1 : 0);
        final minDx = wrap ? -1 : (cx > 0 ? -1 : 0);
        final maxDx = wrap ? 1 : (cx < gridCols - 1 ? 1 : 0);

        for (var oy = minDy; oy <= maxDy; oy++) {
          var ny = cy + oy;
          if (wrap) {
            if (ny < 0) {
              ny += gridRows;
            } else if (ny >= gridRows) {
              ny -= gridRows;
            }
          }
          final rowOffset = ny * gridCols;

          for (var ox = minDx; ox <= maxDx; ox++) {
            var nx = cx + ox;
            if (wrap) {
              if (nx < 0) {
                nx += gridCols;
              } else if (nx >= gridCols) {
                nx -= gridCols;
              }
            }

            var j = cellHead[rowOffset + nx];
            while (j != -1) {
              if (j != i) {
                var dx = x[j] - xi;
                var dy = y[j] - yi;
                if (wrap) {
                  if (dx > halfW) {
                    dx -= w;
                  } else if (dx < -halfW) {
                    dx += w;
                  }
                  if (dy > halfH) {
                    dy -= h;
                  } else if (dy < -halfH) {
                    dy += h;
                  }
                }
                final distSq = dx * dx + dy * dy;
                if (distSq > 1e-6 && distSq < percSq) {
                  neighbors++;
                  aliX += vx[j];
                  aliY += vy[j];
                  cohX += dx;
                  cohY += dy;
                  if (distSq < sepSq) {
                    sepNeighbors++;
                    final invDistSq = 1.0 / distSq;
                    sepX -= dx * invDistSq;
                    sepY -= dy * invDistSq;
                  }
                }
              }
              j = nextItem[j];
            }
          }
        }
      } else {
        for (var j = 0; j < n; j++) {
          if (j == i) continue;
          var dx = x[j] - xi;
          var dy = y[j] - yi;
          if (wrap) {
            if (dx > halfW) {
              dx -= w;
            } else if (dx < -halfW) {
              dx += w;
            }
            if (dy > halfH) {
              dy -= h;
            } else if (dy < -halfH) {
              dy += h;
            }
          }
          final distSq = dx * dx + dy * dy;
          if (distSq > 1e-6 && distSq < percSq) {
            neighbors++;
            aliX += vx[j];
            aliY += vy[j];
            cohX += dx;
            cohY += dy;
            if (distSq < sepSq) {
              sepNeighbors++;
              final invDistSq = 1.0 / distSq;
              sepX -= dx * invDistSq;
              sepY -= dy * invDistSq;
            }
          }
        }
      }

      var fx = 0.0;
      var fy = 0.0;

      if (neighbors > 0) {
        final invN = 1.0 / neighbors;

        if (alignmentWeight > 0.0) {
          final avgVx = aliX * invN;
          final avgVy = aliY * invN;
          final magSq = avgVx * avgVx + avgVy * avgVy;
          if (magSq > 1e-6) {
            final invMag = maxSpeed / math.sqrt(magSq);
            fx += (avgVx * invMag - vxi) * alignmentWeight;
            fy += (avgVy * invMag - vyi) * alignmentWeight;
          }
        }

        if (cohesionWeight > 0.0) {
          final cxAvg = cohX * invN;
          final cyAvg = cohY * invN;
          final magSq = cxAvg * cxAvg + cyAvg * cyAvg;
          if (magSq > 1e-6) {
            final invMag = maxSpeed / math.sqrt(magSq);
            fx += (cxAvg * invMag - vxi) * cohesionWeight;
            fy += (cyAvg * invMag - vyi) * cohesionWeight;
          }
        }
      }

      if (sepNeighbors > 0 && separationWeight > 0.0) {
        final magSq = sepX * sepX + sepY * sepY;
        if (magSq > 1e-6) {
          final invMag = maxSpeed / math.sqrt(magSq);
          fx += (sepX * invMag - vxi) * separationWeight;
          fy += (sepY * invMag - vyi) * separationWeight;
        }
      }

      final wanderAngle = flapPhase[i] * 0.25 + i * 0.73;
      fx += math.cos(wanderAngle) * (14.0 * speed);
      fy += math.sin(wanderAngle) * (14.0 * speed);

      if (!wrap) {
        if (xi < margin) {
          fx += turnFactor * (1.0 - xi / margin);
        } else if (xi > w - margin) {
          fx -= turnFactor * (1.0 - (w - xi) / margin);
        }
        if (yi < margin) {
          fy += turnFactor * (1.0 - yi / margin);
        } else if (yi > h - margin) {
          fy -= turnFactor * (1.0 - (h - yi) / margin);
        }
      }

      final fSq = fx * fx + fy * fy;
      if (fSq > maxForceSq) {
        final invF = maxForce / math.sqrt(fSq);
        fx *= invF;
        fy *= invF;
      }

      _ax[i] = fx;
      _ay[i] = fy;
    }

    for (var i = 0; i < n; i++) {
      var nvx = vx[i] + _ax[i] * dt;
      var nvy = vy[i] + _ay[i] * dt;

      final depthSpeedFactor = 0.85 + 0.25 * scale[i];
      final birdMax = maxSpeed * depthSpeedFactor;
      final birdMin = minSpeed * depthSpeedFactor;
      final spdSq = nvx * nvx + nvy * nvy;
      if (spdSq > birdMax * birdMax) {
        final inv = birdMax / math.sqrt(spdSq);
        nvx *= inv;
        nvy *= inv;
      } else if (spdSq < birdMin * birdMin) {
        if (spdSq > 1e-6) {
          final inv = birdMin / math.sqrt(spdSq);
          nvx *= inv;
          nvy *= inv;
        } else {
          nvx = birdMin;
          nvy = 0.0;
        }
      }

      vx[i] = nvx;
      vy[i] = nvy;

      var nx = x[i] + nvx * dt;
      var ny = y[i] + nvy * dt;

      if (wrap) {
        if (nx < 0.0) {
          nx += w;
        } else if (nx >= w) {
          nx -= w;
        }
        if (ny < 0.0) {
          ny += h;
        } else if (ny >= h) {
          ny -= h;
        }
      } else {
        if (nx < 0.0) {
          nx = 0.0;
          vx[i] = nvx.abs();
        } else if (nx > w) {
          nx = w;
          vx[i] = -nvx.abs();
        }
        if (ny < 0.0) {
          ny = 0.0;
          vy[i] = nvy.abs();
        } else if (ny > h) {
          ny = h;
          vy[i] = -nvy.abs();
        }
      }

      x[i] = nx;
      y[i] = ny;
      flapPhase[i] += dt * flapSpeed * flapRate[i];
    }
  }
}
