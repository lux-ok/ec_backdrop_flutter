// ec_radar_backdrop.dart

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../core/sim/ec_sim_radar.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Rotating radar sweep backdrop with concentric range rings and phosphor
/// persistence target blips.
///
/// Sweeps a rotating cached sweep-gradient wedge across batched concentric
/// rings; targets brighten when illuminated by the beam and decay smoothly like
/// a real CRT phosphor display.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.radar()
/// ```
///
/// ### Cyan telemetry radar preset
/// ```dart
/// const EcBackdrop.radar(
///   color: Color(0xFF38BDF8),
///   ringCount: 5,
///   blipCount: 16,
///   speed: 0.9,
/// )
/// ```
///
/// Set [speed] to `0.0` for a frozen radar sweep with no active [Ticker].
class const EcRadarBackdrop({
  super.key,

  /// Primary radar phosphor tint color. Defaults to emerald green.
  final Color color = const Color(EcSimRadarDefaults.color),

  /// Number of concentric range rings. Must be positive. Defaults to `4`.
  final int ringCount = EcSimRadarDefaults.ringCount,

  /// Number of radar target blips inside the sweep radius. Must be `>= 0`.
  /// Defaults to `12`.
  final int blipCount = EcSimRadarDefaults.blipCount,

  /// Angular width of the trailing sweep wedge in radians. Must be in
  /// `(0.0, 2 * pi)`. Defaults to `0.85`.
  final double sweepAngle = EcSimRadarDefaults.sweepAngle,

  /// Sweep rotation speed in radians per second. Set to `0.0` for a static
  /// radar with no active [Ticker]. Defaults to `1.1`.
  final double speed = EcSimRadarDefaults.speed,

  /// Whether to draw subtle horizontal and vertical reticle crosshairs.
  /// Defaults to `true`.
  final bool showCrosshair = EcSimRadarDefaults.showCrosshair,

  /// Deterministic random seed for blip placement. Defaults to `127`.
  final int seed = EcSimRadarDefaults.seed,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = EcSimRadarDefaults.opacity,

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
    : assert(ringCount > 0, 'ringCount must be positive.'),
      assert(blipCount >= 0, 'blipCount must be non-negative.'),
      assert(
        sweepAngle > 0.0 && sweepAngle < math.pi * 2.0,
        'sweepAngle must be between 0 and 2*pi.',
      ),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcRadarBackdrop> createState() => _EcRadarBackdropState();
}

class _EcRadarBackdropState extends State<EcRadarBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  late EcSimRadar _sim;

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
    _sim.step(dt, speed: widget.speed);
    _repaint.notify();
  }

  @override
  void onBackdropReset() {
    _sim.reset();
    _repaint.notify();
  }

  @override
  void initState() {
    super.initState();
    _sim = EcSimRadar(blipCount: widget.blipCount, seed: widget.seed);
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcRadarBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.blipCount != widget.blipCount ||
        oldWidget.seed != widget.seed) {
      _sim.reallocate(blipCount: widget.blipCount, seed: widget.seed);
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
          painter: _EcRadarPainter(
            repaint: _repaint,
            sim: _sim,
            color: ecScaleColorOpacity(widget.color, widget.opacity),
            ringCount: widget.ringCount,
            blipCount: widget.blipCount,
            sweepAngle: widget.sweepAngle,
            showCrosshair: widget.showCrosshair,
            seed: widget.seed,
          ),
        ),
      ),
    ),
  );
}

class _EcRadarPainter extends CustomPainter {
  _EcRadarPainter({
    required this.repaint,
    required this.sim,
    required this.color,
    required this.ringCount,
    required this.blipCount,
    required this.sweepAngle,
    required this.showCrosshair,
    required this.seed,
  }) : super(repaint: repaint) {
    final baseAlpha = color.a;
    _ringColor = color.withValues(alpha: (baseAlpha * 0.24).clamp(0.0, 1.0));
    _crosshairColor = color.withValues(
      alpha: (baseAlpha * 0.16).clamp(0.0, 1.0),
    );
    _beamColor = color.withValues(alpha: (baseAlpha * 0.85).clamp(0.0, 1.0));
    _sweepPaint.shader = ui.Gradient.sweep(
      Offset.zero,
      [
        color.withValues(alpha: 0.0),
        color.withValues(alpha: (baseAlpha * 0.36).clamp(0.0, 1.0)),
      ],
      null,
      ui.TileMode.clamp,
      0.0,
      sweepAngle,
    );
  }

