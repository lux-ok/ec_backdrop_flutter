// ec_halftone_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Dynamic halftone dot-matrix backdrop whose dot radii pulse across an
/// animated 2D interference wave field.
///
/// Batches dots into precomputed wave tiers rendered via `canvas.drawRawPoints`
/// using pre-allocated TypedData buffers and reused [Paint] for smooth,
/// allocation-light rendering.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.halftone()
/// ```
///
/// ### Customizing spacing, wave scale, and dual-tone colors
/// ```dart
/// const EcBackdrop.halftone(
///   spacing: 20.0,
///   minRadius: 1.0,
///   maxRadius: 7.0,
///   color: Color(0x8838BDF8),
///   secondaryColor: Color(0x88C084FC),
///   speed: 1.4,
/// )
/// ```
///
/// Set [speed] to `0.0` for a static halftone pattern with no active [Ticker].
class const EcHalftoneBackdrop({
  super.key,

  /// Center-to-center distance between halftone dots in logical pixels.
  /// Must be `>= 6.0`. Defaults to `18.0`.
  final double spacing = 18.0,

  /// Minimum dot radius at wave troughs in logical pixels. Must be `>= 0.0`.
  /// Defaults to `1.0`.
  final double minRadius = 1.0,

  /// Maximum dot radius at wave crests in logical pixels. Must be `>= minRadius`.
  /// Defaults to `6.2`.
  final double maxRadius = 6.2,

  /// Primary dot color at wave troughs.
  final Color color = const Color(0x7038BDF8),

  /// Secondary dot color blended in at wave crests.
  final Color secondaryColor = const Color(0x99818CF8),

  /// Wave propagation speed multiplier. Set to `0.0` for static halftone with
  /// no active [Ticker]. Defaults to `1.2`.
  final double speed = 1.2,

  /// Spatial frequency of the 2D interference wave. Must be positive.
  /// Defaults to `0.022`.
  final double frequency = 0.022,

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
    : assert(spacing >= 6.0, 'spacing must be at least 6.0.'),
      assert(minRadius >= 0.0, 'minRadius must be non-negative.'),
      assert(maxRadius >= minRadius, 'maxRadius must be >= minRadius.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(frequency > 0.0, 'frequency must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcHalftoneBackdrop> createState() => _EcHalftoneBackdropState();
}

class _EcHalftoneBackdropState extends State<EcHalftoneBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final ValueNotifier<double> _time = ValueNotifier<double>(0.0);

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
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcHalftoneBackdrop oldWidget) {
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
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => buildBackdropLayer(
    () => RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(
          painter: _EcHalftonePainter(
            time: _time,
            spacing: widget.spacing,
            minRadius: widget.minRadius,
            maxRadius: widget.maxRadius,
            color: ecScaleColorOpacity(widget.color, widget.opacity),
            secondaryColor: ecScaleColorOpacity(
              widget.secondaryColor,
              widget.opacity,
            ),
            frequency: widget.frequency,
          ),
        ),
      ),
    ),
  );
}

class _EcHalftonePainter extends CustomPainter {
  _EcHalftonePainter({
    required this.time,
    required this.spacing,
    required this.minRadius,
    required this.maxRadius,
    required this.color,
    required this.secondaryColor,
    required this.frequency,
  }) : super(repaint: time) {
    final rRange = maxRadius - minRadius;
    final r0 = color.r;
    final g0 = color.g;
    final b0 = color.b;
    final a0 = color.a;
    final dr = secondaryColor.r - r0;
    final dg = secondaryColor.g - g0;
    final db = secondaryColor.b - b0;
    final da = secondaryColor.a - a0;

    _bucketDiameters = Float64List(_bucketCount);
    _bucketColors = List<Color>.generate(_bucketCount, (b) {
      final repWave = (b + 0.5) / _bucketCount;
      _bucketDiameters[b] = math.max(0.3, (minRadius + rRange * repWave) * 2.0);
      return Color.from(
        alpha: (a0 + da * repWave).clamp(0.0, 1.0),
        red: (r0 + dr * repWave).clamp(0.0, 1.0),
        green: (g0 + dg * repWave).clamp(0.0, 1.0),
        blue: (b0 + db * repWave).clamp(0.0, 1.0),
      );
    }, growable: false);
  }

  static const int _bucketCount = 16;

