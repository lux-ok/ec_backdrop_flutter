// ec_lightning_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Fractal lightning / plasma-arc backdrop generated via midpoint displacement.
///
/// Periodically strikes branching bolts across the viewport with a subtle
/// double-stroke outer glow and bright electric core (avoiding expensive
/// `MaskFilter.blur` passes), fading smoothly between strikes.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.lightning()
/// ```
///
/// ### Violet plasma preset
/// ```dart
/// const EcBackdrop.lightning(
///   color: Color(0xFFA855F7),
///   coreColor: Color(0xFFF5F3FF),
///   boltCount: 3,
///   frequency: 0.9,
/// )
/// ```
///
/// Set [speed] to `0.0` for a frozen lightning strike with no active [Ticker].
class const EcLightningBackdrop({
  super.key,

  /// Outer plasma glow color of the lightning bolt.
  final Color color = const Color(0xFF38BDF8),

  /// Inner bright electric core color.
  final Color coreColor = const Color(0xF2F8FAFC),

  /// Maximum number of concurrent bolt slots. Must be positive. Defaults to `2`.
  final int boltCount = 2,

  /// Average strikes per second per bolt slot. Must be positive.
  /// Defaults to `0.65`.
  final double frequency = 0.65,

  /// Core stroke width in logical pixels. Must be positive. Defaults to `2.0`.
  final double strokeWidth = 2.0,

  /// Simulation speed multiplier. Set to `0.0` to freeze with no active
  /// [Ticker]. Defaults to `1.0`.
  final double speed = 1.0,

  /// Deterministic random seed for bolt geometry and strike timing.
  /// Defaults to `113`.
  final int seed = 113,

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
    : assert(boltCount > 0, 'boltCount must be positive.'),
      assert(frequency > 0.0, 'frequency must be positive.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcLightningBackdrop> createState() => _EcLightningBackdropState();
}

class _EcLightningBackdropState extends State<EcLightningBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  late final _LightningSim _sim;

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
    _sim.step(dt: dt, speed: widget.speed, frequency: widget.frequency);
  }

  @override
  void onBackdropReset() {
    _sim.reallocate(boltCount: widget.boltCount, seed: widget.seed);
  }

  @override
  void initState() {
    super.initState();
    _sim = _LightningSim(boltCount: widget.boltCount, seed: widget.seed);
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcLightningBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.boltCount != widget.boltCount ||
        oldWidget.seed != widget.seed) {
      _sim.reallocate(boltCount: widget.boltCount, seed: widget.seed);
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
          painter: _EcLightningPainter(
            sim: _sim,
            color: ecScaleColorOpacity(widget.color, widget.opacity),
            coreColor: ecScaleColorOpacity(widget.coreColor, widget.opacity),
            strokeWidth: widget.strokeWidth,
          ),
        ),
      ),
    ),
  );
}

class _BoltData {
  // 2^4 + 1 = 17 main vertices + 2 branches of 5 vertices each.
  static const int mainPts = 17;
  static const int branchPts = 5;

  final Float64List mx = Float64List(mainPts);
  final Float64List my = Float64List(mainPts);
  final Float64List b1x = Float64List(branchPts);
  final Float64List b1y = Float64List(branchPts);
  final Float64List b2x = Float64List(branchPts);
  final Float64List b2y = Float64List(branchPts);

  double life = 0.0; // 1.0 -> 0.0 fade
  double cooldown = 0.0;
}

class _LightningSim extends ChangeNotifier {
  _LightningSim({required int boltCount, required int seed}) {
    _init(boltCount, seed);
  }

  late List<_BoltData> bolts;
  late math.Random _rng;
  double _width = 0.0;
  double _height = 0.0;
  bool _initialized = false;

  void _init(int count, int seed) {
    _rng = math.Random(seed);
    bolts = List.generate(count, (_) => _BoltData(), growable: false);
    if (_width > 0.0 && _height > 0.0) {
      _seedInitialBolts();
      _initialized = true;
    } else {
      _initialized = false;
    }
  }

