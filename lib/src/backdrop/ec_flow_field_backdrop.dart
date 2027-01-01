// ec_flow_field_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Flowing silk-ribbon particle backdrop driven by a 2D smooth-noise vector
/// field.
///
/// Uses pre-allocated [Float64List] circular trail buffers, batched [Path]
/// rendering (one draw call per color), and a [ChangeNotifier] repaint hook
/// to avoid per-frame widget rebuilds and GC churn.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.flowField()
/// ```
///
/// ### Customizing palette, density, and flow scale
/// ```dart
/// const EcBackdrop.flowField(
///   particleCount: 120,
///   trailLength: 16,
///   colors: [Color(0x8838BDF8), Color(0x88818CF8), Color(0x88C084FC)],
///   strokeWidth: 1.8,
///   speed: 1.2,
/// )
/// ```
///
/// Set [speed] to `0.0` for frozen flow trails with no active [Ticker].
class const EcFlowFieldBackdrop({
  super.key,

  /// Number of flowing ribbon particles. Must be positive. Defaults to `90`.
  final int particleCount = 90,

  /// Number of stored trail points per particle. Must be `>= 2`.
  /// Defaults to `12`.
  final int trailLength = 12,

  /// Color palette assigned across ribbons. Built-in rendering batches all
  /// ribbons sharing a color into a single `canvas.drawPath` call per frame.
  /// If empty, nothing is painted.
  final List<Color> colors = const [
    Color(0x7A38BDF8),
    Color(0x70818CF8),
    Color(0x66C084FC),
  ],

  /// Stroke width of each flow ribbon in logical pixels. Must be positive.
  /// Defaults to `1.6`.
  final double strokeWidth = 1.6,

  /// Flow velocity multiplier. Set to `0.0` to pause with no active [Ticker].
  /// Defaults to `1.0`.
  final double speed = 1.0,

  /// Spatial frequency of the 2D noise field. Smaller values yield broad,
  /// sweeping currents; larger values yield tighter swirls.
  /// Defaults to `0.0035`.
  final double noiseScale = 0.0035,

  /// Deterministic random seed for initial particle placement and noise field
  /// offset. Defaults to `19`.
  final int seed = 19,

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
    : assert(particleCount > 0, 'particleCount must be positive.'),
      assert(trailLength >= 2, 'trailLength must be at least 2.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(noiseScale > 0.0, 'noiseScale must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcFlowFieldBackdrop> createState() => _EcFlowFieldBackdropState();
}

class _EcFlowFieldBackdropState extends State<EcFlowFieldBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  late final _FlowFieldSim _sim;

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
    _sim.step(dt: dt, speed: widget.speed, noiseScale: widget.noiseScale);
  }

  @override
  void onBackdropReset() {
    _sim.reallocate(
      particleCount: widget.particleCount,
      trailLength: widget.trailLength,
      colorCount: widget.colors.length,
      seed: widget.seed,
    );
  }

  @override
  void initState() {
    super.initState();
    _sim = _FlowFieldSim(
      particleCount: widget.particleCount,
      trailLength: widget.trailLength,
      colorCount: widget.colors.length,
      seed: widget.seed,
    );
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcFlowFieldBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.particleCount != widget.particleCount ||
        oldWidget.trailLength != widget.trailLength ||
        oldWidget.seed != widget.seed) {
      _sim.reallocate(
        particleCount: widget.particleCount,
        trailLength: widget.trailLength,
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
          painter: _EcFlowFieldPainter(
            sim: _sim,
            colors: ecScaleColorsOpacity(widget.colors, widget.opacity),
            strokeWidth: widget.strokeWidth,
          ),
        ),
      ),
    ),
  );
}

class _FlowFieldSim extends ChangeNotifier {
  _FlowFieldSim({
    required int particleCount,
    required int trailLength,
    required int colorCount,
    required int seed,
  }) {
    _initBuffers(particleCount, trailLength, colorCount, seed);
  }

  late int particleCount;
  late int trailLength;
  late int _seed;
  late math.Random _rng;

