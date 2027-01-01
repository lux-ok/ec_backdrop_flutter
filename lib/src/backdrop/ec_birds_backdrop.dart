// ec_birds_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Built-in bird shapes rendered by [EcBirdsBackdrop].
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

/// Edge behavior for birds in [EcBirdsBackdrop].
enum EcBirdsBoundary {
  /// Birds steer smoothly inward as they approach canvas edges.
  softTurn,

  /// Birds wrap seamlessly from one edge to the opposite edge.
  wrap,
}

/// Custom bird drawing callback for [EcBirdsBackdrop].
///
/// The [canvas] is already translated to the bird's position and rotated so
/// that `+X` points along the bird's flight direction. [size] is the bird's
/// scaled radius/length in logical pixels, [flap] oscillates in `[-1.0, 1.0]`
/// for wing animation, and [paint] is pre-configured with the bird's color.
typedef EcBirdPainter = void Function(
  Canvas canvas,
  double size,
  double flap,
  Paint paint,
);

/// Flocking birds backdrop powered by a zero-allocation SoA Boids simulation.
///
/// Uses flat [Float64List] / [Int32List] buffers, an automatic spatial hash
/// grid for large flocks (`> 48` birds), batched [Path] rendering, and a
/// [ChangeNotifier] repaint hook so animation frames avoid widget rebuilds and
/// per-frame GC churn.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.birds()
/// ```
///
/// ### Customizing colors, shape, and flock behavior
/// ```dart
/// const EcBackdrop.birds(
///   birdCount: 80,
///   colors: [Color(0xD91E293B), Color(0xBF334155), Color(0x99475569)],
///   shape: .swift,
///   boundary: .softTurn,
///   birdSize: 12.0,
///   speed: 1.2,
///   flapSpeed: 9.0,
/// )
/// ```
///
/// ### Custom bird shape with [birdPainter]
/// When [birdPainter] is provided, it overrides [shape]. The [Canvas] is
/// pre-translated to each bird's center and rotated so `+X` points forward:
/// ```dart
/// EcBackdrop.birds(
///   birdCount: 40,
///   colors: const [Color(0xE6F59E0B), Color(0xCCEF4444)],
///   birdPainter: (canvas, size, flap, paint) {
///     final wingY = size * (0.9 - 0.25 * flap.abs());
///     final path = Path()
///       ..moveTo(size * 0.8, 0)
///       ..lineTo(-size * 0.5, wingY)
///       ..lineTo(-size * 0.2, 0)
///       ..lineTo(-size * 0.5, -wingY)
///       ..close();
///     canvas.drawPath(path, paint);
///   },
/// )
/// ```
///
/// Set both [speed] and [flapSpeed] to `0.0` for frozen birds with no active
/// [Ticker].
class const EcBirdsBackdrop({
  super.key,

  /// Number of birds in the flock. Must be positive.
  ///
  /// Flocks with more than 48 birds automatically switch to a zero-allocation
  /// spatial hash grid for neighbor queries. Defaults to `48`.
  final int birdCount = 48,

  /// Color palette assigned across birds in the flock.
  ///
  /// Pass a single-element list for uniform color, or multiple colors for
  /// visual depth. Built-in shapes batch all birds of the same color into a
  /// single `canvas.drawPath` call per frame. If empty, nothing is painted.
  final List<Color> colors = const [
    Color(0xD9FFFFFF),
    Color(0xB3E2E8F0),
    Color(0x8CCBD5E1),
  ],

  /// Built-in animated bird silhouette used when [birdPainter] is `null`.
  ///
  /// See [EcBirdShape] for available presets (`silhouette`, `swift`,
  /// `origami`, `dart`). Defaults to [EcBirdShape.silhouette].
  final EcBirdShape shape = .silhouette,

  /// Optional custom drawing callback that overrides [shape].
  ///
  /// See [EcBirdPainter] for coordinate space and parameter details.
  final EcBirdPainter? birdPainter,

  /// Edge behavior when birds reach the viewport boundary.
  ///
  /// Use [EcBirdsBoundary.softTurn] (default) for natural circling inside the
  /// viewport, or [EcBirdsBoundary.wrap] for seamless edge-to-edge wrapping.
  final EcBirdsBoundary boundary = .softTurn,

  /// Base size (approximate half-wingspan / length in logical pixels) of each
  /// bird before per-bird parallax scaling (`0.68x`–`1.24x`). Defaults to `10.0`.
  final double birdSize = 10.0,

  /// Flight speed multiplier.
  ///
  /// `1.0` gives a gentle cruising speed; `0.0` freezes bird movement (birds
  /// still hover and flap if [flapSpeed] > `0.0`). Defaults to `1.0`.
  final double speed = 1.0,

  /// Wing-flapping frequency in radians per second.
  ///
  /// Set to `0.0` for gliding wings. Defaults to `8.0`.
  final double flapSpeed = 8.0,

  /// Neighbor detection radius in logical pixels for alignment and cohesion.
  ///
  /// Larger values create bigger, more synchronized flocks; smaller values
  /// create looser, independent clusters. Defaults to `72.0`.
  final double perceptionRadius = 72.0,

  /// Strength of the separation rule (repelling overly close neighbors).
  ///
  /// Increase to keep birds more spaced apart. Defaults to `1.4`.
  final double separationWeight = 1.4,

  /// Strength of the alignment rule (matching nearby neighbors' heading).
  ///
  /// Increase for more parallel, stream-like flight paths. Defaults to `1.0`.
  final double alignmentWeight = 1.0,

  /// Strength of the cohesion rule (steering toward nearby neighbors' center).
  ///
  /// Increase for tighter, more compact flocks. Defaults to `0.85`.
  final double cohesionWeight = 0.85,

  /// Deterministic random seed for initial positions, velocities, scale,
  /// flapping phase, and color assignment. Defaults to `7`.
  final int seed = 7,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = 1.0,

  /// Optional playback controller for imperative [EcBackdropController.start],
  /// [EcBackdropController.pause], [EcBackdropController.stop], and
  /// [EcBackdropController.restart] control. Defaults to `null`.
  @override final EcBackdropController? controller,

  /// Whether animation starts automatically when mounted. Ignored if
  /// [controller] already has an explicit playback status. Defaults to `true`.
  @override final bool autoStart = true,

  /// Duration of the opacity fade-in when transitioning from stopped to
  /// visible. Non-positive values (including [Duration.zero]) disable fade-in.
  /// Defaults to `Duration(milliseconds: 300)`.
  @override final Duration fadeInDuration = const Duration(milliseconds: 300),

  /// Duration of the opacity fade-out when transitioning from visible to
  /// stopped. Non-positive values (including [Duration.zero]) disable fade-out.
  /// Defaults to `Duration(milliseconds: 300)`.
  @override final Duration fadeOutDuration = const Duration(milliseconds: 300),
}) extends StatefulWidget implements EcAnimatedBackdrop {
  this
    : assert(birdCount > 0, 'birdCount must be positive.'),
      assert(birdSize > 0.0, 'birdSize must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(flapSpeed >= 0.0, 'flapSpeed must be non-negative.'),
      assert(perceptionRadius > 0.0, 'perceptionRadius must be positive.'),
      assert(separationWeight >= 0.0, 'separationWeight must be non-negative.'),
      assert(alignmentWeight >= 0.0, 'alignmentWeight must be non-negative.'),
      assert(cohesionWeight >= 0.0, 'cohesionWeight must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcBirdsBackdrop> createState() => _EcBirdsBackdropState();
}

class _EcBirdsBackdropState extends State<EcBirdsBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  late final _BoidFlock _flock;

  @override
  EcBackdropController? get backdropController => widget.controller;

  @override
  bool get backdropAutoStart => widget.autoStart;

  @override
  bool get backdropHasActiveRate =>
      widget.speed > 0.0 || widget.flapSpeed > 0.0;

  @override
  double get backdropOpacity => widget.opacity;

  @override
  Duration get backdropFadeInDuration => widget.fadeInDuration;

  @override
  Duration get backdropFadeOutDuration => widget.fadeOutDuration;

  @override
  void onBackdropTick(double dt) {
    _flock.step(
      dt: dt,
      boundary: widget.boundary,
      birdSize: widget.birdSize,
      speed: widget.speed,
      flapSpeed: widget.flapSpeed,
      perceptionRadius: widget.perceptionRadius,
      separationWeight: widget.separationWeight,
      alignmentWeight: widget.alignmentWeight,
      cohesionWeight: widget.cohesionWeight,
    );
  }

  @override
  void onBackdropReset() {
    _flock.reallocate(
      count: widget.birdCount,
      colorCount: widget.colors.length,
      seed: widget.seed,
    );
  }

  @override
  void initState() {
    super.initState();
    _flock = _BoidFlock(
      count: widget.birdCount,
      colorCount: widget.colors.length,
      seed: widget.seed,
    );
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcBirdsBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.birdCount != widget.birdCount ||
        oldWidget.seed != widget.seed) {
      _flock.reallocate(
        count: widget.birdCount,
        colorCount: widget.colors.length,
        seed: widget.seed,
      );
    } else if (oldWidget.colors.length != widget.colors.length) {
      _flock.reassignColors(widget.colors.length, widget.seed);
    }
    updateBackdropPlayback(
      oldController: oldWidget.controller,
      oldAutoStart: oldWidget.autoStart,
      rateChanged:
          oldWidget.speed != widget.speed ||
          oldWidget.flapSpeed != widget.flapSpeed ||
          (oldWidget.opacity > 0.0) != (widget.opacity > 0.0),
    );
  }

  @override
  void dispose() {
    disposeBackdropPlayback();
    _flock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => buildBackdropLayer(
    () => RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(
          painter: _EcBirdsPainter(
            flock: _flock,
            colors: ecScaleColorsOpacity(widget.colors, widget.opacity),
            shape: widget.shape,
            birdPainter: widget.birdPainter,
            birdSize: widget.birdSize,
          ),
        ),
      ),
    ),
  );
}

