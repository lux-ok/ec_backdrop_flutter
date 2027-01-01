// ec_metaballs_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Organic liquid-glass / lava-lamp metaballs backdrop powered by zero-GC
/// Marching Squares iso-contouring.
///
/// Samples a metaball potential field into a pre-allocated [Float32List] grid
/// and traces smooth linearly-interpolated blobs into a single reused [Path]
/// per frame, avoiding shader-asset boilerplate and per-frame GC churn.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.metaballs()
/// ```
///
/// ### Customizing palette, outline mode, and blob sizes
/// ```dart
/// const EcBackdrop.metaballs(
///   ballCount: 8,
///   colors: [Color(0xA638BDF8), Color(0xA6818CF8), Color(0xA6F472B6)],
///   filled: false,
///   strokeWidth: 2.2,
///   speed: 1.1,
/// )
/// ```
///
/// Set [speed] to `0.0` for frozen metaballs with no active [Ticker].
class const EcMetaballsBackdrop({
  super.key,

  /// Number of drifting metaball blobs. Must be positive. Defaults to `7`.
  final int ballCount = 7,

  /// Gradient colors painted across the merged liquid blobs (or a single color
  /// if length is 1). If empty, nothing is painted.
  final List<Color> colors = const [
    Color(0x9938BDF8),
    Color(0x99818CF8),
    Color(0x99F472B6),
  ],

  /// Minimum blob influence radius in logical pixels. Must be positive.
  /// Defaults to `34.0`.
  final double minRadius = 34.0,

  /// Maximum blob influence radius in logical pixels. Must be `>= minRadius`.
  /// Defaults to `66.0`.
  final double maxRadius = 66.0,

  /// Marching Squares sampling cell size in logical pixels. Smaller values
  /// yield smoother silhouettes at slightly higher CPU cost. Must be `>= 6.0`.
  /// Defaults to `10.0`.
  final double resolution = 10.0,

  /// Iso-surface potential threshold. Higher values shrink blobs and tighten
  /// necks; lower values expand and merge them earlier. Defaults to `1.0`.
  final double threshold = 1.0,

  /// Whether to fill the interior of the metaballs (`true`) or stroke only
  /// their outer liquid contour (`false`). Defaults to `true`.
  final bool filled = true,

  /// Contour stroke width in logical pixels when [filled] is `false`.
  /// Defaults to `2.0`.
  final double strokeWidth = 2.0,

  /// Blob drift speed multiplier. Set to `0.0` for static blobs with no active
  /// [Ticker]. Defaults to `1.0`.
  final double speed = 1.0,

  /// Deterministic random seed for initial blob positions, velocities, and
  /// radii. Defaults to `71`.
  final int seed = 71,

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
    : assert(ballCount > 0, 'ballCount must be positive.'),
      assert(minRadius > 0.0, 'minRadius must be positive.'),
      assert(maxRadius >= minRadius, 'maxRadius must be >= minRadius.'),
      assert(resolution >= 6.0, 'resolution must be at least 6.0.'),
      assert(threshold > 0.0, 'threshold must be positive.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcMetaballsBackdrop> createState() => _EcMetaballsBackdropState();
}

class _EcMetaballsBackdropState extends State<EcMetaballsBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  late final _MetaballsSim _sim;

  @override
  EcBackdropController? get backdropController => widget.controller;

  @override
  bool get backdropAutoStart => widget.autoStart;

  @override
  bool get backdropHasActiveRate => widget.speed > 0.0;

  @override
  double get backdropOpacity => widget.opacity;

  @override
  Duration get backdropFadeInDuration => widget.fadeInDuration;

  @override
  Duration get backdropFadeOutDuration => widget.fadeOutDuration;

  @override
  void onBackdropTick(double dt) {
    _sim.step(dt: dt, speed: widget.speed);
  }

  @override
  void onBackdropReset() {
    _sim.reallocate(
      count: widget.ballCount,
      minRadius: widget.minRadius,
      maxRadius: widget.maxRadius,
      seed: widget.seed,
    );
  }

  @override
  void initState() {
    super.initState();
    _sim = _MetaballsSim(
      count: widget.ballCount,
      minRadius: widget.minRadius,
      maxRadius: widget.maxRadius,
      seed: widget.seed,
    );
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcMetaballsBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ballCount != widget.ballCount ||
        oldWidget.minRadius != widget.minRadius ||
        oldWidget.maxRadius != widget.maxRadius ||
        oldWidget.seed != widget.seed) {
      _sim.reallocate(
        count: widget.ballCount,
        minRadius: widget.minRadius,
        maxRadius: widget.maxRadius,
        seed: widget.seed,
      );
    }
    updateBackdropPlayback(
      oldController: oldWidget.controller,
      oldAutoStart: oldWidget.autoStart,
      rateChanged:
          oldWidget.speed != widget.speed ||
          (oldWidget.opacity > 0.0) != (widget.opacity > 0.0),
    );
  }

  @override
  void dispose() {
    disposeBackdropPlayback();
    _sim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => buildBackdropLayer(
    () => RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(
          painter: _EcMetaballsPainter(
            sim: _sim,
            colors: ecScaleColorsOpacity(widget.colors, widget.opacity),
            resolution: widget.resolution,
            threshold: widget.threshold,
            filled: widget.filled,
            strokeWidth: widget.strokeWidth,
          ),
        ),
      ),
    ),
  );
}

