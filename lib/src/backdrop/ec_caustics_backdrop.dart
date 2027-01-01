// ec_caustics_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Shimmering underwater Voronoi caustics light-web backdrop rendered in a
/// single GPU `canvas.drawVertices` call.
///
/// Computes the Voronoi ridge distance (`d2 - d1`) from orbiting seed points
/// across a pre-allocated triangular mesh, lighting cell boundaries like
/// refracted sunlight on a pool floor without requiring GLSL shader assets.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.caustics()
/// ```
///
/// ### Customizing water tint, density, and shimmer speed
/// ```dart
/// const EcBackdrop.caustics(
///   cellCount: 22,
///   color: Color(0xB306B6D4),
///   highlightColor: Color(0xE6ECFEFF),
///   speed: 0.85,
///   intensity: 1.15,
/// )
/// ```
///
/// Set [speed] to `0.0` for frozen caustics with no active [Ticker].
class const EcCausticsBackdrop({
  super.key,

  /// Number of orbiting Voronoi caustic cells. Must be `>= 3`.
  /// Defaults to `18`.
  final int cellCount = 18,

  /// Mid-tone caustic filament tint color. Defaults to translucent cyan.
  final Color color = const Color(0xB338BDF8),

  /// Peak highlight color along the brightest caustic ridges.
  final Color highlightColor = const Color(0xE6E0F2FE),

  /// Mesh sampling spacing in logical pixels. Smaller values produce sharper
  /// caustic filaments at slightly higher CPU cost. Must be `>= 8.0`.
  /// Defaults to `22.0`.
  final double resolution = 22.0,

  /// Caustic shimmer speed multiplier. Set to `0.0` for static caustics with
  /// no active [Ticker]. Defaults to `0.7`.
  final double speed = 0.7,

  /// Brightness / contrast multiplier for caustic ridges. Must be positive.
  /// Defaults to `1.0`.
  final double intensity = 1.0,

  /// Deterministic random seed for cell anchor positions and orbit phases.
  /// Defaults to `83`.
  final int seed = 83,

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
    : assert(cellCount >= 3, 'cellCount must be at least 3.'),
      assert(resolution >= 8.0, 'resolution must be at least 8.0.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(intensity > 0.0, 'intensity must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcCausticsBackdrop> createState() => _EcCausticsBackdropState();
}

class _EcCausticsBackdropState extends State<EcCausticsBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  late final _CausticsSim _sim;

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
    _sim.advance(dt * widget.speed);
  }

  @override
  void onBackdropReset() {
    _sim.reset(cellCount: widget.cellCount, seed: widget.seed);
  }

  @override
  void initState() {
    super.initState();
    _sim = _CausticsSim(cellCount: widget.cellCount, seed: widget.seed);
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcCausticsBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cellCount != widget.cellCount ||
        oldWidget.seed != widget.seed) {
      _sim.reallocate(cellCount: widget.cellCount, seed: widget.seed);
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
          painter: _EcCausticsPainter(
            sim: _sim,
            color: ecScaleColorOpacity(widget.color, widget.opacity),
            highlightColor: ecScaleColorOpacity(
              widget.highlightColor,
              widget.opacity,
            ),
            resolution: widget.resolution,
            intensity: widget.intensity,
          ),
        ),
      ),
    ),
  );
}

class _CausticsSim extends ChangeNotifier {
  _CausticsSim({required int cellCount, required int seed}) {
    _initSeeds(cellCount, seed);
  }

  late int cellCount;
  late Float64List anchorX;
  late Float64List anchorY;
  late Float64List orbitRx;
  late Float64List orbitRy;
  late Float64List phase;
  late Float64List freq;
  late Float64List seedX;
  late Float64List seedY;

  double time = 0.0;

  // Cached mesh buffers (reallocated only when viewport size/resolution change).
  double _width = 0.0;
  double _height = 0.0;
  double _resolution = 0.0;
  int cols = 0;
  int rows = 0;
  Float32List positions = Float32List(0);
  Int32List colors = Int32List(0);
  Uint16List indices = Uint16List(0);

  void _initSeeds(int n, int seed) {
    cellCount = n;
    anchorX = Float64List(n);
    anchorY = Float64List(n);
    orbitRx = Float64List(n);
    orbitRy = Float64List(n);
    phase = Float64List(n);
    freq = Float64List(n);
    seedX = Float64List(n);
    seedY = Float64List(n);

    final rng = math.Random(seed);
    for (var i = 0; i < n; i++) {
      anchorX[i] = rng.nextDouble();
      anchorY[i] = rng.nextDouble();
      orbitRx[i] = 0.05 + rng.nextDouble() * 0.09;
      orbitRy[i] = 0.05 + rng.nextDouble() * 0.09;
      phase[i] = rng.nextDouble() * math.pi * 2.0;
      freq[i] = 0.7 + rng.nextDouble() * 0.8;
    }
  }

  void reallocate({required int cellCount, required int seed}) {
    _initSeeds(cellCount, seed);
    notifyListeners();
  }

  void reset({required int cellCount, required int seed}) {
    time = 0.0;
    _initSeeds(cellCount, seed);
    notifyListeners();
  }

  void advance(double dt) {
    time += dt;
    notifyListeners();
  }

