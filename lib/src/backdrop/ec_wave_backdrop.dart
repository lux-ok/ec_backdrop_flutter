// ec_wave_backdrop.dart

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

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
    Color(0x4538BDF8),
    Color(0x38818CF8),
    Color(0x30C084FC),
  ],

  /// Horizontal wave phase speed multiplier. Must be `>= 0.0`. Set to `0.0`
  /// for static waves with no active [Ticker]. Defaults to `0.8`.
  final double speed = 0.8,

  /// Vertical crest amplitude in logical pixels. Must be `>= 0.0`.
  /// Defaults to `26.0`.
  final double amplitude = 26.0,

  /// Vertical height occupied by the wave baseline as a fraction of viewport
  /// height. Must be in `[0.0, 1.0]`. Defaults to `0.45`.
  final double heightFactor = 0.45,

  /// Number of primary wave cycles spanning the viewport width. Must be
  /// positive. Defaults to `1.5`.
  final double frequency = 1.5,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = 1.0,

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
  final ValueNotifier<double> _time = ValueNotifier<double>(0.0);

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
    _time.value += dt * widget.speed;
  }

  @override
  void onBackdropReset() {
    _time.value = 0.0;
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
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => buildBackdropLayer(
    () => RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(
          painter: _EcWavePainter(
            time: _time,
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
    required this.time,
    required this.colors,
    required this.amplitude,
    required this.heightFactor,
    required this.frequency,
  }) : super(repaint: time);

  final ValueNotifier<double> time;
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
    final baseY = size.height * (1.0 - heightFactor);
    final count = colors.length;
    _shaders = List<ui.Shader>.generate(count, (i) {
      final layerRatio = count > 1 ? i / (count - 1) : 0.0;
      final layerY = baseY + layerRatio * amplitude * 1.1;
      final layerAmp = amplitude * (0.75 + 0.35 * (1.0 - layerRatio));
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

    final t = time.value;
    final width = size.width;
    final height = size.height;
    final invWidth = 1.0 / width;
    final baseY = height * (1.0 - heightFactor);
    final step = math.max(6.0, width / 80.0);
    final count = colors.length;
    final shaders = _shaders!;

    for (var i = 0; i < count; i++) {
      final layerRatio = count > 1 ? i / (count - 1) : 0.0;
      final layerY = baseY + layerRatio * amplitude * 1.1;
      final layerAmp = amplitude * (0.75 + 0.35 * (1.0 - layerRatio));
      final layerFreq = frequency * (0.85 + i * 0.22);
      final layerSpeed = (i.isEven ? 1.0 : -0.8) * (1.0 + i * 0.25);
      final phase = t * layerSpeed + i * 1.4;
      final omega = math.pi * 2.0 * layerFreq;

      _path
        ..reset()
        ..moveTo(0.0, height);
      for (var x = 0.0; x <= width + step; x += step) {
        final nx = x * invWidth;
        final wave1 = math.sin(nx * omega + phase);
        final wave2 = math.sin(nx * omega * 0.5 - phase * 0.7) * 0.4;
        _path.lineTo(x, layerY + (wave1 + wave2) * layerAmp);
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
      oldDelegate.time != time ||
      oldDelegate.colors != colors ||
      oldDelegate.amplitude != amplitude ||
      oldDelegate.heightFactor != heightFactor ||
      oldDelegate.frequency != frequency;
}