/// Structure-of-Arrays (SoA) Boids simulation state.
///
/// Extends [ChangeNotifier] so [CustomPainter] repaints directly without
/// triggering widget rebuilds.
class _BoidFlock extends ChangeNotifier {
  _BoidFlock({required int count, required int colorCount, required int seed}) {
    _initBuffers(count, colorCount, seed);
  }

  static const int _gridThreshold = 48;

  late int count;
  late Float64List x;
  late Float64List y;
  late Float64List vx;
  late Float64List vy;
  late Float64List flapPhase;
  late Float64List flapRate;
  late Float64List scale;
  late Uint16List colorIndex;

  // Scratch acceleration buffers (pre-allocated to avoid per-frame GC).
  late Float64List _ax;
  late Float64List _ay;

  // Spatial hash grid linked-list buffers (zero per-frame allocation).
  Int32List _cellHead = Int32List(0);
  late Int32List _nextBird;
  int _gridCols = 0;
  int _gridRows = 0;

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
    _nextBird = Int32List(newCount);

    final rng = math.Random(seed);
    for (var i = 0; i < newCount; i++) {
      // Normalized [0, 1) until the first non-empty canvas Size arrives.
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

  void reallocate({
    required int count,
    required int colorCount,
    required int seed,
  }) {
    _initBuffers(count, colorCount, seed);
    notifyListeners();
  }

  void reassignColors(int colorCount, int seed) {
    final rng = math.Random(seed ^ 0x5F3759DF);
    for (var i = 0; i < count; i++) {
      colorIndex[i] = colorCount > 0 ? rng.nextInt(colorCount) : 0;
    }
    notifyListeners();
  }

  /// Syncs simulation bounds with the painted [Size] without calling
  /// [notifyListeners] (safe to invoke inside [CustomPainter.paint]).
  void ensureSize(Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;
    if (!_initialized) {
      for (var i = 0; i < count; i++) {
        x[i] *= w;
        y[i] *= h;
      }
      _width = w;
      _height = h;
      _initialized = true;
      return;
    }
    if (w == _width && h == _height) return;
    final sx = w / _width;
    final sy = h / _height;
    for (var i = 0; i < count; i++) {
      x[i] *= sx;
      y[i] *= sy;
    }
    _width = w;
    _height = h;
  }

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
      // Stationary hover: only advance wing flap phase.
      for (var i = 0; i < n; i++) {
        flapPhase[i] += dt * flapSpeed * flapRate[i];
      }
      notifyListeners();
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
    final sepRadius = (perceptionRadius * 0.42).clamp(
      birdSize * 1.6,
      perceptionRadius,
    );
    final sepSq = sepRadius * sepRadius;

    final useGrid = n > _gridThreshold;
    var invCellSize = 0.0;
    if (useGrid) {
      final cellSize = perceptionRadius.clamp(16.0, 256.0);
      invCellSize = 1.0 / cellSize;
      _gridCols = math.max(1, (w * invCellSize).ceil());
      _gridRows = math.max(1, (h * invCellSize).ceil());
      final totalCells = _gridCols * _gridRows;
      if (_cellHead.length < totalCells) {
        _cellHead = Int32List(totalCells);
      }
      _cellHead.fillRange(0, totalCells, -1);

      for (var i = 0; i < n; i++) {
        var cx = (x[i] * invCellSize).floor();
        var cy = (y[i] * invCellSize).floor();
        if (cx < 0) {
          cx = 0;
        } else if (cx >= _gridCols) {
          cx = _gridCols - 1;
        }
        if (cy < 0) {
          cy = 0;
        } else if (cy >= _gridRows) {
          cy = _gridRows - 1;
        }
        final cell = cy * _gridCols + cx;
        _nextBird[i] = _cellHead[cell];
        _cellHead[cell] = i;
      }
    }

    final margin = (math.min(w, h) * 0.12).clamp(24.0, 90.0);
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
        var cx = (xi * invCellSize).floor();
        var cy = (yi * invCellSize).floor();
        if (cx < 0) {
          cx = 0;
        } else if (cx >= _gridCols) {
          cx = _gridCols - 1;
        }
        if (cy < 0) {
          cy = 0;
        } else if (cy >= _gridRows) {
          cy = _gridRows - 1;
        }

        final minDy = wrap ? -1 : (cy > 0 ? -1 : 0);
        final maxDy = wrap ? 1 : (cy < _gridRows - 1 ? 1 : 0);
        final minDx = wrap ? -1 : (cx > 0 ? -1 : 0);
        final maxDx = wrap ? 1 : (cx < _gridCols - 1 ? 1 : 0);

        for (var oy = minDy; oy <= maxDy; oy++) {
          var ny = cy + oy;
          if (wrap) {
            if (ny < 0) {
              ny += _gridRows;
            } else if (ny >= _gridRows) {
              ny -= _gridRows;
            }
          }
          final rowOffset = ny * _gridCols;

          for (var ox = minDx; ox <= maxDx; ox++) {
            var nx = cx + ox;
            if (wrap) {
              if (nx < 0) {
                nx += _gridCols;
              } else if (nx >= _gridCols) {
                nx -= _gridCols;
              }
            }

            var j = _cellHead[rowOffset + nx];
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
              j = _nextBird[j];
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

        // Alignment: steer toward average heading of neighbors.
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

        // Cohesion: steer toward center of mass of neighbors.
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

      // Separation: steer away from overly close neighbors.
      if (sepNeighbors > 0 && separationWeight > 0.0) {
        final magSq = sepX * sepX + sepY * sepY;
        if (magSq > 1e-6) {
          final invMag = maxSpeed / math.sqrt(magSq);
          fx += (sepX * invMag - vxi) * separationWeight;
          fy += (sepY * invMag - vyi) * separationWeight;
        }
      }

      // Subtle organic wander so sparse flocks glide gracefully.
      final wanderAngle = flapPhase[i] * 0.25 + i * 0.73;
      fx += math.cos(wanderAngle) * (14.0 * speed);
      fy += math.sin(wanderAngle) * (14.0 * speed);

      // Soft boundary steering keeps birds naturally circling inside the view.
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

      // Clamp steering acceleration.
      final fSq = fx * fx + fy * fy;
      if (fSq > maxForceSq) {
        final invF = maxForce / math.sqrt(fSq);
        fx *= invF;
        fy *= invF;
      }

      _ax[i] = fx;
      _ay[i] = fy;
    }

    // Integrate positions & velocities.
    for (var i = 0; i < n; i++) {
      var nvx = vx[i] + _ax[i] * dt;
      var nvy = vy[i] + _ay[i] * dt;

      // Scale speed slightly by bird depth/scale for natural parallax.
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

    notifyListeners();
  }
}

class _EcBirdsPainter extends CustomPainter {
  _EcBirdsPainter({
    required this.flock,
    required this.colors,
    required this.shape,
    required this.birdPainter,
    required this.birdSize,
  }) : super(repaint: flock);

  final _BoidFlock flock;
  final List<Color> colors;
  final EcBirdShape shape;
  final EcBirdPainter? birdPainter;
  final double birdSize;

  // Reused across frames for zero per-frame Path / Paint allocations.
  final Path _path = Path();
  final Paint _paint = Paint()
    ..style = .fill
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || colors.isEmpty) return;
    flock.ensureSize(size);

    final n = flock.count;
    final x = flock.x;
    final y = flock.y;
    final vx = flock.vx;
    final vy = flock.vy;
    final flapPhase = flock.flapPhase;
    final scale = flock.scale;
    final colorIndex = flock.colorIndex;

    final customPainter = birdPainter;
    if (customPainter != null) {
      for (var i = 0; i < n; i++) {
        _paint
          ..style = .fill
          ..color = colors[colorIndex[i] % colors.length];
        canvas.save();
        canvas.translate(x[i], y[i]);
        canvas.rotate(math.atan2(vy[i], vx[i]));
        customPainter(
          canvas,
          birdSize * scale[i],
          math.sin(flapPhase[i]),
          _paint,
        );
        canvas.restore();
      }
      return;
    }

    _paint.style = .fill;

    // Batched zero-GC rendering: 1 drawPath call per color bucket, using direct
    // 2D orthonormal basis projection instead of canvas save/rotate/restore.
    final colorCount = colors.length;
    for (var c = 0; c < colorCount; c++) {
      _path.reset();
      var hasAny = false;

      for (var i = 0; i < n; i++) {
        if (colorIndex[i] % colorCount != c) continue;
        hasAny = true;

        final bx = x[i];
        final by = y[i];
        final bvx = vx[i];
        final bvy = vy[i];
        final spdSq = bvx * bvx + bvy * bvy;
        final double fx;
        final double fy;
        if (spdSq > 1e-6) {
          final invSpd = 1.0 / math.sqrt(spdSq);
          fx = bvx * invSpd;
          fy = bvy * invSpd;
        } else {
          fx = 1.0;
          fy = 0.0;
        }
        // Right-hand perpendicular basis vector.
        final rx = -fy;
        final ry = fx;

        final s = birdSize * scale[i];
        final flap = math.sin(flapPhase[i]);

        switch (shape) {
          case .silhouette:
            _addSilhouette(_path, bx, by, fx, fy, rx, ry, s, flap);
          case .swift:
            _addSwift(_path, bx, by, fx, fy, rx, ry, s, flap);
          case .origami:
            _addOrigami(_path, bx, by, fx, fy, rx, ry, s, flap);
          case .dart:
            _addDart(_path, bx, by, fx, fy, rx, ry, s, flap);
        }
      }

      if (hasAny) {
        _paint.color = colors[c];
        canvas.drawPath(_path, _paint);
      }
    }
  }