class _MetaballsSim extends ChangeNotifier {
  _MetaballsSim({
    required int count,
    required double minRadius,
    required double maxRadius,
    required int seed,
  }) {
    _initBuffers(count, minRadius, maxRadius, seed);
  }

  late int count;
  late Float64List x;
  late Float64List y;
  late Float64List vx;
  late Float64List vy;
  late Float64List rSq;

  Float32List field = Float32List(0);
  double _width = 0.0;
  double _height = 0.0;
  bool _initialized = false;

  void _initBuffers(int n, double minR, double maxR, int seed) {
    count = n;
    x = Float64List(n);
    y = Float64List(n);
    vx = Float64List(n);
    vy = Float64List(n);
    rSq = Float64List(n);

    final rng = math.Random(seed);
    for (var i = 0; i < n; i++) {
      x[i] = 0.15 + rng.nextDouble() * 0.7;
      y[i] = 0.15 + rng.nextDouble() * 0.7;
      final angle = rng.nextDouble() * math.pi * 2.0;
      final spd = 28.0 + rng.nextDouble() * 36.0;
      vx[i] = math.cos(angle) * spd;
      vy[i] = math.sin(angle) * spd;
      final r = minR + rng.nextDouble() * (maxR - minR);
      rSq[i] = r * r;
    }

    if (_width > 0.0 && _height > 0.0) {
      for (var i = 0; i < n; i++) {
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
    required double minRadius,
    required double maxRadius,
    required int seed,
  }) {
    _initBuffers(count, minRadius, maxRadius, seed);
    notifyListeners();
  }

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

  void step({required double dt, required double speed}) {
    if (!_initialized || _width <= 0.0 || _height <= 0.0) return;

    final w = _width;
    final h = _height;
    for (var i = 0; i < count; i++) {
      final pad = math.sqrt(rSq[i]) * 0.55;
      final minX = math.min(pad, w * 0.45);
      final maxX = math.max(w - pad, w * 0.55);
      final minY = math.min(pad, h * 0.45);
      final maxY = math.max(h - pad, h * 0.55);

      var nx = x[i] + vx[i] * speed * dt;
      var ny = y[i] + vy[i] * speed * dt;
      if (nx < minX) {
        nx = minX;
        vx[i] = vx[i].abs();
      } else if (nx > maxX) {
        nx = maxX;
        vx[i] = -vx[i].abs();
      }
      if (ny < minY) {
        ny = minY;
        vy[i] = vy[i].abs();
      } else if (ny > maxY) {
        ny = maxY;
        vy[i] = -vy[i].abs();
      }
      x[i] = nx;
      y[i] = ny;
    }

    notifyListeners();
  }
}

class _EcMetaballsPainter extends CustomPainter {
  _EcMetaballsPainter({
    required this.sim,
    required this.colors,
    required this.resolution,
    required this.threshold,
    required this.filled,
    required this.strokeWidth,
  }) : super(repaint: sim) {
    _stops = colors.length > 2
        ? List<double>.generate(
            colors.length,
            (i) => i / (colors.length - 1),
            growable: false,
          )
        : null;
  }

  final _MetaballsSim sim;
  final List<Color> colors;
  final double resolution;
  final double threshold;
  final bool filled;
  final double strokeWidth;

  final Path _path = Path();
  final Paint _paint = Paint()..isAntiAlias = true;
  late final List<double>? _stops;
  Size _cachedSize = Size.zero;
  ui.Shader? _gradientShader;

  // Scratch polygon vertices for filled Marching Squares cell clipping (max 6).
  final Float64List _polyX = Float64List(8);
  final Float64List _polyY = Float64List(8);

  void _ensureGradientShader(Size size) {
    if (_cachedSize == size && _gradientShader != null) return;
    _cachedSize = size;
    _gradientShader = ui.Gradient.linear(
      Offset.zero,
      Offset(size.width, size.height),
      colors,
      _stops,
    );
  }

  static double _interp(double a, double b, double va, double vb, double thr) {
    final denom = vb - va;
    if (denom.abs() < 1e-6) return (a + b) * 0.5;
    final t = ((thr - va) / denom).clamp(0.0, 1.0);
    return a + (b - a) * t;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || colors.isEmpty) return;
    sim.ensureSize(size);

    final cols = math.max(4, (size.width / resolution).ceil());
    final rows = math.max(4, (size.height / resolution).ceil());
    final stepX = size.width / cols;
    final stepY = size.height / rows;
    final stride = cols + 1;
    final totalPts = stride * (rows + 1);

    if (sim.field.length < totalPts) {
      sim.field = Float32List(totalPts);
    }
    final field = sim.field;
    final n = sim.count;
    final bx = sim.x;
    final by = sim.y;
    final brSq = sim.rSq;

