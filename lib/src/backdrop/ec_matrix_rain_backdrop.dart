// ec_matrix_rain_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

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
  final Color color = const Color(0xFF34D399),

  /// Global opacity multiplier applied to streaks and droplet heads. Must be
  /// in `[0.0, 1.0]`. Defaults to `0.65`.
  @override final double opacity = 0.65,

  /// Number of falling digital rain columns. Must be positive.
  /// Defaults to `28`.
  final int columnCount = 28,

  /// Fall speed multiplier. Must be `>= 0.0`. Set to `0.0` for frozen streaks
  /// with no active [Ticker]. Defaults to `1.0`.
  final double speed = 1.0,

  /// Trail width in logical pixels (droplet heads scale proportionally).
  /// Must be positive. Defaults to `2.0`.
  final double strokeWidth = 2.0,

  /// Deterministic random seed for column placement, lengths, velocities, and
  /// brightness. Defaults to `7`.
  final int seed = 7,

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

class _MatrixRainData {
  _MatrixRainData({required this.count, required int seed})
    : xRatio = Float64List(count),
      phase = Float64List(count),
      velocity = Float64List(count),
      lengthRatio = Float64List(count),
      brightness = Float64List(count),
      headBucket = Uint8List(count),
      trailPositions = Float32List(count * 24),
      headBucketCursors = Int32List(headBucketCount) {
    final rng = math.Random(seed);
    final totals = Int32List(headBucketCount);

    for (var i = 0; i < count; i++) {
      final baseX = (i + 0.5) / count;
      final jitter = (rng.nextDouble() - 0.5) * (0.45 / count);
      final bright = 0.45 + rng.nextDouble() * 0.55;
      xRatio[i] = (baseX + jitter).clamp(0.01, 0.99);
      phase[i] = rng.nextDouble();
      velocity[i] = 0.22 + rng.nextDouble() * 0.42;
      lengthRatio[i] = 0.14 + rng.nextDouble() * 0.26;
      brightness[i] = bright;

      final b = (((bright - 0.45) / 0.55) * headBucketCount).floor().clamp(
        0,
        headBucketCount - 1,
      );
      headBucket[i] = b;
      totals[b]++;
    }

    headBucketPoints = List<Float32List>.generate(
      headBucketCount,
      (b) => Float32List(totals[b] * 2),
      growable: false,
    );
  }

  static const int headBucketCount = 4;

  final int count;
  final Float64List xRatio;
  final Float64List phase;
  final Float64List velocity;
  final Float64List lengthRatio;
  final Float64List brightness;
  final Uint8List headBucket;
  final Float32List trailPositions;
  late final List<Float32List> headBucketPoints;
  final Int32List headBucketCursors;
}

class _EcMatrixRainBackdropState extends State<EcMatrixRainBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final ValueNotifier<double> _time = ValueNotifier<double>(0.0);
  late _MatrixRainData _data;

  void _generateDrops() {
    _data = _MatrixRainData(count: widget.columnCount, seed: widget.seed);
  }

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
    _time.value += dt * widget.speed;
  }

  @override
  void onBackdropReset() {
    _time.value = 0.0;
  }

  @override
  void initState() {
    super.initState();
    _generateDrops();
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcMatrixRainBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.columnCount != widget.columnCount ||
        oldWidget.seed != widget.seed) {
      _generateDrops();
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
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => buildBackdropLayer(
    () => RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(
          painter: _EcMatrixRainPainter(
            time: _time,
            data: _data,
            color: widget.color,
            opacity: widget.opacity,
            strokeWidth: widget.strokeWidth,
          ),
        ),
      ),
    ),
  );
}