  static void _addSilhouette(
    Path path,
    double bx,
    double by,
    double fx,
    double fy,
    double rx,
    double ry,
    double s,
    double flap,
  ) {
    final absFlap = flap < 0.0 ? -flap : flap;
    final span = s * (1.08 - 0.2 * absFlap);
    final tipX = s * (-0.16 - 0.36 * flap);
    final midX = s * (0.28 - 0.14 * flap);
    final midY = span * 0.56;

    // Nose
    final noseX = bx + fx * (0.58 * s);
    final noseY = by + fy * (0.58 * s);

    // Right wing
    final rMidX = bx + fx * midX + rx * midY;
    final rMidY = by + fy * midX + ry * midY;
    final rTipX = bx + fx * tipX + rx * span;
    final rTipY = by + fy * tipX + ry * span;
    final rInX = bx + fx * (-0.12 * s) + rx * (0.24 * s);
    final rInY = by + fy * (-0.12 * s) + ry * (0.24 * s);

    // Tail
    final tailX = bx + fx * (-0.48 * s);
    final tailY = by + fy * (-0.48 * s);

    // Left wing
    final lInX = bx + fx * (-0.12 * s) - rx * (0.24 * s);
    final lInY = by + fy * (-0.12 * s) - ry * (0.24 * s);
    final lTipX = bx + fx * tipX - rx * span;
    final lTipY = by + fy * tipX - ry * span;
    final lMidX = bx + fx * midX - rx * midY;
    final lMidY = by + fy * midX - ry * midY;

    path
      ..moveTo(noseX, noseY)
      ..quadraticBezierTo(rMidX, rMidY, rTipX, rTipY)
      ..quadraticBezierTo(rInX, rInY, tailX, tailY)
      ..quadraticBezierTo(lInX, lInY, lTipX, lTipY)
      ..quadraticBezierTo(lMidX, lMidY, noseX, noseY)
      ..close();
  }

