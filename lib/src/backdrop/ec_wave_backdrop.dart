// ec_wave_backdrop.dart

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../core/sim/ec_sim_wave.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Layered translucent fluid sine-wave backdrop widget.
///
/// Reuses a single [Path], [Paint], and size-cached vertical gradient shaders
/// driven via a [ValueNotifier] repaint hook so animation frames incur minimal
/// CPU work and zero widget rebuilds.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.wave()
/// ```
///
/// ### Ocean horizon preset
/// ```dart
/// const EcBackdrop.wave(
///   colors: [Color(0x520EA5E9), Color(0x402563EB), Color(0x331D4ED8)],
///   speed: 0.65,
///   amplitude: 32.0,
///   heightFactor: 0.5,
///   frequency: 1.25,
/// )
/// ```
///
/// Set [speed] to `0.0` for static waves with no active [Ticker].
class const EcWaveBackdrop({
  super.key,

  /// Color palette for the layered waves from back to front. If empty, nothing
  /// is painted.
  final List<Color> colors = const [
    Color(EcSimWaveDefaults.color0),
    Color(EcSimWaveDefaults.color1),
    Color(EcSimWaveDefaults.color2),
  ],

  /// Horizontal wave phase speed multiplier. Must be `>= 0.0`. Set to `0.0`
  /// for static waves with no active [Ticker]. Defaults to `0.8`.
  final double speed = EcSimWaveDefaults.speed,

  /// Vertical crest amplitude in logical pixels. Must be `>= 0.0`.
  /// Defaults to `26.0`.
  final double amplitude = EcSimWaveDefaults.amplitude,

  /// Vertical height occupied by the wave baseline as a fraction of viewport
  /// height. Must be in `[0.0, 1.0]`. Defaults to `0.45`.
  final double heightFactor = EcSimWaveDefaults.heightFactor,

  /// Number of primary wave cycles spanning the viewport width. Must be
  /// positive. Defaults to `1.5`.
  final double frequency = EcSimWaveDefaults.frequency,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = EcSimWaveDefaults.opacity,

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
    : assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(amplitude >= 0.0, 'amplitude must be non-negative.'),
      assert(
        heightFactor >= 0.0 && heightFactor <= 1.0,
        'heightFactor must be between 0.0 and 1.0.',
      ),
      assert(frequency > 0.0, 'frequency must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcWaveBackdrop> createState() => _EcWaveBackdropState();
}

class _EcWaveBackdropState extends State<EcWaveBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  final EcSimWave _sim = EcSimWave();

  @override
  EcBackdropController? get backdropController => widget.controller;

  @override
  bool get backdropAutoStart => widget.autoStart;

  @override
  bool get backdropHasActiveRate => widget.speed > 0.0;

  @override
  double get backdropOpacity => widget.opacity;

  @override
  Duration get backdropFadeInDuration => widget.fadeInDuration;

  @override
  Duration get backdropFadeOutDuration => widget.fadeOutDuration;

  @override
  void onBackdropTick(double dt) {
    _sim.step(dt, speed: widget.speed);
    _repaint.notify();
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
  void didUpdateWidget(covariant EcWaveBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    updateBackdropPlayback(
      oldController: oldWidget.controller,
      oldAutoStart: oldWidget.autoStart,
      rateChanged:
          oldWidget.speed != widget.speed ||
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
          painter: _EcWavePainter(
            repaint: _repaint,
            sim: _sim,
            colors: ecScaleColorsOpacity(widget.colors, widget.opacity),
            amplitude: widget.amplitude,
            heightFactor: widget.heightFactor,
            frequency: widget.frequency,
          ),
        ),
      ),
    ),
  );
}

class _EcWavePainter extends CustomPainter {
  _EcWavePainter({
    required this.repaint,
    required this.sim,
    required this.colors,
    required this.amplitude,
    required this.heightFactor,
    required this.frequency,
  }) : super(repaint: repaint);

  final EcBackdropRepaintNotifier repaint;
  final EcSimWave sim;
  final List<Color> colors;
  final double amplitude;
  final double heightFactor;
  final double frequency;

  final Path _path = Path();
  final Paint _paint = Paint()..isAntiAlias = true;
  Size _cachedSize = Size.zero;
  List<ui.Shader>? _shaders;

  void _ensureShaders(Size size) {
    if (_cachedSize == size && _shaders != null) return;
    _cachedSize = size;
    final count = colors.length;
    _shaders = List<ui.Shader>.generate(count, (i) {
      final layerY = EcSimWave.layerBaselineY(
        height: size.height,
        heightFactor: heightFactor,
        amplitude: amplitude,
        layerIndex: i,
        layerCount: count,
      );
      final layerAmp = EcSimWave.layerAmplitude(
        amplitude: amplitude,
        layerIndex: i,
        layerCount: count,
      );
      final topY = layerY - layerAmp;
      final c = colors[i];
      return ui.Gradient.linear(
        Offset(0.0, topY),
        Offset(0.0, topY + size.height),
        [c, c.withValues(alpha: (c.a * 0.25).clamp(0.0, 1.0))],
      );
    }, growable: false);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || colors.isEmpty) return;
    _ensureShaders(size);

    sim.computeFrame(
      width: size.width,
      height: size.height,
      layerCount: colors.length,
      amplitude: amplitude,
      heightFactor: heightFactor,
      frequency: frequency,
    );

    final width = size.width;
    final height = size.height;
    final count = sim.layerCount;
    final samples = sim.sampleCount;
    final wx = sim.waveX;
    final wy = sim.waveY;
    final shaders = _shaders!;

    for (var i = 0; i < count; i++) {
      final base = i * samples;
      _path
        ..reset()
        ..moveTo(0.0, height);
      for (var s = 0; s < samples; s++) {
        _path.lineTo(wx[base + s], wy[base + s]);
      }
      _path
        ..lineTo(width, height)
        ..close();

      _paint.shader = shaders[i];
      canvas.drawPath(_path, _paint);
    }
  }

  @override
  bool shouldRepaint(_EcWavePainter oldDelegate) =>
      oldDelegate.repaint != repaint ||
      oldDelegate.sim != sim ||
      oldDelegate.colors != colors ||
      oldDelegate.amplitude != amplitude ||
      oldDelegate.heightFactor != heightFactor ||
      oldDelegate.frequency != frequency;
}
