// ec_rain_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Slanted parallax rainfall backdrop with ground-impact splash ripples.
///
/// Stores raindrop streaks and splash rings in pre-allocated [Float64List]
/// pools and batches streaks into depth-bucketed [Path] draw calls with zero
/// per-frame GC churn.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.rain()
/// ```
///
/// ### Heavy storm preset
/// ```dart
/// const EcBackdrop.rain(
///   dropCount: 150,
///   angle: 0.28,
///   speed: 1.4,
///   color: Color(0xB393C5FD),
///   showSplashes: true,
/// )
/// ```
///
/// Set [speed] to `0.0` for frozen rain with no active [Ticker].
class const EcRainBackdrop({
  super.key,

  /// Number of falling raindrop streaks. Must be positive. Defaults to `95`.
  final int dropCount = 95,

  /// Base color of falling rain streaks (modulated by parallax depth).
  final Color color = const Color(0x9993C5FD),

  /// Color of elliptical ground-impact splash ripples.
  final Color splashColor = const Color(0x66BAE6FD),

  /// Rainfall speed multiplier. Set to `0.0` for frozen rain with no active
  /// [Ticker]. Defaults to `1.0`.
  final double speed = 1.0,

  /// Wind slant angle in radians (positive slants top-left to bottom-right,
  /// negative slants opposite). Defaults to `0.18`.
  final double angle = 0.18,

  /// Base stroke width of foreground rain streaks in logical pixels.
  /// Must be positive. Defaults to `1.2`.
  final double strokeWidth = 1.2,

  /// Whether to render expanding elliptical splash rings near the bottom edge.
  /// Defaults to `true`.
  final bool showSplashes = true,

  /// Deterministic random seed for drop distribution and splash timing.
  /// Defaults to `109`.
  final int seed = 109,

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
    : assert(dropCount > 0, 'dropCount must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcRainBackdrop> createState() => _EcRainBackdropState();
}

class _EcRainBackdropState extends State<EcRainBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  late final _RainSim _sim;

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
    _sim.step(
      dt: dt,
      speed: widget.speed,
      angle: widget.angle,
      showSplashes: widget.showSplashes,
    );
  }

  @override
  void onBackdropReset() {
    _sim.reallocate(count: widget.dropCount, seed: widget.seed);
  }

  @override
  void initState() {
    super.initState();
    _sim = _RainSim(count: widget.dropCount, seed: widget.seed);
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcRainBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dropCount != widget.dropCount ||
        oldWidget.seed != widget.seed) {
      _sim.reallocate(count: widget.dropCount, seed: widget.seed);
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
          painter: _EcRainPainter(
            sim: _sim,
            color: ecScaleColorOpacity(widget.color, widget.opacity),
            splashColor: ecScaleColorOpacity(
              widget.splashColor,
              widget.opacity,
            ),
            angle: widget.angle,
            strokeWidth: widget.strokeWidth,
            showSplashes: widget.showSplashes,
          ),
        ),
      ),
    ),
  );
}

class _RainSim extends ChangeNotifier {
  _RainSim({required int count, required int seed}) {
    _initBuffers(count, seed);
  }

  static const int splashPoolSize = 24;

  late int count;
  late math.Random _rng;
  late Float64List x;
  late Float64List y;
  late Float64List depth;
  late Float64List length;

  // Fixed ring-buffer pool for ground splashes.
  final Float64List splashX = Float64List(splashPoolSize);
  final Float64List splashY = Float64List(splashPoolSize);
  final Float64List splashAge = Float64List(splashPoolSize);
  int _splashCursor = 0;

  double _width = 0.0;
  double _height = 0.0;
  bool _initialized = false;

