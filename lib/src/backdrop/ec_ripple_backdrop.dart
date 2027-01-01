// ec_ripple_backdrop.dart

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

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
  final Color color = const Color(0x55FFFFFF),

  /// Origin point from which concentric rings expand. Resolves against ambient
  /// [Directionality]. Defaults to [Alignment.center].
  final AlignmentGeometry center = Alignment.center,

  /// Number of simultaneous concentric rings. Must be positive.
  /// Defaults to `4`.
  final int ringCount = 4,

  /// Ring outline stroke width in logical pixels. Must be positive.
  /// Defaults to `1.5`.
  final double strokeWidth = 1.5,

  /// Cycle expansion speed in full cycles per second. Must be `>= 0.0`. Set to
  /// `0.0` for static rings with no active [Ticker]. Defaults to `0.35`.
  final double speed = 0.35,

  /// Whether to draw a soft translucent fill inside each expanding ring.
  /// Defaults to `false`.
  final bool fill = false,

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
  final ValueNotifier<double> _phase = ValueNotifier<double>(0.0);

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
    _phase.value = (_phase.value + dt * widget.speed) % 1.0;
  }

  @override
  void onBackdropReset() {
    _phase.value = 0.0;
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
    _phase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => buildBackdropLayer(
    () => RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(
          painter: _EcRipplePainter(
            phase: _phase,
            color: ecScaleColorOpacity(widget.color, widget.opacity),
            center: widget.center.resolve(Directionality.maybeOf(context)),
            ringCount: widget.ringCount,
            strokeWidth: widget.strokeWidth,
            fill: widget.fill,
          ),
        ),
      ),
    ),
  );
}

class _EcRipplePainter extends CustomPainter {
  _EcRipplePainter({
    required this.phase,
    required this.color,
    required this.center,
    required this.ringCount,
    required this.strokeWidth,
    required this.fill,
  }) : super(repaint: phase) {
    _strokePaint.strokeWidth = strokeWidth;
  }

  final ValueNotifier<double> phase;
  final Color color;
  final Alignment center;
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

    final origin = center.alongSize(size);
    final maxRadius =
        math.sqrt(size.width * size.width + size.height * size.height) * 0.65;
    final baseAlpha = color.a;
    final p = phase.value;
    final invRings = 1.0 / ringCount;

    for (var i = 0; i < ringCount; i++) {
      final t = (p + i * invRings) % 1.0;
      final eased = Curves.easeOut.transform(t);
      final radius = eased * maxRadius;
      // Smoothly fade in near center and fade out at outer edge.
      final envelope = math.sin(t * math.pi);
      final alpha = (baseAlpha * envelope).clamp(0.0, 1.0);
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
      oldDelegate.phase != phase ||
      oldDelegate.color != color ||
      oldDelegate.center != center ||
      oldDelegate.ringCount != ringCount ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.fill != fill;
}
