// ec_dna_helix_backdrop.dart

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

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
  final Color strandColorA = const Color(0xCC38BDF8),

  /// Color of the second counter-phase helix strand nodes.
  final Color strandColorB = const Color(0xCCF472B6),

  /// Color of the connecting base-pair rungs between strands.
  final Color rungColor = const Color(0x55E2E8F0),

  /// Number of base-pair rungs along the helix. Must be `>= 4`.
  /// Defaults to `22`.
  final int pairCount = 22,

  /// Number of full 360-degree twists across the viewport. Must be positive.
  /// Defaults to `2.2`.
  final double turns = 2.2,

  /// Helix half-width relative to the cross-axis viewport dimension in
  /// `(0.0, 0.5]`. Defaults to `0.18`.
  final double amplitude = 0.18,

  /// Base radius of each strand node in logical pixels (scaled by Z-depth).
  /// Must be positive. Defaults to `4.2`.
  final double nodeRadius = 4.2,

  /// Rotation speed in radians per second. Set to `0.0` for a static helix
  /// with no active [Ticker]. Defaults to `1.2`.
  final double speed = 1.2,

  /// Primary axis along which the helix spans (`Axis.vertical` or
  /// `Axis.horizontal`). Defaults to `Axis.vertical`.
  final Axis axis = .vertical,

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
    _phase.value += dt * widget.speed;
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
    _phase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => buildBackdropLayer(
    () => RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(
          painter: _EcDnaHelixPainter(
            phase: _phase,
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
    required this.phase,
    required this.strandColorA,
    required this.strandColorB,
    required this.rungColor,
    required this.pairCount,
    required this.turns,
    required this.amplitude,
    required this.nodeRadius,
    required this.axis,
  }) : super(repaint: phase);

  final ValueNotifier<double> phase;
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

    final vertical = axis == .vertical;
    final mainLen = vertical ? size.height : size.width;
    final crossCenter = (vertical ? size.width : size.height) * 0.5;
    final amp = (vertical ? size.width : size.height) * amplitude;
    final p = phase.value;
    final baseRungAlpha = rungColor.a;
    final baseAlphaA = strandColorA.a;
    final baseAlphaB = strandColorB.a;

    _linePaint.strokeWidth = (nodeRadius * 0.36).clamp(1.0, 2.4);

    for (var i = 0; i < pairCount; i++) {
      final t = (i + 0.5) / pairCount;
      final mainPos = t * mainLen;
      final theta = t * turns * math.pi * 2.0 + p;

      final sinT = math.sin(theta);
      final cosT = math.cos(theta); // Z depth in [-1, 1]

      final offsetA = sinT * amp;
      final offsetB = -offsetA;

      final posA = vertical
          ? Offset(crossCenter + offsetA, mainPos)
          : Offset(mainPos, crossCenter + offsetA);
      final posB = vertical
          ? Offset(crossCenter + offsetB, mainPos)
          : Offset(mainPos, crossCenter + offsetB);

      // Connecting base-pair rung fades slightly when viewed edge-on.
      final rungVis = 0.25 + 0.75 * sinT.abs();
      _linePaint.color = rungColor.withValues(
        alpha: (baseRungAlpha * rungVis).clamp(0.0, 1.0),
      );
      canvas.drawLine(posA, posB, _linePaint);

      // Depth factor in [0.45, 1.25] for A (+cosT) and B (-cosT).
      final depthA = 0.5 + 0.5 * cosT;
      final depthB = 0.5 - 0.5 * cosT;

      final radA = nodeRadius * (0.55 + 0.7 * depthA);
      final radB = nodeRadius * (0.55 + 0.7 * depthB);
      final colA = strandColorA.withValues(
        alpha: (baseAlphaA * (0.38 + 0.62 * depthA)).clamp(0.0, 1.0),
      );
      final colB = strandColorB.withValues(
        alpha: (baseAlphaB * (0.38 + 0.62 * depthB)).clamp(0.0, 1.0),
      );

      // Draw farther node first so the closer strand overlaps naturally.
      if (depthA < depthB) {
        _dotPaint.color = colA;
        canvas.drawCircle(posA, radA, _dotPaint);
        _dotPaint.color = colB;
        canvas.drawCircle(posB, radB, _dotPaint);
      } else {
        _dotPaint.color = colB;
        canvas.drawCircle(posB, radB, _dotPaint);
        _dotPaint.color = colA;
        canvas.drawCircle(posA, radA, _dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_EcDnaHelixPainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.strandColorA != strandColorA ||
      oldDelegate.strandColorB != strandColorB ||
      oldDelegate.rungColor != rungColor ||
      oldDelegate.pairCount != pairCount ||
      oldDelegate.turns != turns ||
      oldDelegate.amplitude != amplitude ||
      oldDelegate.nodeRadius != nodeRadius ||
      oldDelegate.axis != axis;
}
