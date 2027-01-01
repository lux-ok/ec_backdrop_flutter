// ec_bokeh_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Lens aperture shape rendered by [EcBokehBackdrop].
enum EcBokehShape {
  /// Soft circular lens bokeh disc with delicate rim highlight.
  circle,

  /// Six-blade hexagonal camera-aperture bokeh polygon.
  hexagon,
}

/// Shallow depth-of-field lens bokeh backdrop with gently drifting soft-rim
/// light discs or hexagons.
///
/// Renders translucent optical discs with crisp inner/outer rim highlights
/// instead of expensive `MaskFilter.blur` passes, driven by flat [Float64List]
/// buffers and a [ChangeNotifier] repaint hook.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.bokeh()
/// ```
///
/// ### Hexagonal warm bokeh preset
/// ```dart
/// const EcBackdrop.bokeh(
///   count: 28,
///   shape: .hexagon,
///   colors: [Color(0x38FBBF24), Color(0x33FB7185), Color(0x33F97316)],
///   minRadius: 20.0,
///   maxRadius: 60.0,
/// )
/// ```
///
/// Set [speed] to `0.0` for static bokeh with no active [Ticker].
class const EcBokehBackdrop({
  super.key,

  /// Number of bokeh light discs. Must be positive. Defaults to `24`.
  final int count = 24,

  /// Color palette assigned across bokeh discs. If empty, nothing is painted.
  final List<Color> colors = const [
    Color(0x3838BDF8),
    Color(0x33F472B6),
    Color(0x33FBBF24),
    Color(0x33A78BFA),
  ],

  /// Aperture shape of each bokeh disc. See [EcBokehShape]. Defaults to
  /// [EcBokehShape.circle].
  final EcBokehShape shape = .circle,

  /// Minimum disc radius in logical pixels. Must be positive. Defaults to `18.0`.
  final double minRadius = 18.0,

  /// Maximum disc radius in logical pixels. Must be `>= minRadius`.
  /// Defaults to `56.0`.
  final double maxRadius = 56.0,

  /// Drift and breathing speed multiplier. Set to `0.0` for static bokeh with
  /// no active [Ticker]. Defaults to `0.6`.
  final double speed = 0.6,

  /// Deterministic random seed for disc placement, radii, drift, and colors.
  /// Defaults to `101`.
  final int seed = 101,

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
    : assert(count > 0, 'count must be positive.'),
      assert(minRadius > 0.0, 'minRadius must be positive.'),
      assert(maxRadius >= minRadius, 'maxRadius must be >= minRadius.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcBokehBackdrop> createState() => _EcBokehBackdropState();
}

class _EcBokehBackdropState extends State<EcBokehBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  late final _BokehSim _sim;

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
      count: widget.count,
      colorCount: widget.colors.length,
      minRadius: widget.minRadius,
      maxRadius: widget.maxRadius,
      seed: widget.seed,
    );
  }

  @override
  void initState() {
    super.initState();
    _sim = _BokehSim(
      count: widget.count,
      colorCount: widget.colors.length,
      minRadius: widget.minRadius,
      maxRadius: widget.maxRadius,
      seed: widget.seed,
    );
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcBokehBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.count != widget.count ||
        oldWidget.minRadius != widget.minRadius ||
        oldWidget.maxRadius != widget.maxRadius ||
        oldWidget.seed != widget.seed) {
      _sim.reallocate(
        count: widget.count,
        colorCount: widget.colors.length,
        minRadius: widget.minRadius,
        maxRadius: widget.maxRadius,
        seed: widget.seed,
      );
    } else if (oldWidget.colors.length != widget.colors.length) {
      _sim.reassignColors(widget.colors.length, widget.seed);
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
          painter: _EcBokehPainter(
            sim: _sim,
            colors: ecScaleColorsOpacity(widget.colors, widget.opacity),
            shape: widget.shape,
          ),
        ),
      ),
    ),
  );
}

class _BokehSim extends ChangeNotifier {
  _BokehSim({
    required int count,
    required int colorCount,
    required double minRadius,
    required double maxRadius,
    required int seed,
  }) {
    _initBuffers(count, colorCount, minRadius, maxRadius, seed);
  }

  late int count;
  late Float64List x;
  late Float64List y;
  late Float64List vx;
  late Float64List vy;
  late Float64List radius;
  late Float64List phase;
  late Float64List rotation;
  late Uint16List colorIndex;

  double _width = 0.0;
  double _height = 0.0;
  bool _initialized = false;

