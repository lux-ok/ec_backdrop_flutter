// ec_flow_field_backdrop.dart

import 'package:flutter/widgets.dart';

import '../core/sim/ec_sim_flow_field.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Flowing silk-ribbon particle backdrop driven by a 2D smooth-noise vector
/// field.
///
/// Uses pre-allocated [Float64List] circular trail buffers, batched [Path]
/// rendering (one draw call per color), and a [ChangeNotifier] repaint hook
/// to avoid per-frame widget rebuilds and GC churn.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.flowField()
/// ```
///
/// ### Customizing palette, density, and flow scale
/// ```dart
/// const EcBackdrop.flowField(
///   particleCount: 120,
///   trailLength: 16,
///   colors: [Color(0x8838BDF8), Color(0x88818CF8), Color(0x88C084FC)],
///   strokeWidth: 1.8,
///   speed: 1.2,
/// )
/// ```
///
/// Set [speed] to `0.0` for frozen flow trails with no active [Ticker].
class const EcFlowFieldBackdrop({
  super.key,

  /// Number of flowing ribbon particles. Must be positive. Defaults to `90`.
  final int particleCount = EcSimFlowFieldDefaults.particleCount,

  /// Number of stored trail points per particle. Must be `>= 2`.
  /// Defaults to `12`.
  final int trailLength = EcSimFlowFieldDefaults.trailLength,

  /// Color palette assigned across ribbons. Built-in rendering batches all
  /// ribbons sharing a color into a single `canvas.drawPath` call per frame.
  /// If empty, nothing is painted.
  final List<Color> colors = const [
    Color(EcSimFlowFieldDefaults.color0),
    Color(EcSimFlowFieldDefaults.color1),
    Color(EcSimFlowFieldDefaults.color2),
  ],

  /// Stroke width of each flow ribbon in logical pixels. Must be positive.
  /// Defaults to `1.6`.
  final double strokeWidth = EcSimFlowFieldDefaults.strokeWidth,

  /// Flow velocity multiplier. Set to `0.0` to pause with no active [Ticker].
  /// Defaults to `1.0`.
  final double speed = EcSimFlowFieldDefaults.speed,

  /// Spatial frequency of the 2D noise field. Smaller values yield broad,
  /// sweeping currents; larger values yield tighter swirls.
  /// Defaults to `0.0035`.
  final double noiseScale = EcSimFlowFieldDefaults.noiseScale,

  /// Deterministic random seed for initial particle placement and noise field
  /// offset. Defaults to `19`.
  final int seed = EcSimFlowFieldDefaults.seed,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = EcSimFlowFieldDefaults.opacity,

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
    : assert(particleCount > 0, 'particleCount must be positive.'),
      assert(trailLength >= 2, 'trailLength must be at least 2.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(noiseScale > 0.0, 'noiseScale must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcFlowFieldBackdrop> createState() => _EcFlowFieldBackdropState();
}

class _EcFlowFieldBackdropState extends State<EcFlowFieldBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  late final EcSimFlowField _sim;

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
    _sim.step(dt, speed: widget.speed, noiseScale: widget.noiseScale);
    _repaint.notify();
  }

  @override
  void onBackdropReset() {
    _sim.reset(
      particleCount: widget.particleCount,
      trailLength: widget.trailLength,
      colorCount: widget.colors.length,
      seed: widget.seed,
      noiseScale: widget.noiseScale,
    );
    _repaint.notify();
  }

  @override
  void initState() {
    super.initState();
    _sim = EcSimFlowField(
      particleCount: widget.particleCount,
      trailLength: widget.trailLength,
      colorCount: widget.colors.length,
      seed: widget.seed,
      noiseScale: widget.noiseScale,
    );
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcFlowFieldBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.particleCount != widget.particleCount ||
        oldWidget.trailLength != widget.trailLength ||
        oldWidget.seed != widget.seed) {
      _sim.reallocate(
        particleCount: widget.particleCount,
        trailLength: widget.trailLength,
        colorCount: widget.colors.length,
        seed: widget.seed,
        noiseScale: widget.noiseScale,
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
          painter: _EcFlowFieldPainter(
            repaint: _repaint,
            sim: _sim,
            colors: ecScaleColorsOpacity(widget.colors, widget.opacity),
            strokeWidth: widget.strokeWidth,
            noiseScale: widget.noiseScale,
          ),
        ),
      ),
    ),
  );
}

class _EcFlowFieldPainter extends CustomPainter {
  _EcFlowFieldPainter({
    required this.repaint,
    required this.sim,
    required this.colors,
    required this.strokeWidth,
    required this.noiseScale,
  }) : super(repaint: repaint);

  final EcBackdropRepaintNotifier repaint;
  final EcSimFlowField sim;
  final List<Color> colors;
  final double strokeWidth;
  final double noiseScale;

  final Path _path = Path();
  final Paint _paint = Paint()
    ..style = .stroke
    ..strokeCap = .round
    ..strokeJoin = .round
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || colors.isEmpty) return;
    sim.ensureSize(size.width, size.height, noiseScale: noiseScale);

    final pCount = sim.particleCount;
    final tLen = sim.trailLength;
    final trailX = sim.trailX;
    final trailY = sim.trailY;
    final trailHead = sim.trailHead;
    final trailCount = sim.trailCount;
    final colorIndex = sim.colorIndex;
    final cLen = colors.length;

    _paint.strokeWidth = strokeWidth;

    for (var c = 0; c < cLen; c++) {
      _path.reset();
      var hasAny = false;

      for (var i = 0; i < pCount; i++) {
        if (colorIndex[i] % cLen != c) continue;
        final count = trailCount[i];
        if (count < 2) continue;
        hasAny = true;

        final base = i * tLen;
        final oldest = (trailHead[i] - count + 1 + tLen) % tLen;
        _path.moveTo(trailX[base + oldest], trailY[base + oldest]);
        for (var k = 1; k < count; k++) {
          final idx = (oldest + k) % tLen;
          _path.lineTo(trailX[base + idx], trailY[base + idx]);
        }
      }

      if (hasAny) {
        _paint.color = colors[c];
        canvas.drawPath(_path, _paint);
      }
    }
  }

  @override
  bool shouldRepaint(_EcFlowFieldPainter oldDelegate) =>
      oldDelegate.repaint != repaint ||
      oldDelegate.sim != sim ||
      oldDelegate.colors != colors ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.noiseScale != noiseScale;
}
