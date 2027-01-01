// ec_warp_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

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
  final int starCount = 110,

  /// Color palette assigned across star streaks. If empty, nothing is painted.
  final List<Color> colors = const [
    Color(0xE6FFFFFF),
    Color(0xCC93C5FD),
    Color(0xB3C4B5FD),
  ],

  /// Forward travel speed multiplier. Set to `0.0` for frozen streaks with no
  /// active [Ticker]. Defaults to `1.0`.
  final double speed = 1.0,

  /// Multiplier controlling the radial tail length of each star streak.
  /// Must be positive. Defaults to `1.0`.
  final double streakLength = 1.0,

  /// Stroke width of star streaks in logical pixels. Must be positive.
  /// Defaults to `1.5`.
  final double strokeWidth = 1.5,

  /// Deterministic random seed for 3D star coordinates and color assignment.
  /// Defaults to `131`.
  final int seed = 131,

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
  late final _WarpSim _sim;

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
    _sim.step(dt: dt, speed: widget.speed);
  }

  @override
  void onBackdropReset() {
    _sim.reallocate(
      count: widget.starCount,
      colorCount: widget.colors.length,
      seed: widget.seed,
    );
  }

  @override
  void initState() {
    super.initState();
    _sim = _WarpSim(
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
    } else if (oldWidget.colors.length != widget.colors.length) {
      _sim.reassignColors(widget.colors.length, widget.seed);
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
    _sim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => buildBackdropLayer(
    () => RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(
          painter: _EcWarpPainter(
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

class _WarpSim extends ChangeNotifier {
  _WarpSim({required int count, required int colorCount, required int seed}) {
    _initBuffers(count, colorCount, seed);
  }

  late int count;
  late math.Random _rng;
  late Float64List x;
  late Float64List y;
  late Float64List z;
  late Uint16List colorIndex;

  void _initBuffers(int n, int colorCount, int seed) {
    count = n;
    _rng = math.Random(seed);
    x = Float64List(n);
    y = Float64List(n);
    z = Float64List(n);
    colorIndex = Uint16List(n);

    for (var i = 0; i < n; i++) {
      _respawn(i, randomZ: true);
      colorIndex[i] = colorCount > 0 ? _rng.nextInt(colorCount) : 0;
    }
  }

  void _respawn(int i, {required bool randomZ}) {
    // Avoid dead center so stars always streak radially outward.
    var sx = _rng.nextDouble() * 2.0 - 1.0;
    var sy = _rng.nextDouble() * 2.0 - 1.0;
    if (sx.abs() < 0.05 && sy.abs() < 0.05) {
      sx = sx >= 0.0 ? 0.08 : -0.08;
    }
    x[i] = sx;
    y[i] = sy;
    z[i] = randomZ ? (0.08 + _rng.nextDouble() * 0.92) : 1.0;
  }

  void reallocate({
    required int count,
    required int colorCount,
    required int seed,
  }) {
    _initBuffers(count, colorCount, seed);
    notifyListeners();
  }

  void reassignColors(int colorCount, int seed) {
    final rng = math.Random(seed ^ 0x27D4EB2D);
    for (var i = 0; i < count; i++) {
      colorIndex[i] = colorCount > 0 ? rng.nextInt(colorCount) : 0;
    }
    notifyListeners();
  }

  void step({required double dt, required double speed}) {
    final dz = dt * 0.55 * speed;
    for (var i = 0; i < count; i++) {
      final nz = z[i] - dz;
      if (nz <= 0.04) {
        _respawn(i, randomZ: false);
      } else {
        z[i] = nz;
      }
    }
    notifyListeners();
  }
}

class _EcWarpPainter extends CustomPainter {
  _EcWarpPainter({
    required this.sim,
    required this.colors,
    required this.streakLength,
    required this.strokeWidth,
  }) : super(repaint: sim);

  final _WarpSim sim;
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

    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final focal = math.min(size.width, size.height) * 0.52;
    final n = sim.count;
    final x = sim.x;
    final y = sim.y;
    final z = sim.z;
    final colorIndex = sim.colorIndex;
    final cLen = colors.length;
    final tailOffset = 0.065 * streakLength;

    _paint.strokeWidth = strokeWidth;

    for (var c = 0; c < cLen; c++) {
      _path.reset();
      var hasAny = false;

      for (var i = 0; i < n; i++) {
        if (colorIndex[i] % cLen != c) continue;
        final zi = z[i];
        final prevZ = (zi + tailOffset).clamp(0.05, 1.2);
        final headX = cx + (x[i] / zi) * focal;
        final headY = cy + (y[i] / zi) * focal;
        final tailX = cx + (x[i] / prevZ) * focal;
        final tailY = cy + (y[i] / prevZ) * focal;

        if (headX < -40.0 ||
            headX > size.width + 40.0 ||
            headY < -40.0 ||
            headY > size.height + 40.0) {
          continue;
        }
        hasAny = true;
        _path
          ..moveTo(tailX, tailY)
          ..lineTo(headX, headY);
      }

      if (hasAny) {
        _paint.color = colors[c];
        canvas.drawPath(_path, _paint);
      }
    }
  }

  @override
  bool shouldRepaint(_EcWarpPainter oldDelegate) =>
      oldDelegate.sim != sim ||
      oldDelegate.colors != colors ||
      oldDelegate.streakLength != streakLength ||
      oldDelegate.strokeWidth != strokeWidth;
}
