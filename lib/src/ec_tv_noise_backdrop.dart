// ec_tv_noise_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';

/// Vintage CRT television static noise and scanline backdrop widget.
///
/// Designed to be used as a decorative background (e.g., `EcDrawerScrim.background`,
/// `EcDrawer.background`, or `EcFlexItem.background`). Automatically stops its
/// internal [Ticker] when unmounted.
class const EcTvNoiseBackdrop({
  super.key,
  final double fps = 20.0,
  final double density = 1.0,
  final double pointSize = 1.6,
  final Color brightColor = const Color(0x40FFFFFF),
  final Color dimColor = const Color(0x38000000),
  final Color scanlineColor = const Color(0x18000000),
  final double scanlineSpacing = 3.0,
  final bool showScanlines = true,
}) extends StatefulWidget implements EcBackdrop {
  this
    : assert(fps >= 0.0, 'fps must be non-negative.'),
      assert(density > 0.0, 'density must be positive.'),
      assert(pointSize > 0.0, 'pointSize must be positive.'),
      assert(scanlineSpacing > 0.0, 'scanlineSpacing must be positive.');

  @override
  State<EcTvNoiseBackdrop> createState() => _EcTvNoiseBackdropState();
}

///
///
///
class _EcTvNoiseBackdropState extends State<EcTvNoiseBackdrop>
    with SingleTickerProviderStateMixin {
  Ticker? _ticker;
  int _seed = 0;
  Duration _lastUpdate = .zero;

  Duration get _frameInterval =>
      Duration(microseconds: (1000000 / widget.fps).round());

  void _syncTicker() {
    if (widget.fps == 0.0) {
      _ticker?.dispose();
      _ticker = null;
      return;
    }
    _ticker ??= createTicker((elapsed) {
      if (elapsed - _lastUpdate < _frameInterval) return;
      _lastUpdate = elapsed;
      setState(() => _seed++);
    })..start();
  }

  @override
  void initState() {
    super.initState();
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant EcTvNoiseBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fps != widget.fps) {
      _syncTicker();
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _EcTvNoisePainter(
      seed: _seed,
      density: widget.density,
      pointSize: widget.pointSize,
      brightColor: widget.brightColor,
      dimColor: widget.dimColor,
      scanlineColor: widget.scanlineColor,
      scanlineSpacing: widget.scanlineSpacing,
      showScanlines: widget.showScanlines,
    ),
  );
}

///
///
///
class const _EcTvNoisePainter({
  required final int seed,
  required final double density,
  required final double pointSize,
  required final Color brightColor,
  required final Color dimColor,
  required final Color scanlineColor,
  required final double scanlineSpacing,
  required final bool showScanlines,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(seed);
    final count = ((size.width * size.height) / 140 * density)
        .clamp(200, 6000)
        .toInt();

    final brightPoints = Float32List(count * 2);
    final dimPoints = Float32List(count * 2);

    for (var i = 0; i < count * 2; i += 2) {
      brightPoints[i] = rng.nextDouble() * size.width;
      brightPoints[i + 1] = rng.nextDouble() * size.height;
      dimPoints[i] = rng.nextDouble() * size.width;
      dimPoints[i + 1] = rng.nextDouble() * size.height;
    }

    canvas.drawRawPoints(
      ui.PointMode.points,
      brightPoints,
      Paint()
        ..color = brightColor
        ..strokeWidth = pointSize,
    );
    canvas.drawRawPoints(
      ui.PointMode.points,
      dimPoints,
      Paint()
        ..color = dimColor
        ..strokeWidth = pointSize,
    );

    if (showScanlines) {
      final scanPaint = Paint()
        ..color = scanlineColor
        ..strokeWidth = 1.0;
      for (var y = 0.0; y < size.height; y += scanlineSpacing) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), scanPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_EcTvNoisePainter oldDelegate) =>
      oldDelegate.seed != seed ||
      oldDelegate.density != density ||
      oldDelegate.pointSize != pointSize ||
      oldDelegate.brightColor != brightColor ||
      oldDelegate.dimColor != dimColor ||
      oldDelegate.scanlineColor != scanlineColor ||
      oldDelegate.scanlineSpacing != scanlineSpacing ||
      oldDelegate.showScanlines != showScanlines;
}