  late Float64List trailX;
  late Float64List trailY;
  late Int32List trailHead;
  late Int32List trailCount;
  late Float64List age;
  late Float64List maxAge;
  late Float64List speedMul;
  late Uint16List colorIndex;

  double _time = 0.0;
  double _width = 0.0;
  double _height = 0.0;
  bool _initialized = false;

  void _initBuffers(int pCount, int tLen, int colorCount, int seed) {
    particleCount = pCount;
    trailLength = tLen;
    _seed = seed;
    _time = 0.0;
    _rng = math.Random(seed);

    trailX = Float64List(pCount * tLen);
    trailY = Float64List(pCount * tLen);
    trailHead = Int32List(pCount);
    trailCount = Int32List(pCount);
    age = Float64List(pCount);
    maxAge = Float64List(pCount);
    speedMul = Float64List(pCount);
    colorIndex = Uint16List(pCount);

    for (var i = 0; i < pCount; i++) {
      final px = _rng.nextDouble();
      final py = _rng.nextDouble();
      final base = i * tLen;
      trailX[base] = px;
      trailY[base] = py;
      trailHead[i] = 0;
      trailCount[i] = 1;
      maxAge[i] = 2.2 + _rng.nextDouble() * 3.8;
      age[i] = _rng.nextDouble() * maxAge[i];
      speedMul[i] = 0.72 + _rng.nextDouble() * 0.56;
      colorIndex[i] = colorCount > 0 ? _rng.nextInt(colorCount) : 0;
    }

    if (_width > 0.0 && _height > 0.0) {
      for (var i = 0; i < pCount; i++) {
        final base = i * tLen;
        trailX[base] *= _width;
        trailY[base] *= _height;
      }
      _initialized = true;
      _warmup(0.0035);
    } else {
      _initialized = false;
    }
  }

  void _warmup(double noiseScale) {
    // Advance a few short steps so frame 0 already displays visible ribbons.
    for (var s = 0; s < math.min(trailLength - 1, 6); s++) {
      _advance(1.0 / 60.0, 1.0, noiseScale);
    }
  }

  void reallocate({
    required int particleCount,
    required int trailLength,
    required int colorCount,
    required int seed,
  }) {
    _initBuffers(particleCount, trailLength, colorCount, seed);
    notifyListeners();
  }

  void reassignColors(int colorCount, int seed) {
    final rng = math.Random(seed ^ 0x1B873593);
    for (var i = 0; i < particleCount; i++) {
      colorIndex[i] = colorCount > 0 ? rng.nextInt(colorCount) : 0;
    }
    notifyListeners();
  }

  void ensureSize(Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;
    if (!_initialized) {
      for (var i = 0; i < particleCount; i++) {
        final base = i * trailLength;
        trailX[base] *= w;
        trailY[base] *= h;
      }
      _width = w;
      _height = h;
      _initialized = true;
      _warmup(0.0035);
      return;
    }
    if (w == _width && h == _height) return;
    final sx = w / _width;
    final sy = h / _height;
    final total = particleCount * trailLength;
    for (var i = 0; i < total; i++) {
      trailX[i] *= sx;
      trailY[i] *= sy;
    }
    _width = w;
    _height = h;
  }

  void step({
    required double dt,
    required double speed,
    required double noiseScale,
  }) {
    if (!_initialized || _width <= 0.0 || _height <= 0.0) return;
    _advance(dt, speed, noiseScale);
    notifyListeners();
  }

