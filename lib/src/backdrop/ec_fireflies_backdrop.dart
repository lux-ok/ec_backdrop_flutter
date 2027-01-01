// ec_fireflies_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Bioluminescent fireflies backdrop with smooth Brownian drift and breathing
/// multi-ring halos.
///
/// Uses pre-allocated [Float64List] state buffers, concentric translucent
/// circles (avoiding expensive `MaskFilter.blur` passes), and a
/// [ChangeNotifier] repaint hook for smooth zero-GC animation.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.fireflies()
/// ```
///
/// ### Customizing palette and glow intensity
/// ```dart
/// const EcBackdrop.fireflies(
///   count: 45,
///   colors: [Color(0xFFFDE047), Color(0xFF86EFAC), Color(0xFF67E8F9)],
///   maxRadius: 3.8,
///   glowScale: 4.5,
///   speed: 0.9,
///   pulseSpeed: 1.8,
/// )
/// ```
///
/// Set both [speed] and [pulseSpeed] to `0.0` for static fireflies with no
/// active [Ticker].
class const EcFirefliesBackdrop({
  super.key,

  /// Number of fireflies. Must be positive. Defaults to `36`.
  final int count = 36,

  /// Color palette assigned across fireflies. If empty, nothing is painted.
  final List<Color> colors = const [
    Color(0xFFFDE047),
    Color(0xFFBEF264),
    Color(0xFFFEF08A),
  ],

  /// Maximum core radius of each firefly in logical pixels. Must be positive.
  /// Defaults to `3.2`.
  final double maxRadius = 3.2,

  /// Multiplier for the outer soft halo radius relative to the core radius.
  /// Must be `>= 1.0`. Defaults to `4.2`.
  final double glowScale = 4.2,

  /// Drift speed multiplier. Set to `0.0` for stationary pulsing fireflies.
  /// Defaults to `1.0`.
  final double speed = 1.0,

  /// Breathing luminescence frequency multiplier. Set to `0.0` for steady glow.
  /// Defaults to `1.6`.
  final double pulseSpeed = 1.6,

  /// Deterministic random seed for initial positions, drift, pulse phase, and
  /// color assignment. Defaults to `29`.
  final int seed = 29,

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
    : assert(count > 0, 'count must be positive.'),
      assert(maxRadius > 0.0, 'maxRadius must be positive.'),
      assert(glowScale >= 1.0, 'glowScale must be at least 1.0.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(pulseSpeed >= 0.0, 'pulseSpeed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcFirefliesBackdrop> createState() => _EcFirefliesBackdropState();
}

class _EcFirefliesBackdropState extends State<EcFirefliesBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  late final _FireflySim _sim;

  @override
  EcBackdropController? get backdropController => widget.controller;

  @override
  bool get backdropAutoStart => widget.autoStart;

  @override
  bool get backdropHasActiveRate =>
      widget.speed > 0.0 || widget.pulseSpeed > 0.0;

  @override
  double get backdropOpacity => widget.opacity;

  @override
  Duration get backdropFadeInDuration => widget.fadeInDuration;

  @override
  Duration get backdropFadeOutDuration => widget.fadeOutDuration;

  @override
  void onBackdropTick(double dt) {
    _sim.step(dt: dt, speed: widget.speed, pulseSpeed: widget.pulseSpeed);
  }

  @override
  void onBackdropReset() {
    _sim.reallocate(
      count: widget.count,
      colorCount: widget.colors.length,
      seed: widget.seed,
    );
  }

  @override
  void initState() {
    super.initState();
    _sim = _FireflySim(
      count: widget.count,
      colorCount: widget.colors.length,
      seed: widget.seed,
    );
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcFirefliesBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.count != widget.count || oldWidget.seed != widget.seed) {
      _sim.reallocate(
        count: widget.count,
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
          oldWidget.pulseSpeed != widget.pulseSpeed ||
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
          painter: _EcFirefliesPainter(
            sim: _sim,
            colors: ecScaleColorsOpacity(widget.colors, widget.opacity),
            maxRadius: widget.maxRadius,
            glowScale: widget.glowScale,
          ),
        ),
      ),
    ),
  );
}

class _FireflySim extends ChangeNotifier {
  _FireflySim({
    required int count,
    required int colorCount,
    required int seed,
  }) {
    _initBuffers(count, colorCount, seed);
  }

  late int count;
  late math.Random _rng;

  late Float64List x;
  late Float64List y;
  late Float64List vx;
  late Float64List vy;
  late Float64List depth;
  late Float64List pulsePhase;
  late Float64List pulseRate;
  late Uint16List colorIndex;

  double _width = 0.0;
  double _height = 0.0;
  bool _initialized = false;