  void ensureMesh(Size size, double resolution) {
    if (size.width == _width &&
        size.height == _height &&
        resolution == _resolution) {
      return;
    }

    _width = size.width;
    _height = size.height;
    _resolution = resolution;

    // Keep vertex count within Uint16 index range (max 65535).
    cols = math.max(4, (_width / resolution).ceil().clamp(4, 180));
    rows = math.max(4, (_height / resolution).ceil().clamp(4, 180));
    final stride = cols + 1;
    final vCount = stride * (rows + 1);
    final stepX = _width / cols;
    final stepY = _height / rows;

    positions = Float32List(vCount * 2);
    colors = Int32List(vCount);
    indices = Uint16List(cols * rows * 6);

    var pIdx = 0;
    for (var r = 0; r <= rows; r++) {
      final y = r * stepY;
      for (var c = 0; c <= cols; c++) {
        positions[pIdx++] = c * stepX;
        positions[pIdx++] = y;
      }
    }

    var iIdx = 0;
    for (var r = 0; r < rows; r++) {
      final r0 = r * stride;
      final r1 = r0 + stride;
      for (var c = 0; c < cols; c++) {
        final tl = r0 + c;
        final tr = tl + 1;
        final bl = r1 + c;
        final br = bl + 1;
        indices[iIdx++] = tl;
        indices[iIdx++] = tr;
        indices[iIdx++] = br;
        indices[iIdx++] = tl;
        indices[iIdx++] = br;
        indices[iIdx++] = bl;
      }
    }
  }
}

class _EcCausticsPainter extends CustomPainter {
  _EcCausticsPainter({
    required this.sim,
    required this.color,
    required this.highlightColor,
    required this.resolution,
    required this.intensity,
  }) : super(repaint: sim);

  final _CausticsSim sim;
  final Color color;
  final Color highlightColor;
  final double resolution;
  final double intensity;

  final Paint _paint = Paint()..isAntiAlias = false;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    sim.ensureMesh(size, resolution);

    final w = size.width;
    final h = size.height;
    final n = sim.cellCount;
    final t = sim.time;
    final seedX = sim.seedX;
    final seedY = sim.seedY;

    for (var i = 0; i < n; i++) {
      final a = t * sim.freq[i] + sim.phase[i];
      seedX[i] = (sim.anchorX[i] + math.cos(a) * sim.orbitRx[i]) * w;
      seedY[i] = (sim.anchorY[i] + math.sin(a * 1.17) * sim.orbitRy[i]) * h;
    }

    final cols = sim.cols;
    final rows = sim.rows;
    final positions = sim.positions;
    final colBuf = sim.colors;
    final vCount = (cols + 1) * (rows + 1);

    // Characteristic cell radius scales sharpness with canvas area & cellCount.
    final avgCellSpan = math.sqrt((w * h) / n);
    final invSharpness = 1.0 / (avgCellSpan * 0.24);

    final baseR = color.r * 255.0;
    final baseG = color.g * 255.0;
    final baseB = color.b * 255.0;
    final baseA = color.a;

    final hiR = highlightColor.r * 255.0;
    final hiG = highlightColor.g * 255.0;
    final hiB = highlightColor.b * 255.0;
    final hiA = highlightColor.a;

    for (var v = 0; v < vCount; v++) {
      final px = positions[v * 2];
      final py = positions[v * 2 + 1];

      var d1Sq = double.infinity;
      var d2Sq = double.infinity;

      for (var i = 0; i < n; i++) {
        final dx = px - seedX[i];
        final dy = py - seedY[i];
        final dSq = dx * dx + dy * dy;
        if (dSq < d1Sq) {
          d2Sq = d1Sq;
          d1Sq = dSq;
        } else if (dSq < d2Sq) {
          d2Sq = dSq;
        }
      }

      // Voronoi ridge proximity: 1.0 on exact cell border, 0.0 inside cells.
      final edgeDist = math.sqrt(d2Sq) - math.sqrt(d1Sq);
      final raw = (1.0 - edgeDist * invSharpness).clamp(0.0, 1.0);
      final ridge = (raw * raw * intensity).clamp(0.0, 1.0);

      // Blend from base water filament color to bright caustic highlight peak.
      final hiMix = ridge * ridge;
      final r = (baseR + (hiR - baseR) * hiMix).round().clamp(0, 255);
      final g = (baseG + (hiG - baseG) * hiMix).round().clamp(0, 255);
      final b = (baseB + (hiB - baseB) * hiMix).round().clamp(0, 255);
      final a = ((baseA + (hiA - baseA) * hiMix) * ridge * 255.0).round().clamp(
        0,
        255,
      );

      colBuf[v] = (a << 24) | (r << 16) | (g << 8) | b;
    }

    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      positions,
      colors: colBuf,
      indices: sim.indices,
    );
    canvas.drawVertices(vertices, ui.BlendMode.dst, _paint);
  }

  @override
  bool shouldRepaint(_EcCausticsPainter oldDelegate) =>
      oldDelegate.sim != sim ||
      oldDelegate.color != color ||
      oldDelegate.highlightColor != highlightColor ||
      oldDelegate.resolution != resolution ||
      oldDelegate.intensity != intensity;
}