  static void _addSwift(
    Path path,
    double bx,
    double by,
    double fx,
    double fy,
    double rx,
    double ry,
    double s,
    double flap,
  ) {
    final absFlap = flap < 0.0 ? -flap : flap;
    final span = s * (1.28 - 0.18 * absFlap);
    final tipX = s * (-0.34 - 0.3 * flap);

    final noseX = bx + fx * (0.76 * s);
    final noseY = by + fy * (0.76 * s);
    final rCtrlX = bx + fx * (0.3 * s) + rx * (span * 0.55);
    final rCtrlY = by + fy * (0.3 * s) + ry * (span * 0.55);
    final rTipX = bx + fx * tipX + rx * span;
    final rTipY = by + fy * tipX + ry * span;
    final rRootX = bx + fx * (-0.14 * s) + rx * (0.14 * s);
    final rRootY = by + fy * (-0.14 * s) + ry * (0.14 * s);
    final rForkX = bx + fx * (-0.78 * s) + rx * (0.22 * s);
    final rForkY = by + fy * (-0.78 * s) + ry * (0.22 * s);
    final notchX = bx + fx * (-0.42 * s);
    final notchY = by + fy * (-0.42 * s);
    final lForkX = bx + fx * (-0.78 * s) - rx * (0.22 * s);
    final lForkY = by + fy * (-0.78 * s) - ry * (0.22 * s);
    final lRootX = bx + fx * (-0.14 * s) - rx * (0.14 * s);
    final lRootY = by + fy * (-0.14 * s) - ry * (0.14 * s);
    final lTipX = bx + fx * tipX - rx * span;
    final lTipY = by + fy * tipX - ry * span;
    final lCtrlX = bx + fx * (0.3 * s) - rx * (span * 0.55);
    final lCtrlY = by + fy * (0.3 * s) - ry * (span * 0.55);

    path
      ..moveTo(noseX, noseY)
      ..quadraticBezierTo(rCtrlX, rCtrlY, rTipX, rTipY)
      ..lineTo(rRootX, rRootY)
      ..lineTo(rForkX, rForkY)
      ..lineTo(notchX, notchY)
      ..lineTo(lForkX, lForkY)
      ..lineTo(lRootX, lRootY)
      ..lineTo(lTipX, lTipY)
      ..quadraticBezierTo(lCtrlX, lCtrlY, noseX, noseY)
      ..close();
  }

