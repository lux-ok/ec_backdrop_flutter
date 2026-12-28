// ec_starfield_backdrop.dart

import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';

/// Drifting twinkling starfield backdrop with subtle starlight cross-glints.
///
/// Set both [speed] and [twinkleSpeed] to `0.0` for a static starfield with no
/// active [Ticker].
class const EcStarfieldBackdrop({
  super.key,
  final int starCount = 90,
  final Color color = const Color(0xCCFFFFFF),
  final double speed = 0.35,
  final double twinkleSpeed = 1.4,
  final double maxRadius = 2.0,
  final bool showGlint = true,
  final int seed = 42,
}) extends StatefulWidget implements EcBackdrop {
  this
    : assert(starCount > 0, 'starCount must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(twinkleSpeed >= 0.0, 'twinkleSpeed must be non-negative.'),
      assert(maxRadius > 0.0, 'maxRadius must be positive.');

  @override
  State<EcStarfieldBackdrop> createState() => _EcStarfieldBackdropState();
}

typedef _Star = ({
  double x,
  double y,
  double depth,
  double phase,
  double twinkleRate,
});

class _EcStarfieldBackdropState extends State<EcStarfieldBackdrop>
    with SingleTickerProviderStateMixin {
  Ticker? _ticker;
  double _time = 0.0;
  late List<_Star> _stars;

  bool get _needsTicker => widget.speed > 0.0 || widget.twinkleSpeed > 0.0;

  void _generateStars() {
    final rng = math.Random(widget.seed);
    _stars = List.generate(widget.starCount, (_) {
      final depth = 0.25 + rng.nextDouble() * 0.75;
      return (
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        depth: depth,
        phase: rng.nextDouble() * math.pi * 2,
        twinkleRate: 0.6 + rng.nextDouble() * 1.4,
      );
    }, growable: false);
  }

  void _syncTicker() {
    if (!_needsTicker) {
      _ticker?.dispose();
      _ticker = null;
      return;
    }
    _ticker ??= createTicker((elapsed) {
      setState(() {
        _time = elapsed.inMicroseconds / 1000000.0;
      });
    })..start();
  }

  @override
  void initState() {
    super.initState();
    _generateStars();
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant EcStarfieldBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.starCount != widget.starCount ||
        oldWidget.seed != widget.seed) {
      _generateStars();
    }
    if (oldWidget.speed != widget.speed ||
        oldWidget.twinkleSpeed != widget.twinkleSpeed) {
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
      painter: _EcStarfieldPainter(
        stars: _stars,
        color: widget.color,
        speed: widget.speed,
        twinkleSpeed: widget.twinkleSpeed,
        maxRadius: widget.maxRadius,
        showGlint: widget.showGlint,
        time: _time,
      ),
    ),
  );
}

class const _EcStarfieldPainter({
  required final List<_Star> stars,
  required final Color color,
  required final double speed,
  required final double twinkleSpeed,
  required final double maxRadius,
  required final bool showGlint,
  required final double time,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final baseAlpha = color.a;
    final paint = Paint();
    final glintPaint = Paint()..strokeCap = .round;

    for (final star in stars) {
      // Gentle upward-right parallax drift wrapped seamlessly in [0, 1).
      final drift = time * speed * 0.04 * star.depth;
      final nx = (star.x + drift * 0.35) % 1.0;
      final ny = (star.y - drift) % 1.0;
      final x = nx * size.width;
      final y = (ny < 0 ? ny + 1.0 : ny) * size.height;

      final twinkle = twinkleSpeed > 0.0
          ? 0.4 +
                0.6 *
                    (0.5 +
                        0.5 *
                            math.sin(
                              time * twinkleSpeed * star.twinkleRate +
                                  star.phase,
                            ))
          : 1.0;

      final alpha = (baseAlpha * star.depth * twinkle).clamp(0.0, 1.0);
      final radius = maxRadius * (0.35 + 0.65 * star.depth);

      paint.color = color.withValues(alpha: alpha);
      canvas.drawCircle(Offset(x, y), radius, paint);

      if (showGlint && star.depth > 0.82 && twinkle > 0.72) {
        final arm = radius * 3.2 * twinkle;
        glintPaint
          ..color = color.withValues(alpha: alpha * 0.65)
          ..strokeWidth = 0.8;
        canvas.drawLine(Offset(x - arm, y), Offset(x + arm, y), glintPaint);
        canvas.drawLine(Offset(x, y - arm), Offset(x, y + arm), glintPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_EcStarfieldPainter oldDelegate) =>
      oldDelegate.time != time ||
      oldDelegate.stars != stars ||
      oldDelegate.color != color ||
      oldDelegate.speed != speed ||
      oldDelegate.twinkleSpeed != twinkleSpeed ||
      oldDelegate.maxRadius != maxRadius ||
      oldDelegate.showGlint != showGlint;
}
