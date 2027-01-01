// ec_petals_backdrop.dart

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../core/sim/ec_sim_petals.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

export '../core/sim/ec_sim_petals.dart' show EcPetalShape;

/// 3D tumbling falling petals / leaves backdrop with wind gusts.
///
/// Each petal tracks pitch, roll, and yaw angles in flat [Float64List] buffers
/// to project realistic 3D tumbling foreshortening onto a batched [Path] per
/// color—avoiding per-petal `canvas.save/rotate/restore` and GC churn.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.petals()
/// ```
///
/// ### Autumn leaves preset
/// ```dart
/// const EcBackdrop.petals(
///   petalCount: 36,
///   shape: .leaf,
///   colors: [Color(0xD9F97316), Color(0xCCF59E0B), Color(0xB3DC2626)],
///   petalSize: 11.0,
///   wind: 0.7,
/// )
/// ```
///
/// Set [speed] to `0.0` for frozen petals with no active [Ticker].
class const EcPetalsBackdrop({
  super.key,

  /// Number of falling petals. Must be positive. Defaults to `42`.
  final int petalCount = 42,

  /// Color palette assigned across petals. Built-in rendering batches all
  /// petals of the same color into one `canvas.drawPath` call per frame.
  /// If empty, nothing is painted.
  final List<Color> colors = const [
    Color(0xE6FBCFE8),
    Color(0xD9F9A8D4),
    Color(0xCCF472B6),
  ],

  /// Petal silhouette shape. See [EcPetalShape]. Defaults to
  /// [EcPetalShape.sakura].
  final EcPetalShape shape = .sakura,

  /// Base petal length in logical pixels before per-petal depth scaling.
  /// Must be positive. Defaults to `9.0`.
  final double petalSize = 9.0,

  /// Fall and tumble speed multiplier. Set to `0.0` for static petals with no
  /// active [Ticker]. Defaults to `1.0`.
  final double speed = 1.0,

  /// Horizontal wind strength (negative blows left, positive blows right).
  /// Defaults to `0.45`.
  final double wind = 0.45,

  /// Deterministic random seed for initial layout, tumble phases, and colors.
  /// Defaults to `37`.
  final int seed = 37,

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
    : assert(petalCount > 0, 'petalCount must be positive.'),
      assert(petalSize > 0.0, 'petalSize must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcPetalsBackdrop> createState() => _EcPetalsBackdropState();
}

class _EcPetalsBackdropState extends State<EcPetalsBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  late final EcSimPetals _sim;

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
    _sim.step(dt: dt, speed: widget.speed, wind: widget.wind);
    _repaint.notify();
  }

  @override
  void onBackdropReset() {
    _sim.reallocate(
      count: widget.petalCount,
      colorCount: widget.colors.length,
      seed: widget.seed,
    );
    _repaint.notify();
  }

  @override
  void initState() {
    super.initState();
    _sim = EcSimPetals(
      count: widget.petalCount,
      colorCount: widget.colors.length,
      seed: widget.seed,
    );
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcPetalsBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.petalCount != widget.petalCount ||
        oldWidget.seed != widget.seed) {
      _sim.reallocate(
        count: widget.petalCount,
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
          painter: _EcPetalsPainter(
            repaint: _repaint,
            sim: _sim,
            colors: ecScaleColorsOpacity(widget.colors, widget.opacity),
            shape: widget.shape,
            petalSize: widget.petalSize,
          ),
        ),
      ),
    ),
  );
}

class _EcPetalsPainter extends CustomPainter {
  _EcPetalsPainter({
    required this.repaint,
    required this.sim,
    required this.colors,
    required this.shape,
    required this.petalSize,
  }) : super(repaint: repaint);

  final EcBackdropRepaintNotifier repaint;
  final EcSimPetals sim;
  final List<Color> colors;
  final EcPetalShape shape;
  final double petalSize;