  void _initBuffers(int n, int colorCount, int seed) {
    count = n;
    _rng = math.Random(seed);

    x = Float64List(n);
    y = Float64List(n);
    vx = Float64List(n);
    vy = Float64List(n);
    depth = Float64List(n);
    pulsePhase = Float64List(n);
    pulseRate = Float64List(n);
    colorIndex = Uint16List(n);

    for (var i = 0; i < n; i++) {
      x[i] = _rng.nextDouble();
      y[i] = _rng.nextDouble();
      final angle = _rng.nextDouble() * math.pi * 2.0;
      final spd = 8.0 + _rng.nextDouble() * 18.0;
      vx[i] = math.cos(angle) * spd;
      vy[i] = math.sin(angle) * spd;
      depth[i] = 0.35 + _rng.nextDouble() * 0.65;
      pulsePhase[i] = _rng.nextDouble() * math.pi * 2.0;
      pulseRate[i] = 0.6 + _rng.nextDouble() * 1.1;
      colorIndex[i] = colorCount > 0 ? _rng.nextInt(colorCount) : 0;
    }

    if (_width > 0.0 && _height > 0.0) {
      for (var i = 0; i < n; i++) {
        x[i] *= _width;
        y[i] *= _height;
      }
      _initialized = true;
    } else {
      _initialized = false;
    }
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
    final rng = math.Random(seed ^ 0x9E3779B9);
    for (var i = 0; i < count; i++) {
      colorIndex[i] = colorCount > 0 ? rng.nextInt(colorCount) : 0;
    }
    notifyListeners();
  }

  void ensureSize(Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;
    if (!_initialized) {
      for (var i = 0; i < count; i++) {
        x[i] *= w;
        y[i] *= h;
      }
      _width = w;
      _height = h;
      _initialized = true;
      return;
    }
    if (w == _width && h == _height) return;
    final sx = w / _width;
    final sy = h / _height;
    for (var i = 0; i < count; i++) {
      x[i] *= sx;
      y[i] *= sy;
    }
    _width = w;
    _height = h;
  }

  void step({
    required double dt,
    required double speed,
    required double pulseSpeed,
  }) {
    if (!_initialized || _width <= 0.0 || _height <= 0.0) return;

    final w = _width;
    final h = _height;
    final drag = math.exp(-1.1 * dt);
    final jitter = 42.0 * speed * math.sqrt(dt);
    final maxSpd = 32.0 * speed;
    final maxSpdSq = maxSpd * maxSpd;

    for (var i = 0; i < count; i++) {
      pulsePhase[i] += dt * pulseSpeed * pulseRate[i];
      if (speed == 0.0) continue;

      // Ornstein-Uhlenbeck smooth random acceleration.
      var nvx = vx[i] * drag + (_rng.nextDouble() * 2.0 - 1.0) * jitter;
      var nvy = vy[i] * drag + (_rng.nextDouble() * 2.0 - 1.0) * jitter;

      final spdSq = nvx * nvx + nvy * nvy;
      if (spdSq > maxSpdSq && spdSq > 1e-6) {
        final inv = maxSpd / math.sqrt(spdSq);
        nvx *= inv;
        nvy *= inv;
      }

      vx[i] = nvx;
      vy[i] = nvy;

      var nx = x[i] + nvx * dt * (0.55 + 0.45 * depth[i]);
      var ny = y[i] + nvy * dt * (0.55 + 0.45 * depth[i]);

      if (nx < -20.0) {
        nx += w + 40.0;
      } else if (nx > w + 20.0) {
        nx -= w + 40.0;
      }
      if (ny < -20.0) {
        ny += h + 40.0;
      } else if (ny > h + 20.0) {
        ny -= h + 40.0;
      }

      x[i] = nx;
      y[i] = ny;
    }

    notifyListeners();
  }
}

class _EcFirefliesPainter extends CustomPainter {
  _EcFirefliesPainter({
    required this.sim,
    required this.colors,
    required this.maxRadius,
    required this.glowScale,
  }) : super(repaint: sim);

  final _FireflySim sim;
  final List<Color> colors;
  final double maxRadius;
  final double glowScale;

  final Paint _paint = Paint()..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || colors.isEmpty) return;
    sim.ensureSize(size);

    final n = sim.count;
    final x = sim.x;
    final y = sim.y;
    final depth = sim.depth;
    final pulsePhase = sim.pulsePhase;
    final colorIndex = sim.colorIndex;
    final cLen = colors.length;

    for (var i = 0; i < n; i++) {
      final baseColor = colors[colorIndex[i] % cLen];
      // Asymmetric breathing curve (longer dim rest, bright warm flash).
      final raw = 0.5 + 0.5 * math.sin(pulsePhase[i]);
      final glow = 0.15 + 0.85 * raw * raw;
      final d = depth[i];
      final r = maxRadius * (0.45 + 0.55 * d) * (0.8 + 0.25 * glow);
      final alpha = (baseColor.a * glow * (0.45 + 0.55 * d)).clamp(0.0, 1.0);
      final center = Offset(x[i], y[i]);

      // Outer halo
      _paint.color = baseColor.withValues(alpha: alpha * 0.14);
      canvas.drawCircle(center, r * glowScale, _paint);

      // Mid glow
      _paint.color = baseColor.withValues(alpha: alpha * 0.34);
      canvas.drawCircle(center, r * (1.0 + (glowScale - 1.0) * 0.42), _paint);

      // Bright core
      _paint.color = baseColor.withValues(alpha: alpha);
      canvas.drawCircle(center, r, _paint);
    }
  }

  @override
  bool shouldRepaint(_EcFirefliesPainter oldDelegate) =>
      oldDelegate.sim != sim ||
      oldDelegate.colors != colors ||
      oldDelegate.maxRadius != maxRadius ||
      oldDelegate.glowScale != glowScale;
}
