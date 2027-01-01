// ec_topographic_backdrop.dart

import 'package:flutter/widgets.dart';

import '../core/sim/ec_sim_topographic.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Animated topographic map contour-lines backdrop powered by a 2D smooth-noise
/// height field and zero-GC multi-level Marching Squares.
///
/// Renders minor elevation contours in [color] and every third index contour in
/// [indexColor] with slightly heavier stroke weight, batched into two reused
/// [Path] objects per frame.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.topographic()
/// ```
///
/// ### Customizing contour density and palette
/// ```dart
/// const EcBackdrop.topographic(
///   color: Color(0x5594A3B8),
///   indexColor: Color(0x9938BDF8),
///   levelCount: 8,
///   noiseScale: 0.004,
///   speed: 0.4,
/// )
/// ```
///
/// Set [speed] to `0.0` for static contour lines with no active [Ticker].
class const EcTopographicBackdrop({
  super.key,

  /// Color of standard elevation contour lines.
  final Color color = const Color(EcSimTopographicDefaults.color),

  /// Accent color of major index contours (every 3rd elevation band).
  final Color indexColor = const Color(EcSimTopographicDefaults.indexColor),

  /// Number of elevation contour bands between `0.15` and `0.85`. Must be
  /// positive. Defaults to `7`.
  final int levelCount = EcSimTopographicDefaults.levelCount,

  /// Marching Squares sampling cell size in logical pixels. Smaller values
  /// produce smoother curves at higher CPU cost. Must be `>= 8.0`.
  /// Defaults to `18.0`.
  final double resolution = EcSimTopographicDefaults.resolution,

  /// Spatial frequency of the 2D elevation noise field. Must be positive.
  /// Defaults to `0.0045`.
  final double noiseScale = EcSimTopographicDefaults.noiseScale,

  /// Base stroke width of minor contour lines in logical pixels. Must be
  /// positive. Defaults to `1.0`.
  final double strokeWidth = EcSimTopographicDefaults.strokeWidth,

  /// Drift speed multiplier of the elevation field. Set to `0.0` for static
  /// contours with no active [Ticker]. Defaults to `0.35`.
  final double speed = EcSimTopographicDefaults.speed,

  /// Deterministic random seed for the elevation field offset. Defaults to `97`.
  final int seed = EcSimTopographicDefaults.seed,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = EcSimTopographicDefaults.opacity,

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
    : assert(levelCount > 0, 'levelCount must be positive.'),
      assert(resolution >= 8.0, 'resolution must be at least 8.0.'),
      assert(noiseScale > 0.0, 'noiseScale must be positive.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcTopographicBackdrop> createState() => _EcTopographicBackdropState();
}

class _EcTopographicBackdropState extends State<EcTopographicBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  final EcSimTopographic _sim = EcSimTopographic();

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
  void didUpdateWidget(covariant EcTopographicBackdrop oldWidget) {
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
          painter: _EcTopographicPainter(
            repaint: _repaint,
            sim: _sim,
            color: ecScaleColorOpacity(widget.color, widget.opacity),
            indexColor: ecScaleColorOpacity(widget.indexColor, widget.opacity),
            levelCount: widget.levelCount,
            resolution: widget.resolution,
            noiseScale: widget.noiseScale,
            strokeWidth: widget.strokeWidth,
            seed: widget.seed,
          ),
        ),
      ),
    ),
  );
}

class _EcTopographicPainter extends CustomPainter {
  _EcTopographicPainter({
    required this.repaint,
    required this.sim,
    required this.color,
    required this.indexColor,
    required this.levelCount,
    required this.resolution,
    required this.noiseScale,
    required this.strokeWidth,
    required this.seed,
  }) : super(repaint: repaint);

  final EcBackdropRepaintNotifier repaint;
  final EcSimTopographic sim;
  final Color color;
  final Color indexColor;
  final int levelCount;
  final double resolution;
  final double noiseScale;
  final double strokeWidth;
  final int seed;

  final Path _minorPath = Path();
  final Path _indexPath = Path();
  final Paint _paint = Paint()
    ..style = .stroke
    ..strokeCap = .round
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    sim.computeFrame(
      width: size.width,
      height: size.height,
      levelCount: levelCount,
      resolution: resolution,
      noiseScale: noiseScale,
      seed: seed,
    );

    _minorPath.reset();
    final minorSegs = sim.minorSegments;
    final minorCount = sim.minorFloatCount;
    for (var i = 0; i < minorCount; i += 4) {
      _minorPath
        ..moveTo(minorSegs[i], minorSegs[i + 1])
        ..lineTo(minorSegs[i + 2], minorSegs[i + 3]);
    }

    _indexPath.reset();
    final indexSegs = sim.indexSegments;
    final indexCount = sim.indexFloatCount;
    for (var i = 0; i < indexCount; i += 4) {
      _indexPath
        ..moveTo(indexSegs[i], indexSegs[i + 1])
        ..lineTo(indexSegs[i + 2], indexSegs[i + 3]);
    }

    _paint
      ..color = color
      ..strokeWidth = strokeWidth;
    canvas.drawPath(_minorPath, _paint);

    _paint
      ..color = indexColor
      ..strokeWidth = strokeWidth * 1.45;
    canvas.drawPath(_indexPath, _paint);
  }

  @override
  bool shouldRepaint(_EcTopographicPainter oldDelegate) =>
      oldDelegate.repaint != repaint ||
      oldDelegate.sim != sim ||
      oldDelegate.color != color ||
      oldDelegate.indexColor != indexColor ||
      oldDelegate.levelCount != levelCount ||
      oldDelegate.resolution != resolution ||
      oldDelegate.noiseScale != noiseScale ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.seed != seed;
}
