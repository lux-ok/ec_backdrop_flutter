// ec_rain_backdrop.dart

import 'package:flutter/widgets.dart';

import '../core/sim/ec_sim_rain.dart';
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
  final int dropCount = EcSimRainDefaults.dropCount,

  /// Base color of falling rain streaks (modulated by parallax depth).
  final Color color = const Color(EcSimRainDefaults.color),

  /// Color of elliptical ground-impact splash ripples.
  final Color splashColor = const Color(EcSimRainDefaults.splashColor),

  /// Rainfall speed multiplier. Set to `0.0` for frozen rain with no active
  /// [Ticker]. Defaults to `1.0`.
  final double speed = EcSimRainDefaults.speed,

  /// Wind slant angle in radians (positive slants top-left to bottom-right,
  /// negative slants opposite). Defaults to `0.18`.
  final double angle = EcSimRainDefaults.angle,

  /// Base stroke width of foreground rain streaks in logical pixels.
  /// Must be positive. Defaults to `1.2`.
  final double strokeWidth = EcSimRainDefaults.strokeWidth,

  /// Whether to render expanding elliptical splash rings near the bottom edge.
  /// Defaults to `true`.
  final bool showSplashes = EcSimRainDefaults.showSplashes,

  /// Deterministic random seed for drop distribution and splash timing.
  /// Defaults to `109`.
  final int seed = EcSimRainDefaults.seed,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = EcSimRainDefaults.opacity,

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
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  late final EcSimRain _sim;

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
      dt,
      speed: widget.speed,
      angle: widget.angle,
      showSplashes: widget.showSplashes,
    );
    _repaint.notify();
  }

  @override
  void onBackdropReset() {
    _sim.reset(count: widget.dropCount, seed: widget.seed);
    _repaint.notify();
  }

  @override
  void initState() {
    super.initState();
    _sim = EcSimRain(count: widget.dropCount, seed: widget.seed);
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcRainBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dropCount != widget.dropCount ||
        oldWidget.seed != widget.seed) {
      _sim.reallocate(count: widget.dropCount, seed: widget.seed);
      _repaint.notify();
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
    _repaint.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => buildBackdropLayer(
    () => RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(
          painter: _EcRainPainter(
            repaint: _repaint,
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

class _EcRainPainter extends CustomPainter {
  _EcRainPainter({
    required this.repaint,
    required this.sim,
    required this.color,
    required this.splashColor,
    required this.angle,
    required this.strokeWidth,
    required this.showSplashes,
  }) : super(repaint: repaint);

  final EcBackdropRepaintNotifier repaint;
  final EcSimRain sim;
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
    sim.computeFrame(width: size.width, height: size.height, angle: angle);

    final dx = sim.streakDx;
    final dy = sim.streakDy;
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
      final target = depth[i] > EcSimRain.nearLayerThreshold
          ? _nearPath
          : _farPath;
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
      for (var s = 0; s < EcSimRain.splashPoolSize; s++) {
        final age = sim.splashAge[s];
        if (age >= 1.0) continue;
        final rx = EcSimRain.splashRadiusX(age);
        final ry = EcSimRain.splashRadiusY(age);
        final alpha = (baseAlpha * EcSimRain.splashAlphaFactor(age)).clamp(
          0.0,
          1.0,
        );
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
      oldDelegate.repaint != repaint ||
      oldDelegate.sim != sim ||
      oldDelegate.color != color ||
      oldDelegate.splashColor != splashColor ||
      oldDelegate.angle != angle ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.showSplashes != showSplashes;
}