  void _initBuffers(int n, int seed) {
    count = n;
    _splashCursor = 0;
    _rng = math.Random(seed);
    x = Float64List(n);
    y = Float64List(n);
    depth = Float64List(n);
    length = Float64List(n);

    for (var i = 0; i < n; i++) {
      x[i] = _rng.nextDouble();
      y[i] = _rng.nextDouble();
      final d = 0.3 + _rng.nextDouble() * 0.7;
      depth[i] = d;
      length[i] = 10.0 + d * 18.0;
    }
    for (var s = 0; s < splashPoolSize; s++) {
      splashAge[s] = 1.0; // Inactive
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

  void reallocate({required int count, required int seed}) {
    _initBuffers(count, seed);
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

  void step({
    required double dt,
    required double speed,
    required double angle,
    required bool showSplashes,
  }) {
    if (!_initialized || _width <= 0.0 || _height <= 0.0) return;

    final w = _width;
    final h = _height;
    final dxFactor = math.sin(angle);
    final dyFactor = math.cos(angle);

    for (var i = 0; i < count; i++) {
      final d = depth[i];
      final v = (360.0 + 420.0 * d) * speed;
      var nx = x[i] + dxFactor * v * dt;
      var ny = y[i] + dyFactor * v * dt;

      if (ny > h + length[i]) {
        if (showSplashes && d > 0.55) {
          splashX[_splashCursor] = nx.clamp(0.0, w);
          splashY[_splashCursor] = h - 4.0 - _rng.nextDouble() * 14.0;
          splashAge[_splashCursor] = 0.0;
          _splashCursor = (_splashCursor + 1) % splashPoolSize;
        }
        ny = -length[i] - _rng.nextDouble() * 30.0;
        nx = _rng.nextDouble() * (w + 120.0) - 60.0;
      } else if (nx < -60.0) {
        nx += w + 120.0;
      } else if (nx > w + 60.0) {
        nx -= w + 120.0;
      }

      x[i] = nx;
      y[i] = ny;
    }

    if (showSplashes) {
      for (var s = 0; s < splashPoolSize; s++) {
        if (splashAge[s] < 1.0) {
          splashAge[s] += dt * (2.6 * speed);
        }
      }
    }

    notifyListeners();
  }
}

class _EcRainPainter extends CustomPainter {
  _EcRainPainter({
    required this.sim,
    required this.color,
    required this.splashColor,
    required this.angle,
    required this.strokeWidth,
    required this.showSplashes,
  }) : super(repaint: sim);

  final _RainSim sim;
  final Color color;
  final Color splashColor;
  final double angle;
  final double strokeWidth;
  final bool showSplashes;

  final Path _farPath = Path();
  final Path _nearPath = Path();
  final Paint _paint = Paint()
    ..style = .stroke
    ..strokeCap = .round
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    sim.ensureSize(size);

    final dx = math.sin(angle);
    final dy = math.cos(angle);
    final n = sim.count;
    final x = sim.x;
    final y = sim.y;
    final depth = sim.depth;
    final length = sim.length;

    _farPath.reset();
    _nearPath.reset();

    for (var i = 0; i < n; i++) {
      final px = x[i];
      final py = y[i];
      final len = length[i];
      final target = depth[i] > 0.62 ? _nearPath : _farPath;
      target
        ..moveTo(px, py)
        ..lineTo(px - dx * len, py - dy * len);
    }

    _paint
      ..color = color.withValues(alpha: (color.a * 0.5).clamp(0.0, 1.0))
      ..strokeWidth = strokeWidth * 0.7;
    canvas.drawPath(_farPath, _paint);

    _paint
      ..color = color
      ..strokeWidth = strokeWidth;
    canvas.drawPath(_nearPath, _paint);

    if (showSplashes) {
      _paint.strokeWidth = strokeWidth * 0.85;
      final baseAlpha = splashColor.a;
      for (var s = 0; s < _RainSim.splashPoolSize; s++) {
        final age = sim.splashAge[s];
        if (age >= 1.0) continue;
        final rx = 2.0 + age * 11.0;
        final ry = 0.8 + age * 3.2;
        final alpha = (baseAlpha * (1.0 - age)).clamp(0.0, 1.0);
        _paint.color = splashColor.withValues(alpha: alpha);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(sim.splashX[s], sim.splashY[s]),
            width: rx * 2.0,
            height: ry * 2.0,
          ),
          _paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_EcRainPainter oldDelegate) =>
      oldDelegate.sim != sim ||
      oldDelegate.color != color ||
      oldDelegate.splashColor != splashColor ||
      oldDelegate.angle != angle ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.showSplashes != showSplashes;
}
