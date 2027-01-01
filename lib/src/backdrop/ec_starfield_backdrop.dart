// ec_starfield_backdrop.dart

import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../core/sim/ec_sim_starfield.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Drifting twinkling starfield backdrop with subtle starlight cross-glints.
///
/// Stores star attributes in flat SoA [Float64List] arrays, reuses [Paint] and
/// brightness-bucketed glint [Path] buffers, and drives updates through a
/// [ValueNotifier] repaint hook.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.starfield()
/// ```
///
/// ### Deep-space slow twinkle preset
/// ```dart
/// const EcBackdrop.starfield(
///   starCount: 140,
///   color: Color(0xE6E0F2FE),
///   speed: 0.2,
///   twinkleSpeed: 1.1,
///   maxRadius: 2.2,
///   showGlint: true,
/// )
/// ```
///
/// Set both [speed] and [twinkleSpeed] to `0.0` for a static starfield with no
/// active [Ticker].
class const EcStarfieldBackdrop({
  super.key,

  /// Number of stars rendered across the viewport. Must be positive.
  /// Defaults to `90`.
  final int starCount = EcSimStarfieldDefaults.starCount,

  /// Base starlight color (alpha is modulated by depth and twinkle).
  /// Defaults to translucent white.
  final Color color = const Color(EcSimStarfieldDefaults.color),

  /// Parallax drift speed multiplier. Must be `>= 0.0`. Defaults to `0.35`.
  final double speed = EcSimStarfieldDefaults.speed,

  /// Twinkle modulation speed multiplier. Must be `>= 0.0`. Set to `0.0` for
  /// steady brightness. Defaults to `1.4`.
  final double twinkleSpeed = EcSimStarfieldDefaults.twinkleSpeed,

  /// Maximum radius of foreground stars in logical pixels. Must be positive.
  /// Defaults to `2.0`.
  final double maxRadius = EcSimStarfieldDefaults.maxRadius,

  /// Whether bright foreground stars emit subtle cross-glint rays.
  /// Defaults to `true`.
  final bool showGlint = EcSimStarfieldDefaults.showGlint,

  /// Deterministic random seed for star placement, depth, and twinkle rates.
  /// Defaults to `42`.
  final int seed = EcSimStarfieldDefaults.seed,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = EcSimStarfieldDefaults.opacity,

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
      assert(twinkleSpeed >= 0.0, 'twinkleSpeed must be non-negative.'),
      assert(maxRadius > 0.0, 'maxRadius must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcStarfieldBackdrop> createState() => _EcStarfieldBackdropState();
}

class _EcStarfieldBackdropState extends State<EcStarfieldBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  late EcSimStarfield _sim;

  @override
  EcBackdropController? get backdropController => widget.controller;

  @override
  bool get backdropAutoStart => widget.autoStart;

  @override
  bool get backdropHasActiveRate =>
      widget.speed > 0.0 || widget.twinkleSpeed > 0.0;

  @override
  double get backdropOpacity => widget.opacity;

  @override
  Duration get backdropFadeInDuration => widget.fadeInDuration;

  @override
  Duration get backdropFadeOutDuration => widget.fadeOutDuration;

  @override
  void onBackdropTick(double dt) {
    _sim.step(dt);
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
    _sim = EcSimStarfield(count: widget.starCount, seed: widget.seed);
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcStarfieldBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.starCount != widget.starCount ||
        oldWidget.seed != widget.seed) {
      _sim.reallocate(count: widget.starCount, seed: widget.seed);
      _repaint.notify();
    }
    updateBackdropPlayback(
      oldController: oldWidget.controller,
      oldAutoStart: oldWidget.autoStart,
      rateChanged:
          oldWidget.speed != widget.speed ||
          oldWidget.twinkleSpeed != widget.twinkleSpeed ||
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
          painter: _EcStarfieldPainter(
            repaint: _repaint,
            sim: _sim,
            color: ecScaleColorOpacity(widget.color, widget.opacity),
            speed: widget.speed,
            twinkleSpeed: widget.twinkleSpeed,
            maxRadius: widget.maxRadius,
            showGlint: widget.showGlint,
            starCount: widget.starCount,
            seed: widget.seed,
          ),
        ),
      ),
    ),
  );
}

