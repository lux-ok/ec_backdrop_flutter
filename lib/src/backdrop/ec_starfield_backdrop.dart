// ec_starfield_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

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
  final int starCount = 90,

  /// Base starlight color (alpha is modulated by depth and twinkle).
  /// Defaults to translucent white.
  final Color color = const Color(0xCCFFFFFF),

  /// Parallax drift speed multiplier. Must be `>= 0.0`. Defaults to `0.35`.
  final double speed = 0.35,

  /// Twinkle modulation speed multiplier. Must be `>= 0.0`. Set to `0.0` for
  /// steady brightness. Defaults to `1.4`.
  final double twinkleSpeed = 1.4,

  /// Maximum radius of foreground stars in logical pixels. Must be positive.
  /// Defaults to `2.0`.
  final double maxRadius = 2.0,

  /// Whether bright foreground stars emit subtle cross-glint rays.
  /// Defaults to `true`.
  final bool showGlint = true,

  /// Deterministic random seed for star placement, depth, and twinkle rates.
  /// Defaults to `42`.
  final int seed = 42,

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
      assert(twinkleSpeed >= 0.0, 'twinkleSpeed must be non-negative.'),
      assert(maxRadius > 0.0, 'maxRadius must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcStarfieldBackdrop> createState() => _EcStarfieldBackdropState();
}

class _StarfieldData {
  _StarfieldData({required this.count, required int seed})
    : x = Float64List(count),
      y = Float64List(count),
      depth = Float64List(count),
      phase = Float64List(count),
      twinkleRate = Float64List(count) {
    final rng = math.Random(seed);
    for (var i = 0; i < count; i++) {
      x[i] = rng.nextDouble();
      y[i] = rng.nextDouble();
      depth[i] = 0.25 + rng.nextDouble() * 0.75;
      phase[i] = rng.nextDouble() * math.pi * 2.0;
      twinkleRate[i] = 0.6 + rng.nextDouble() * 1.4;
    }
  }

  final int count;
  final Float64List x;
  final Float64List y;
  final Float64List depth;
  final Float64List phase;
  final Float64List twinkleRate;
}

class _EcStarfieldBackdropState extends State<EcStarfieldBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final ValueNotifier<double> _time = ValueNotifier<double>(0.0);
  late _StarfieldData _data;

  void _generateStars() {
    _data = _StarfieldData(count: widget.starCount, seed: widget.seed);
  }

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
    // Keep _time unscaled so speed and twinkleSpeed act independently.
    _time.value += dt;
  }

  @override
  void onBackdropReset() {
    _time.value = 0.0;
  }

  @override
  void initState() {
    super.initState();
    _generateStars();
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcStarfieldBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.starCount != widget.starCount ||
        oldWidget.seed != widget.seed) {
      _generateStars();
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
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => buildBackdropLayer(
    () => RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(
          painter: _EcStarfieldPainter(
            time: _time,
            data: _data,
            color: ecScaleColorOpacity(widget.color, widget.opacity),
            speed: widget.speed,
            twinkleSpeed: widget.twinkleSpeed,
            maxRadius: widget.maxRadius,
            showGlint: widget.showGlint,
          ),
        ),
      ),
    ),
  );
}

class _EcStarfieldPainter extends CustomPainter {
  _EcStarfieldPainter({
    required this.time,
    required this.data,
    required this.color,
    required this.speed,
    required this.twinkleSpeed,
    required this.maxRadius,
    required this.showGlint,
  }) : super(repaint: time) {
    _glintColors = List<Color>.generate(_glintBucketCount, (b) {
      final repTwinkle = 0.72 + ((b + 0.5) / _glintBucketCount) * 0.28;
      final repAlpha = (color.a * 0.91 * repTwinkle * 0.65).clamp(0.0, 1.0);
      return color.withValues(alpha: repAlpha);
    }, growable: false);
  }

  static const int _glintBucketCount = 3;

  final ValueNotifier<double> time;
  final _StarfieldData data;
  final Color color;
  final double speed;
  final double twinkleSpeed;
  final double maxRadius;
  final bool showGlint;

  final Paint _starPaint = Paint()..isAntiAlias = true;
  final Paint _glintPaint = Paint()
    ..style = .stroke
    ..strokeWidth = 0.8
    ..strokeCap = .round
    ..isAntiAlias = true;
  final List<Path> _glintPaths = List<Path>.generate(
    _glintBucketCount,
    (_) => Path(),
    growable: false,
  );
  final Uint8List _glintHasAny = Uint8List(_glintBucketCount);
  late final List<Color> _glintColors;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final t = time.value;
    final w = size.width;
    final h = size.height;
    final baseAlpha = color.a;
    final n = data.count;
    final x = data.x;
    final y = data.y;
    final depth = data.depth;
    final phase = data.phase;
    final twinkleRate = data.twinkleRate;
    final driftBase = t * speed * 0.04;
    final canTwinkle = twinkleSpeed > 0.0;

    if (showGlint) {
      for (var b = 0; b < _glintBucketCount; b++) {
        _glintPaths[b].reset();
        _glintHasAny[b] = 0;
      }
    }

    for (var i = 0; i < n; i++) {
      final d = depth[i];
      // Gentle upward-right parallax drift wrapped seamlessly in [0, 1).
      final drift = driftBase * d;
      final nx = (x[i] + drift * 0.35) % 1.0;
      final ny = (y[i] - drift) % 1.0;
      final px = nx * w;
      final py = (ny < 0.0 ? ny + 1.0 : ny) * h;

      final twinkle = canTwinkle
          ? 0.4 +
                0.6 *
                    (0.5 +
                        0.5 *
                            math.sin(
                              t * twinkleSpeed * twinkleRate[i] + phase[i],
                            ))
          : 1.0;

      final alpha = (baseAlpha * d * twinkle).clamp(0.0, 1.0);
      final radius = maxRadius * (0.35 + 0.65 * d);

      _starPaint.color = color.withValues(alpha: alpha);
      canvas.drawCircle(Offset(px, py), radius, _starPaint);

      if (showGlint && d > 0.82 && twinkle > 0.72) {
        final arm = radius * 3.2 * twinkle;
        final gb = (((twinkle - 0.72) / 0.28) * _glintBucketCount)
            .floor()
            .clamp(0, _glintBucketCount - 1);
        _glintPaths[gb]
          ..moveTo(px - arm, py)
          ..lineTo(px + arm, py)
          ..moveTo(px, py - arm)
          ..lineTo(px, py + arm);
        _glintHasAny[gb] = 1;
      }
    }

    if (showGlint) {
      for (var b = 0; b < _glintBucketCount; b++) {
        if (_glintHasAny[b] == 0) continue;
        _glintPaint.color = _glintColors[b];
        canvas.drawPath(_glintPaths[b], _glintPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_EcStarfieldPainter oldDelegate) =>
      oldDelegate.time != time ||
      oldDelegate.data != data ||
      oldDelegate.color != color ||
      oldDelegate.speed != speed ||
      oldDelegate.twinkleSpeed != twinkleSpeed ||
      oldDelegate.maxRadius != maxRadius ||
      oldDelegate.showGlint != showGlint;
}
