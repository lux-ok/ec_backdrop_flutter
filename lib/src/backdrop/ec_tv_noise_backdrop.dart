// ec_tv_noise_backdrop.dart

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../core/sim/ec_sim_tv_noise.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Vintage CRT television static noise and scanline backdrop widget.
///
/// Reuses pre-allocated [Float32List] point buffers, a cached scanline [Path],
/// and a zero-allocation xorshift32 PRNG driven by a [ValueNotifier] repaint
/// hook so animation frames incur minimal GC churn and zero widget rebuilds.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.tvNoise()
/// ```
///
/// ### Subtle film-grain preset without scanlines
/// ```dart
/// const EcBackdrop.tvNoise(
///   fps: 12.0,
///   density: 0.45,
///   pointSize: 1.2,
///   brightColor: Color(0x26FFFFFF),
///   dimColor: Color(0x1F000000),
///   showScanlines: false,
/// )
/// ```
///
/// Set [fps] to `0.0` for static noise with no active [Ticker].
class const EcTvNoiseBackdrop({
  super.key,

  /// Target noise refresh rate in frames per second. Must be `>= 0.0`.
  /// Set to `0.0` for static noise with no active [Ticker]. Defaults to `20.0`.
  final double fps = EcSimTvNoiseDefaults.fps,

  /// Noise point density multiplier relative to viewport area. Must be
  /// positive. Defaults to `1.0`.
  final double density = EcSimTvNoiseDefaults.density,

  /// Diameter of each noise speck in logical pixels. Must be positive.
  /// Defaults to `1.6`.
  final double pointSize = EcSimTvNoiseDefaults.pointSize,

  /// Color of bright static speckles. Defaults to translucent white.
  final Color brightColor = const Color(EcSimTvNoiseDefaults.brightColor),

  /// Color of dark static speckles. Defaults to translucent black.
  final Color dimColor = const Color(EcSimTvNoiseDefaults.dimColor),

  /// Color of horizontal CRT scanlines when [showScanlines] is `true`.
  /// Defaults to subtle translucent black.
  final Color scanlineColor = const Color(EcSimTvNoiseDefaults.scanlineColor),

  /// Vertical distance between consecutive scanlines in logical pixels.
  /// Must be positive. Defaults to `3.0`.
  final double scanlineSpacing = EcSimTvNoiseDefaults.scanlineSpacing,

  /// Whether to draw horizontal CRT scanlines over the noise.
  /// Defaults to `true`.
  final bool showScanlines = EcSimTvNoiseDefaults.showScanlines,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = EcSimTvNoiseDefaults.opacity,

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
    : assert(fps >= 0.0, 'fps must be non-negative.'),
      assert(density > 0.0, 'density must be positive.'),
      assert(pointSize > 0.0, 'pointSize must be positive.'),
      assert(scanlineSpacing > 0.0, 'scanlineSpacing must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcTvNoiseBackdrop> createState() => _EcTvNoiseBackdropState();
}

class _EcTvNoiseBackdropState extends State<EcTvNoiseBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  final EcSimTvNoise _sim = EcSimTvNoise();

  @override
  EcBackdropController? get backdropController => widget.controller;

  @override
  bool get backdropAutoStart => widget.autoStart;

  @override
  bool get backdropHasActiveRate => widget.fps > 0.0;

  @override
  double get backdropOpacity => widget.opacity;

  @override
  Duration get backdropFadeInDuration => widget.fadeInDuration;

  @override
  Duration get backdropFadeOutDuration => widget.fadeOutDuration;

  @override
  void onBackdropTick(double dt) {
    if (_sim.step(dt, fps: widget.fps)) {
      _repaint.notify();
    }
  }

  @override
  void onBackdropReset() {
    _sim.reset();
    _repaint.notify();
  }

  @override
  void initState() {
    super.initState();
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcTvNoiseBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    updateBackdropPlayback(
      oldController: oldWidget.controller,
      oldAutoStart: oldWidget.autoStart,
      rateChanged:
          oldWidget.fps != widget.fps ||
          (oldWidget.opacity > 0.0) != (widget.opacity > 0.0),
    );
  }

  @override
  void dispose() {
    disposeBackdropPlayback();
    _repaint.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => buildBackdropLayer(
    () => RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(
          painter: _EcTvNoisePainter(
            repaint: _repaint,
            sim: _sim,
            density: widget.density,
            pointSize: widget.pointSize,
            brightColor: ecScaleColorOpacity(
              widget.brightColor,
              widget.opacity,
            ),
            dimColor: ecScaleColorOpacity(widget.dimColor, widget.opacity),
            scanlineColor: ecScaleColorOpacity(
              widget.scanlineColor,
              widget.opacity,
            ),
            scanlineSpacing: widget.scanlineSpacing,
            showScanlines: widget.showScanlines,
          ),
        ),
      ),
    ),
  );
}

class _EcTvNoisePainter extends CustomPainter {
  _EcTvNoisePainter({
    required this.repaint,
    required this.sim,
    required this.density,
    required this.pointSize,
    required this.brightColor,
    required this.dimColor,
    required this.scanlineColor,
    required this.scanlineSpacing,
    required this.showScanlines,
  }) : super(repaint: repaint) {
    _brightPaint
      ..color = brightColor
      ..strokeWidth = pointSize;
    _dimPaint
      ..color = dimColor
      ..strokeWidth = pointSize;
    _scanlinePaint.color = scanlineColor;
  }

  final EcBackdropRepaintNotifier repaint;
  final EcSimTvNoise sim;
  final double density;
  final double pointSize;
  final Color brightColor;
  final Color dimColor;
  final Color scanlineColor;
  final double scanlineSpacing;
  final bool showScanlines;

  final Paint _brightPaint = Paint();
  final Paint _dimPaint = Paint();
  final Paint _scanlinePaint = Paint()
    ..style = .stroke
    ..strokeWidth = 1.0;
  final Path _scanlinePath = Path();
  Size _cachedScanlineSize = Size.zero;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    sim.computeFrame(width: size.width, height: size.height, density: density);

    canvas.drawRawPoints(ui.PointMode.points, sim.brightPoints, _brightPaint);
    canvas.drawRawPoints(ui.PointMode.points, sim.dimPoints, _dimPaint);

    if (showScanlines) {
      if (_cachedScanlineSize != size) {
        _cachedScanlineSize = size;
        _scanlinePath.reset();
        for (var y = 0.0; y < size.height; y += scanlineSpacing) {
          _scanlinePath
            ..moveTo(0.0, y)
            ..lineTo(size.width, y);
        }
      }
      canvas.drawPath(_scanlinePath, _scanlinePaint);
    }
  }

  @override
  bool shouldRepaint(_EcTvNoisePainter oldDelegate) =>
      oldDelegate.repaint != repaint ||
      oldDelegate.sim != sim ||
      oldDelegate.density != density ||
      oldDelegate.pointSize != pointSize ||
      oldDelegate.brightColor != brightColor ||
      oldDelegate.dimColor != dimColor ||
      oldDelegate.scanlineColor != scanlineColor ||
      oldDelegate.scanlineSpacing != scanlineSpacing ||
      oldDelegate.showScanlines != showScanlines;
}
