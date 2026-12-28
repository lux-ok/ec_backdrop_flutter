// ec_ripple_backdrop.dart

import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';

/// Expanding concentric sonar / water-ripple backdrop widget.
///
/// Set [speed] to `0.0` for static concentric rings with no active [Ticker].
class const EcRippleBackdrop({
  super.key,
  final Color color = const Color(0x55FFFFFF),
  final AlignmentGeometry center = Alignment.center,
  final int ringCount = 4,
  final double strokeWidth = 1.5,
  final double speed = 0.35,
  final bool fill = false,
}) extends StatefulWidget implements EcBackdrop {
  this
    : assert(ringCount > 0, 'ringCount must be positive.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.');

  @override
  State<EcRippleBackdrop> createState() => _EcRippleBackdropState();
}

class _EcRippleBackdropState extends State<EcRippleBackdrop>
    with SingleTickerProviderStateMixin {
  Ticker? _ticker;
  double _phase = 0.0;

  void _syncTicker() {
    if (widget.speed == 0.0) {
      _ticker?.dispose();
      _ticker = null;
      return;
    }
    _ticker ??= createTicker((elapsed) {
      setState(() {
        _phase = ((elapsed.inMicroseconds / 1000000.0) * widget.speed) % 1.0;
      });
    })..start();
  }

  @override
  void initState() {
    super.initState();
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant EcRippleBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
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
      painter: _EcRipplePainter(
        color: widget.color,
        center: widget.center.resolve(Directionality.maybeOf(context)),
        ringCount: widget.ringCount,
        strokeWidth: widget.strokeWidth,
        fill: widget.fill,
        phase: _phase,
      ),
    ),
  );
}

class const _EcRipplePainter({
  required final Color color,
  required final Alignment center,
  required final int ringCount,
  required final double strokeWidth,
  required final bool fill,
  required final double phase,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final origin = center.alongSize(size);
    final maxRadius =
        math.sqrt(size.width * size.width + size.height * size.height) * 0.65;
    final baseAlpha = color.a;

    final strokePaint = Paint()
      ..style = .stroke
      ..strokeWidth = strokeWidth;
    final fillPaint = fill ? (Paint()..style = .fill) : null;

    for (var i = 0; i < ringCount; i++) {
      final t = (phase + i / ringCount) % 1.0;
      final eased = Curves.easeOut.transform(t);
      final radius = eased * maxRadius;
      // Smoothly fade in near center and fade out at outer edge.
      final envelope = math.sin(t * math.pi);
      final alpha = (baseAlpha * envelope).clamp(0.0, 1.0);

      if (fillPaint != null) {
        fillPaint.color = color.withValues(alpha: alpha * 0.22);
        canvas.drawCircle(origin, radius, fillPaint);
      }

      strokePaint.color = color.withValues(alpha: alpha);
      canvas.drawCircle(origin, radius, strokePaint);
    }
  }

  @override
  bool shouldRepaint(_EcRipplePainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.color != color ||
      oldDelegate.center != center ||
      oldDelegate.ringCount != ringCount ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.fill != fill;
}
