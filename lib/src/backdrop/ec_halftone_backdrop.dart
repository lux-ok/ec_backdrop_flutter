// ec_halftone_backdrop.dart

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../core/sim/ec_sim_halftone.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Dynamic halftone dot-matrix backdrop whose dot radii pulse across an
/// animated 2D interference wave field.
///
/// Batches dots into precomputed wave tiers rendered via `canvas.drawRawPoints`
/// using pre-allocated TypedData buffers and reused [Paint] for smooth,
/// allocation-light rendering.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.halftone()
/// ```
///
/// ### Customizing spacing, wave scale, and dual-tone colors
/// ```dart
/// const EcBackdrop.halftone(
///   spacing: 20.0,
///   minRadius: 1.0,
///   maxRadius: 7.0,
///   color: Color(0x8838BDF8),
///   secondaryColor: Color(0x88C084FC),
///   speed: 1.4,
/// )
/// ```
///
/// Set [speed] to `0.0` for a static halftone pattern with no active [Ticker].
class const EcHalftoneBackdrop({
  super.key,

  /// Center-to-center distance between halftone dots in logical pixels.
  /// Must be `>= 6.0`. Defaults to `18.0`.
  final double spacing = EcSimHalftoneDefaults.spacing,

  /// Minimum dot radius at wave troughs in logical pixels. Must be `>= 0.0`.
  /// Defaults to `1.0`.
  final double minRadius = EcSimHalftoneDefaults.minRadius,

  /// Maximum dot radius at wave crests in logical pixels. Must be `>= minRadius`.
  /// Defaults to `6.2`.
  final double maxRadius = EcSimHalftoneDefaults.maxRadius,

  /// Primary dot color at wave troughs.
  final Color color = const Color(EcSimHalftoneDefaults.color),

  /// Secondary dot color blended in at wave crests.
  final Color secondaryColor = const Color(
    EcSimHalftoneDefaults.secondaryColor,
  ),

  /// Wave propagation speed multiplier. Set to `0.0` for static halftone with
  /// no active [Ticker]. Defaults to `1.2`.
  final double speed = EcSimHalftoneDefaults.speed,

  /// Spatial frequency of the 2D interference wave. Must be positive.
  /// Defaults to `0.022`.
  final double frequency = EcSimHalftoneDefaults.frequency,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = EcSimHalftoneDefaults.opacity,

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
    : assert(spacing >= 6.0, 'spacing must be at least 6.0.'),
      assert(minRadius >= 0.0, 'minRadius must be non-negative.'),
      assert(maxRadius >= minRadius, 'maxRadius must be >= minRadius.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(frequency > 0.0, 'frequency must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcHalftoneBackdrop> createState() => _EcHalftoneBackdropState();
}

class _EcHalftoneBackdropState extends State<EcHalftoneBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  final EcSimHalftone _sim = EcSimHalftone();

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
  void didUpdateWidget(covariant EcHalftoneBackdrop oldWidget) {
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
          painter: _EcHalftonePainter(
            repaint: _repaint,
            sim: _sim,
            spacing: widget.spacing,
            minRadius: widget.minRadius,
            maxRadius: widget.maxRadius,
            color: ecScaleColorOpacity(widget.color, widget.opacity),
            secondaryColor: ecScaleColorOpacity(
              widget.secondaryColor,
              widget.opacity,
            ),
            frequency: widget.frequency,
          ),
        ),
      ),
    ),
  );
}

class _EcHalftonePainter extends CustomPainter {
  _EcHalftonePainter({
    required this.repaint,
    required this.sim,
    required this.spacing,
    required this.minRadius,
    required this.maxRadius,
    required this.color,
    required this.secondaryColor,
    required this.frequency,
  }) : super(repaint: repaint) {
    final r0 = color.r;
    final g0 = color.g;
    final b0 = color.b;
    final a0 = color.a;
    final dr = secondaryColor.r - r0;
    final dg = secondaryColor.g - g0;
    final db = secondaryColor.b - b0;
    final da = secondaryColor.a - a0;

    _bucketDiameters = Float64List(EcSimHalftone.bucketCount);
    _bucketColors = List<Color>.generate(EcSimHalftone.bucketCount, (b) {
      final repWave = EcSimHalftone.bucketWave(b);
      _bucketDiameters[b] = EcSimHalftone.bucketDiameter(
        b,
        minRadius: minRadius,
        maxRadius: maxRadius,
      );
      return Color.from(
        alpha: (a0 + da * repWave).clamp(0.0, 1.0),
        red: (r0 + dr * repWave).clamp(0.0, 1.0),
        green: (g0 + dg * repWave).clamp(0.0, 1.0),
        blue: (b0 + db * repWave).clamp(0.0, 1.0),
      );
    }, growable: false);
  }

  final EcBackdropRepaintNotifier repaint;
  final EcSimHalftone sim;
  final double spacing;
  final double minRadius;
  final double maxRadius;
  final Color color;
  final Color secondaryColor;
  final double frequency;

  final Paint _paint = Paint()
    ..strokeCap = .round
    ..isAntiAlias = true;
  late final Float64List _bucketDiameters;
  late final List<Color> _bucketColors;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    sim.computeFrame(
      width: size.width,
      height: size.height,
      spacing: spacing,
      minRadius: minRadius,
      maxRadius: maxRadius,
      frequency: frequency,
    );

    final packed = sim.packedPoints;
    final counts = sim.bucketCounts;
    final offsets = sim.bucketOffsets;
    for (var b = 0; b < EcSimHalftone.bucketCount; b++) {
      final count = counts[b];
      if (count == 0) continue;
      final start = offsets[b];
      _paint
        ..color = _bucketColors[b]
        ..strokeWidth = _bucketDiameters[b];
      canvas.drawRawPoints(
        ui.PointMode.points,
        Float32List.sublistView(packed, start, start + count * 2),
        _paint,
      );
    }
  }

  @override
  bool shouldRepaint(_EcHalftonePainter oldDelegate) =>
      oldDelegate.repaint != repaint ||
      oldDelegate.sim != sim ||
      oldDelegate.spacing != spacing ||
      oldDelegate.minRadius != minRadius ||
      oldDelegate.maxRadius != maxRadius ||
      oldDelegate.color != color ||
      oldDelegate.secondaryColor != secondaryColor ||
      oldDelegate.frequency != frequency;
}
