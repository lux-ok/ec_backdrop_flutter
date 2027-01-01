// ec_fireflies_backdrop.dart

import 'package:flutter/widgets.dart';

import '../core/sim/ec_sim_fireflies.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Bioluminescent fireflies backdrop with smooth Brownian drift and breathing
/// multi-ring halos.
///
/// Uses pre-allocated [Float64List] state buffers, concentric translucent
/// circles (avoiding expensive `MaskFilter.blur` passes), and a
/// [ChangeNotifier] repaint hook for smooth zero-GC animation.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.fireflies()
/// ```
///
/// ### Customizing palette and glow intensity
/// ```dart
/// const EcBackdrop.fireflies(
///   count: 45,
///   colors: [Color(0xFFFDE047), Color(0xFF86EFAC), Color(0xFF67E8F9)],
///   maxRadius: 3.8,
///   glowScale: 4.5,
///   speed: 0.9,
///   pulseSpeed: 1.8,
/// )
/// ```
///
/// Set both [speed] and [pulseSpeed] to `0.0` for static fireflies with no
/// active [Ticker].
class const EcFirefliesBackdrop({
  super.key,

  /// Number of fireflies. Must be positive. Defaults to `36`.
  final int count = EcSimFirefliesDefaults.count,

  /// Color palette assigned across fireflies. If empty, nothing is painted.
  final List<Color> colors = const [
    Color(EcSimFirefliesDefaults.color0),
    Color(EcSimFirefliesDefaults.color1),
    Color(EcSimFirefliesDefaults.color2),
  ],

  /// Maximum core radius of each firefly in logical pixels. Must be positive.
  /// Defaults to `3.2`.
  final double maxRadius = EcSimFirefliesDefaults.maxRadius,

  /// Multiplier for the outer soft halo radius relative to the core radius.
  /// Must be `>= 1.0`. Defaults to `4.2`.
  final double glowScale = EcSimFirefliesDefaults.glowScale,

  /// Drift speed multiplier. Set to `0.0` for stationary pulsing fireflies.
  /// Defaults to `1.0`.
  final double speed = EcSimFirefliesDefaults.speed,

  /// Breathing luminescence frequency multiplier. Set to `0.0` for steady glow.
  /// Defaults to `1.6`.
  final double pulseSpeed = EcSimFirefliesDefaults.pulseSpeed,

  /// Deterministic random seed for initial positions, drift, pulse phase, and
  /// color assignment. Defaults to `29`.
  final int seed = EcSimFirefliesDefaults.seed,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = EcSimFirefliesDefaults.opacity,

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
      assert(maxRadius > 0.0, 'maxRadius must be positive.'),
      assert(glowScale >= 1.0, 'glowScale must be at least 1.0.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(pulseSpeed >= 0.0, 'pulseSpeed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcFirefliesBackdrop> createState() => _EcFirefliesBackdropState();
}

class _EcFirefliesBackdropState extends State<EcFirefliesBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  late final EcSimFireflies _sim;

  @override
  EcBackdropController? get backdropController => widget.controller;

  @override
  bool get backdropAutoStart => widget.autoStart;

  @override
  bool get backdropHasActiveRate =>
      widget.speed > 0.0 || widget.pulseSpeed > 0.0;

  @override
  double get backdropOpacity => widget.opacity;

  @override
  Duration get backdropFadeInDuration => widget.fadeInDuration;

  @override
  Duration get backdropFadeOutDuration => widget.fadeOutDuration;

  @override
  void onBackdropTick(double dt) {
    _sim.step(dt, speed: widget.speed, pulseSpeed: widget.pulseSpeed);
    _repaint.notify();
  }

  @override
  void onBackdropReset() {
    _sim.reset(
      count: widget.count,
      colorCount: widget.colors.length,
      seed: widget.seed,
    );
    _repaint.notify();
  }

  @override
  void initState() {
    super.initState();
    _sim = EcSimFireflies(
      count: widget.count,
      colorCount: widget.colors.length,
      seed: widget.seed,
    );
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcFirefliesBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.count != widget.count || oldWidget.seed != widget.seed) {
      _sim.reallocate(
        count: widget.count,
        colorCount: widget.colors.length,
        seed: widget.seed,
      );
      _repaint.notify();
    } else if (oldWidget.colors.length != widget.colors.length) {
      _sim.reassignColors(widget.colors.length, widget.seed);
      _repaint.notify();
    }
    updateBackdropPlayback(
      oldController: oldWidget.controller,
      oldAutoStart: oldWidget.autoStart,
      rateChanged:
          oldWidget.speed != widget.speed ||
          oldWidget.pulseSpeed != widget.pulseSpeed ||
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
          painter: _EcFirefliesPainter(
            repaint: _repaint,
            sim: _sim,
            colors: ecScaleColorsOpacity(widget.colors, widget.opacity),
            maxRadius: widget.maxRadius,
            glowScale: widget.glowScale,
          ),
        ),
      ),
    ),
  );
}

class _EcFirefliesPainter extends CustomPainter {
  _EcFirefliesPainter({
    required this.repaint,
    required this.sim,
    required this.colors,
    required this.maxRadius,
    required this.glowScale,
  }) : super(repaint: repaint);

  final EcBackdropRepaintNotifier repaint;
  final EcSimFireflies sim;
  final List<Color> colors;
  final double maxRadius;
  final double glowScale;

  final Paint _paint = Paint()..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || colors.isEmpty) return;
    sim.computeFrame(
      width: size.width,
      height: size.height,
      maxRadius: maxRadius,
      glowScale: glowScale,
    );

    final n = sim.count;
    final x = sim.x;
    final y = sim.y;
    final renderRadius = sim.renderRadius;
    final renderMidRadius = sim.renderMidRadius;
    final renderHaloRadius = sim.renderHaloRadius;
    final renderAlphaFactor = sim.renderAlphaFactor;
    final colorIndex = sim.colorIndex;
    final cLen = colors.length;

    for (var i = 0; i < n; i++) {
      final baseColor = colors[colorIndex[i] % cLen];
      final alpha = (baseColor.a * renderAlphaFactor[i]).clamp(0.0, 1.0);
      final center = Offset(x[i], y[i]);

      // Outer halo
      _paint.color = baseColor.withValues(alpha: alpha * 0.14);
      canvas.drawCircle(center, renderHaloRadius[i], _paint);

      // Mid glow
      _paint.color = baseColor.withValues(alpha: alpha * 0.34);
      canvas.drawCircle(center, renderMidRadius[i], _paint);

      // Bright core
      _paint.color = baseColor.withValues(alpha: alpha);
      canvas.drawCircle(center, renderRadius[i], _paint);
    }
  }

  @override
  bool shouldRepaint(_EcFirefliesPainter oldDelegate) =>
      oldDelegate.repaint != repaint ||
      oldDelegate.sim != sim ||
      oldDelegate.colors != colors ||
      oldDelegate.maxRadius != maxRadius ||
      oldDelegate.glowScale != glowScale;
}
