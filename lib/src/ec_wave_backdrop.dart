// ec_wave_backdrop.dart

import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';

/// Layered translucent fluid sine-wave backdrop widget.
///
/// Set [speed] to `0.0` for static waves with no active [Ticker].
class const EcWaveBackdrop({
  super.key,
  final List<Color> colors = const [
    Color(0x4538BDF8),
    Color(0x38818CF8),
    Color(0x30C084FC),
  ],
  final double speed = 0.8,
  final double amplitude = 26.0,
  final double heightFactor = 0.45,
  final double frequency = 1.5,
}) extends StatefulWidget implements EcBackdrop {
  this
    : assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(amplitude >= 0.0, 'amplitude must be non-negative.'),
      assert(
        heightFactor >= 0.0 && heightFactor <= 1.0,
        'heightFactor must be between 0.0 and 1.0.',
      ),
      assert(frequency > 0.0, 'frequency must be positive.');

  @override
  State<EcWaveBackdrop> createState() => _EcWaveBackdropState();
}

class _EcWaveBackdropState extends State<EcWaveBackdrop>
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
  void didUpdateWidget(covariant EcWaveBackdrop oldWidget) {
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
        painter: _EcWavePainter(
          colors: widget.colors,
          amplitude: widget.amplitude,
          heightFactor: widget.heightFactor,
          frequency: widget.frequency,
          time: _time,
        ),
      ),
    );
  }
}

class const _EcWavePainter({
  required final List<Color> colors,
  required final double amplitude,
  required final double heightFactor,
  required final double frequency,
  required final double time,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final baseY = size.height * (1.0 - heightFactor);
    final step = math.max(6.0, size.width / 80);

    for (var i = 0; i < colors.length; i++) {
      final layerRatio = colors.length > 1 ? i / (colors.length - 1) : 0.0;
      final layerY = baseY + layerRatio * amplitude * 1.1;
      final layerAmp = amplitude * (0.75 + 0.35 * (1.0 - layerRatio));
      final layerFreq = frequency * (0.85 + i * 0.22);
      final layerSpeed = (i.isEven ? 1.0 : -0.8) * (1.0 + i * 0.25);
      final phase = time * layerSpeed + i * 1.4;

      final path = Path()..moveTo(0, size.height);
      for (var x = 0.0; x <= size.width + step; x += step) {
        final nx = x / size.width;
        final wave1 = math.sin(nx * math.pi * 2 * layerFreq + phase);
        final wave2 =
            math.sin(nx * math.pi * 2 * layerFreq * 0.5 - phase * 0.7) * 0.4;
        final y = layerY + (wave1 + wave2) * layerAmp;
        path.lineTo(x, y);
      }
      path
        ..lineTo(size.width, size.height)
        ..close();

      final color = colors[i];
      final paint = Paint()
        ..shader =
            LinearGradient(
              begin: .topCenter,
              end: .bottomCenter,
              colors: [
                color,
                color.withValues(alpha: color.a * 0.25),
              ],
            ).createShader(
              Rect.fromLTWH(0, layerY - layerAmp, size.width, size.height),
            );

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_EcWavePainter oldDelegate) =>
      oldDelegate.time != time ||
      oldDelegate.colors != colors ||
      oldDelegate.amplitude != amplitude ||
      oldDelegate.heightFactor != heightFactor ||
      oldDelegate.frequency != frequency;
}
