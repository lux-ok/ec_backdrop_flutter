// ec_low_poly_backdrop.dart

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../core/ec_sim_argb.dart';
import '../core/sim/ec_sim_low_poly.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Animated low-poly faceted triangular mesh backdrop rendered in a single GPU
/// `canvas.drawVertices` call.
///
/// Uses a jittered grid triangulation whose vertices oscillate smoothly in
/// pre-allocated [Float32List] buffers, shading each triangular facet by its
/// dynamic orientation and position along [colors].
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.lowPoly()
/// ```
///
/// ### Customizing palette, facet size, and lighting
/// ```dart
/// const EcBackdrop.lowPoly(
///   colors: [Color(0xFF1E1B4B), Color(0xFF3730A3), Color(0xFF0EA5E9)],
///   cellSize: 64.0,
///   jitter: 0.45,
///   speed: 0.7,
///   lightIntensity: 0.22,
/// )
/// ```
///
/// Set [speed] to `0.0` for a static faceted mesh with no active [Ticker].
class const EcLowPolyBackdrop({
  super.key,

  /// Gradient color stops interpolated diagonally across the triangular mesh.
  /// If empty, nothing is painted.
  final List<Color> colors = const [
    Color(EcSimLowPolyDefaults.color0),
    Color(EcSimLowPolyDefaults.color1),
    Color(EcSimLowPolyDefaults.color2),
  ],

  /// Approximate width/height of each grid cell in logical pixels (each cell
  /// is split into two triangular facets). Must be positive. Defaults to `72.0`.
  final double cellSize = EcSimLowPolyDefaults.cellSize,

  /// Vertex jitter factor relative to [cellSize] in `[0.0, 0.48]`.
  /// Higher values create more irregular crystal facets. Defaults to `0.4`.
  final double jitter = EcSimLowPolyDefaults.jitter,

  /// Vertex oscillation speed multiplier. Set to `0.0` for static facets with
  /// no active [Ticker]. Defaults to `0.6`.
  final double speed = EcSimLowPolyDefaults.speed,

  /// Directional facet lighting contrast in `[0.0, 0.5]`. Defaults to `0.18`.
  final double lightIntensity = EcSimLowPolyDefaults.lightIntensity,

  /// Deterministic random seed for vertex jitter and animation phases.
  /// Defaults to `53`.
  final int seed = EcSimLowPolyDefaults.seed,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = EcSimLowPolyDefaults.opacity,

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
    : assert(cellSize > 0.0, 'cellSize must be positive.'),
      assert(
        jitter >= 0.0 && jitter <= 0.48,
        'jitter must be between 0.0 and 0.48.',
      ),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        lightIntensity >= 0.0 && lightIntensity <= 0.5,
        'lightIntensity must be between 0.0 and 0.5.',
      ),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcLowPolyBackdrop> createState() => _EcLowPolyBackdropState();
}

class _EcLowPolyBackdropState extends State<EcLowPolyBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  late final EcSimLowPoly _mesh;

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
    _mesh.step(dt, speed: widget.speed);
    _repaint.notify();
  }

  @override
  void onBackdropReset() {
    _mesh.reset(seed: widget.seed);
    _repaint.notify();
  }

  @override
  void initState() {
    super.initState();
    _mesh = EcSimLowPoly(seed: widget.seed);
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcLowPolyBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seed != widget.seed ||
        oldWidget.cellSize != widget.cellSize ||
        oldWidget.jitter != widget.jitter) {
      _mesh.reallocate(seed: widget.seed);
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
          painter: _EcLowPolyPainter(
            repaint: _repaint,
            mesh: _mesh,
            colors: ecScaleColorsOpacity(widget.colors, widget.opacity),
            cellSize: widget.cellSize,
            jitter: widget.jitter,
            lightIntensity: widget.lightIntensity,
          ),
        ),
      ),
    ),
  );
}

class _EcLowPolyPainter extends CustomPainter {
  _EcLowPolyPainter({
    required this.repaint,
    required this.mesh,
    required this.colors,
    required this.cellSize,
    required this.jitter,
    required this.lightIntensity,
  }) : super(repaint: repaint) {
    _argbColors = colors
        .map((c) => EcSimArgb(c.toARGB32()))
        .toList(growable: false);
  }

  final EcBackdropRepaintNotifier repaint;
  final EcSimLowPoly mesh;
  final List<Color> colors;
  final double cellSize;
  final double jitter;
  final double lightIntensity;

  late final List<EcSimArgb> _argbColors;
  final Paint _paint = Paint()..isAntiAlias = false;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || _argbColors.isEmpty) return;
    mesh.computeFrame(
      width: size.width,
      height: size.height,
      cellSize: cellSize,
      jitter: jitter,
      colors: _argbColors,
      lightIntensity: lightIntensity,
    );
    if (mesh.cols == 0 || mesh.rows == 0) return;

    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      mesh.triPositions,
      colors: mesh.triColors,
    );
    canvas.drawVertices(vertices, ui.BlendMode.dst, _paint);
  }

  @override
  bool shouldRepaint(_EcLowPolyPainter oldDelegate) =>
      oldDelegate.repaint != repaint ||
      oldDelegate.mesh != mesh ||
      oldDelegate.colors != colors ||
      oldDelegate.cellSize != cellSize ||
      oldDelegate.jitter != jitter ||
      oldDelegate.lightIntensity != lightIntensity;
}
