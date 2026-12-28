// ec_snow_backdrop.dart

import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';

/// Gently falling parallax snowflakes backdrop widget.
///
/// Set [speed] to `0.0` for frozen snow with no active [Ticker].
class const EcSnowBackdrop({
  super.key,
  final int flakeCount = 80,
  final Color color = const Color(0xD9FFFFFF),
  final double speed = 0.6,
  final double wind = 0.25,
  final double maxRadius = 3.2,
  final int seed = 13,
}) extends StatefulWidget implements EcBackdrop {
  this
    : assert(flakeCount > 0, 'flakeCount must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(maxRadius > 0.0, 'maxRadius must be positive.');

  @override
  State<EcSnowBackdrop> createState() => _EcSnowBackdropState();
}

typedef _Snowflake = ({
  double x,
  double y,
  double depth,
  double phase,
  double swayAmp,
  double swayFreq,
});

class _EcSnowBackdropState extends State<EcSnowBackdrop>
    with SingleTickerProviderStateMixin {
  Ticker? _ticker;
  double _time = 0.0;
  late List<_Snowflake> _flakes;

  void _generateFlakes() {
    final rng = math.Random(widget.seed);
    _flakes = List.generate(widget.flakeCount, (_) {
      final depth = 0.25 + rng.nextDouble() * 0.75;
      return (
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        depth: depth,
        phase: rng.nextDouble() * math.pi * 2,
        swayAmp: 0.012 + rng.nextDouble() * 0.025,
        swayFreq: 0.7 + rng.nextDouble() * 1.1,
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
    _generateFlakes();
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant EcSnowBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.flakeCount != widget.flakeCount ||
        oldWidget.seed != widget.seed) {
      _generateFlakes();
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
      painter: _EcSnowPainter(
        flakes: _flakes,
        color: widget.color,
        wind: widget.wind,
        maxRadius: widget.maxRadius,
        time: _time,
      ),
    ),
  );
}

class const _EcSnowPainter({
  required final List<_Snowflake> flakes,
  required final Color color,
  required final double wind,
  required final double maxRadius,
  required final double time,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final baseAlpha = color.a;
    final paint = Paint();
    final softPaint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.8);

    for (final flake in flakes) {
      final fallSpeed = 0.08 + 0.16 * flake.depth;
      final ny = (flake.y + time * fallSpeed) % 1.0;
      final sway =
          math.sin(time * flake.swayFreq + flake.phase) *
          flake.swayAmp *
          flake.depth;
      var nx = (flake.x + time * wind * 0.05 * flake.depth + sway) % 1.0;
      if (nx < 0) nx += 1.0;

      final pos = Offset(nx * size.width, ny * size.height);
      final radius = maxRadius * (0.3 + 0.7 * flake.depth);
      final alpha = (baseAlpha * (0.35 + 0.65 * flake.depth)).clamp(0.0, 1.0);

      // Foreground flakes get a subtle soft outer halo.
      if (flake.depth > 0.72) {
        softPaint.color = color.withValues(alpha: alpha * 0.45);
        canvas.drawCircle(pos, radius * 1.45, softPaint);
      }

      paint.color = color.withValues(alpha: alpha);
      canvas.drawCircle(pos, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_EcSnowPainter oldDelegate) =>
      oldDelegate.time != time ||
      oldDelegate.flakes != flakes ||
      oldDelegate.color != color ||
      oldDelegate.wind != wind ||
      oldDelegate.maxRadius != maxRadius;
}
