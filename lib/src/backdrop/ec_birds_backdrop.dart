// ec_birds_backdrop.dart

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../core/sim/ec_sim_birds.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

export '../core/sim/ec_sim_birds.dart' show EcBirdShape, EcBirdsBoundary;

/// Custom bird drawing callback for [EcBirdsBackdrop].
///
/// The [canvas] is already translated to the bird's position and rotated so
/// that `+X` points along the bird's flight direction. [size] is the bird's
/// scaled radius/length in logical pixels, [flap] oscillates in `[-1.0, 1.0]`
/// for wing animation, and [paint] is pre-configured with the bird's color.
typedef EcBirdPainter = void Function(
  Canvas canvas,
  double size,
  double flap,
  Paint paint,
);

/// Flocking birds backdrop powered by a zero-allocation SoA Boids simulation.
///
/// Uses flat [Float64List] / [Int32List] buffers, an automatic spatial hash
/// grid for large flocks (`> 48` birds), batched [Path] rendering, and a
/// [ChangeNotifier] repaint hook so animation frames avoid widget rebuilds and
/// per-frame GC churn.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.birds()
/// ```
///
/// ### Customizing colors, shape, and flock behavior
/// ```dart
/// const EcBackdrop.birds(
///   birdCount: 80,
///   colors: [Color(0xD91E293B), Color(0xBF334155), Color(0x99475569)],
///   shape: .swift,
///   boundary: .softTurn,
///   birdSize: 12.0,
///   speed: 1.2,
///   flapSpeed: 9.0,
/// )
/// ```
///
/// ### Custom bird shape with [birdPainter]
/// When [birdPainter] is provided, it overrides [shape]. The [Canvas] is
/// pre-translated to each bird's center and rotated so `+X` points forward:
/// ```dart
/// EcBackdrop.birds(
///   birdCount: 40,
///   colors: const [Color(0xE6F59E0B), Color(0xCCEF4444)],
///   birdPainter: (canvas, size, flap, paint) {
///     final wingY = size * (0.9 - 0.25 * flap.abs());
///     final path = Path()
///       ..moveTo(size * 0.8, 0)
///       ..lineTo(-size * 0.5, wingY)
///       ..lineTo(-size * 0.2, 0)
///       ..lineTo(-size * 0.5, -wingY)
///       ..close();
///     canvas.drawPath(path, paint);
///   },
/// )
/// ```
///
/// Set both [speed] and [flapSpeed] to `0.0` for frozen birds with no active
/// [Ticker].
class const EcBirdsBackdrop({
  super.key,

  /// Number of birds in the flock. Must be positive.
  ///
  /// Flocks with more than 48 birds automatically switch to a zero-allocation
  /// spatial hash grid for neighbor queries. Defaults to `48`.
  final int birdCount = EcSimBirdsDefaults.birdCount,

  /// Color palette assigned across birds in the flock.
  ///
  /// Pass a single-element list for uniform color, or multiple colors for
  /// visual depth. Built-in shapes batch all birds of the same color into a
  /// single `canvas.drawPath` call per frame. If empty, nothing is painted.
  final List<Color> colors = const [
    Color(EcSimBirdsDefaults.color0),
    Color(EcSimBirdsDefaults.color1),
    Color(EcSimBirdsDefaults.color2),
  ],

  /// Built-in animated bird silhouette used when [birdPainter] is `null`.
  ///
  /// See [EcBirdShape] for available presets (`silhouette`, `swift`,
  /// `origami`, `dart`). Defaults to [EcBirdShape.silhouette].
  final EcBirdShape shape = EcSimBirdsDefaults.shape,

  /// Optional custom drawing callback that overrides [shape].
  ///
  /// See [EcBirdPainter] for coordinate space and parameter details.
  final EcBirdPainter? birdPainter,

  /// Edge behavior when birds reach the viewport boundary.
  ///
  /// Use [EcBirdsBoundary.softTurn] (default) for natural circling inside the
  /// viewport, or [EcBirdsBoundary.wrap] for seamless edge-to-edge wrapping.
  final EcBirdsBoundary boundary = EcSimBirdsDefaults.boundary,

  /// Base size (approximate half-wingspan / length in logical pixels) of each
  /// bird before per-bird parallax scaling (`0.68x`–`1.24x`). Defaults to `10.0`.
  final double birdSize = EcSimBirdsDefaults.birdSize,

  /// Flight speed multiplier.
  ///
  /// `1.0` gives a gentle cruising speed; `0.0` freezes bird movement (birds
  /// still hover and flap if [flapSpeed] > `0.0`). Defaults to `1.0`.
  final double speed = EcSimBirdsDefaults.speed,

  /// Wing-flapping frequency in radians per second.
  ///
  /// Set to `0.0` for gliding wings. Defaults to `8.0`.
  final double flapSpeed = EcSimBirdsDefaults.flapSpeed,

  /// Neighbor detection radius in logical pixels for alignment and cohesion.
  ///
  /// Larger values create bigger, more synchronized flocks; smaller values
  /// create looser, independent clusters. Defaults to `72.0`.
  final double perceptionRadius = EcSimBirdsDefaults.perceptionRadius,

  /// Strength of the separation rule (repelling overly close neighbors).
  ///
  /// Increase to keep birds more spaced apart. Defaults to `1.4`.
  final double separationWeight = EcSimBirdsDefaults.separationWeight,

  /// Strength of the alignment rule (matching nearby neighbors' heading).
  ///
  /// Increase for more parallel, stream-like flight paths. Defaults to `1.0`.
  final double alignmentWeight = EcSimBirdsDefaults.alignmentWeight,

  /// Strength of the cohesion rule (steering toward nearby neighbors' center).
  ///
  /// Increase for tighter, more compact flocks. Defaults to `0.85`.
  final double cohesionWeight = EcSimBirdsDefaults.cohesionWeight,

  /// Deterministic random seed for initial positions, velocities, scale,
  /// flapping phase, and color assignment. Defaults to `7`.
  final int seed = EcSimBirdsDefaults.seed,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = EcSimBirdsDefaults.opacity,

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
    : assert(birdCount > 0, 'birdCount must be positive.'),
      assert(birdSize > 0.0, 'birdSize must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(flapSpeed >= 0.0, 'flapSpeed must be non-negative.'),
      assert(perceptionRadius > 0.0, 'perceptionRadius must be positive.'),
      assert(separationWeight >= 0.0, 'separationWeight must be non-negative.'),
      assert(alignmentWeight >= 0.0, 'alignmentWeight must be non-negative.'),
      assert(cohesionWeight >= 0.0, 'cohesionWeight must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcBirdsBackdrop> createState() => _EcBirdsBackdropState();
}

class _EcBirdsBackdropState extends State<EcBirdsBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  late final EcSimBirds _flock;

  @override
  EcBackdropController? get backdropController => widget.controller;

  @override
  bool get backdropAutoStart => widget.autoStart;

  @override
  bool get backdropHasActiveRate =>
      widget.speed > 0.0 || widget.flapSpeed > 0.0;

  @override
  double get backdropOpacity => widget.opacity;

  @override
  Duration get backdropFadeInDuration => widget.fadeInDuration;

  @override
  Duration get backdropFadeOutDuration => widget.fadeOutDuration;

  @override
  void onBackdropTick(double dt) {
    _flock.step(
      dt,
      boundary: widget.boundary,
      birdSize: widget.birdSize,
      speed: widget.speed,
      flapSpeed: widget.flapSpeed,
      perceptionRadius: widget.perceptionRadius,
      separationWeight: widget.separationWeight,
      alignmentWeight: widget.alignmentWeight,
      cohesionWeight: widget.cohesionWeight,
    );
    _repaint.notify();
  }

  @override
  void onBackdropReset() {
    _flock.reset(
      count: widget.birdCount,
      colorCount: widget.colors.length,
      seed: widget.seed,
    );
    _repaint.notify();
  }

  @override
  void initState() {
    super.initState();
    _flock = EcSimBirds(
      count: widget.birdCount,
      colorCount: widget.colors.length,
      seed: widget.seed,
    );
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcBirdsBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.birdCount != widget.birdCount ||
        oldWidget.seed != widget.seed) {
      _flock.reallocate(
        count: widget.birdCount,
        colorCount: widget.colors.length,
        seed: widget.seed,
      );
      _repaint.notify();
    } else if (oldWidget.colors.length != widget.colors.length) {
      _flock.reassignColors(widget.colors.length, widget.seed);
      _repaint.notify();
    }
    updateBackdropPlayback(
      oldController: oldWidget.controller,
      oldAutoStart: oldWidget.autoStart,
      rateChanged:
          oldWidget.speed != widget.speed ||
          oldWidget.flapSpeed != widget.flapSpeed ||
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
          painter: _EcBirdsPainter(
            repaint: _repaint,
            flock: _flock,
            colors: ecScaleColorsOpacity(widget.colors, widget.opacity),
            shape: widget.shape,
            birdPainter: widget.birdPainter,
            birdSize: widget.birdSize,
          ),
        ),
      ),
    ),
  );
}

