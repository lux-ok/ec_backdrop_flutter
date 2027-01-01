// ec_topographic_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Animated topographic map contour-lines backdrop powered by a 2D smooth-noise
/// height field and zero-GC multi-level Marching Squares.
///
/// Renders minor elevation contours in [color] and every third index contour in
/// [indexColor] with slightly heavier stroke weight, batched into two reused
/// [Path] objects per frame.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.topographic()
/// ```
///
/// ### Customizing contour density and palette
/// ```dart
/// const EcBackdrop.topographic(
///   color: Color(0x5594A3B8),
///   indexColor: Color(0x9938BDF8),
///   levelCount: 8,
///   noiseScale: 0.004,
///   speed: 0.4,
/// )
/// ```
///
/// Set [speed] to `0.0` for static contour lines with no active [Ticker].
class const EcTopographicBackdrop({
  super.key,

  /// Color of standard elevation contour lines.
  final Color color = const Color(0x6694A3B8),

  /// Accent color of major index contours (every 3rd elevation band).
  final Color indexColor = const Color(0x9938BDF8),

  /// Number of elevation contour bands between `0.15` and `0.85`. Must be
  /// positive. Defaults to `7`.
  final int levelCount = 7,

  /// Marching Squares sampling cell size in logical pixels. Smaller values
  /// produce smoother curves at higher CPU cost. Must be `>= 8.0`.
  /// Defaults to `18.0`.
  final double resolution = 18.0,

  /// Spatial frequency of the 2D elevation noise field. Must be positive.
  /// Defaults to `0.0045`.
  final double noiseScale = 0.0045,

  /// Base stroke width of minor contour lines in logical pixels. Must be
  /// positive. Defaults to `1.0`.
  final double strokeWidth = 1.0,

  /// Drift speed multiplier of the elevation field. Set to `0.0` for static
  /// contours with no active [Ticker]. Defaults to `0.35`.
  final double speed = 0.35,

  /// Deterministic random seed for the elevation field offset. Defaults to `97`.
  final int seed = 97,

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
    : assert(levelCount > 0, 'levelCount must be positive.'),
      assert(resolution >= 8.0, 'resolution must be at least 8.0.'),
      assert(noiseScale > 0.0, 'noiseScale must be positive.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcTopographicBackdrop> createState() => _EcTopographicBackdropState();
}

class _EcTopographicBackdropState extends State<EcTopographicBackdrop>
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
  void didUpdateWidget(covariant EcTopographicBackdrop oldWidget) {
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
          painter: _EcTopographicPainter(
            time: _time,
            color: ecScaleColorOpacity(widget.color, widget.opacity),
            indexColor: ecScaleColorOpacity(widget.indexColor, widget.opacity),
            levelCount: widget.levelCount,
            resolution: widget.resolution,
            noiseScale: widget.noiseScale,
            strokeWidth: widget.strokeWidth,
            seed: widget.seed,
          ),
        ),
      ),
    ),
  );
}

class _EcTopographicPainter extends CustomPainter {
  _EcTopographicPainter({
    required this.time,
    required this.color,
    required this.indexColor,
    required this.levelCount,
    required this.resolution,
    required this.noiseScale,
    required this.strokeWidth,
    required this.seed,
  }) : super(repaint: time);

  final ValueNotifier<double> time;
  final Color color;
  final Color indexColor;
  final int levelCount;
  final double resolution;
  final double noiseScale;
  final double strokeWidth;
  final int seed;

  Float32List _field = Float32List(0);
  final Float64List _ex = Float64List(4);
  final Float64List _ey = Float64List(4);
  final Path _minorPath = Path();
  final Path _indexPath = Path();
  final Paint _paint = Paint()
    ..style = .stroke
    ..strokeCap = .round
    ..isAntiAlias = true;

  static double _hash2D(int ix, int iy) {
    var n = ix * 374761393 + iy * 668265263;
    n = (n ^ (n >> 13)) * 1274126177;
    return ((n ^ (n >> 16)) & 0x7FFFFFFF) / 2147483647.0;
  }

