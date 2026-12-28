// ec_radar_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';

/// Rotating radar sweep backdrop with concentric range rings and phosphor
/// persistence target blips.
///
/// Sweeps a rotating [SweepGradient] wedge across concentric rings; targets
/// brighten when illuminated by the beam and decay smoothly like a real CRT
/// phosphor display.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.radar()
/// ```
///
/// ### Cyan telemetry radar preset
/// ```dart
/// const EcBackdrop.radar(
///   color: Color(0xFF38BDF8),
///   ringCount: 5,
///   blipCount: 16,
///   speed: 0.9,
/// )
/// ```
///
/// Set [speed] to `0.0` for a frozen radar sweep with no active [Ticker].
class const EcRadarBackdrop({
  super.key,

  /// Primary radar phosphor tint color. Defaults to emerald green.
  final Color color = const Color(0xFF34D399),

  /// Number of concentric range rings. Must be positive. Defaults to `4`.
  final int ringCount = 4,

  /// Number of radar target blips inside the sweep radius. Must be `>= 0`.
  /// Defaults to `12`.
  final int blipCount = 12,

  /// Angular width of the trailing sweep wedge in radians. Must be in
  /// `(0.0, 2 * pi)`. Defaults to `0.85`.
  final double sweepAngle = 0.85,

  /// Sweep rotation speed in radians per second. Set to `0.0` for a static
  /// radar with no active [Ticker]. Defaults to `1.1`.
  final double speed = 1.1,

  /// Whether to draw subtle horizontal and vertical reticle crosshairs.
  /// Defaults to `true`.
  final bool showCrosshair = true,

  /// Deterministic random seed for blip placement. Defaults to `127`.
  final int seed = 127,
}) extends StatefulWidget implements EcBackdrop {
  this
    : assert(ringCount > 0, 'ringCount must be positive.'),
      assert(blipCount >= 0, 'blipCount must be non-negative.'),
      assert(
        sweepAngle > 0.0 && sweepAngle < math.pi * 2.0,
        'sweepAngle must be between 0 and 2*pi.',
      ),
      assert(speed >= 0.0, 'speed must be non-negative.');

  @override
  State<EcRadarBackdrop> createState() => _EcRadarBackdropState();
}

class _EcRadarBackdropState extends State<EcRadarBackdrop>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _angle = ValueNotifier<double>(0.0);
  Ticker? _ticker;
  late Float64List _blipRadius;
  late Float64List _blipAngle;

  void _generateBlips() {
    final n = widget.blipCount;
    _blipRadius = Float64List(n);
    _blipAngle = Float64List(n);
    final rng = math.Random(widget.seed);
    for (var i = 0; i < n; i++) {
      _blipRadius[i] = 0.16 + math.sqrt(rng.nextDouble()) * 0.78;
      _blipAngle[i] = rng.nextDouble() * math.pi * 2.0;
    }
  }

  void _syncTicker() {
    if (widget.speed == 0.0) {
      _ticker?.dispose();
      _ticker = null;
      return;
    }
    _ticker ??= createTicker((elapsed) {
      _angle.value =
          ((elapsed.inMicroseconds / 1000000.0) * widget.speed) %
          (math.pi * 2.0);
    })..start();
  }

  @override
  void initState() {
    super.initState();
    _generateBlips();
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant EcRadarBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.blipCount != widget.blipCount ||
        oldWidget.seed != widget.seed) {
      _generateBlips();
    }
    if (oldWidget.speed != widget.speed) {
      _syncTicker();
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _angle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ClipRect(
      child: CustomPaint(
        painter: _EcRadarPainter(
          angle: _angle,
          color: widget.color,
          ringCount: widget.ringCount,
          blipRadius: _blipRadius,
          blipAngle: _blipAngle,
          sweepAngle: widget.sweepAngle,
          showCrosshair: widget.showCrosshair,
        ),
      ),
    ),
  );
}

class _EcRadarPainter extends CustomPainter {
  _EcRadarPainter({
    required this.angle,
    required this.color,
    required this.ringCount,
    required this.blipRadius,
    required this.blipAngle,
    required this.sweepAngle,
    required this.showCrosshair,
  }) : super(repaint: angle);