  void _seedInitialBolts() {
    for (var i = 0; i < bolts.length; i++) {
      if (i == 0) {
        _generateBolt(bolts[i]);
        bolts[i].life = 0.85;
      } else {
        bolts[i].life = 0.0;
        bolts[i].cooldown = 0.4 + _rng.nextDouble() * 1.2;
      }
    }
  }

  void reallocate({required int boltCount, required int seed}) {
    _init(boltCount, seed);
    notifyListeners();
  }

  void ensureSize(Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;
    if (!_initialized) {
      _width = w;
      _height = h;
      _seedInitialBolts();
      _initialized = true;
      return;
    }
    if (w == _width && h == _height) return;
    final sx = w / _width;
    final sy = h / _height;
    for (final bolt in bolts) {
      for (var i = 0; i < _BoltData.mainPts; i++) {
        bolt.mx[i] *= sx;
        bolt.my[i] *= sy;
      }
      for (var i = 0; i < _BoltData.branchPts; i++) {
        bolt.b1x[i] *= sx;
        bolt.b1y[i] *= sy;
        bolt.b2x[i] *= sx;
        bolt.b2y[i] *= sy;
      }
    }
    _width = w;
    _height = h;
  }

  void _subdivide(
    Float64List xs,
    Float64List ys,
    int start,
    int end,
    double disp,
  ) {
    if (end - start <= 1) return;
    final mid = (start + end) >> 1;
    final mx = (xs[start] + xs[end]) * 0.5;
    final my = (ys[start] + ys[end]) * 0.5;
    final dx = xs[end] - xs[start];
    final dy = ys[end] - ys[start];
    final len = math.sqrt(dx * dx + dy * dy);
    if (len > 1e-4) {
      final nx = -dy / len;
      final ny = dx / len;
      final offset = (_rng.nextDouble() * 2.0 - 1.0) * disp;
      xs[mid] = mx + nx * offset;
      ys[mid] = my + ny * offset;
    } else {
      xs[mid] = mx;
      ys[mid] = my;
    }
    _subdivide(xs, ys, start, mid, disp * 0.52);
    _subdivide(xs, ys, mid, end, disp * 0.52);
  }

  void _generateBolt(_BoltData bolt) {
    final w = _width;
    final h = _height;
    final startX = w * (0.12 + _rng.nextDouble() * 0.76);
    final endX = (startX + (_rng.nextDouble() * 2.0 - 1.0) * w * 0.32).clamp(
      w * 0.05,
      w * 0.95,
    );

    bolt.mx[0] = startX;
    bolt.my[0] = 0.0;
    bolt.mx[_BoltData.mainPts - 1] = endX;
    bolt.my[_BoltData.mainPts - 1] = h;
    _subdivide(bolt.mx, bolt.my, 0, _BoltData.mainPts - 1, w * 0.14);

    // Branch 1 from upper-middle vertex.
    const idx1 = 5;
    final dir1 = _rng.nextBool() ? 1.0 : -1.0;
    bolt.b1x[0] = bolt.mx[idx1];
    bolt.b1y[0] = bolt.my[idx1];
    bolt.b1x[_BoltData.branchPts - 1] =
        bolt.mx[idx1] + dir1 * w * (0.1 + _rng.nextDouble() * 0.14);
    bolt.b1y[_BoltData.branchPts - 1] =
        bolt.my[idx1] + h * (0.18 + _rng.nextDouble() * 0.22);
    _subdivide(bolt.b1x, bolt.b1y, 0, _BoltData.branchPts - 1, w * 0.05);

    // Branch 2 from lower-middle vertex.
    const idx2 = 10;
    final dir2 = -dir1;
    bolt.b2x[0] = bolt.mx[idx2];
    bolt.b2y[0] = bolt.my[idx2];
    bolt.b2x[_BoltData.branchPts - 1] =
        bolt.mx[idx2] + dir2 * w * (0.08 + _rng.nextDouble() * 0.14);
    bolt.b2y[_BoltData.branchPts - 1] =
        bolt.my[idx2] + h * (0.16 + _rng.nextDouble() * 0.2);
    _subdivide(bolt.b2x, bolt.b2y, 0, _BoltData.branchPts - 1, w * 0.045);

    bolt.life = 1.0;
  }

