// ec_lightning_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../core/sim/ec_sim_lightning.dart';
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
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  late final EcSimLightning _sim;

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
    _repaint.notify();
  }

  @override
  void onBackdropReset() {
    _sim.reallocate(boltCount: widget.boltCount, seed: widget.seed);
    _repaint.notify();
  }

  @override
  void initState() {
    super.initState();
    _sim = EcSimLightning(boltCount: widget.boltCount, seed: widget.seed);
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcLightningBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.boltCount != widget.boltCount ||
        oldWidget.seed != widget.seed) {
      _sim.reallocate(boltCount: widget.boltCount, seed: widget.seed);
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
          painter: _EcLightningPainter(
            repaint: _repaint,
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

class _EcLightningPainter extends CustomPainter {
  _EcLightningPainter({
    required this.repaint,
    required this.sim,
    required this.color,
    required this.coreColor,
    required this.strokeWidth,
  }) : super(repaint: repaint);

  final EcBackdropRepaintNotifier repaint;
  final EcSimLightning sim;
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
    sim.ensureSize(size.width, size.height);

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
      oldDelegate.repaint != repaint ||
      oldDelegate.sim != sim ||
      oldDelegate.color != color ||
      oldDelegate.coreColor != coreColor ||
      oldDelegate.strokeWidth != strokeWidth;
}
