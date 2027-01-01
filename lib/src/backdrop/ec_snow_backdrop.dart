// ec_snow_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Gently falling parallax snowflakes backdrop widget.
///
/// Stores flake state in flat SoA [Float64List] arrays and batches drawing via
/// `canvas.drawRawPoints` depth buckets with dual concentric translucent halos
/// for foreground flakes instead of `MaskFilter.blur`, driven by a
/// [ValueNotifier] repaint hook.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.snow()
/// ```
///
/// ### Heavy blizzard preset
/// ```dart
/// const EcBackdrop.snow(
///   flakeCount: 160,
///   color: Color(0xE6F8FAFC),
///   speed: 1.15,
///   wind: 0.75,
///   maxRadius: 3.6,
/// )
/// ```
///
/// Set [speed] to `0.0` for frozen snow with no active [Ticker].
class const EcSnowBackdrop({
  super.key,

  /// Number of snowflakes. Must be positive. Defaults to `80`.
  final int flakeCount = 80,

  /// Base color of snowflakes (alpha is scaled by parallax depth).
  /// Defaults to translucent white.
  final Color color = const Color(0xD9FFFFFF),

  /// Falling speed multiplier. Must be `>= 0.0`. Set to `0.0` for frozen snow
  /// with no active [Ticker]. Defaults to `0.6`.
  final double speed = 0.6,

  /// Horizontal wind drift factor (positive blows right, negative blows left).
  /// Defaults to `0.25`.
  final double wind = 0.25,

  /// Maximum radius of foreground snowflakes in logical pixels. Must be
  /// positive. Defaults to `3.2`.
  final double maxRadius = 3.2,

  /// Deterministic random seed for flake placement, depth, and sway phases.
  /// Defaults to `13`.
  final int seed = 13,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = 1.0,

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
    : assert(flakeCount > 0, 'flakeCount must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(maxRadius > 0.0, 'maxRadius must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcSnowBackdrop> createState() => _EcSnowBackdropState();
}

class _SnowData {
  _SnowData({required this.count, required int seed})
    : x = Float64List(count),
      y = Float64List(count),
      depth = Float64List(count),
      phase = Float64List(count),
      swayScale = Float64List(count),
      swayFreq = Float64List(count),
      fallSpeed = Float64List(count),
      bucket = Uint8List(count),
      bucketCursors = Int32List(bucketCount) {
    final rng = math.Random(seed);
    final totals = Int32List(bucketCount);

    for (var i = 0; i < count; i++) {
      final d = 0.25 + rng.nextDouble() * 0.75;
      x[i] = rng.nextDouble();
      y[i] = rng.nextDouble();
      depth[i] = d;
      phase[i] = rng.nextDouble() * math.pi * 2.0;
      final swayAmp = 0.012 + rng.nextDouble() * 0.025;
      swayScale[i] = swayAmp * d;
      swayFreq[i] = 0.7 + rng.nextDouble() * 1.1;
      fallSpeed[i] = 0.08 + 0.16 * d;

      final b = (((d - 0.25) / 0.75) * bucketCount).floor().clamp(
        0,
        bucketCount - 1,
      );
      bucket[i] = b;
      totals[b]++;
    }

    bucketPoints = List<Float32List>.generate(
      bucketCount,
      (b) => Float32List(totals[b] * 2),
      growable: false,
    );
  }

  static const int bucketCount = 6;

  final int count;
  final Float64List x;
  final Float64List y;
  final Float64List depth;
  final Float64List phase;
  final Float64List swayScale;
  final Float64List swayFreq;
  final Float64List fallSpeed;
  final Uint8List bucket;
  late final List<Float32List> bucketPoints;
  final Int32List bucketCursors;
}

class _EcSnowBackdropState extends State<EcSnowBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final ValueNotifier<double> _time = ValueNotifier<double>(0.0);
  late _SnowData _data;

  void _generateFlakes() {
    _data = _SnowData(count: widget.flakeCount, seed: widget.seed);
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
    _generateFlakes();
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcSnowBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.flakeCount != widget.flakeCount ||
        oldWidget.seed != widget.seed) {
      _generateFlakes();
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
          painter: _EcSnowPainter(
            time: _time,
            data: _data,
            color: ecScaleColorOpacity(widget.color, widget.opacity),
            wind: widget.wind,
            maxRadius: widget.maxRadius,
          ),
        ),
      ),
    ),
  );
}

