// ec_bokeh_backdrop.dart

import 'package:flutter/widgets.dart';

import '../core/sim/ec_sim_bokeh.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

export '../core/sim/ec_sim_bokeh.dart' show EcBokehShape;

/// Shallow depth-of-field lens bokeh backdrop with gently drifting soft-rim
/// light discs or hexagons.
///
/// Renders translucent optical discs with crisp inner/outer rim highlights
/// instead of expensive `MaskFilter.blur` passes, driven by flat [Float64List]
/// buffers and a [ChangeNotifier] repaint hook.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.bokeh()
/// ```
///
/// ### Hexagonal warm bokeh preset
/// ```dart
/// const EcBackdrop.bokeh(
///   count: 28,
///   shape: .hexagon,
///   colors: [Color(0x38FBBF24), Color(0x33FB7185), Color(0x33F97316)],
///   minRadius: 20.0,
///   maxRadius: 60.0,
/// )
/// ```
///
/// Set [speed] to `0.0` for static bokeh with no active [Ticker].
class const EcBokehBackdrop({
  super.key,

  /// Number of bokeh light discs. Must be positive. Defaults to `24`.
  final int count = EcSimBokehDefaults.count,

  /// Color palette assigned across bokeh discs. If empty, nothing is painted.
  final List<Color> colors = const [
    Color(EcSimBokehDefaults.color0),
    Color(EcSimBokehDefaults.color1),
    Color(EcSimBokehDefaults.color2),
    Color(EcSimBokehDefaults.color3),
  ],

  /// Aperture shape of each bokeh disc. See [EcBokehShape]. Defaults to
  /// [EcBokehShape.circle].
  final EcBokehShape shape = EcSimBokehDefaults.shape,

  /// Minimum disc radius in logical pixels. Must be positive. Defaults to `18.0`.
  final double minRadius = EcSimBokehDefaults.minRadius,

  /// Maximum disc radius in logical pixels. Must be `>= minRadius`.
  /// Defaults to `56.0`.
  final double maxRadius = EcSimBokehDefaults.maxRadius,

  /// Drift and breathing speed multiplier. Set to `0.0` for static bokeh with
  /// no active [Ticker]. Defaults to `0.6`.
  final double speed = EcSimBokehDefaults.speed,

  /// Deterministic random seed for disc placement, radii, drift, and colors.
  /// Defaults to `101`.
  final int seed = EcSimBokehDefaults.seed,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = EcSimBokehDefaults.opacity,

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
      assert(minRadius > 0.0, 'minRadius must be positive.'),
      assert(maxRadius >= minRadius, 'maxRadius must be >= minRadius.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcBokehBackdrop> createState() => _EcBokehBackdropState();
}

class _EcBokehBackdropState extends State<EcBokehBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  late final EcSimBokeh _sim;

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
      count: widget.count,
      colorCount: widget.colors.length,
      minRadius: widget.minRadius,
      maxRadius: widget.maxRadius,
      seed: widget.seed,
    );
    _repaint.notify();
  }

  @override
  void initState() {
    super.initState();
    _sim = EcSimBokeh(
      count: widget.count,
      colorCount: widget.colors.length,
      minRadius: widget.minRadius,
      maxRadius: widget.maxRadius,
      seed: widget.seed,
    );
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcBokehBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.count != widget.count ||
        oldWidget.minRadius != widget.minRadius ||
        oldWidget.maxRadius != widget.maxRadius ||
        oldWidget.seed != widget.seed) {
      _sim.reallocate(
        count: widget.count,
        colorCount: widget.colors.length,
        minRadius: widget.minRadius,
        maxRadius: widget.maxRadius,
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
          painter: _EcBokehPainter(
            repaint: _repaint,
            sim: _sim,
            colors: ecScaleColorsOpacity(widget.colors, widget.opacity),
            shape: widget.shape,
          ),
        ),
      ),
    ),
  );
}

class _EcBokehPainter extends CustomPainter {
  _EcBokehPainter({
    required this.repaint,
    required this.sim,
    required this.colors,
    required this.shape,
  }) : super(repaint: repaint);

  final EcBackdropRepaintNotifier repaint;
  final EcSimBokeh sim;
  final List<Color> colors;
  final EcBokehShape shape;

  final Path _hexPath = Path();
  final Paint _fillPaint = Paint()
    ..style = .fill
    ..isAntiAlias = true;
  final Paint _rimPaint = Paint()
    ..style = .stroke
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || colors.isEmpty) return;
    sim.computeFrame(width: size.width, height: size.height);

    final n = sim.count;
    final x = sim.x;
    final y = sim.y;
    final renderRadius = sim.renderRadius;
    final renderAlphaFactor = sim.renderAlphaFactor;
    final renderRimStrokeWidth = sim.renderRimStrokeWidth;
    final rotation = sim.rotation;
    final colorIndex = sim.colorIndex;
    final hexX = sim.hexX;
    final hexY = sim.hexY;
    final cLen = colors.length;

    for (var i = 0; i < n; i++) {
      final base = colors[colorIndex[i] % cLen];
      final r = renderRadius[i];
      final alpha = (base.a * renderAlphaFactor[i]).clamp(0.0, 1.0);

      _fillPaint.color = base.withValues(alpha: alpha);
      _rimPaint
        ..color = base.withValues(alpha: (alpha * 1.65).clamp(0.0, 1.0))
        ..strokeWidth = renderRimStrokeWidth[i];

      switch (shape) {
        case .circle:
          final center = Offset(x[i], y[i]);
          canvas.drawCircle(center, r, _fillPaint);
          canvas.drawCircle(center, r * 0.96, _rimPaint);
        case .hexagon:
          _hexPath.reset();
          EcSimBokeh.writeHexagonVertices(
            x[i],
            y[i],
            r,
            rotation[i],
            hexX,
            hexY,
          );
          _hexPath.moveTo(hexX[0], hexY[0]);
          for (var k = 1; k < 6; k++) {
            _hexPath.lineTo(hexX[k], hexY[k]);
          }
          _hexPath.close();
          canvas.drawPath(_hexPath, _fillPaint);
          canvas.drawPath(_hexPath, _rimPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_EcBokehPainter oldDelegate) =>
      oldDelegate.repaint != repaint ||
      oldDelegate.sim != sim ||
      oldDelegate.colors != colors ||
      oldDelegate.shape != shape;
}