  final ValueNotifier<double> time;
  final double spacing;
  final double minRadius;
  final double maxRadius;
  final Color color;
  final Color secondaryColor;
  final double frequency;

  final Paint _paint = Paint()
    ..strokeCap = .round
    ..isAntiAlias = true;
  late final Float64List _bucketDiameters;
  late final List<Color> _bucketColors;

  Size _cachedSize = Size.zero;
  int _total = 0;
  Float32List _dotX = Float32List(0);
  Float32List _dotY = Float32List(0);
  Uint8List _dotBucket = Uint8List(0);
  Float32List _packedPoints = Float32List(0);
  final Int32List _bucketCounts = Int32List(_bucketCount);
  final Int32List _bucketOffsets = Int32List(_bucketCount);
  final Int32List _bucketCursors = Int32List(_bucketCount);

  void _ensureGrid(Size size) {
    if (_cachedSize == size) return;
    _cachedSize = size;
    final cols = (size.width / spacing).ceil();
    final rows = (size.height / spacing).ceil();
    final total = cols * rows;
    _total = total;

    if (_dotX.length != total) {
      _dotX = Float32List(total);
      _dotY = Float32List(total);
      _dotBucket = Uint8List(total);
      _packedPoints = Float32List(total * 2);
    }

    final offsetX = (size.width - (cols - 1) * spacing) * 0.5;
    final offsetY = (size.height - (rows - 1) * spacing) * 0.5;
    var idx = 0;
    for (var row = 0; row < rows; row++) {
      final y = offsetY + row * spacing;
      for (var col = 0; col < cols; col++) {
        _dotX[idx] = offsetX + col * spacing;
        _dotY[idx] = y;
        idx++;
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    _ensureGrid(size);

    final t = time.value;
    final rRange = maxRadius - minRadius;
    final t1 = t * 2.1;
    final t2 = t * 1.6;
    final total = _total;

    _bucketCounts.fillRange(0, _bucketCount, 0);

    // Pass 1: assign each visible dot to a wave tier and count bucket sizes.
    for (var i = 0; i < total; i++) {
      final wx = _dotX[i] * frequency;
      final wy = _dotY[i] * frequency;
      final w1 = math.sin(wx * 0.9 + wy * 0.7 - t1);
      final w2 = math.cos(wx * 0.6 - wy * 1.05 + t2);
      final wave = 0.5 + 0.25 * (w1 + w2);
      final r = minRadius + rRange * wave;
      if (r <= 0.15) {
        _dotBucket[i] = 255;
        continue;
      }
      final b = (wave * _bucketCount).floor().clamp(0, _bucketCount - 1);
      _dotBucket[i] = b;
      _bucketCounts[b]++;
    }

    // Prefix sum in float-element units (2 floats per point).
    var running = 0;
    for (var b = 0; b < _bucketCount; b++) {
      _bucketOffsets[b] = running;
      _bucketCursors[b] = running;
      running += _bucketCounts[b] * 2;
    }

    // Pass 2: scatter coordinates into contiguous per-bucket slices.
    for (var i = 0; i < total; i++) {
      final b = _dotBucket[i];
      if (b == 255) continue;
      final dst = _bucketCursors[b];
      _packedPoints[dst] = _dotX[i];
      _packedPoints[dst + 1] = _dotY[i];
      _bucketCursors[b] = dst + 2;
    }

    // Pass 3: emit at most _bucketCount drawRawPoints calls via zero-copy views.
    for (var b = 0; b < _bucketCount; b++) {
      final count = _bucketCounts[b];
      if (count == 0) continue;
      final start = _bucketOffsets[b];
      _paint
        ..color = _bucketColors[b]
        ..strokeWidth = _bucketDiameters[b];
      canvas.drawRawPoints(
        ui.PointMode.points,
        Float32List.sublistView(_packedPoints, start, start + count * 2),
        _paint,
      );
    }
  }

  @override
  bool shouldRepaint(_EcHalftonePainter oldDelegate) =>
      oldDelegate.time != time ||
      oldDelegate.spacing != spacing ||
      oldDelegate.minRadius != minRadius ||
      oldDelegate.maxRadius != maxRadius ||
      oldDelegate.color != color ||
      oldDelegate.secondaryColor != secondaryColor ||
      oldDelegate.frequency != frequency;
}
