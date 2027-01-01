// ec_metaballs_backdrop.dart

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../core/math/ec_math_marching_squares.dart';
import '../core/sim/ec_sim_metaballs.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Organic liquid-glass / lava-lamp metaballs backdrop powered by zero-GC
/// Marching Squares iso-contouring.
///
/// Samples a metaball potential field into a pre-allocated [Float32List] grid
/// and traces smooth linearly-interpolated blobs into a single reused [Path]
/// per frame, avoiding shader-asset boilerplate and per-frame GC churn.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.metaballs()
/// ```
///
/// ### Customizing palette, outline mode, and blob sizes
/// ```dart
/// const EcBackdrop.metaballs(
///   ballCount: 8,
///   colors: [Color(0xA638BDF8), Color(0xA6818CF8), Color(0xA6F472B6)],
///   filled: false,
///   strokeWidth: 2.2,
///   speed: 1.1,
/// )
/// ```
///
/// Set [speed] to `0.0` for frozen metaballs with no active [Ticker].
class const EcMetaballsBackdrop({
  super.key,

  /// Number of drifting metaball blobs. Must be positive. Defaults to `7`.
  final int ballCount = EcSimMetaballsDefaults.ballCount,

  /// Gradient colors painted across the merged liquid blobs (or a single color
  /// if length is 1). If empty, nothing is painted.
  final List<Color> colors = const [
    Color(EcSimMetaballsDefaults.color0),
    Color(EcSimMetaballsDefaults.color1),
    Color(EcSimMetaballsDefaults.color2),
  ],

  /// Minimum blob influence radius in logical pixels. Must be positive.
  /// Defaults to `34.0`.
  final double minRadius = EcSimMetaballsDefaults.minRadius,

  /// Maximum blob influence radius in logical pixels. Must be `>= minRadius`.
  /// Defaults to `66.0`.
  final double maxRadius = EcSimMetaballsDefaults.maxRadius,

  /// Marching Squares sampling cell size in logical pixels. Smaller values
  /// yield smoother silhouettes at slightly higher CPU cost. Must be `>= 6.0`.
  /// Defaults to `10.0`.
  final double resolution = EcSimMetaballsDefaults.resolution,

  /// Iso-surface potential threshold. Higher values shrink blobs and tighten
  /// necks; lower values expand and merge them earlier. Defaults to `1.0`.
  final double threshold = EcSimMetaballsDefaults.threshold,

  /// Whether to fill the interior of the metaballs (`true`) or stroke only
  /// their outer liquid contour (`false`). Defaults to `true`.
  final bool filled = EcSimMetaballsDefaults.filled,

  /// Contour stroke width in logical pixels when [filled] is `false`.
  /// Defaults to `2.0`.
  final double strokeWidth = EcSimMetaballsDefaults.strokeWidth,

  /// Blob drift speed multiplier. Set to `0.0` for static blobs with no active
  /// [Ticker]. Defaults to `1.0`.
  final double speed = EcSimMetaballsDefaults.speed,

  /// Deterministic random seed for initial blob positions, velocities, and
  /// radii. Defaults to `71`.
  final int seed = EcSimMetaballsDefaults.seed,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = EcSimMetaballsDefaults.opacity,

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
    : assert(ballCount > 0, 'ballCount must be positive.'),
      assert(minRadius > 0.0, 'minRadius must be positive.'),
      assert(maxRadius >= minRadius, 'maxRadius must be >= minRadius.'),
      assert(resolution >= 6.0, 'resolution must be at least 6.0.'),
      assert(threshold > 0.0, 'threshold must be positive.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcMetaballsBackdrop> createState() => _EcMetaballsBackdropState();
}

class _EcMetaballsBackdropState extends State<EcMetaballsBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  late final EcSimMetaballs _sim;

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
    _sim.reset(
      count: widget.ballCount,
      minRadius: widget.minRadius,
      maxRadius: widget.maxRadius,
      seed: widget.seed,
    );
    _repaint.notify();
  }

  @override
  void initState() {
    super.initState();
    _sim = EcSimMetaballs(
      count: widget.ballCount,
      minRadius: widget.minRadius,
      maxRadius: widget.maxRadius,
      seed: widget.seed,
    );
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcMetaballsBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ballCount != widget.ballCount ||
        oldWidget.minRadius != widget.minRadius ||
        oldWidget.maxRadius != widget.maxRadius ||
        oldWidget.seed != widget.seed) {
      _sim.reallocate(
        count: widget.ballCount,
        minRadius: widget.minRadius,
        maxRadius: widget.maxRadius,
        seed: widget.seed,
      );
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
          painter: _EcMetaballsPainter(
            repaint: _repaint,
            sim: _sim,
            colors: ecScaleColorsOpacity(widget.colors, widget.opacity),
            resolution: widget.resolution,
            threshold: widget.threshold,
            filled: widget.filled,
            strokeWidth: widget.strokeWidth,
          ),
        ),
      ),
    ),
  );
}