class _EcMatrixRainPainter extends CustomPainter {
  _EcMatrixRainPainter({
    required this.time,
    required this.data,
    required this.color,
    required this.opacity,
    required this.strokeWidth,
  }) : super(repaint: time) {
    final baseAlpha = (color.a * opacity).clamp(0.0, 1.0);
    final n = data.count;
    final brightness = data.brightness;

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
    _headBucketColors = List<Color>.generate(_MatrixRainData.headBucketCount, (
      bucket,
    ) {
      final repBright =
          0.45 + ((bucket + 0.5) / _MatrixRainData.headBucketCount) * 0.55;
      return headBase.withValues(
        alpha: (baseAlpha * repBright).clamp(0.0, 1.0),
      );
    }, growable: false);

    _headPaint.strokeWidth = strokeWidth * 1.7;
  }

  final ValueNotifier<double> time;
  final _MatrixRainData data;
  final Color color;
  final double opacity;
  final double strokeWidth;

  final Paint _trailPaint = Paint()..isAntiAlias = true;
  final Paint _headPaint = Paint()
    ..strokeCap = .round
    ..isAntiAlias = true;
  late final Int32List _trailColors;
  late final List<Color> _headBucketColors;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || opacity == 0.0) return;

    final t = time.value;
    final w = size.width;
    final h = size.height;
    final hw = strokeWidth * 0.5;
    final n = data.count;
    final xRatio = data.xRatio;
    final phase = data.phase;
    final velocity = data.velocity;
    final lengthRatio = data.lengthRatio;
    final headBucket = data.headBucket;
    final pos = data.trailPositions;
    final headBucketPoints = data.headBucketPoints;
    final cursors = data.headBucketCursors;

    cursors.fillRange(0, _MatrixRainData.headBucketCount, 0);

    var p = 0;
    for (var i = 0; i < n; i++) {
      final length = h * lengthRatio[i];
      final totalTravel = h + length;
      final headY = ((phase[i] + t * velocity[i]) % 1.0) * totalTravel;
      final tailY = headY - length;
      final midY = tailY + length * 0.72;
      final x = xRatio[i] * w;
      final xL = x - hw;
      final xR = x + hw;

      // Tri 1: (xL, tailY), (xR, tailY), (xR, midY)
      pos[p++] = xL;
      pos[p++] = tailY;
      pos[p++] = xR;
      pos[p++] = tailY;
      pos[p++] = xR;
      pos[p++] = midY;

      // Tri 2: (xL, tailY), (xR, midY), (xL, midY)
      pos[p++] = xL;
      pos[p++] = tailY;
      pos[p++] = xR;
      pos[p++] = midY;
      pos[p++] = xL;
      pos[p++] = midY;

      // Tri 3: (xL, midY), (xR, midY), (xR, headY)
      pos[p++] = xL;
      pos[p++] = midY;
      pos[p++] = xR;
      pos[p++] = midY;
      pos[p++] = xR;
      pos[p++] = headY;

      // Tri 4: (xL, midY), (xR, headY), (xL, headY)
      pos[p++] = xL;
      pos[p++] = midY;
      pos[p++] = xR;
      pos[p++] = headY;
      pos[p++] = xL;
      pos[p++] = headY;

      final b = headBucket[i];
      final idx = cursors[b];
      final buf = headBucketPoints[b];
      buf[idx] = x;
      buf[idx + 1] = headY;
      cursors[b] = idx + 2;
    }

    // Use BlendMode.dst so vertex colors are rendered directly without tinting.
    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      pos,
      colors: _trailColors,
    );
    canvas.drawVertices(vertices, ui.BlendMode.dst, _trailPaint);

    for (var b = 0; b < _MatrixRainData.headBucketCount; b++) {
      final buf = headBucketPoints[b];
      if (buf.isEmpty) continue;
      _headPaint.color = _headBucketColors[b];
      canvas.drawRawPoints(ui.PointMode.points, buf, _headPaint);
    }
  }

  @override
  bool shouldRepaint(_EcMatrixRainPainter oldDelegate) =>
      oldDelegate.time != time ||
      oldDelegate.data != data ||
      oldDelegate.color != color ||
      oldDelegate.opacity != opacity ||
      oldDelegate.strokeWidth != strokeWidth;
}
