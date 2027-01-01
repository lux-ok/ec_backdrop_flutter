// ec_aurora_backdrop.dart

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../core/sim/ec_sim_aurora.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Soft drifting aurora / ambient mesh-glow backdrop widget.
///
/// Renders cached radial-gradient glow orbs translated along smooth Lissajous
/// orbits via a [ValueNotifier] repaint hook, avoiding per-frame widget
/// rebuilds and expensive `MaskFilter.blur` passes.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.aurora()
/// ```
///
/// ### Warm sunset glow preset
/// ```dart
/// const EcBackdrop.aurora(
///   colors: [Color(0xFFF97316), Color(0xFFEC4899), Color(0xFFFACC15)],
///   opacity: 0.28,
///   speed: 0.45,
///   blurSigma: 64.0,
/// )
/// ```
///
/// Set [speed] to `0.0` for a static ambient glow with no active [Ticker].
class const EcAuroraBackdrop({
  super.key,

  /// Color palette for the drifting glow orbs. If empty, nothing is painted.
  final List<Color> colors = const [
    Color(EcSimAuroraDefaults.color0),
    Color(EcSimAuroraDefaults.color1),
    Color(EcSimAuroraDefaults.color2),
  ],

  /// Global opacity multiplier applied to every orb color. Must be in
  /// `[0.0, 1.0]`. Defaults to `0.35`.
  @override final double opacity = EcSimAuroraDefaults.opacity,

  /// Orbital drift speed multiplier. Must be `>= 0.0`. Set to `0.0` for a
  /// static ambient glow with no active [Ticker]. Defaults to `0.6`.
  final double speed = EcSimAuroraDefaults.speed,

  /// Soft feather radius controlling the radial-gradient falloff around each
  /// orb. Must be `>= 0.0`. Set to `0.0` for crisp solid discs.
  /// Defaults to `56.0`.
  final double blurSigma = EcSimAuroraDefaults.blurSigma,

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
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  final EcSimAurora _sim = EcSimAurora();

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
  void didUpdateWidget(covariant EcAuroraBackdrop oldWidget) {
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
          painter: _EcAuroraPainter(
            repaint: _repaint,
            sim: _sim,
            colors: widget.colors,
            opacity: widget.opacity,
            blurSigma: widget.blurSigma,
          ),
        ),
      ),
    ),
  );
}

class _EcAuroraPainter extends CustomPainter {
  _EcAuroraPainter({
    required this.repaint,
    required this.sim,
    required this.colors,
    required this.opacity,
    required this.blurSigma,
  }) : super(repaint: repaint) {
    _solidColors = ecScaleColorsOpacity(colors, opacity);
  }

  final EcBackdropRepaintNotifier repaint;
  final EcSimAurora sim;
  final List<Color> colors;
  final double opacity;
  final double blurSigma;

  late final List<Color> _solidColors;
  final Paint _paint = Paint()..isAntiAlias = true;
  Size _cachedSize = Size.zero;
  List<ui.Shader>? _shaders;
  double _cachedGlowRadius = 0.0;

  void _ensureShaders(Size size, double orbRadius) {
    if (_cachedSize == size && _shaders != null) return;
    _cachedSize = size;
    final glowRadius = EcSimAurora.glowRadiusFor(orbRadius, blurSigma);
    _cachedGlowRadius = glowRadius;
    final stops = EcSimAurora.gradientStops(orbRadius, blurSigma);
    const mult = EcSimAuroraDefaults.gradientAlphaMultipliers;

    _shaders = List<ui.Shader>.generate(colors.length, (i) {
      final base = _solidColors[i];
      final a = base.a;
      return ui.Gradient.radial(Offset.zero, glowRadius, [
        base,
        base.withValues(alpha: (a * mult[1]).clamp(0.0, 1.0)),
        base.withValues(alpha: (a * mult[2]).clamp(0.0, 1.0)),
        base.withValues(alpha: (a * mult[3]).clamp(0.0, 1.0)),
        base.withValues(alpha: mult[4]),
      ], stops);
    }, growable: false);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || colors.isEmpty || opacity == 0.0) return;

    sim.computeFrame(
      width: size.width,
      height: size.height,
      count: colors.length,
    );
    final orbRadius = sim.orbRadius;
    final count = sim.orbCount;
    final orbX = sim.orbX;
    final orbY = sim.orbY;

    if (blurSigma > 0.0) {
      _ensureShaders(size, orbRadius);
    }

    canvas.save();
    var prevX = 0.0;
    var prevY = 0.0;
    for (var i = 0; i < count; i++) {
      final cx = orbX[i];
      final cy = orbY[i];
      canvas.translate(cx - prevX, cy - prevY);
      prevX = cx;
      prevY = cy;

      if (blurSigma > 0.0) {
        _paint.shader = _shaders![i];
        canvas.drawCircle(Offset.zero, _cachedGlowRadius, _paint);
      } else {
        _paint
          ..shader = null
          ..color = _solidColors[i];
        canvas.drawCircle(Offset.zero, orbRadius, _paint);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_EcAuroraPainter oldDelegate) =>
      oldDelegate.repaint != repaint ||
      oldDelegate.sim != sim ||
      oldDelegate.colors != colors ||
      oldDelegate.opacity != opacity ||
      oldDelegate.blurSigma != blurSigma;
}