    // Evaluate scalar potential field at every grid corner.
    var fIdx = 0;
    for (var r = 0; r <= rows; r++) {
      final py = r * stepY;
      for (var c = 0; c <= cols; c++) {
        final px = c * stepX;
        var sum = 0.0;
        for (var i = 0; i < n; i++) {
          final dx = px - bx[i];
          final dy = py - by[i];
          sum += brSq[i] / (dx * dx + dy * dy + 1.0);
        }
        field[fIdx++] = sum;
      }
    }

    _path.reset();
    final thr = threshold;

    for (var r = 0; r < rows; r++) {
      final y0 = r * stepY;
      final y1 = y0 + stepY;
      final row0 = r * stride;
      final row1 = row0 + stride;

      for (var c = 0; c < cols; c++) {
        final v00 = field[row0 + c];
        final v10 = field[row0 + c + 1];
        final v11 = field[row1 + c + 1];
        final v01 = field[row1 + c];

        final b0 = v00 >= thr ? 1 : 0;
        final b1 = v10 >= thr ? 2 : 0;
        final b2 = v11 >= thr ? 4 : 0;
        final b3 = v01 >= thr ? 8 : 0;
        final mask = b0 | b1 | b2 | b3;
        if (mask == 0) continue;

        final x0 = c * stepX;
        final x1 = x0 + stepX;

        if (filled) {
          if (mask == 15) {
            _path
              ..moveTo(x0, y0)
              ..lineTo(x1, y0)
              ..lineTo(x1, y1)
              ..lineTo(x0, y1)
              ..close();
            continue;
          }
          // Walk cell perimeter clockwise, collecting inside corners and edge
          // threshold crossings to build a clean clipped polygon.
          var pCount = 0;
          if (b0 != 0) {
            _polyX[pCount] = x0;
            _polyY[pCount++] = y0;
          }
          if ((b0 != 0) != (b1 != 0)) {
            _polyX[pCount] = _interp(x0, x1, v00, v10, thr);
            _polyY[pCount++] = y0;
          }
          if (b1 != 0) {
            _polyX[pCount] = x1;
            _polyY[pCount++] = y0;
          }
          if ((b1 != 0) != (b2 != 0)) {
            _polyX[pCount] = x1;
            _polyY[pCount++] = _interp(y0, y1, v10, v11, thr);
          }
          if (b2 != 0) {
            _polyX[pCount] = x1;
            _polyY[pCount++] = y1;
          }
          if ((b2 != 0) != (b3 != 0)) {
            _polyX[pCount] = _interp(x1, x0, v11, v01, thr);
            _polyY[pCount++] = y1;
          }
          if (b3 != 0) {
            _polyX[pCount] = x0;
            _polyY[pCount++] = y1;
          }
          if ((b3 != 0) != (b0 != 0)) {
            _polyX[pCount] = x0;
            _polyY[pCount++] = _interp(y1, y0, v01, v00, thr);
          }

          if (pCount >= 3) {
            _path.moveTo(_polyX[0], _polyY[0]);
            for (var k = 1; k < pCount; k++) {
              _path.lineTo(_polyX[k], _polyY[k]);
            }
            _path.close();
          }
        } else {
          if (mask == 15) continue;
          // Emit contour line segment(s) between edge crossings.
          var eCount = 0;
          if ((b0 != 0) != (b1 != 0)) {
            _polyX[eCount] = _interp(x0, x1, v00, v10, thr);
            _polyY[eCount++] = y0;
          }
          if ((b1 != 0) != (b2 != 0)) {
            _polyX[eCount] = x1;
            _polyY[eCount++] = _interp(y0, y1, v10, v11, thr);
          }
          if ((b2 != 0) != (b3 != 0)) {
            _polyX[eCount] = _interp(x1, x0, v11, v01, thr);
            _polyY[eCount++] = y1;
          }
          if ((b3 != 0) != (b0 != 0)) {
            _polyX[eCount] = x0;
            _polyY[eCount++] = _interp(y1, y0, v01, v00, thr);
          }
          if (eCount >= 2) {
            _path
              ..moveTo(_polyX[0], _polyY[0])
              ..lineTo(_polyX[1], _polyY[1]);
          }
          if (eCount == 4) {
            _path
              ..moveTo(_polyX[2], _polyY[2])
              ..lineTo(_polyX[3], _polyY[3]);
          }
        }
      }
    }

    if (colors.length == 1) {
      _paint
        ..shader = null
        ..color = colors[0];
    } else {
      _ensureGradientShader(size);
      _paint
        ..color = const Color(0xFFFFFFFF)
        ..shader = _gradientShader;
    }

    _paint
      ..style = filled ? .fill : .stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = .round;

    canvas.drawPath(_path, _paint);
  }

  @override
  bool shouldRepaint(_EcMetaballsPainter oldDelegate) =>
      oldDelegate.sim != sim ||
      oldDelegate.colors != colors ||
      oldDelegate.resolution != resolution ||
      oldDelegate.threshold != threshold ||
      oldDelegate.filled != filled ||
      oldDelegate.strokeWidth != strokeWidth;
}
