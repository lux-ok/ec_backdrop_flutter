// ec_aurora_backdrop.dart

import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';

/// Soft drifting aurora / ambient mesh-glow backdrop widget.
///
/// Set [speed] to `0.0` for a static ambient glow with no active [Ticker].
class const EcAuroraBackdrop({
  super.key,
  final List<Color> colors = const [
    Color(0xFF38BDF8),
    Color(0xFFA855F7),
    Color(0xFFF472B6),
  ],
  final double opacity = 0.35,
  final double speed = 0.6,
  final double blurSigma = 56.0,
}) extends StatefulWidget implements EcBackdrop {
  this
    : assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      ),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(blurSigma >= 0.0, 'blurSigma must be non-negative.');

  @override
  State<EcAuroraBackdrop> createState() => _EcAuroraBackdropState();
}

class _EcAuroraBackdropState extends State<EcAuroraBackdrop>
    with SingleTickerProviderStateMixin {
  Ticker? _ticker;
  double _time = 0.0;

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
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant EcAuroraBackdrop oldWidget) {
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
  Widget build(BuildContext context) {
    assert(widget.colors.isNotEmpty, 'colors must not be empty.');
    return ClipRect(
      child: CustomPaint(
        painter: _EcAuroraPainter(
          colors: widget.colors,
          opacity: widget.opacity,
          blurSigma: widget.blurSigma,
          time: _time,
        ),
      ),
    );
  }
}

class const _EcAuroraPainter({
  required final List<Color> colors,
  required final double opacity,
  required final double blurSigma,
  required final double time,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final minSide = math.min(size.width, size.height);
    final orbRadius = minSide * 0.42;
    final maskFilter = blurSigma > 0.0
        ? MaskFilter.blur(BlurStyle.normal, blurSigma)
        : null;

    for (var i = 0; i < colors.length; i++) {
      final phase = i * (2 * math.pi / colors.length);
      final cx =
          size.width * (0.5 + 0.32 * math.cos(time * (0.7 + i * 0.17) + phase));
      final cy =
          size.height *
          (0.5 + 0.30 * math.sin(time * (0.55 + i * 0.13) + phase * 1.3));

      final paint = Paint()
        ..color = colors[i].withValues(
          alpha: (colors[i].a * opacity).clamp(0.0, 1.0),
        )
        ..maskFilter = maskFilter;

      canvas.drawCircle(Offset(cx, cy), orbRadius, paint);
    }
  }

  @override
  bool shouldRepaint(_EcAuroraPainter oldDelegate) =>
      oldDelegate.time != time ||
      oldDelegate.opacity != opacity ||
      oldDelegate.blurSigma != blurSigma ||
      oldDelegate.colors != colors;
}