  static void _addOrigami(
    Path path,
    double bx,
    double by,
    double fx,
    double fy,
    double rx,
    double ry,
    double s,
    double flap,
  ) {
    final absFlap = flap < 0.0 ? -flap : flap;
    final span = s * (1.15 - 0.24 * absFlap);
    final tipX = s * (-0.08 - 0.36 * flap);

    path
      ..moveTo(bx + fx * (0.86 * s), by + fy * (0.86 * s))
      ..lineTo(
        bx + fx * (0.18 * s) + rx * (0.2 * s),
        by + fy * (0.18 * s) + ry * (0.2 * s),
      )
      ..lineTo(bx + fx * tipX + rx * span, by + fy * tipX + ry * span)
      ..lineTo(
        bx + fx * (-0.34 * s) + rx * (0.24 * s),
        by + fy * (-0.34 * s) + ry * (0.24 * s),
      )
      ..lineTo(bx + fx * (-0.76 * s), by + fy * (-0.76 * s))
      ..lineTo(
        bx + fx * (-0.34 * s) - rx * (0.24 * s),
        by + fy * (-0.34 * s) - ry * (0.24 * s),
      )
      ..lineTo(bx + fx * tipX - rx * span, by + fy * tipX - ry * span)
      ..lineTo(
        bx + fx * (0.18 * s) - rx * (0.2 * s),
        by + fy * (0.18 * s) - ry * (0.2 * s),
      )
      ..close();
  }

  static void _addDart(
    Path path,
    double bx,
    double by,
    double fx,
    double fy,
    double rx,
    double ry,
    double s,
    double flap,
  ) {
    final absFlap = flap < 0.0 ? -flap : flap;
    final span = s * (0.68 - 0.1 * absFlap);
    final wingX = s * (-0.55 - 0.14 * flap);

    path
      ..moveTo(bx + fx * (0.85 * s), by + fy * (0.85 * s))
      ..lineTo(bx + fx * wingX + rx * span, by + fy * wingX + ry * span)
      ..lineTo(bx + fx * (-0.24 * s), by + fy * (-0.24 * s))
      ..lineTo(bx + fx * wingX - rx * span, by + fy * wingX - ry * span)
      ..close();
  }

  @override
  bool shouldRepaint(_EcBirdsPainter oldDelegate) =>
      oldDelegate.flock != flock ||
      oldDelegate.colors != colors ||
      oldDelegate.shape != shape ||
      oldDelegate.birdPainter != birdPainter ||
      oldDelegate.birdSize != birdSize;
}