class _EcSnowPainter extends CustomPainter {
  _EcSnowPainter({
    required this.time,
    required this.data,
    required this.color,
    required this.wind,
    required this.maxRadius,
  }) : super(repaint: time) {
    final baseAlpha = color.a;
    _diameters = Float64List(_SnowData.bucketCount);
    _isForeground = Uint8List(_SnowData.bucketCount);
    _coreColors = List<Color>.filled(_SnowData.bucketCount, color);
    _midHaloColors = List<Color>.filled(_SnowData.bucketCount, color);
    _outerHaloColors = List<Color>.filled(_SnowData.bucketCount, color);

    for (var b = 0; b < _SnowData.bucketCount; b++) {
      final repDepth = 0.25 + ((b + 0.5) / _SnowData.bucketCount) * 0.75;
      _diameters[b] = maxRadius * (0.3 + 0.7 * repDepth) * 2.0;
      final alpha = (baseAlpha * (0.35 + 0.65 * repDepth)).clamp(0.0, 1.0);
      _coreColors[b] = color.withValues(alpha: alpha);
      if (repDepth > 0.72) {
        _isForeground[b] = 1;
        _midHaloColors[b] = color.withValues(
          alpha: (alpha * 0.38).clamp(0.0, 1.0),
        );
        _outerHaloColors[b] = color.withValues(
          alpha: (alpha * 0.20).clamp(0.0, 1.0),
        );
      }
    }
  }

  final ValueNotifier<double> time;
  final _SnowData data;
  final Color color;
  final double wind;
  final double maxRadius;

  final Paint _paint = Paint()
    ..strokeCap = .round
    ..isAntiAlias = true;
  late final Float64List _diameters;
  late final Uint8List _isForeground;
  late final List<Color> _coreColors;
  late final List<Color> _midHaloColors;
  late final List<Color> _outerHaloColors;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final t = time.value;
    final w = size.width;
    final h = size.height;
    final windFactor = wind * 0.05;
    final n = data.count;
    final x = data.x;
    final y = data.y;
    final depth = data.depth;
    final phase = data.phase;
    final swayScale = data.swayScale;
    final swayFreq = data.swayFreq;
    final fallSpeed = data.fallSpeed;
    final bucket = data.bucket;
    final bucketPoints = data.bucketPoints;
    final cursors = data.bucketCursors;

    cursors.fillRange(0, _SnowData.bucketCount, 0);

    for (var i = 0; i < n; i++) {
      final ny = (y[i] + t * fallSpeed[i]) % 1.0;
      final sway = math.sin(t * swayFreq[i] + phase[i]) * swayScale[i];
      var nx = (x[i] + t * windFactor * depth[i] + sway) % 1.0;
      if (nx < 0.0) nx += 1.0;

      final b = bucket[i];
      final idx = cursors[b];
      final buf = bucketPoints[b];
      buf[idx] = nx * w;
      buf[idx + 1] = ny * h;
      cursors[b] = idx + 2;
    }

    for (var b = 0; b < _SnowData.bucketCount; b++) {
      final buf = bucketPoints[b];
      if (buf.isEmpty) continue;
      final diameter = _diameters[b];

      // Replace MaskFilter.blur with dual concentric translucent halos.
      if (_isForeground[b] != 0) {
        _paint
          ..color = _outerHaloColors[b]
          ..strokeWidth = diameter * 1.9;
        canvas.drawRawPoints(ui.PointMode.points, buf, _paint);

        _paint
          ..color = _midHaloColors[b]
          ..strokeWidth = diameter * 1.4;
        canvas.drawRawPoints(ui.PointMode.points, buf, _paint);
      }

      _paint
        ..color = _coreColors[b]
        ..strokeWidth = diameter;
      canvas.drawRawPoints(ui.PointMode.points, buf, _paint);
    }
  }

  @override
  bool shouldRepaint(_EcSnowPainter oldDelegate) =>
      oldDelegate.time != time ||
      oldDelegate.data != data ||
      oldDelegate.color != color ||
      oldDelegate.wind != wind ||
      oldDelegate.maxRadius != maxRadius;
}