  void _initBuffers(int n, int colorCount, double minR, double maxR, int seed) {
    count = n;
    x = Float64List(n);
    y = Float64List(n);
    vx = Float64List(n);
    vy = Float64List(n);
    radius = Float64List(n);
    phase = Float64List(n);
    rotation = Float64List(n);
    colorIndex = Uint16List(n);

    final rng = math.Random(seed);
    for (var i = 0; i < n; i++) {
      x[i] = rng.nextDouble();
      y[i] = rng.nextDouble();
      final angle = rng.nextDouble() * math.pi * 2.0;
      final spd = 6.0 + rng.nextDouble() * 14.0;
      vx[i] = math.cos(angle) * spd;
      vy[i] = math.sin(angle) * spd;
      radius[i] = minR + rng.nextDouble() * (maxR - minR);
      phase[i] = rng.nextDouble() * math.pi * 2.0;
      rotation[i] = rng.nextDouble() * math.pi;
      colorIndex[i] = colorCount > 0 ? rng.nextInt(colorCount) : 0;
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
    required int colorCount,
    required double minRadius,
    required double maxRadius,
    required int seed,
  }) {
    _initBuffers(count, colorCount, minRadius, maxRadius, seed);
    notifyListeners();
  }

  void reassignColors(int colorCount, int seed) {
    final rng = math.Random(seed ^ 0x45D9F3B);
    for (var i = 0; i < count; i++) {
      colorIndex[i] = colorCount > 0 ? rng.nextInt(colorCount) : 0;
    }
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
      final r = radius[i];
      var nx = x[i] + vx[i] * speed * dt;
      var ny = y[i] + vy[i] * speed * dt;
      if (nx < -r) {
        nx += w + r * 2.0;
      } else if (nx > w + r) {
        nx -= w + r * 2.0;
      }
      if (ny < -r) {
        ny += h + r * 2.0;
      } else if (ny > h + r) {
        ny -= h + r * 2.0;
      }
      x[i] = nx;
      y[i] = ny;
      phase[i] += dt * speed * 1.1;
    }

    notifyListeners();
  }
}

class _EcBokehPainter extends CustomPainter {
  _EcBokehPainter({
    required this.sim,
    required this.colors,
    required this.shape,
  }) : super(repaint: sim);

  final _BokehSim sim;
  final List<Color> colors;
  final EcBokehShape shape;

  final Path _hexPath = Path();
  final Paint _fillPaint = Paint()
    ..style = .fill
    ..isAntiAlias = true;
  final Paint _rimPaint = Paint()
    ..style = .stroke
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || colors.isEmpty) return;
    sim.ensureSize(size);

    final n = sim.count;
    final x = sim.x;
    final y = sim.y;
    final radius = sim.radius;
    final phase = sim.phase;
    final rotation = sim.rotation;
    final colorIndex = sim.colorIndex;
    final cLen = colors.length;

    for (var i = 0; i < n; i++) {
      final base = colors[colorIndex[i] % cLen];
      final breathe = 0.88 + 0.16 * math.sin(phase[i]);
      final r = radius[i] * breathe;
      final alpha = (base.a * (0.72 + 0.28 * math.sin(phase[i] * 0.8 + 1.0)))
          .clamp(0.0, 1.0);

      _fillPaint.color = base.withValues(alpha: alpha);
      _rimPaint
        ..color = base.withValues(alpha: (alpha * 1.65).clamp(0.0, 1.0))
        ..strokeWidth = (r * 0.06).clamp(1.0, 2.5);

      switch (shape) {
        case .circle:
          final center = Offset(x[i], y[i]);
          canvas.drawCircle(center, r, _fillPaint);
          canvas.drawCircle(center, r * 0.96, _rimPaint);
        case .hexagon:
          _hexPath.reset();
          final cx = x[i];
          final cy = y[i];
          final rot = rotation[i];
          for (var k = 0; k < 6; k++) {
            final a = rot + k * (math.pi / 3.0);
            final px = cx + math.cos(a) * r;
            final py = cy + math.sin(a) * r;
            if (k == 0) {
              _hexPath.moveTo(px, py);
            } else {
              _hexPath.lineTo(px, py);
            }
          }
          _hexPath.close();
          canvas.drawPath(_hexPath, _fillPaint);
          canvas.drawPath(_hexPath, _rimPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_EcBokehPainter oldDelegate) =>
      oldDelegate.sim != sim ||
      oldDelegate.colors != colors ||
      oldDelegate.shape != shape;
}
