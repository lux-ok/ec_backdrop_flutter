// ec_snow_backdrop.dart

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../core/sim/ec_sim_snow.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Gently falling parallax snowflakes backdrop widget.
///
/// Stores flake state in flat SoA [Float64List] arrays and batches drawing via
/// `canvas.drawRawPoints` depth buckets with dual concentric translucent halos
/// for foreground flakes instead of `MaskFilter.blur`, driven by a
/// [ValueNotifier] repaint hook.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.snow()
/// ```
///
/// ### Heavy blizzard preset
/// ```dart
/// const EcBackdrop.snow(
///   flakeCount: 160,
///   color: Color(0xE6F8FAFC),
///   speed: 1.15,
///   wind: 0.75,
///   maxRadius: 3.6,
/// )
/// ```
///
/// Set [speed] to `0.0` for frozen snow with no active [Ticker].
class const EcSnowBackdrop({
  super.key,

  /// Number of snowflakes. Must be positive. Defaults to `80`.
  final int flakeCount = EcSimSnowDefaults.flakeCount,

  /// Base color of snowflakes (alpha is scaled by parallax depth).
  /// Defaults to translucent white.
  final Color color = const Color(EcSimSnowDefaults.color),

  /// Falling speed multiplier. Must be `>= 0.0`. Set to `0.0` for frozen snow
  /// with no active [Ticker]. Defaults to `0.6`.
  final double speed = EcSimSnowDefaults.speed,

  /// Horizontal wind drift factor (positive blows right, negative blows left).
  /// Defaults to `0.25`.
  final double wind = EcSimSnowDefaults.wind,

  /// Maximum radius of foreground snowflakes in logical pixels. Must be
  /// positive. Defaults to `3.2`.
  final double maxRadius = EcSimSnowDefaults.maxRadius,

  /// Deterministic random seed for flake placement, depth, and sway phases.
  /// Defaults to `13`.
  final int seed = EcSimSnowDefaults.seed,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = EcSimSnowDefaults.opacity,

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
    : assert(flakeCount > 0, 'flakeCount must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(maxRadius > 0.0, 'maxRadius must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcSnowBackdrop> createState() => _EcSnowBackdropState();
}

class _EcSnowBackdropState extends State<EcSnowBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  late EcSimSnow _sim;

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
    _sim = EcSimSnow(count: widget.flakeCount, seed: widget.seed);
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcSnowBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.flakeCount != widget.flakeCount ||
        oldWidget.seed != widget.seed) {
      _sim.reallocate(count: widget.flakeCount, seed: widget.seed);
      _repaint.notify();
    }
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
          painter: _EcSnowPainter(
            repaint: _repaint,
            sim: _sim,
            color: ecScaleColorOpacity(widget.color, widget.opacity),
            wind: widget.wind,
            maxRadius: widget.maxRadius,
            flakeCount: widget.flakeCount,
            seed: widget.seed,
          ),
        ),
      ),
    ),
  );
}

class _EcSnowPainter extends CustomPainter {
  _EcSnowPainter({
    required this.repaint,
    required this.sim,
    required this.color,
    required this.wind,
    required this.maxRadius,
    required this.flakeCount,
    required this.seed,
  }) : super(repaint: repaint) {
    final baseAlpha = color.a;
    _diameters = Float64List(EcSimSnow.bucketCount);
    _isForeground = Uint8List(EcSimSnow.bucketCount);
    _coreColors = List<Color>.filled(EcSimSnow.bucketCount, color);
    _midHaloColors = List<Color>.filled(EcSimSnow.bucketCount, color);
    _outerHaloColors = List<Color>.filled(EcSimSnow.bucketCount, color);

    for (var b = 0; b < EcSimSnow.bucketCount; b++) {
      final repDepth = EcSimSnow.bucketDepth(b);
      _diameters[b] = EcSimSnow.bucketDiameter(b, maxRadius);
      final alpha = (baseAlpha * (0.35 + 0.65 * repDepth)).clamp(0.0, 1.0);
      _coreColors[b] = color.withValues(alpha: alpha);
      if (EcSimSnow.isForegroundBucket(b)) {
        _isForeground[b] = 1;
        _midHaloColors[b] = color.withValues(
          alpha: (alpha * 0.38).clamp(0.0, 1.0),
        );
        _outerHaloColors[b] = color.withValues(
          alpha: (alpha * 0.20).clamp(0.0, 1.0),
        );
      }
    }
  }

  final EcBackdropRepaintNotifier repaint;
  final EcSimSnow sim;
  final Color color;
  final double wind;
  final double maxRadius;
  final int flakeCount;
  final int seed;

  final Paint _paint = Paint()
    ..strokeCap = .round
    ..isAntiAlias = true;
  late final Float64List _diameters;
  late final Uint8List _isForeground;
  late final List<Color> _coreColors;
  late final List<Color> _midHaloColors;
  late final List<Color> _outerHaloColors;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    sim.computeFrame(width: size.width, height: size.height, wind: wind);

    final bucketPoints = sim.bucketPoints;
    for (var b = 0; b < EcSimSnow.bucketCount; b++) {
      final buf = bucketPoints[b];
      if (buf.isEmpty) continue;
      final diameter = _diameters[b];

      // Replace MaskFilter.blur with dual concentric translucent halos.
      if (_isForeground[b] != 0) {
        _paint
          ..color = _outerHaloColors[b]
          ..strokeWidth = diameter * 1.9;
        canvas.drawRawPoints(ui.PointMode.points, buf, _paint);

        _paint
          ..color = _midHaloColors[b]
          ..strokeWidth = diameter * 1.4;
        canvas.drawRawPoints(ui.PointMode.points, buf, _paint);
      }

      _paint
        ..color = _coreColors[b]
        ..strokeWidth = diameter;
      canvas.drawRawPoints(ui.PointMode.points, buf, _paint);
    }
  }

  @override
  bool shouldRepaint(_EcSnowPainter oldDelegate) =>
      oldDelegate.repaint != repaint ||
      oldDelegate.sim != sim ||
      oldDelegate.color != color ||
      oldDelegate.wind != wind ||
      oldDelegate.maxRadius != maxRadius ||
      oldDelegate.flakeCount != flakeCount ||
      oldDelegate.seed != seed;
}
