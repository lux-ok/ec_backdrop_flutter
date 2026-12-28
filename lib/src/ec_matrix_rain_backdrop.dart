// ec_matrix_rain_backdrop.dart

import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';

/// Cyberpunk glowing digital rain-streaks backdrop widget.
///
/// Set [speed] to `0.0` for frozen neon streaks with no active [Ticker].
class const EcMatrixRainBackdrop({
  super.key,
  final Color color = const Color(0xFF34D399),
  final double opacity = 0.65,
  final int columnCount = 28,
  final double speed = 1.0,
  final double strokeWidth = 2.0,
  final int seed = 7,
}) extends StatefulWidget implements EcBackdrop {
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

typedef _Drop = ({
  double xRatio,
  double phase,
  double velocity,
  double lengthRatio,
  double brightness,
});

class _EcMatrixRainBackdropState extends State<EcMatrixRainBackdrop>
    with SingleTickerProviderStateMixin {
  Ticker? _ticker;
  double _time = 0.0;
  late List<_Drop> _drops;

  void _generateDrops() {
    final rng = math.Random(widget.seed);
    _drops = List.generate(widget.columnCount, (i) {
      final baseX = (i + 0.5) / widget.columnCount;
      final jitter = (rng.nextDouble() - 0.5) * (0.45 / widget.columnCount);
      return (
        xRatio: (baseX + jitter).clamp(0.01, 0.99),
        phase: rng.nextDouble(),
        velocity: 0.22 + rng.nextDouble() * 0.42,
        lengthRatio: 0.14 + rng.nextDouble() * 0.26,
        brightness: 0.45 + rng.nextDouble() * 0.55,
      );
    }, growable: false);
  }

  void _syncTicker() {
    if (widget.speed == 0.0) {
      _ticker?.dispose();
      _ticker = null;
      return;
    }
    _ticker ??= createTicker((elapsed) {
      setState(() {
        _time = (elapsed.inMicroseconds / 1000000.0) * widget.speed;
      });
    })..start();
  }

  @override
  void initState() {
    super.initState();
    _generateDrops();
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant EcMatrixRainBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.columnCount != widget.columnCount ||
        oldWidget.seed != widget.seed) {
      _generateDrops();
    }
    if (oldWidget.speed != widget.speed) {
      _syncTicker();
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRect(
    child: CustomPaint(
      painter: _EcMatrixRainPainter(
        drops: _drops,
        color: widget.color,
        opacity: widget.opacity,
        strokeWidth: widget.strokeWidth,
        time: _time,
      ),
    ),
  );
}

class const _EcMatrixRainPainter({
  required final List<_Drop> drops,
  required final Color color,
  required final double opacity,
  required final double strokeWidth,
  required final double time,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final baseAlpha = (color.a * opacity).clamp(0.0, 1.0);
    final headPaint = Paint();

    for (final drop in drops) {
      final length = size.height * drop.lengthRatio;
      final totalTravel = size.height + length;
      final headY = ((drop.phase + time * drop.velocity) % 1.0) * totalTravel;
      final tailY = headY - length;
      final x = drop.xRatio * size.width;
      final alpha = (baseAlpha * drop.brightness).clamp(0.0, 1.0);

      final trailPaint = Paint()
        ..strokeWidth = strokeWidth
        ..strokeCap = .round
        ..shader =
            LinearGradient(
              begin: .topCenter,
              end: .bottomCenter,
              colors: [
                color.withValues(alpha: 0.0),
                color.withValues(alpha: alpha * 0.45),
                color.withValues(alpha: alpha),
              ],
              stops: const [0.0, 0.72, 1.0],
            ).createShader(
              Rect.fromLTRB(x - strokeWidth, tailY, x + strokeWidth, headY),
            );

      canvas.drawLine(Offset(x, tailY), Offset(x, headY), trailPaint);

      // Glowing droplet head.
      headPaint.color = Color.lerp(
        color,
        const Color(0xFFFFFFFF),
        0.55,
      )!.withValues(alpha: alpha);
      canvas.drawCircle(Offset(x, headY), strokeWidth * 0.85, headPaint);
    }
  }

  @override
  bool shouldRepaint(_EcMatrixRainPainter oldDelegate) =>
      oldDelegate.time != time ||
      oldDelegate.drops != drops ||
      oldDelegate.color != color ||
      oldDelegate.opacity != opacity ||
      oldDelegate.strokeWidth != strokeWidth;
}
