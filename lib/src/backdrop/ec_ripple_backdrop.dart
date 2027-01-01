// ec_ripple_backdrop.dart

import 'package:flutter/widgets.dart';

import '../core/ec_sim_alignment.dart';
import '../core/sim/ec_sim_ripple.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Expanding concentric sonar / water-ripple backdrop widget.
///
/// Reuses [Paint] objects and drives smooth phase progression via a
/// [ValueNotifier] repaint hook with clamped `dt` stepping and zero per-frame
/// widget rebuilds.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.ripple()
/// ```
///
/// ### Filled bottom-right sonar preset
/// ```dart
/// const EcBackdrop.ripple(
///   color: Color(0x4D38BDF8),
///   center: Alignment.bottomRight,
///   ringCount: 5,
///   strokeWidth: 2.0,
///   speed: 0.45,
///   fill: true,
/// )
/// ```
///
/// Set [speed] to `0.0` for static concentric rings with no active [Ticker].
class const EcRippleBackdrop({
  super.key,

  /// Base color of expanding ripple rings (alpha fades smoothly at birth and
  /// expansion edge). Defaults to translucent white.
  final Color color = const Color(EcSimRippleDefaults.color),

  /// Origin point from which concentric rings expand. Resolves against ambient
  /// [Directionality]. Defaults to [Alignment.center].
  final AlignmentGeometry center = Alignment.center,

  /// Number of simultaneous concentric rings. Must be positive.
  /// Defaults to `4`.
  final int ringCount = EcSimRippleDefaults.ringCount,

  /// Ring outline stroke width in logical pixels. Must be positive.
  /// Defaults to `1.5`.
  final double strokeWidth = EcSimRippleDefaults.strokeWidth,

  /// Cycle expansion speed in full cycles per second. Must be `>= 0.0`. Set to
  /// `0.0` for static rings with no active [Ticker]. Defaults to `0.35`.
  final double speed = EcSimRippleDefaults.speed,

  /// Whether to draw a soft translucent fill inside each expanding ring.
  /// Defaults to `false`.
  final bool fill = EcSimRippleDefaults.fill,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = EcSimRippleDefaults.opacity,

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
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcRippleBackdrop> createState() => _EcRippleBackdropState();
}

class _EcRippleBackdropState extends State<EcRippleBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  final EcSimRipple _sim = EcSimRipple();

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
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcRippleBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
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
  Widget build(BuildContext context) {
    final resolved = widget.center.resolve(Directionality.maybeOf(context));
    return buildBackdropLayer(
      () => RepaintBoundary(
        child: ClipRect(
          child: CustomPaint(
            painter: _EcRipplePainter(
              repaint: _repaint,
              sim: _sim,
              color: ecScaleColorOpacity(widget.color, widget.opacity),
              center: EcSimAlignment(resolved.x, resolved.y),
              ringCount: widget.ringCount,
              strokeWidth: widget.strokeWidth,
              fill: widget.fill,
            ),
          ),
        ),
      ),
    );
  }
}

class _EcRipplePainter extends CustomPainter {
  _EcRipplePainter({
    required this.repaint,
    required this.sim,
    required this.color,
    required this.center,
    required this.ringCount,
    required this.strokeWidth,
    required this.fill,
  }) : super(repaint: repaint) {
    _strokePaint.strokeWidth = strokeWidth;
  }

  final EcBackdropRepaintNotifier repaint;
  final EcSimRipple sim;
  final Color color;
  final EcSimAlignment center;
  final int ringCount;
  final double strokeWidth;
  final bool fill;

  final Paint _strokePaint = Paint()
    ..style = .stroke
    ..isAntiAlias = true;
  final Paint _fillPaint = Paint()
    ..style = .fill
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || color.a <= 0.0) return;

    sim.computeFrame(
      width: size.width,
      height: size.height,
      center: center,
      ringCount: ringCount,
    );

    final origin = Offset(sim.originX, sim.originY);
    final baseAlpha = color.a;
    final n = sim.ringCount;
    final radii = sim.ringRadii;
    final alphaFactors = sim.ringAlphaFactors;

    for (var i = 0; i < n; i++) {
      final radius = radii[i];
      final alpha = (baseAlpha * alphaFactors[i]).clamp(0.0, 1.0);
      if (radius <= 0.0 || alpha <= 0.0) continue;

      if (fill) {
        _fillPaint.color = color.withValues(alpha: alpha * 0.22);
        canvas.drawCircle(origin, radius, _fillPaint);
      }

      _strokePaint.color = color.withValues(alpha: alpha);
      canvas.drawCircle(origin, radius, _strokePaint);
    }
  }

  @override
  bool shouldRepaint(_EcRipplePainter oldDelegate) =>
      oldDelegate.repaint != repaint ||
      oldDelegate.sim != sim ||
      oldDelegate.color != color ||
      oldDelegate.center != center ||
      oldDelegate.ringCount != ringCount ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.fill != fill;
}