  void step({
    required double dt,
    required double speed,
    required double frequency,
  }) {
    if (!_initialized || _width <= 0.0 || _height <= 0.0) return;

    final scaledDt = dt * speed;
    for (final bolt in bolts) {
      if (bolt.life > 0.0) {
        bolt.life -= scaledDt * 2.4;
        if (bolt.life <= 0.0) {
          bolt.life = 0.0;
          final avgGap = 1.0 / frequency;
          bolt.cooldown = avgGap * (0.45 + _rng.nextDouble() * 1.1);
        }
      } else {
        bolt.cooldown -= scaledDt;
        if (bolt.cooldown <= 0.0) {
          _generateBolt(bolt);
        }
      }
    }

    notifyListeners();
  }
}

class _EcLightningPainter extends CustomPainter {
  _EcLightningPainter({
    required this.sim,
    required this.color,
    required this.coreColor,
    required this.strokeWidth,
  }) : super(repaint: sim);

  final _LightningSim sim;
  final Color color;
  final Color coreColor;
  final double strokeWidth;

  final Path _mainPath = Path();
  final Path _branchPath = Path();
  final Paint _paint = Paint()
    ..style = .stroke
    ..strokeCap = .round
    ..strokeJoin = .round
    ..isAntiAlias = true;

  static void _appendPolyline(Path path, Float64List xs, Float64List ys) {
    path.moveTo(xs[0], ys[0]);
    for (var i = 1; i < xs.length; i++) {
      path.lineTo(xs[i], ys[i]);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    sim.ensureSize(size);

    for (final bolt in sim.bolts) {
      final life = bolt.life;
      if (life <= 0.01) continue;

      // Subtle double-flash flicker right after strike.
      final flicker = life > 0.72
          ? (0.65 + 0.35 * math.sin(life * 55.0).abs())
          : life * life;
      final glowAlpha = (color.a * flicker).clamp(0.0, 1.0);
      final coreAlpha = (coreColor.a * flicker).clamp(0.0, 1.0);

      _mainPath.reset();
      _appendPolyline(_mainPath, bolt.mx, bolt.my);

      _branchPath.reset();
      _appendPolyline(_branchPath, bolt.b1x, bolt.b1y);
      _appendPolyline(_branchPath, bolt.b2x, bolt.b2y);

      // Wide outer halo
      _paint
        ..color = color.withValues(alpha: glowAlpha * 0.22)
        ..strokeWidth = strokeWidth * 5.2;
      canvas.drawPath(_mainPath, _paint);

      // Mid plasma glow
      _paint
        ..color = color.withValues(alpha: glowAlpha * 0.52)
        ..strokeWidth = strokeWidth * 2.4;
      canvas.drawPath(_mainPath, _paint);
      _paint.strokeWidth = strokeWidth * 1.4;
      canvas.drawPath(_branchPath, _paint);

      // Crisp bright electric core
      _paint
        ..color = coreColor.withValues(alpha: coreAlpha)
        ..strokeWidth = strokeWidth;
      canvas.drawPath(_mainPath, _paint);
      _paint
        ..color = coreColor.withValues(alpha: coreAlpha * 0.75)
        ..strokeWidth = strokeWidth * 0.55;
      canvas.drawPath(_branchPath, _paint);
    }
  }

  @override
  bool shouldRepaint(_EcLightningPainter oldDelegate) =>
      oldDelegate.sim != sim ||
      oldDelegate.color != color ||
      oldDelegate.coreColor != coreColor ||
      oldDelegate.strokeWidth != strokeWidth;
}
