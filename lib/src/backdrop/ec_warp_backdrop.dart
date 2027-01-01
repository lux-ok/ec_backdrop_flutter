// ec_warp_backdrop.dart

import 'package:flutter/widgets.dart';

import '../core/sim/ec_sim_warp.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// 3D perspective hyperspace warp-speed star-streak tunnel backdrop.
///
/// Projects stars in 3D space (`x / z`, `y / z`) from flat [Float64List]
/// buffers, stretching radial light streaks outward from the viewport center
/// into batched [Path] draw calls (one per color).
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.warp()
/// ```
///
/// ### High-speed neon hyperspace preset
/// ```dart
/// const EcBackdrop.warp(
///   starCount: 150,
///   colors: [Color(0xE6FFFFFF), Color(0xCC38BDF8), Color(0xB3C084FC)],
///   speed: 1.5,
///   streakLength: 1.4,
/// )
/// ```
///
/// Set [speed] to `0.0` for frozen hyperspace streaks with no active [Ticker].
class const EcWarpBackdrop({
  super.key,

  /// Number of 3D warp stars. Must be positive. Defaults to `110`.
  final int starCount = EcSimWarpDefaults.starCount,

  /// Color palette assigned across star streaks. If empty, nothing is painted.
  final List<Color> colors = const [
    Color(EcSimWarpDefaults.color0),
    Color(EcSimWarpDefaults.color1),
    Color(EcSimWarpDefaults.color2),
  ],

  /// Forward travel speed multiplier. Set to `0.0` for frozen streaks with no
  /// active [Ticker]. Defaults to `1.0`.
  final double speed = EcSimWarpDefaults.speed,

  /// Multiplier controlling the radial tail length of each star streak.
  /// Must be positive. Defaults to `1.0`.
  final double streakLength = EcSimWarpDefaults.streakLength,

  /// Stroke width of star streaks in logical pixels. Must be positive.
  /// Defaults to `1.5`.
  final double strokeWidth = EcSimWarpDefaults.strokeWidth,

  /// Deterministic random seed for 3D star coordinates and color assignment.
  /// Defaults to `131`.
  final int seed = EcSimWarpDefaults.seed,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = EcSimWarpDefaults.opacity,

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
    : assert(starCount > 0, 'starCount must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(streakLength > 0.0, 'streakLength must be positive.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcWarpBackdrop> createState() => _EcWarpBackdropState();
}

class _EcWarpBackdropState extends State<EcWarpBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  late final EcSimWarp _sim;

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
    _sim.reset(
      count: widget.starCount,
      colorCount: widget.colors.length,
      seed: widget.seed,
    );
    _repaint.notify();
  }

  @override
  void initState() {
    super.initState();
    _sim = EcSimWarp(
      count: widget.starCount,
      colorCount: widget.colors.length,
      seed: widget.seed,
    );
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcWarpBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.starCount != widget.starCount ||
        oldWidget.seed != widget.seed) {
      _sim.reallocate(
        count: widget.starCount,
        colorCount: widget.colors.length,
        seed: widget.seed,
      );
      _repaint.notify();
    } else if (oldWidget.colors.length != widget.colors.length) {
      _sim.reassignColors(widget.colors.length, widget.seed);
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
          painter: _EcWarpPainter(
            repaint: _repaint,
            sim: _sim,
            colors: ecScaleColorsOpacity(widget.colors, widget.opacity),
            streakLength: widget.streakLength,
            strokeWidth: widget.strokeWidth,
          ),
        ),
      ),
    ),
  );
}

class _EcWarpPainter extends CustomPainter {
  _EcWarpPainter({
    required this.repaint,
    required this.sim,
    required this.colors,
    required this.streakLength,
    required this.strokeWidth,
  }) : super(repaint: repaint);

  final EcBackdropRepaintNotifier repaint;
  final EcSimWarp sim;
  final List<Color> colors;
  final double streakLength;
  final double strokeWidth;

  final Path _path = Path();
  final Paint _paint = Paint()
    ..style = .stroke
    ..strokeCap = .round
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || colors.isEmpty) return;
    sim.computeFrame(
      width: size.width,
      height: size.height,
      streakLength: streakLength,
    );

    final n = sim.count;
    final headX = sim.headX;
    final headY = sim.headY;
    final tailX = sim.tailX;
    final tailY = sim.tailY;
    final visible = sim.visible;
    final colorIndex = sim.colorIndex;
    final cLen = colors.length;

    _paint.strokeWidth = strokeWidth;

    for (var c = 0; c < cLen; c++) {
      _path.reset();
      var hasAny = false;

      for (var i = 0; i < n; i++) {
        if (colorIndex[i] % cLen != c || visible[i] == 0) continue;
        hasAny = true;
        _path
          ..moveTo(tailX[i], tailY[i])
          ..lineTo(headX[i], headY[i]);
      }

      if (hasAny) {
        _paint.color = colors[c];
        canvas.drawPath(_path, _paint);
      }
    }
  }

  @override
  bool shouldRepaint(_EcWarpPainter oldDelegate) =>
      oldDelegate.repaint != repaint ||
      oldDelegate.sim != sim ||
      oldDelegate.colors != colors ||
      oldDelegate.streakLength != streakLength ||
      oldDelegate.strokeWidth != strokeWidth;
}
