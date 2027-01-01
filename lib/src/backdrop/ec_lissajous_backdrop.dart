// ec_lissajous_backdrop.dart

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Mathematical Lissajous / Harmonograph glowing silk-ribbon backdrop.
///
/// Evaluates stateless analytical parametric curves onto a reused [Path] and
/// [Paint], driven via a [ValueNotifier] repaint hook so animation frames
/// incur minimal CPU work and zero widget rebuilds.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.lissajous()
/// ```
///
/// ### Customizing harmonic ratios and ribbon colors
/// ```dart
/// const EcBackdrop.lissajous(
///   colors: [Color(0x9938BDF8), Color(0x88F472B6), Color(0x7AA78BFA)],
///   ribbonCount: 5,
///   freqX: 3.0,
///   freqY: 4.0,
///   strokeWidth: 1.8,
///   speed: 0.5,
/// )
/// ```
///
/// Set [speed] to `0.0` for static harmonic curves with no active [Ticker].
class const EcLissajousBackdrop({
  super.key,

  /// Color palette cycled across the layered harmonic ribbons. If empty,
  /// nothing is painted.
  final List<Color> colors = const [
    Color(0x8838BDF8),
    Color(0x7A818CF8),
    Color(0x6EC084FC),
  ],

  /// Number of phase-shifted ribbons to layer. Must be positive.
  /// Defaults to `4`.
  final int ribbonCount = 4,

  /// Horizontal harmonic frequency multiplier. Must be positive.
  /// Defaults to `3.0`.
  final double freqX = 3.0,

  /// Vertical harmonic frequency multiplier. Must be positive.
  /// Defaults to `2.0`.
  final double freqY = 2.0,

  /// Stroke width of each ribbon in logical pixels. Must be positive.
  /// Defaults to `1.6`.
  final double strokeWidth = 1.6,

  /// Phase drift speed multiplier. Set to `0.0` for static ribbons with no
  /// active [Ticker]. Defaults to `0.45`.
  final double speed = 0.45,

  /// Number of curve samples per ribbon. Higher values produce smoother
  /// high-frequency knots. Must be `>= 16`. Defaults to `180`.
  final int samples = 180,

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
    : assert(ribbonCount > 0, 'ribbonCount must be positive.'),
      assert(freqX > 0.0, 'freqX must be positive.'),
      assert(freqY > 0.0, 'freqY must be positive.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(samples >= 16, 'samples must be at least 16.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcLissajousBackdrop> createState() => _EcLissajousBackdropState();
}

class _EcLissajousBackdropState extends State<EcLissajousBackdrop>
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
  void didUpdateWidget(covariant EcLissajousBackdrop oldWidget) {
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
          painter: _EcLissajousPainter(
            time: _time,
            colors: ecScaleColorsOpacity(widget.colors, widget.opacity),
            ribbonCount: widget.ribbonCount,
            freqX: widget.freqX,
            freqY: widget.freqY,
            strokeWidth: widget.strokeWidth,
            samples: widget.samples,
          ),
        ),
      ),
    ),
  );
}

class _EcLissajousPainter extends CustomPainter {
  _EcLissajousPainter({
    required this.time,
    required this.colors,
    required this.ribbonCount,
    required this.freqX,
    required this.freqY,
    required this.strokeWidth,
    required this.samples,
  }) : super(repaint: time);

  final ValueNotifier<double> time;
  final List<Color> colors;
  final int ribbonCount;
  final double freqX;
  final double freqY;
  final double strokeWidth;
  final int samples;

  final Path _path = Path();
  final Paint _paint = Paint()
    ..style = .stroke
    ..strokeCap = .round
    ..strokeJoin = .round
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || colors.isEmpty) return;

    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final rx = size.width * 0.42;
    final ry = size.height * 0.42;
    final t = time.value;
    final step = (math.pi * 2.0) / samples;

    _paint.strokeWidth = strokeWidth;

    for (var r = 0; r < ribbonCount; r++) {
      final frac = ribbonCount == 1 ? 0.0 : r / (ribbonCount - 1);
      final phaseX = t * (0.7 + 0.15 * r) + r * 0.55;
      final phaseY = t * (0.5 + 0.12 * r) + r * 0.9 + math.pi * 0.25;
      final scale = 0.72 + 0.28 * (1.0 - frac * 0.5);
      final ax = rx * scale;
      final ay = ry * scale;

      _path.reset();
      for (var i = 0; i <= samples; i++) {
        final theta = i * step;
        final px = cx + math.sin(freqX * theta + phaseX) * ax;
        final py = cy + math.sin(freqY * theta + phaseY) * ay;
        if (i == 0) {
          _path.moveTo(px, py);
        } else {
          _path.lineTo(px, py);
        }
      }

      _paint.color = colors[r % colors.length];
      canvas.drawPath(_path, _paint);
    }
  }

  @override
  bool shouldRepaint(_EcLissajousPainter oldDelegate) =>
      oldDelegate.time != time ||
      oldDelegate.colors != colors ||
      oldDelegate.ribbonCount != ribbonCount ||
      oldDelegate.freqX != freqX ||
      oldDelegate.freqY != freqY ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.samples != samples;
}