class _EcBirdsPainter extends CustomPainter {
  _EcBirdsPainter({
    required this.repaint,
    required this.flock,
    required this.colors,
    required this.shape,
    required this.birdPainter,
    required this.birdSize,
  }) : super(repaint: repaint);

  final EcBackdropRepaintNotifier repaint;
  final EcSimBirds flock;
  final List<Color> colors;
  final EcBirdShape shape;
  final EcBirdPainter? birdPainter;
  final double birdSize;

  // Reused across frames for zero per-frame Path / Paint allocations.
  final Path _path = Path();
  final Paint _paint = Paint()
    ..style = .fill
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || colors.isEmpty) return;
    flock.ensureSize(size.width, size.height);

    final n = flock.count;
    final x = flock.x;
    final y = flock.y;
    final vx = flock.vx;
    final vy = flock.vy;
    final flapPhase = flock.flapPhase;
    final scale = flock.scale;
    final colorIndex = flock.colorIndex;

    final customPainter = birdPainter;
    if (customPainter != null) {
      for (var i = 0; i < n; i++) {
        _paint
          ..style = .fill
          ..color = colors[colorIndex[i] % colors.length];
        canvas.save();
        canvas.translate(x[i], y[i]);
        canvas.rotate(math.atan2(vy[i], vx[i]));
        customPainter(
          canvas,
          birdSize * scale[i],
          math.sin(flapPhase[i]),
          _paint,
        );
        canvas.restore();
      }
      return;
    }

    _paint.style = .fill;

    // Batched zero-GC rendering: 1 drawPath call per color bucket, using direct
    // 2D orthonormal basis projection instead of canvas save/rotate/restore.
    final colorCount = colors.length;
    for (var c = 0; c < colorCount; c++) {
      _path.reset();
      var hasAny = false;

      for (var i = 0; i < n; i++) {
        if (colorIndex[i] % colorCount != c) continue;
        hasAny = true;

        final bx = x[i];
        final by = y[i];
        final bvx = vx[i];
        final bvy = vy[i];
        final spdSq = bvx * bvx + bvy * bvy;
        final double fx;
        final double fy;
        if (spdSq > 1e-6) {
          final invSpd = 1.0 / math.sqrt(spdSq);
          fx = bvx * invSpd;
          fy = bvy * invSpd;
        } else {
          fx = 1.0;
          fy = 0.0;
        }
        // Right-hand perpendicular basis vector.
        final rx = -fy;
        final ry = fx;

        final s = birdSize * scale[i];
        final flap = math.sin(flapPhase[i]);

        switch (shape) {
          case .silhouette:
            _addSilhouette(_path, bx, by, fx, fy, rx, ry, s, flap);
          case .swift:
            _addSwift(_path, bx, by, fx, fy, rx, ry, s, flap);
          case .origami:
            _addOrigami(_path, bx, by, fx, fy, rx, ry, s, flap);
          case .dart:
            _addDart(_path, bx, by, fx, fy, rx, ry, s, flap);
        }
      }

      if (hasAny) {
        _paint.color = colors[c];
        canvas.drawPath(_path, _paint);
      }
    }
  }

  static void _addSilhouette(
    Path path,
    double bx,
    double by,
    double fx,
    double fy,
    double rx,
    double ry,
    double s,
    double flap,
  ) {
    final absFlap = flap < 0.0 ? -flap : flap;
    final span = s * (1.08 - 0.2 * absFlap);
    final tipX = s * (-0.16 - 0.36 * flap);
    final midX = s * (0.28 - 0.14 * flap);
    final midY = span * 0.56;

    // Nose
    final noseX = bx + fx * (0.58 * s);
    final noseY = by + fy * (0.58 * s);

    // Right wing
    final rMidX = bx + fx * midX + rx * midY;
    final rMidY = by + fy * midX + ry * midY;
    final rTipX = bx + fx * tipX + rx * span;
    final rTipY = by + fy * tipX + ry * span;
    final rInX = bx + fx * (-0.12 * s) + rx * (0.24 * s);
    final rInY = by + fy * (-0.12 * s) + ry * (0.24 * s);

    // Tail
    final tailX = bx + fx * (-0.48 * s);
    final tailY = by + fy * (-0.48 * s);

    // Left wing
    final lInX = bx + fx * (-0.12 * s) - rx * (0.24 * s);
    final lInY = by + fy * (-0.12 * s) - ry * (0.24 * s);
    final lTipX = bx + fx * tipX - rx * span;
    final lTipY = by + fy * tipX - ry * span;
    final lMidX = bx + fx * midX - rx * midY;
    final lMidY = by + fy * midX - ry * midY;

    path
      ..moveTo(noseX, noseY)
      ..quadraticBezierTo(rMidX, rMidY, rTipX, rTipY)
      ..quadraticBezierTo(rInX, rInY, tailX, tailY)
      ..quadraticBezierTo(lInX, lInY, lTipX, lTipY)
      ..quadraticBezierTo(lMidX, lMidY, noseX, noseY)
      ..close();
  }

  static void _addSwift(
    Path path,
    double bx,
    double by,
    double fx,
    double fy,
    double rx,
    double ry,
    double s,
    double flap,
  ) {
    final absFlap = flap < 0.0 ? -flap : flap;
    final span = s * (1.28 - 0.18 * absFlap);
    final tipX = s * (-0.34 - 0.3 * flap);

    final noseX = bx + fx * (0.76 * s);
    final noseY = by + fy * (0.76 * s);
    final rCtrlX = bx + fx * (0.3 * s) + rx * (span * 0.55);
    final rCtrlY = by + fy * (0.3 * s) + ry * (span * 0.55);
    final rTipX = bx + fx * tipX + rx * span;
    final rTipY = by + fy * tipX + ry * span;
    final rRootX = bx + fx * (-0.14 * s) + rx * (0.14 * s);
    final rRootY = by + fy * (-0.14 * s) + ry * (0.14 * s);
    final rForkX = bx + fx * (-0.78 * s) + rx * (0.22 * s);
    final rForkY = by + fy * (-0.78 * s) + ry * (0.22 * s);
    final notchX = bx + fx * (-0.42 * s);
    final notchY = by + fy * (-0.42 * s);
    final lForkX = bx + fx * (-0.78 * s) - rx * (0.22 * s);
    final lForkY = by + fy * (-0.78 * s) - ry * (0.22 * s);
    final lRootX = bx + fx * (-0.14 * s) - rx * (0.14 * s);
    final lRootY = by + fy * (-0.14 * s) - ry * (0.14 * s);
    final lTipX = bx + fx * tipX - rx * span;
    final lTipY = by + fy * tipX - ry * span;
    final lCtrlX = bx + fx * (0.3 * s) - rx * (span * 0.55);
    final lCtrlY = by + fy * (0.3 * s) - ry * (span * 0.55);

    path
      ..moveTo(noseX, noseY)
      ..quadraticBezierTo(rCtrlX, rCtrlY, rTipX, rTipY)
      ..lineTo(rRootX, rRootY)
      ..lineTo(rForkX, rForkY)
      ..lineTo(notchX, notchY)
      ..lineTo(lForkX, lForkY)
      ..lineTo(lRootX, lRootY)
      ..lineTo(lTipX, lTipY)
      ..quadraticBezierTo(lCtrlX, lCtrlY, noseX, noseY)
      ..close();
  }

  static void _addOrigami(
    Path path,
    double bx,
    double by,
    double fx,
    double fy,
    double rx,
    double ry,
    double s,
    double flap,
  ) {
    final absFlap = flap < 0.0 ? -flap : flap;
    final span = s * (1.15 - 0.24 * absFlap);
    final tipX = s * (-0.08 - 0.36 * flap);

    path
      ..moveTo(bx + fx * (0.86 * s), by + fy * (0.86 * s))
      ..lineTo(
        bx + fx * (0.18 * s) + rx * (0.2 * s),
        by + fy * (0.18 * s) + ry * (0.2 * s),
      )
      ..lineTo(bx + fx * tipX + rx * span, by + fy * tipX + ry * span)
      ..lineTo(
        bx + fx * (-0.34 * s) + rx * (0.24 * s),
        by + fy * (-0.34 * s) + ry * (0.24 * s),
      )
      ..lineTo(bx + fx * (-0.76 * s), by + fy * (-0.76 * s))
      ..lineTo(
        bx + fx * (-0.34 * s) - rx * (0.24 * s),
        by + fy * (-0.34 * s) - ry * (0.24 * s),
      )
      ..lineTo(bx + fx * tipX - rx * span, by + fy * tipX - ry * span)
      ..lineTo(
        bx + fx * (0.18 * s) - rx * (0.2 * s),
        by + fy * (0.18 * s) - ry * (0.2 * s),
      )
      ..close();
  }

  static void _addDart(
    Path path,
    double bx,
    double by,
    double fx,
    double fy,
    double rx,
    double ry,
    double s,
    double flap,
  ) {
    final absFlap = flap < 0.0 ? -flap : flap;
    final span = s * (0.68 - 0.1 * absFlap);
    final wingX = s * (-0.55 - 0.14 * flap);

    path
      ..moveTo(bx + fx * (0.85 * s), by + fy * (0.85 * s))
      ..lineTo(bx + fx * wingX + rx * span, by + fy * wingX + ry * span)
      ..lineTo(bx + fx * (-0.24 * s), by + fy * (-0.24 * s))
      ..lineTo(bx + fx * wingX - rx * span, by + fy * wingX - ry * span)
      ..close();
  }

  @override
  bool shouldRepaint(_EcBirdsPainter oldDelegate) =>
      oldDelegate.repaint != repaint ||
      oldDelegate.flock != flock ||
      oldDelegate.colors != colors ||
      oldDelegate.shape != shape ||
      oldDelegate.birdPainter != birdPainter ||
      oldDelegate.birdSize != birdSize;
}