  final EcBackdropRepaintNotifier repaint;
  final EcSimRadar sim;
  final Color color;
  final int ringCount;
  final int blipCount;
  final double sweepAngle;
  final bool showCrosshair;
  final int seed;

  late final Color _ringColor;
  late final Color _crosshairColor;
  late final Color _beamColor;

  final Paint _linePaint = Paint()
    ..style = .stroke
    ..strokeWidth = 1.0
    ..isAntiAlias = true;
  final Paint _fillPaint = Paint()
    ..style = .fill
    ..isAntiAlias = true;
  final Paint _sweepPaint = Paint()
    ..style = .fill
    ..isAntiAlias = true;

  Size _cachedSize = Size.zero;
  final Path _ringsPath = Path();
  final Path _crosshairPath = Path();
  Rect _localArcRect = Rect.zero;

  void _ensureGeometry(Size size) {
    if (_cachedSize == size) return;
    _cachedSize = size;
    final cx = sim.centerX;
    final cy = sim.centerY;
    final center = Offset(cx, cy);
    final maxR = sim.maxRadius;
    _localArcRect = Rect.fromCircle(center: Offset.zero, radius: maxR);

    _ringsPath.reset();
    for (var i = 1; i <= ringCount; i++) {
      _ringsPath.addOval(
        Rect.fromCircle(center: center, radius: maxR * (i / ringCount)),
      );
    }

    _crosshairPath.reset();
    if (showCrosshair) {
      _crosshairPath
        ..moveTo(cx - maxR, cy)
        ..lineTo(cx + maxR, cy)
        ..moveTo(cx, cy - maxR)
        ..lineTo(cx, cy + maxR);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    sim.computeFrame(width: size.width, height: size.height);
    _ensureGeometry(size);

    final cx = sim.centerX;
    final cy = sim.centerY;
    final baseAlpha = color.a;

    // Concentric range rings (batched single draw call).
    _linePaint
      ..color = _ringColor
      ..strokeWidth = 1.0;
    canvas.drawPath(_ringsPath, _linePaint);

    // Optional reticle crosshairs (batched single draw call).
    if (showCrosshair) {
      _linePaint.color = _crosshairColor;
      canvas.drawPath(_crosshairPath, _linePaint);
    }

    // Trailing phosphor sweep wedge reusing cached origin-centered shader.
    final startAngle = sim.angle - sweepAngle;
    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(startAngle);
    canvas.drawArc(_localArcRect, 0.0, sweepAngle, true, _sweepPaint);
    canvas.restore();

    // Leading beam hairline.
    _linePaint
      ..color = _beamColor
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(cx, cy),
      Offset(sim.beamEndX, sim.beamEndY),
      _linePaint,
    );

    // Phosphor blips: bright immediately after beam passes, then fade smoothly.
    final n = sim.blipCount;
    final bx = sim.blipX;
    final by = sim.blipY;
    final glow = sim.blipGlow;
    final haloRadius = sim.blipHaloRadius;
    for (var i = 0; i < n; i++) {
      final g = glow[i];
      if (g <= 0.0) continue;
      final pos = Offset(bx[i], by[i]);

      _fillPaint.color = color.withValues(
        alpha: (baseAlpha * g * 0.28).clamp(0.0, 1.0),
      );
      canvas.drawCircle(pos, haloRadius[i], _fillPaint);

      _fillPaint.color = color.withValues(
        alpha: (baseAlpha * g).clamp(0.0, 1.0),
      );
      canvas.drawCircle(pos, 2.6, _fillPaint);
    }
  }

  @override
  bool shouldRepaint(_EcRadarPainter oldDelegate) =>
      oldDelegate.repaint != repaint ||
      oldDelegate.sim != sim ||
      oldDelegate.color != color ||
      oldDelegate.ringCount != ringCount ||
      oldDelegate.blipCount != blipCount ||
      oldDelegate.sweepAngle != sweepAngle ||
      oldDelegate.showCrosshair != showCrosshair ||
      oldDelegate.seed != seed;
}