class _EcMetaballsPainter extends CustomPainter {
  _EcMetaballsPainter({
    required this.repaint,
    required this.sim,
    required this.colors,
    required this.resolution,
    required this.threshold,
    required this.filled,
    required this.strokeWidth,
  }) : super(repaint: repaint) {
    _stops = colors.length > 2
        ? List<double>.generate(
            colors.length,
            (i) => i / (colors.length - 1),
            growable: false,
          )
        : null;
  }

  final EcBackdropRepaintNotifier repaint;
  final EcSimMetaballs sim;
  final List<Color> colors;
  final double resolution;
  final double threshold;
  final bool filled;
  final double strokeWidth;

  final Path _path = Path();
  final Paint _paint = Paint()..isAntiAlias = true;
  late final List<double>? _stops;
  Size _cachedSize = Size.zero;
  ui.Shader? _gradientShader;

  void _ensureGradientShader(Size size) {
    if (_cachedSize == size && _gradientShader != null) return;
    _cachedSize = size;
    _gradientShader = ui.Gradient.linear(
      Offset.zero,
      Offset(size.width, size.height),
      colors,
      _stops,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || colors.isEmpty) return;

    sim.computeFrame(
      width: size.width,
      height: size.height,
      resolution: resolution,
    );

    final cols = sim.cols;
    final rows = sim.rows;
    final stride = sim.stride;
    final stepX = sim.stepX;
    final stepY = sim.stepY;
    final field = sim.field;
    final polyX = sim.polyX;
    final polyY = sim.polyY;
    final thr = threshold;

    _path.reset();

    for (var r = 0; r < rows; r++) {
      final y0 = r * stepY;
      final y1 = y0 + stepY;
      final row0 = r * stride;
      final row1 = row0 + stride;

      for (var c = 0; c < cols; c++) {
        final x0 = c * stepX;
        final x1 = x0 + stepX;
        final v00 = field[row0 + c];
        final v10 = field[row0 + c + 1];
        final v11 = field[row1 + c + 1];
        final v01 = field[row1 + c];

        if (filled) {
          final pCount = ecMathMarchingCellPolygon(
            x0: x0,
            y0: y0,
            x1: x1,
            y1: y1,
            v00: v00,
            v10: v10,
            v11: v11,
            v01: v01,
            threshold: thr,
            outX: polyX,
            outY: polyY,
          );
          if (pCount >= 3) {
            _path.moveTo(polyX[0], polyY[0]);
            for (var k = 1; k < pCount; k++) {
              _path.lineTo(polyX[k], polyY[k]);
            }
            _path.close();
          }
        } else {
          final eCount = ecMathMarchingCellSegments(
            x0: x0,
            y0: y0,
            x1: x1,
            y1: y1,
            v00: v00,
            v10: v10,
            v11: v11,
            v01: v01,
            threshold: thr,
            outX: polyX,
            outY: polyY,
          );
          if (eCount >= 2) {
            _path
              ..moveTo(polyX[0], polyY[0])
              ..lineTo(polyX[1], polyY[1]);
          }
          if (eCount == 4) {
            _path
              ..moveTo(polyX[2], polyY[2])
              ..lineTo(polyX[3], polyY[3]);
          }
        }
      }
    }

    if (colors.length == 1) {
      _paint
        ..shader = null
        ..color = colors[0];
    } else {
      _ensureGradientShader(size);
      _paint
        ..color = const Color(0xFFFFFFFF)
        ..shader = _gradientShader;
    }

    _paint
      ..style = filled ? .fill : .stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = .round;

    canvas.drawPath(_path, _paint);
  }

  @override
  bool shouldRepaint(_EcMetaballsPainter oldDelegate) =>
      oldDelegate.repaint != repaint ||
      oldDelegate.sim != sim ||
      oldDelegate.colors != colors ||
      oldDelegate.resolution != resolution ||
      oldDelegate.threshold != threshold ||
      oldDelegate.filled != filled ||
      oldDelegate.strokeWidth != strokeWidth;
}
