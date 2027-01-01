// ec_dna_helix_backdrop.dart

import 'package:flutter/widgets.dart';

import '../core/ec_sim_axis.dart';
import '../core/sim/ec_sim_dna_helix.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// 3D projected rotating DNA double-helix particle ribbon backdrop.
///
/// Renders two counter-phase sinusoidal particle strands joined by translucent
/// base-pair rungs, scaling node radius and opacity by Z-depth for clear 3D
/// perspective without allocating per-frame objects.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.dnaHelix()
/// ```
///
/// ### Horizontal cyan/amber helix preset
/// ```dart
/// const EcBackdrop.dnaHelix(
///   axis: .horizontal,
///   strandColorA: Color(0xCC38BDF8),
///   strandColorB: Color(0xCCFBBF24),
///   pairCount: 26,
///   turns: 2.5,
/// )
/// ```
///
/// Set [speed] to `0.0` for a frozen double helix with no active [Ticker].
class const EcDnaHelixBackdrop({
  super.key,

  /// Color of the first helix strand nodes.
  final Color strandColorA = const Color(EcSimDnaHelixDefaults.strandColorA),

  /// Color of the second counter-phase helix strand nodes.
  final Color strandColorB = const Color(EcSimDnaHelixDefaults.strandColorB),

  /// Color of the connecting base-pair rungs between strands.
  final Color rungColor = const Color(EcSimDnaHelixDefaults.rungColor),

  /// Number of base-pair rungs along the helix. Must be `>= 4`.
  /// Defaults to `22`.
  final int pairCount = EcSimDnaHelixDefaults.pairCount,

  /// Number of full 360-degree twists across the viewport. Must be positive.
  /// Defaults to `2.2`.
  final double turns = EcSimDnaHelixDefaults.turns,

  /// Helix half-width relative to the cross-axis viewport dimension in
  /// `(0.0, 0.5]`. Defaults to `0.18`.
  final double amplitude = EcSimDnaHelixDefaults.amplitude,

  /// Base radius of each strand node in logical pixels (scaled by Z-depth).
  /// Must be positive. Defaults to `4.2`.
  final double nodeRadius = EcSimDnaHelixDefaults.nodeRadius,

  /// Rotation speed in radians per second. Set to `0.0` for a static helix
  /// with no active [Ticker]. Defaults to `1.2`.
  final double speed = EcSimDnaHelixDefaults.speed,

  /// Primary axis along which the helix spans (`Axis.vertical` or
  /// `Axis.horizontal`). Defaults to `Axis.vertical`.
  final Axis axis = .vertical,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = EcSimDnaHelixDefaults.opacity,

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
    : assert(pairCount >= 4, 'pairCount must be at least 4.'),
      assert(turns > 0.0, 'turns must be positive.'),
      assert(
        amplitude > 0.0 && amplitude <= 0.5,
        'amplitude must be in (0.0, 0.5].',
      ),
      assert(nodeRadius > 0.0, 'nodeRadius must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcDnaHelixBackdrop> createState() => _EcDnaHelixBackdropState();
}

class _EcDnaHelixBackdropState extends State<EcDnaHelixBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  final EcSimDnaHelix _sim = EcSimDnaHelix();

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
  void didUpdateWidget(covariant EcDnaHelixBackdrop oldWidget) {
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
  Widget build(BuildContext context) => buildBackdropLayer(
    () => RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(
          painter: _EcDnaHelixPainter(
            repaint: _repaint,
            sim: _sim,
            strandColorA: ecScaleColorOpacity(
              widget.strandColorA,
              widget.opacity,
            ),
            strandColorB: ecScaleColorOpacity(
              widget.strandColorB,
              widget.opacity,
            ),
            rungColor: ecScaleColorOpacity(widget.rungColor, widget.opacity),
            pairCount: widget.pairCount,
            turns: widget.turns,
            amplitude: widget.amplitude,
            nodeRadius: widget.nodeRadius,
            axis: widget.axis,
          ),
        ),
      ),
    ),
  );
}

class _EcDnaHelixPainter extends CustomPainter {
  _EcDnaHelixPainter({
    required this.repaint,
    required this.sim,
    required this.strandColorA,
    required this.strandColorB,
    required this.rungColor,
    required this.pairCount,
    required this.turns,
    required this.amplitude,
    required this.nodeRadius,
    required this.axis,
  }) : super(repaint: repaint);

  final EcBackdropRepaintNotifier repaint;
  final EcSimDnaHelix sim;
  final Color strandColorA;
  final Color strandColorB;
  final Color rungColor;
  final int pairCount;
  final double turns;
  final double amplitude;
  final double nodeRadius;
  final Axis axis;

  final Paint _linePaint = Paint()
    ..style = .stroke
    ..strokeCap = .round
    ..isAntiAlias = true;
  final Paint _dotPaint = Paint()
    ..style = .fill
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    sim.computeFrame(
      width: size.width,
      height: size.height,
      pairCount: pairCount,
      turns: turns,
      amplitude: amplitude,
      nodeRadius: nodeRadius,
      axis: axis == .vertical ? EcSimAxis.vertical : EcSimAxis.horizontal,
    );

    final baseRungAlpha = rungColor.a;
    final baseAlphaA = strandColorA.a;
    final baseAlphaB = strandColorB.a;
    _linePaint.strokeWidth = sim.rungStrokeWidth;

    final n = sim.pairCount;
    final ax = sim.ax;
    final ay = sim.ay;
    final bx = sim.bx;
    final by = sim.by;
    final depthA = sim.depthA;
    final depthB = sim.depthB;
    final radA = sim.radA;
    final radB = sim.radB;
    final alphaFactorA = sim.alphaFactorA;
    final alphaFactorB = sim.alphaFactorB;
    final rungAlphaFactor = sim.rungAlphaFactor;

    for (var i = 0; i < n; i++) {
      final posA = Offset(ax[i], ay[i]);
      final posB = Offset(bx[i], by[i]);

      _linePaint.color = rungColor.withValues(
        alpha: (baseRungAlpha * rungAlphaFactor[i]).clamp(0.0, 1.0),
      );
      canvas.drawLine(posA, posB, _linePaint);

      final colA = strandColorA.withValues(
        alpha: (baseAlphaA * alphaFactorA[i]).clamp(0.0, 1.0),
      );
      final colB = strandColorB.withValues(
        alpha: (baseAlphaB * alphaFactorB[i]).clamp(0.0, 1.0),
      );

      // Draw farther node first so the closer strand overlaps naturally.
      if (depthA[i] < depthB[i]) {
        _dotPaint.color = colA;
        canvas.drawCircle(posA, radA[i], _dotPaint);
        _dotPaint.color = colB;
        canvas.drawCircle(posB, radB[i], _dotPaint);
      } else {
        _dotPaint.color = colB;
        canvas.drawCircle(posB, radB[i], _dotPaint);
        _dotPaint.color = colA;
        canvas.drawCircle(posA, radA[i], _dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_EcDnaHelixPainter oldDelegate) =>
      oldDelegate.repaint != repaint ||
      oldDelegate.sim != sim ||
      oldDelegate.strandColorA != strandColorA ||
      oldDelegate.strandColorB != strandColorB ||
      oldDelegate.rungColor != rungColor ||
      oldDelegate.pairCount != pairCount ||
      oldDelegate.turns != turns ||
      oldDelegate.amplitude != amplitude ||
      oldDelegate.nodeRadius != nodeRadius ||
      oldDelegate.axis != axis;
}
