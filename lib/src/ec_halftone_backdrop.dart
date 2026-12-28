// ec_halftone_backdrop.dart

import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';

/// Dynamic halftone dot-matrix backdrop whose dot radii pulse across an
/// animated 2D interference wave field.
///
/// Stateless analytical evaluation driven by a [ValueNotifier] repaint hook
/// with reused [Paint] for smooth, allocation-light rendering.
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
}) extends StatefulWidget implements EcBackdrop {
  this
    : assert(spacing >= 6.0, 'spacing must be at least 6.0.'),
      assert(minRadius >= 0.0, 'minRadius must be non-negative.'),
      assert(maxRadius >= minRadius, 'maxRadius must be >= minRadius.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(frequency > 0.0, 'frequency must be positive.');

  @override
  State<EcHalftoneBackdrop> createState() => _EcHalftoneBackdropState();
}

class _EcHalftoneBackdropState extends State<EcHalftoneBackdrop>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _time = ValueNotifier<double>(0.0);
  Ticker? _ticker;

  void _syncTicker() {
    if (widget.speed == 0.0) {
      _ticker?.dispose();
      _ticker = null;
      return;
    }
    _ticker ??= createTicker((elapsed) {
      _time.value = (elapsed.inMicroseconds / 1000000.0) * widget.speed;
    })..start();
  }

  @override
  void initState() {
    super.initState();
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant EcHalftoneBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.speed != widget.speed) {
      _syncTicker();
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ClipRect(
      child: CustomPaint(
        painter: _EcHalftonePainter(
          time: _time,
          spacing: widget.spacing,
          minRadius: widget.minRadius,
          maxRadius: widget.maxRadius,
          color: widget.color,
          secondaryColor: widget.secondaryColor,
          frequency: widget.frequency,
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
  }) : super(repaint: time);

  final ValueNotifier<double> time;
  final double spacing;
  final double minRadius;
  final double maxRadius;
  final Color color;
  final Color secondaryColor;
  final double frequency;

  final Paint _paint = Paint()..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final t = time.value;
    final cols = (size.width / spacing).ceil();
    final rows = (size.height / spacing).ceil();
    final offsetX = (size.width - (cols - 1) * spacing) * 0.5;
    final offsetY = (size.height - (rows - 1) * spacing) * 0.5;
    final rRange = maxRadius - minRadius;

    final r0 = color.r;
    final g0 = color.g;
    final b0 = color.b;
    final a0 = color.a;
    final dr = secondaryColor.r - r0;
    final dg = secondaryColor.g - g0;
    final db = secondaryColor.b - b0;
    final da = secondaryColor.a - a0;

    for (var row = 0; row < rows; row++) {
      final y = offsetY + row * spacing;
      final wy = y * frequency;
      for (var col = 0; col < cols; col++) {
        final x = offsetX + col * spacing;
        final wx = x * frequency;

        // Dual diagonal wave interference in [0, 1].
        final w1 = math.sin(wx * 0.9 + wy * 0.7 - t * 2.1);
        final w2 = math.cos(wx * 0.6 - wy * 1.05 + t * 1.6);
        final wave = 0.5 + 0.25 * (w1 + w2);
        final r = minRadius + rRange * wave;
        if (r <= 0.15) continue;

        _paint.color = Color.from(
          alpha: (a0 + da * wave).clamp(0.0, 1.0),
          red: (r0 + dr * wave).clamp(0.0, 1.0),
          green: (g0 + dg * wave).clamp(0.0, 1.0),
          blue: (b0 + db * wave).clamp(0.0, 1.0),
        );
        canvas.drawCircle(Offset(x, y), r, _paint);
      }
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