  void _advance(double dt, double speed, double noiseScale) {
    _time += dt * 0.16 * speed;
    final w = _width;
    final h = _height;
    final tLen = trailLength;
    final baseVelocity = 68.0 * speed;
    final timeShiftX = _time * 0.8 + (_seed & 0xFF) * 0.13;
    final timeShiftY = _time * 0.55 + ((_seed >> 8) & 0xFF) * 0.17;

    for (var i = 0; i < particleCount; i++) {
      age[i] += dt;
      final base = i * tLen;
      final head = trailHead[i];
      var px = trailX[base + head];
      var py = trailY[base + head];

      if (age[i] >= maxAge[i] ||
          px < -16.0 ||
          px > w + 16.0 ||
          py < -16.0 ||
          py > h + 16.0) {
        px = _rng.nextDouble() * w;
        py = _rng.nextDouble() * h;
        trailHead[i] = 0;
        trailCount[i] = 1;
        trailX[base] = px;
        trailY[base] = py;
        age[i] = 0.0;
        continue;
      }

      final angle =
          _valueNoise2D(
            px * noiseScale + timeShiftX,
            py * noiseScale + timeShiftY,
          ) *
          math.pi *
          4.0;
      final dist = baseVelocity * speedMul[i] * dt;
      final nx = px + math.cos(angle) * dist;
      final ny = py + math.sin(angle) * dist;

      final nextHead = (head + 1) % tLen;
      trailHead[i] = nextHead;
      trailX[base + nextHead] = nx;
      trailY[base + nextHead] = ny;
      if (trailCount[i] < tLen) {
        trailCount[i]++;
      }
    }
  }

  static double _hash2D(int ix, int iy) {
    var n = ix * 374761393 + iy * 668265263;
    n = (n ^ (n >> 13)) * 1274126177;
    return ((n ^ (n >> 16)) & 0x7FFFFFFF) / 2147483647.0;
  }

  static double _valueNoise2D(double x, double y) {
    final ix = x.floor();
    final iy = y.floor();
    final fx = x - ix;
    final fy = y - iy;
    // Quintic smoothstep for C2-continuous flow lines.
    final u = fx * fx * fx * (fx * (fx * 6.0 - 15.0) + 10.0);
    final v = fy * fy * fy * (fy * (fy * 6.0 - 15.0) + 10.0);

    final a = _hash2D(ix, iy);
    final b = _hash2D(ix + 1, iy);
    final c = _hash2D(ix, iy + 1);
    final d = _hash2D(ix + 1, iy + 1);

    final ab = a + (b - a) * u;
    final cd = c + (d - c) * u;
    return ab + (cd - ab) * v;
  }
}

class _EcFlowFieldPainter extends CustomPainter {
  _EcFlowFieldPainter({
    required this.sim,
    required this.colors,
    required this.strokeWidth,
  }) : super(repaint: sim);

  final _FlowFieldSim sim;
  final List<Color> colors;
  final double strokeWidth;

  final Path _path = Path();
  final Paint _paint = Paint()
    ..style = .stroke
    ..strokeCap = .round
    ..strokeJoin = .round
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || colors.isEmpty) return;
    sim.ensureSize(size);

    final pCount = sim.particleCount;
    final tLen = sim.trailLength;
    final trailX = sim.trailX;
    final trailY = sim.trailY;
    final trailHead = sim.trailHead;
    final trailCount = sim.trailCount;
    final colorIndex = sim.colorIndex;
    final cLen = colors.length;

    _paint.strokeWidth = strokeWidth;

    for (var c = 0; c < cLen; c++) {
      _path.reset();
      var hasAny = false;

      for (var i = 0; i < pCount; i++) {
        if (colorIndex[i] % cLen != c) continue;
        final count = trailCount[i];
        if (count < 2) continue;
        hasAny = true;

        final base = i * tLen;
        final oldest = (trailHead[i] - count + 1 + tLen) % tLen;
        _path.moveTo(trailX[base + oldest], trailY[base + oldest]);
        for (var k = 1; k < count; k++) {
          final idx = (oldest + k) % tLen;
          _path.lineTo(trailX[base + idx], trailY[base + idx]);
        }
      }

      if (hasAny) {
        _paint.color = colors[c];
        canvas.drawPath(_path, _paint);
      }
    }
  }

  @override
  bool shouldRepaint(_EcFlowFieldPainter oldDelegate) =>
      oldDelegate.sim != sim ||
      oldDelegate.colors != colors ||
      oldDelegate.strokeWidth != strokeWidth;
}
