// ec_matrix_rain_backdrop.dart

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../core/sim/ec_sim_matrix_rain.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Cyberpunk glowing digital rain-streaks backdrop widget.
///
/// Stores column state in flat SoA [Float64List] buffers, renders all gradient
/// trails in a single `canvas.drawVertices` call using pre-allocated vertex
/// buffers, and batches glowing droplet heads via `canvas.drawRawPoints`
/// brightness buckets driven by a [ValueNotifier] repaint hook.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.matrixRain()
/// ```
///
/// ### Neon cyan terminal preset
/// ```dart
/// const EcBackdrop.matrixRain(
///   color: Color(0xFF22D3EE),
///   opacity: 0.7,
///   columnCount: 40,
///   speed: 1.25,
///   strokeWidth: 2.2,
/// )
/// ```
///
/// Set [speed] to `0.0` for frozen neon streaks with no active [Ticker].
class const EcMatrixRainBackdrop({
  super.key,

  /// Primary neon streak color. Defaults to emerald green.
  final Color color = const Color(EcSimMatrixRainDefaults.color),

  /// Global opacity multiplier applied to streaks and droplet heads. Must be
  /// in `[0.0, 1.0]`. Defaults to `0.65`.
  @override final double opacity = EcSimMatrixRainDefaults.opacity,

  /// Number of falling digital rain columns. Must be positive.
  /// Defaults to `28`.
  final int columnCount = EcSimMatrixRainDefaults.columnCount,

  /// Fall speed multiplier. Must be `>= 0.0`. Set to `0.0` for frozen streaks
  /// with no active [Ticker]. Defaults to `1.0`.
  final double speed = EcSimMatrixRainDefaults.speed,

  /// Trail width in logical pixels (droplet heads scale proportionally).
  /// Must be positive. Defaults to `2.0`.
  final double strokeWidth = EcSimMatrixRainDefaults.strokeWidth,

  /// Deterministic random seed for column placement, lengths, velocities, and
  /// brightness. Defaults to `7`.
  final int seed = EcSimMatrixRainDefaults.seed,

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
    : assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      ),
      assert(columnCount > 0, 'columnCount must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.');

  @override
  State<EcMatrixRainBackdrop> createState() => _EcMatrixRainBackdropState();
}

class _EcMatrixRainBackdropState extends State<EcMatrixRainBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  late EcSimMatrixRain _sim;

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
    _sim = EcSimMatrixRain(count: widget.columnCount, seed: widget.seed);
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcMatrixRainBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.columnCount != widget.columnCount ||
        oldWidget.seed != widget.seed) {
      _sim.reallocate(count: widget.columnCount, seed: widget.seed);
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
          painter: _EcMatrixRainPainter(
            repaint: _repaint,
            sim: _sim,
            color: widget.color,
            opacity: widget.opacity,
            strokeWidth: widget.strokeWidth,
            columnCount: widget.columnCount,
            seed: widget.seed,
          ),
        ),
      ),
    ),
  );
}

class _EcMatrixRainPainter extends CustomPainter {
  _EcMatrixRainPainter({
    required this.repaint,
    required this.sim,
    required this.color,
    required this.opacity,
    required this.strokeWidth,
    required this.columnCount,
    required this.seed,
  }) : super(repaint: repaint) {
    final baseAlpha = (color.a * opacity).clamp(0.0, 1.0);
    final n = sim.count;
    final brightness = sim.brightness;

    _trailColors = Int32List(n * 12);
    final r = (color.r * 255.0).round().clamp(0, 255);
    final g = (color.g * 255.0).round().clamp(0, 255);
    final b = (color.b * 255.0).round().clamp(0, 255);
    final rgb = (r << 16) | (g << 8) | b;

    var cIdx = 0;
    for (var i = 0; i < n; i++) {
      final alpha = (baseAlpha * brightness[i]).clamp(0.0, 1.0);
      final c0 = rgb;
      final cMid = (((alpha * 0.45 * 255.0).round().clamp(0, 255)) << 24) | rgb;
      final cHead = (((alpha * 255.0).round().clamp(0, 255)) << 24) | rgb;

      // Four triangles per column matching stops [0.0, 0.72, 1.0].
      _trailColors[cIdx++] = c0;
      _trailColors[cIdx++] = c0;
      _trailColors[cIdx++] = cMid;

      _trailColors[cIdx++] = c0;
      _trailColors[cIdx++] = cMid;
      _trailColors[cIdx++] = cMid;

      _trailColors[cIdx++] = cMid;
      _trailColors[cIdx++] = cMid;
      _trailColors[cIdx++] = cHead;

      _trailColors[cIdx++] = cMid;
      _trailColors[cIdx++] = cHead;
      _trailColors[cIdx++] = cHead;
    }

    final headBase = Color.lerp(color, const Color(0xFFFFFFFF), 0.55)!;
    _headBucketColors = List<Color>.generate(EcSimMatrixRain.headBucketCount, (
      bucket,
    ) {
      final repBright =
          0.45 + ((bucket + 0.5) / EcSimMatrixRain.headBucketCount) * 0.55;
      return headBase.withValues(
        alpha: (baseAlpha * repBright).clamp(0.0, 1.0),
      );
    }, growable: false);

    _headPaint.strokeWidth = strokeWidth * 1.7;
  }

  final EcBackdropRepaintNotifier repaint;
  final EcSimMatrixRain sim;
  final Color color;
  final double opacity;
  final double strokeWidth;
  final int columnCount;
  final int seed;

  final Paint _trailPaint = Paint()..isAntiAlias = true;
  final Paint _headPaint = Paint()
    ..strokeCap = .round
    ..isAntiAlias = true;
  late final Int32List _trailColors;
  late final List<Color> _headBucketColors;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || opacity == 0.0) return;

    sim.computeFrame(
      width: size.width,
      height: size.height,
      strokeWidth: strokeWidth,
    );

    // Use BlendMode.dst so vertex colors are rendered directly without tinting.
    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      sim.trailPositions,
      colors: _trailColors,
    );
    canvas.drawVertices(vertices, ui.BlendMode.dst, _trailPaint);

    final headBucketPoints = sim.headBucketPoints;
    for (var b = 0; b < EcSimMatrixRain.headBucketCount; b++) {
      final buf = headBucketPoints[b];
      if (buf.isEmpty) continue;
      _headPaint.color = _headBucketColors[b];
      canvas.drawRawPoints(ui.PointMode.points, buf, _headPaint);
    }
  }

  @override
  bool shouldRepaint(_EcMatrixRainPainter oldDelegate) =>
      oldDelegate.repaint != repaint ||
      oldDelegate.sim != sim ||
      oldDelegate.color != color ||
      oldDelegate.opacity != opacity ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.columnCount != columnCount ||
      oldDelegate.seed != seed;
}