  final Path _path = Path();
  final Paint _paint = Paint()
    ..style = .fill
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || colors.isEmpty) return;
    sim.ensureSize(size.width, size.height);

    final n = sim.count;
    final x = sim.x;
    final y = sim.y;
    final depth = sim.depth;
    final yaw = sim.yaw;
    final pitch = sim.pitch;
    final colorIndex = sim.colorIndex;
    final cLen = colors.length;

    for (var c = 0; c < cLen; c++) {
      _path.reset();
      var hasAny = false;

      for (var i = 0; i < n; i++) {
        if (colorIndex[i] % cLen != c) continue;
        hasAny = true;

        final px = x[i];
        final py = y[i];
        final s = petalSize * (0.55 + 0.65 * depth[i]);
        final cy = math.cos(yaw[i]);
        final sy = math.sin(yaw[i]);
        // 3D pitch foreshortening along the petal's width axis (clamped so it
        // never collapses to a zero-width degenerate sliver).
        final tilt = math.cos(pitch[i]);
        final widthScale = tilt >= 0.0
            ? (0.18 + 0.82 * tilt)
            : (-0.18 + 0.82 * tilt);

        // Local +X = (cy, sy), local +Y (foreshortened) = (-sy * widthScale, cy * widthScale)
        final fx = cy;
        final fy = sy;
        final rx = -sy * widthScale;
        final ry = cy * widthScale;

        switch (shape) {
          case .sakura:
            _addSakura(_path, px, py, fx, fy, rx, ry, s);
          case .leaf:
            _addLeaf(_path, px, py, fx, fy, rx, ry, s);
          case .diamond:
            _addDiamond(_path, px, py, fx, fy, rx, ry, s);
        }
      }

      if (hasAny) {
        _paint.color = colors[c];
        canvas.drawPath(_path, _paint);
      }
    }
  }

  static void _addSakura(
    Path path,
    double px,
    double py,
    double fx,
    double fy,
    double rx,
    double ry,
    double s,
  ) {
    final baseX = px - fx * (0.65 * s);
    final baseY = py - fy * (0.65 * s);
    final notchX = px + fx * (0.48 * s);
    final notchY = py + fy * (0.48 * s);

    path
      ..moveTo(baseX, baseY)
      ..quadraticBezierTo(
        px + fx * (0.15 * s) + rx * (0.68 * s),
        py + fy * (0.15 * s) + ry * (0.68 * s),
        px + fx * (0.72 * s) + rx * (0.22 * s),
        py + fy * (0.72 * s) + ry * (0.22 * s),
      )
      ..lineTo(notchX, notchY)
      ..lineTo(
        px + fx * (0.72 * s) - rx * (0.22 * s),
        py + fy * (0.72 * s) - ry * (0.22 * s),
      )
      ..quadraticBezierTo(
        px + fx * (0.15 * s) - rx * (0.68 * s),
        py + fy * (0.15 * s) - ry * (0.68 * s),
        baseX,
        baseY,
      )
      ..close();
  }

  static void _addLeaf(
    Path path,
    double px,
    double py,
    double fx,
    double fy,
    double rx,
    double ry,
    double s,
  ) {
    final stemX = px - fx * (0.8 * s);
    final stemY = py - fy * (0.8 * s);
    final tipX = px + fx * (0.85 * s);
    final tipY = py + fy * (0.85 * s);

    path
      ..moveTo(stemX, stemY)
      ..quadraticBezierTo(
        px + fx * (0.05 * s) + rx * (0.58 * s),
        py + fy * (0.05 * s) + ry * (0.58 * s),
        tipX,
        tipY,
      )
      ..quadraticBezierTo(
        px + fx * (0.05 * s) - rx * (0.58 * s),
        py + fy * (0.05 * s) - ry * (0.58 * s),
        stemX,
        stemY,
      )
      ..close();
  }

  static void _addDiamond(
    Path path,
    double px,
    double py,
    double fx,
    double fy,
    double rx,
    double ry,
    double s,
  ) {
    path
      ..moveTo(px + fx * (0.78 * s), py + fy * (0.78 * s))
      ..lineTo(px + rx * (0.48 * s), py + ry * (0.48 * s))
      ..lineTo(px - fx * (0.78 * s), py - fy * (0.78 * s))
      ..lineTo(px - rx * (0.48 * s), py - ry * (0.48 * s))
      ..close();
  }

  @override
  bool shouldRepaint(_EcPetalsPainter oldDelegate) =>
      oldDelegate.repaint != repaint ||
      oldDelegate.sim != sim ||
      oldDelegate.colors != colors ||
      oldDelegate.shape != shape ||
      oldDelegate.petalSize != petalSize;
}
