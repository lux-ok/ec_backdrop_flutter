// ec_plexus_backdrop.dart

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../core/sim/ec_sim_plexus.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Drifting constellation / plexus network backdrop with proximity-faded edges.
///
/// Uses flat [Float64List] node buffers, a zero-allocation spatial hash grid
/// ([Int32List]) for neighbor edge discovery, 4 distance-alpha batched [Path]
/// buckets, and `canvas.drawRawPoints` for nodes so frames stay fast and
/// GC-free.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.plexus()
/// ```
///
/// ### Customizing colors, link distance, and density
/// ```dart
/// const EcBackdrop.plexus(
///   nodeCount: 70,
///   maxDistance: 120.0,
///   nodeColor: Color(0xE638BDF8),
///   lineColor: Color(0x99818CF8),
///   nodeRadius: 2.5,
///   strokeWidth: 1.1,
/// )
/// ```
///
/// Set [speed] to `0.0` for a static constellation with no active [Ticker].
class const EcPlexusBackdrop({
  super.key,

  /// Number of network nodes. Must be positive. Defaults to `55`.
  final int nodeCount = EcSimPlexusDefaults.nodeCount,

  /// Maximum distance in logical pixels between two nodes to draw a connecting
  /// edge. Must be positive. Defaults to `110.0`.
  final double maxDistance = EcSimPlexusDefaults.maxDistance,

  /// Color of the circular node dots. Defaults to translucent sky blue.
  final Color nodeColor = const Color(EcSimPlexusDefaults.nodeColor),

  /// Base color of connecting edges (alpha fades smoothly with distance).
  final Color lineColor = const Color(EcSimPlexusDefaults.lineColor),

  /// Radius of each node dot in logical pixels. Must be positive.
  /// Defaults to `2.2`.
  final double nodeRadius = EcSimPlexusDefaults.nodeRadius,

  /// Stroke width of connecting edges in logical pixels. Must be positive.
  /// Defaults to `1.0`.
  final double strokeWidth = EcSimPlexusDefaults.strokeWidth,

  /// Node drift speed multiplier. Set to `0.0` for a static network with no
  /// active [Ticker]. Defaults to `1.0`.
  final double speed = EcSimPlexusDefaults.speed,

  /// Deterministic random seed for initial node positions and velocities.
  /// Defaults to `41`.
  final int seed = EcSimPlexusDefaults.seed,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = EcSimPlexusDefaults.opacity,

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
    : assert(nodeCount > 0, 'nodeCount must be positive.'),
      assert(maxDistance > 0.0, 'maxDistance must be positive.'),
      assert(nodeRadius > 0.0, 'nodeRadius must be positive.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcPlexusBackdrop> createState() => _EcPlexusBackdropState();
}

class _EcPlexusBackdropState extends State<EcPlexusBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  late final EcSimPlexus _sim;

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
    _sim.reset(count: widget.nodeCount, seed: widget.seed);
    _repaint.notify();
  }

  @override
  void initState() {
    super.initState();
    _sim = EcSimPlexus(count: widget.nodeCount, seed: widget.seed);
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcPlexusBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.nodeCount != widget.nodeCount ||
        oldWidget.seed != widget.seed) {
      _sim.reallocate(count: widget.nodeCount, seed: widget.seed);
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
          painter: _EcPlexusPainter(
            repaint: _repaint,
            sim: _sim,
            maxDistance: widget.maxDistance,
            nodeColor: ecScaleColorOpacity(widget.nodeColor, widget.opacity),
            lineColor: ecScaleColorOpacity(widget.lineColor, widget.opacity),
            nodeRadius: widget.nodeRadius,
            strokeWidth: widget.strokeWidth,
          ),
        ),
      ),
    ),
  );
}

class _EcPlexusPainter extends CustomPainter {
  _EcPlexusPainter({
    required this.repaint,
    required this.sim,
    required this.maxDistance,
    required this.nodeColor,
    required this.lineColor,
    required this.nodeRadius,
    required this.strokeWidth,
  }) : super(repaint: repaint) {
    final baseLineAlpha = lineColor.a;
    _bucketColors = List<Color>.generate(EcSimPlexus.bucketCount, (b) {
      final alphaFactor = EcSimPlexus.bucketAlphaFactor(b);
      return lineColor.withValues(
        alpha: (baseLineAlpha * alphaFactor).clamp(0.0, 1.0),
      );
    }, growable: false);
  }

  final EcBackdropRepaintNotifier repaint;
  final EcSimPlexus sim;
  final double maxDistance;
  final Color nodeColor;
  final Color lineColor;
  final double nodeRadius;
  final double strokeWidth;

  final List<Path> _buckets = List.generate(
    EcSimPlexus.bucketCount,
    (_) => Path(),
  );
  late final List<Color> _bucketColors;
  final Paint _linePaint = Paint()
    ..style = .stroke
    ..strokeCap = .round
    ..isAntiAlias = true;
  final Paint _nodePaint = Paint()
    ..strokeCap = .round
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    sim.computeFrame(
      width: size.width,
      height: size.height,
      maxDistance: maxDistance,
    );

    _linePaint.strokeWidth = strokeWidth;
    final edgeBuffers = sim.bucketEdges;

    for (var b = 0; b < EcSimPlexus.bucketCount; b++) {
      final edgeBuf = edgeBuffers[b];
      final floatCount = edgeBuf.floatCount;
      if (floatCount == 0) continue;
      final path = _buckets[b]..reset();
      final buf = edgeBuf.data;
      for (var i = 0; i < floatCount; i += 4) {
        path
          ..moveTo(buf[i], buf[i + 1])
          ..lineTo(buf[i + 2], buf[i + 3]);
      }
      _linePaint.color = _bucketColors[b];
      canvas.drawPath(path, _linePaint);
    }

    _nodePaint
      ..color = nodeColor
      ..strokeWidth = nodeRadius * 2.0;
    canvas.drawRawPoints(ui.PointMode.points, sim.pointBuffer, _nodePaint);
  }

  @override
  bool shouldRepaint(_EcPlexusPainter oldDelegate) =>
      oldDelegate.repaint != repaint ||
      oldDelegate.sim != sim ||
      oldDelegate.maxDistance != maxDistance ||
      oldDelegate.nodeColor != nodeColor ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.nodeRadius != nodeRadius ||
      oldDelegate.strokeWidth != strokeWidth;
}