class _EcStarfieldPainter extends CustomPainter {
  _EcStarfieldPainter({
    required this.repaint,
    required this.sim,
    required this.color,
    required this.speed,
    required this.twinkleSpeed,
    required this.maxRadius,
    required this.showGlint,
    required this.starCount,
    required this.seed,
  }) : super(repaint: repaint) {
    _glintColors = List<Color>.generate(EcSimStarfield.glintBucketCount, (b) {
      final repTwinkle =
          0.72 + ((b + 0.5) / EcSimStarfield.glintBucketCount) * 0.28;
      final repAlpha = (color.a * 0.91 * repTwinkle * 0.65).clamp(0.0, 1.0);
      return color.withValues(alpha: repAlpha);
    }, growable: false);
  }

  final EcBackdropRepaintNotifier repaint;
  final EcSimStarfield sim;
  final Color color;
  final double speed;
  final double twinkleSpeed;
  final double maxRadius;
  final bool showGlint;
  final int starCount;
  final int seed;

  final Paint _starPaint = Paint()..isAntiAlias = true;
  final Paint _glintPaint = Paint()
    ..style = .stroke
    ..strokeWidth = 0.8
    ..strokeCap = .round
    ..isAntiAlias = true;
  final List<Path> _glintPaths = List<Path>.generate(
    EcSimStarfield.glintBucketCount,
    (_) => Path(),
    growable: false,
  );
  final Uint8List _glintHasAny = Uint8List(EcSimStarfield.glintBucketCount);
  late final List<Color> _glintColors;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    sim.computeFrame(
      width: size.width,
      height: size.height,
      speed: speed,
      twinkleSpeed: twinkleSpeed,
      maxRadius: maxRadius,
      showGlint: showGlint,
    );

    final baseAlpha = color.a;
    final n = sim.count;
    final sx = sim.starX;
    final sy = sim.starY;
    final sr = sim.starRadius;
    final sa = sim.starAlphaFactor;
    final arm = sim.starGlintArm;
    final gb = sim.starGlintBucket;

    if (showGlint) {
      for (var b = 0; b < EcSimStarfield.glintBucketCount; b++) {
        _glintPaths[b].reset();
        _glintHasAny[b] = 0;
      }
    }

    for (var i = 0; i < n; i++) {
      final px = sx[i];
      final py = sy[i];
      _starPaint.color = color.withValues(
        alpha: (baseAlpha * sa[i]).clamp(0.0, 1.0),
      );
      canvas.drawCircle(Offset(px, py), sr[i], _starPaint);

      final bucket = gb[i];
      if (bucket != 255) {
        final a = arm[i];
        _glintPaths[bucket]
          ..moveTo(px - a, py)
          ..lineTo(px + a, py)
          ..moveTo(px, py - a)
          ..lineTo(px, py + a);
        _glintHasAny[bucket] = 1;
      }
    }

    if (showGlint) {
      for (var b = 0; b < EcSimStarfield.glintBucketCount; b++) {
        if (_glintHasAny[b] == 0) continue;
        _glintPaint.color = _glintColors[b];
        canvas.drawPath(_glintPaths[b], _glintPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_EcStarfieldPainter oldDelegate) =>
      oldDelegate.repaint != repaint ||
      oldDelegate.sim != sim ||
      oldDelegate.color != color ||
      oldDelegate.speed != speed ||
      oldDelegate.twinkleSpeed != twinkleSpeed ||
      oldDelegate.maxRadius != maxRadius ||
      oldDelegate.showGlint != showGlint ||
      oldDelegate.starCount != starCount ||
      oldDelegate.seed != seed;
}