  static double _noise2D(double x, double y) {
    final ix = x.floor();
    final iy = y.floor();
    final fx = x - ix;
    final fy = y - iy;
    final u = fx * fx * fx * (fx * (fx * 6.0 - 15.0) + 10.0);
    final v = fy * fy * fy * (fy * (fy * 6.0 - 15.0) + 10.0);
    final a = _hash2D(ix, iy);
    final b = _hash2D(ix + 1, iy);
    final c = _hash2D(ix, iy + 1);
    final d = _hash2D(ix + 1, iy + 1);
    final ab = a + (b - a) * u;
    final cd = c + (d - c) * u;
    return ab + (cd - ab) * v;
  }

  static double _interp(double a, double b, double va, double vb, double thr) {
    final d = vb - va;
    if (d.abs() < 1e-6) return (a + b) * 0.5;
    return a + (b - a) * ((thr - va) / d).clamp(0.0, 1.0);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final cols = math.max(4, (size.width / resolution).ceil());
    final rows = math.max(4, (size.height / resolution).ceil());
    final stepX = size.width / cols;
    final stepY = size.height / rows;
    final stride = cols + 1;
    final total = stride * (rows + 1);
    if (_field.length < total) {
      _field = Float32List(total);
    }

    final t = time.value;
    final ox = (seed & 0xFF) * 0.37 + t * 0.22;
    final oy = ((seed >> 8) & 0xFF) * 0.41 + t * 0.16;

    // Two-octave fBm height field for organic ridges and valleys.
    var idx = 0;
    for (var r = 0; r <= rows; r++) {
      final ny = r * stepY * noiseScale + oy;
      for (var c = 0; c <= cols; c++) {
        final nx = c * stepX * noiseScale + ox;
        final n1 = _noise2D(nx, ny);
        final n2 = _noise2D(nx * 2.1 + 11.3 - t * 0.14, ny * 2.1 + 7.9);
        _field[idx++] = n1 * 0.68 + n2 * 0.32;
      }
    }

    _minorPath.reset();
    _indexPath.reset();

    for (var l = 0; l < levelCount; l++) {
      final thr = 0.16 + (0.68 * (l + 0.5)) / levelCount;
      final targetPath = (l % 3 == 1) ? _indexPath : _minorPath;

      for (var r = 0; r < rows; r++) {
        final y0 = r * stepY;
        final y1 = y0 + stepY;
        final row0 = r * stride;
        final row1 = row0 + stride;

        for (var c = 0; c < cols; c++) {
          final v00 = _field[row0 + c];
          final v10 = _field[row0 + c + 1];
          final v11 = _field[row1 + c + 1];
          final v01 = _field[row1 + c];

          final b0 = v00 >= thr;
          final b1 = v10 >= thr;
          final b2 = v11 >= thr;
          final b3 = v01 >= thr;
          if (b0 == b1 && b1 == b2 && b2 == b3) continue;

          final x0 = c * stepX;
          final x1 = x0 + stepX;
          var eCount = 0;

          if (b0 != b1) {
            _ex[eCount] = _interp(x0, x1, v00, v10, thr);
            _ey[eCount++] = y0;
          }
          if (b1 != b2) {
            _ex[eCount] = x1;
            _ey[eCount++] = _interp(y0, y1, v10, v11, thr);
          }
          if (b2 != b3) {
            _ex[eCount] = _interp(x1, x0, v11, v01, thr);
            _ey[eCount++] = y1;
          }
          if (b3 != b0) {
            _ex[eCount] = x0;
            _ey[eCount++] = _interp(y1, y0, v01, v00, thr);
          }

          if (eCount >= 2) {
            targetPath
              ..moveTo(_ex[0], _ey[0])
              ..lineTo(_ex[1], _ey[1]);
          }
          if (eCount == 4) {
            targetPath
              ..moveTo(_ex[2], _ey[2])
              ..lineTo(_ex[3], _ey[3]);
          }
        }
      }
    }

    _paint
      ..color = color
      ..strokeWidth = strokeWidth;
    canvas.drawPath(_minorPath, _paint);

    _paint
      ..color = indexColor
      ..strokeWidth = strokeWidth * 1.45;
    canvas.drawPath(_indexPath, _paint);
  }

  @override
  bool shouldRepaint(_EcTopographicPainter oldDelegate) =>
      oldDelegate.time != time ||
      oldDelegate.color != color ||
      oldDelegate.indexColor != indexColor ||
      oldDelegate.levelCount != levelCount ||
      oldDelegate.resolution != resolution ||
      oldDelegate.noiseScale != noiseScale ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.seed != seed;
}
