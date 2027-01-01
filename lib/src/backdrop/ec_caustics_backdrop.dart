// ec_caustics_backdrop.dart

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../core/ec_sim_argb.dart';
import '../core/sim/ec_sim_caustics.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Shimmering underwater Voronoi caustics light-web backdrop rendered in a
/// single GPU `canvas.drawVertices` call.
///
/// Computes the Voronoi ridge distance (`d2 - d1`) from orbiting seed points
/// across a pre-allocated triangular mesh, lighting cell boundaries like
/// refracted sunlight on a pool floor without requiring GLSL shader assets.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.caustics()
/// ```
///
/// ### Customizing water tint, density, and shimmer speed
/// ```dart
/// const EcBackdrop.caustics(
///   cellCount: 22,
///   color: Color(0xB306B6D4),
///   highlightColor: Color(0xE6ECFEFF),
///   speed: 0.85,
///   intensity: 1.15,
/// )
/// ```
///
/// Set [speed] to `0.0` for frozen caustics with no active [Ticker].
class const EcCausticsBackdrop({
  super.key,

  /// Number of orbiting Voronoi caustic cells. Must be `>= 3`.
  /// Defaults to `18`.
  final int cellCount = EcSimCausticsDefaults.cellCount,

  /// Mid-tone caustic filament tint color. Defaults to translucent cyan.
  final Color color = const Color(EcSimCausticsDefaults.color),

  /// Peak highlight color along the brightest caustic ridges.
  final Color highlightColor = const Color(
    EcSimCausticsDefaults.highlightColor,
  ),

  /// Mesh sampling spacing in logical pixels. Smaller values produce sharper
  /// caustic filaments at slightly higher CPU cost. Must be `>= 8.0`.
  /// Defaults to `22.0`.
  final double resolution = EcSimCausticsDefaults.resolution,

  /// Caustic shimmer speed multiplier. Set to `0.0` for static caustics with
  /// no active [Ticker]. Defaults to `0.7`.
  final double speed = EcSimCausticsDefaults.speed,

  /// Brightness / contrast multiplier for caustic ridges. Must be positive.
  /// Defaults to `1.0`.
  final double intensity = EcSimCausticsDefaults.intensity,

  /// Deterministic random seed for cell anchor positions and orbit phases.
  /// Defaults to `83`.
  final int seed = EcSimCausticsDefaults.seed,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = EcSimCausticsDefaults.opacity,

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
    : assert(cellCount >= 3, 'cellCount must be at least 3.'),
      assert(resolution >= 8.0, 'resolution must be at least 8.0.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(intensity > 0.0, 'intensity must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcCausticsBackdrop> createState() => _EcCausticsBackdropState();
}

class _EcCausticsBackdropState extends State<EcCausticsBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  late final EcSimCaustics _sim;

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
    _sim.reset(cellCount: widget.cellCount, seed: widget.seed);
    _repaint.notify();
  }

  @override
  void initState() {
    super.initState();
    _sim = EcSimCaustics(cellCount: widget.cellCount, seed: widget.seed);
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcCausticsBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cellCount != widget.cellCount ||
        oldWidget.seed != widget.seed) {
      _sim.reallocate(cellCount: widget.cellCount, seed: widget.seed);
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
          painter: _EcCausticsPainter(
            repaint: _repaint,
            sim: _sim,
            color: ecScaleColorOpacity(widget.color, widget.opacity),
            highlightColor: ecScaleColorOpacity(
              widget.highlightColor,
              widget.opacity,
            ),
            resolution: widget.resolution,
            intensity: widget.intensity,
          ),
        ),
      ),
    ),
  );
}

class _EcCausticsPainter extends CustomPainter {
  _EcCausticsPainter({
    required this.repaint,
    required this.sim,
    required this.color,
    required this.highlightColor,
    required this.resolution,
    required this.intensity,
  }) : super(repaint: repaint);

  final EcBackdropRepaintNotifier repaint;
  final EcSimCaustics sim;
  final Color color;
  final Color highlightColor;
  final double resolution;
  final double intensity;

  final Paint _paint = Paint()..isAntiAlias = false;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    sim.computeFrame(
      width: size.width,
      height: size.height,
      resolution: resolution,
      color: EcSimArgb(color.toARGB32()),
      highlightColor: EcSimArgb(highlightColor.toARGB32()),
      intensity: intensity,
    );
    if (sim.cols == 0 || sim.rows == 0) return;

    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      sim.positions,
      colors: sim.colors,
      indices: sim.indices,
    );
    canvas.drawVertices(vertices, ui.BlendMode.dst, _paint);
  }

  @override
  bool shouldRepaint(_EcCausticsPainter oldDelegate) =>
      oldDelegate.repaint != repaint ||
      oldDelegate.sim != sim ||
      oldDelegate.color != color ||
      oldDelegate.highlightColor != highlightColor ||
      oldDelegate.resolution != resolution ||
      oldDelegate.intensity != intensity;
}