  final ValueNotifier<double> angle;
  final Color color;
  final int ringCount;
  final Float64List blipRadius;
  final Float64List blipAngle;
  final double sweepAngle;
  final bool showCrosshair;

  final Paint _linePaint = Paint()
    ..style = .stroke
    ..strokeWidth = 1.0
    ..isAntiAlias = true;
  final Paint _fillPaint = Paint()
    ..style = .fill
    ..isAntiAlias = true;
  final Paint _sweepPaint = Paint()
    ..style = .fill
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final center = Offset(size.width * 0.5, size.height * 0.5);
    final maxR = math.min(size.width, size.height) * 0.46;
    final beam = angle.value;
    final baseAlpha = color.a;

    // Concentric range rings.
    _linePaint
      ..color = color.withValues(alpha: (baseAlpha * 0.24).clamp(0.0, 1.0))
      ..strokeWidth = 1.0;
    for (var i = 1; i <= ringCount; i++) {
      canvas.drawCircle(center, maxR * (i / ringCount), _linePaint);
    }

    // Optional reticle crosshairs.
    if (showCrosshair) {
      _linePaint.color = color.withValues(
        alpha: (baseAlpha * 0.16).clamp(0.0, 1.0),
      );
      canvas.drawLine(
        Offset(center.dx - maxR, center.dy),
        Offset(center.dx + maxR, center.dy),
        _linePaint,
      );
      canvas.drawLine(
        Offset(center.dx, center.dy - maxR),
        Offset(center.dx, center.dy + maxR),
        _linePaint,
      );
    }

    // Trailing phosphor sweep wedge.
    final rect = Rect.fromCircle(center: center, radius: maxR);
    final startAngle = beam - sweepAngle;
    _sweepPaint.shader = SweepGradient(
      startAngle: 0.0,
      endAngle: sweepAngle,
      transform: GradientRotation(startAngle),
      colors: [
        color.withValues(alpha: 0.0),
        color.withValues(alpha: (baseAlpha * 0.36).clamp(0.0, 1.0)),
      ],
    ).createShader(rect);
    canvas.drawArc(rect, startAngle, sweepAngle, true, _sweepPaint);

    // Leading beam hairline.
    _linePaint
      ..color = color.withValues(alpha: (baseAlpha * 0.85).clamp(0.0, 1.0))
      ..strokeWidth = 1.5;
    canvas.drawLine(
      center,
      Offset(
        center.dx + math.cos(beam) * maxR,
        center.dy + math.sin(beam) * maxR,
      ),
      _linePaint,
    );

    // Phosphor blips: bright immediately after beam passes, then fade smoothly.
    const twoPi = math.pi * 2.0;
    for (var i = 0; i < blipRadius.length; i++) {
      final ba = blipAngle[i];
      var delta = (beam - ba) % twoPi;
      if (delta < 0.0) delta += twoPi;
      final persistence = (1.0 - delta / (twoPi * 0.72)).clamp(0.0, 1.0);
      if (persistence <= 0.02) continue;

      final glow = persistence * persistence;
      final r = blipRadius[i] * maxR;
      final pos = Offset(
        center.dx + math.cos(ba) * r,
        center.dy + math.sin(ba) * r,
      );

      _fillPaint.color = color.withValues(
        alpha: (baseAlpha * glow * 0.28).clamp(0.0, 1.0),
      );
      canvas.drawCircle(pos, 7.5 * (0.6 + 0.4 * glow), _fillPaint);

      _fillPaint.color = color.withValues(
        alpha: (baseAlpha * glow).clamp(0.0, 1.0),
      );
      canvas.drawCircle(pos, 2.6, _fillPaint);
    }
  }

  @override
  bool shouldRepaint(_EcRadarPainter oldDelegate) =>
      oldDelegate.angle != angle ||
      oldDelegate.color != color ||
      oldDelegate.ringCount != ringCount ||
      oldDelegate.blipRadius != blipRadius ||
      oldDelegate.blipAngle != blipAngle ||
      oldDelegate.sweepAngle != sweepAngle ||
      oldDelegate.showCrosshair != showCrosshair;
}
