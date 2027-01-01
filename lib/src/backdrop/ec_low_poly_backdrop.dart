// ec_low_poly_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Animated low-poly faceted triangular mesh backdrop rendered in a single GPU
/// `canvas.drawVertices` call.
///
/// Uses a jittered grid triangulation whose vertices oscillate smoothly in
/// pre-allocated [Float32List] buffers, shading each triangular facet by its
/// dynamic orientation and position along [colors].
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.lowPoly()
/// ```
///
/// ### Customizing palette, facet size, and lighting
/// ```dart
/// const EcBackdrop.lowPoly(
///   colors: [Color(0xFF1E1B4B), Color(0xFF3730A3), Color(0xFF0EA5E9)],
///   cellSize: 64.0,
///   jitter: 0.45,
///   speed: 0.7,
///   lightIntensity: 0.22,
/// )
/// ```
///
/// Set [speed] to `0.0` for a static faceted mesh with no active [Ticker].
class const EcLowPolyBackdrop({
  super.key,

  /// Gradient color stops interpolated diagonally across the triangular mesh.
  /// If empty, nothing is painted.
  final List<Color> colors = const [
    Color(0xFF0F172A),
    Color(0xFF1E3A8A),
    Color(0xFF0284C7),
  ],

  /// Approximate width/height of each grid cell in logical pixels (each cell
  /// is split into two triangular facets). Must be positive. Defaults to `72.0`.
  final double cellSize = 72.0,

  /// Vertex jitter factor relative to [cellSize] in `[0.0, 0.48]`.
  /// Higher values create more irregular crystal facets. Defaults to `0.4`.
  final double jitter = 0.4,

  /// Vertex oscillation speed multiplier. Set to `0.0` for static facets with
  /// no active [Ticker]. Defaults to `0.6`.
  final double speed = 0.6,

  /// Directional facet lighting contrast in `[0.0, 0.5]`. Defaults to `0.18`.
  final double lightIntensity = 0.18,

  /// Deterministic random seed for vertex jitter and animation phases.
  /// Defaults to `53`.
  final int seed = 53,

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
    : assert(cellSize > 0.0, 'cellSize must be positive.'),
      assert(
        jitter >= 0.0 && jitter <= 0.48,
        'jitter must be between 0.0 and 0.48.',
      ),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        lightIntensity >= 0.0 && lightIntensity <= 0.5,
        'lightIntensity must be between 0.0 and 0.5.',
      ),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcLowPolyBackdrop> createState() => _EcLowPolyBackdropState();
}

class _EcLowPolyBackdropState extends State<EcLowPolyBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  late final _LowPolyMesh _mesh;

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
    _mesh.advance(dt * widget.speed);
  }

  @override
  void onBackdropReset() {
    _mesh.reset(seed: widget.seed);
  }

  @override
  void initState() {
    super.initState();
    _mesh = _LowPolyMesh(seed: widget.seed);
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcLowPolyBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seed != widget.seed ||
        oldWidget.cellSize != widget.cellSize ||
        oldWidget.jitter != widget.jitter) {
      _mesh.invalidate(seed: widget.seed);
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
    _mesh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => buildBackdropLayer(
    () => RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(
          painter: _EcLowPolyPainter(
            mesh: _mesh,
            colors: ecScaleColorsOpacity(widget.colors, widget.opacity),
            cellSize: widget.cellSize,
            jitter: widget.jitter,
            lightIntensity: widget.lightIntensity,
          ),
        ),
      ),
    ),
  );
}

class _LowPolyMesh extends ChangeNotifier {
  _LowPolyMesh({required this._seed});

  int _seed;
  double time = 0.0;

  double _width = 0.0;
  double _height = 0.0;
  double _cellSize = 0.0;
  double _jitter = 0.0;

  int cols = 0;
  int rows = 0;

  // Per-grid-vertex anchor coordinates and oscillation parameters.
  Float32List baseX = Float32List(0);
  Float32List baseY = Float32List(0);
  Float32List phase = Float32List(0);
  Float32List ampX = Float32List(0);
  Float32List ampY = Float32List(0);
  Float32List curX = Float32List(0);
  Float32List curY = Float32List(0);

  // Triangle-soup vertex buffers passed directly to ui.Vertices.raw.
  Float32List triPositions = Float32List(0);
  Int32List triColors = Int32List(0);

  void invalidate({required int seed}) {
    _seed = seed;
    _width = 0.0;
    _height = 0.0;
    notifyListeners();
  }

  void reset({required int seed}) {
    time = 0.0;
    _seed = seed;
    _width = 0.0;
    _height = 0.0;
    notifyListeners();
  }

  void advance(double dt) {
    time += dt;
    notifyListeners();
  }

  void ensureGrid(Size size, double cellSize, double jitter) {
    if (size.width == _width &&
        size.height == _height &&
        cellSize == _cellSize &&
        jitter == _jitter) {
      return;
    }

    _width = size.width;
    _height = size.height;
    _cellSize = cellSize;
    _jitter = jitter;

    // Extra 1-cell bleed around edges so oscillating vertices never leave gaps.
    cols = math.max(2, (_width / cellSize).ceil() + 2);
    rows = math.max(2, (_height / cellSize).ceil() + 2);
    final vCount = (cols + 1) * (rows + 1);
    final triCount = cols * rows * 2;

    baseX = Float32List(vCount);
    baseY = Float32List(vCount);
    phase = Float32List(vCount);
    ampX = Float32List(vCount);
    ampY = Float32List(vCount);
    curX = Float32List(vCount);
    curY = Float32List(vCount);
    triPositions = Float32List(triCount * 6);
    triColors = Int32List(triCount * 3);

    final rng = math.Random(_seed);
    final startX = -cellSize;
    final startY = -cellSize;
    final maxJitter = cellSize * jitter;

    var idx = 0;
    for (var r = 0; r <= rows; r++) {
      for (var c = 0; c <= cols; c++) {
        final isBorder = r == 0 || r == rows || c == 0 || c == cols;
        final jx = isBorder ? 0.0 : (rng.nextDouble() * 2.0 - 1.0) * maxJitter;
        final jy = isBorder ? 0.0 : (rng.nextDouble() * 2.0 - 1.0) * maxJitter;
        baseX[idx] = startX + c * cellSize + jx;
        baseY[idx] = startY + r * cellSize + jy;
        phase[idx] = rng.nextDouble() * math.pi * 2.0;
        ampX[idx] = isBorder ? 0.0 : cellSize * (0.08 + rng.nextDouble() * 0.1);
        ampY[idx] = isBorder ? 0.0 : cellSize * (0.08 + rng.nextDouble() * 0.1);
        idx++;
      }
    }
  }
}

class _EcLowPolyPainter extends CustomPainter {
  _EcLowPolyPainter({
    required this.mesh,
    required this.colors,
    required this.cellSize,
    required this.jitter,
    required this.lightIntensity,
  }) : super(repaint: mesh);

  final _LowPolyMesh mesh;
  final List<Color> colors;
  final double cellSize;
  final double jitter;
  final double lightIntensity;

  final Paint _paint = Paint()..isAntiAlias = false;

  Color _samplePalette(double t) {
    if (colors.length == 1) return colors[0];
    final clamped = t.clamp(0.0, 1.0);
    final scaled = clamped * (colors.length - 1);
    final idx = scaled.floor().clamp(0, colors.length - 2);
    final frac = scaled - idx;
    return Color.lerp(colors[idx], colors[idx + 1], frac) ?? colors[idx];
  }

  int _shadeColor(Color base, double shade) {
    final factor = (1.0 + shade).clamp(0.0, 1.8);
    final a = (base.a * 255.0).round().clamp(0, 255);
    final r = (base.r * 255.0 * factor).round().clamp(0, 255);
    final g = (base.g * 255.0 * factor).round().clamp(0, 255);
    final b = (base.b * 255.0 * factor).round().clamp(0, 255);
    return (a << 24) | (r << 16) | (g << 8) | b;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || colors.isEmpty) return;
    mesh.ensureGrid(size, cellSize, jitter);

    final cols = mesh.cols;
    final rows = mesh.rows;
    final stride = cols + 1;
    final vCount = stride * (rows + 1);
    final t = mesh.time;

    final baseX = mesh.baseX;
    final baseY = mesh.baseY;
    final phase = mesh.phase;
    final ampX = mesh.ampX;
    final ampY = mesh.ampY;
    final curX = mesh.curX;
    final curY = mesh.curY;

    for (var i = 0; i < vCount; i++) {
      final p = phase[i];
      curX[i] = baseX[i] + math.sin(t * 1.15 + p) * ampX[i];
      curY[i] = baseY[i] + math.cos(t * 0.95 + p * 1.3) * ampY[i];
    }

    final pos = mesh.triPositions;
    final colBuf = mesh.triColors;
    final invW = 1.0 / size.width;
    final invH = 1.0 / size.height;

    var pIdx = 0;
    var cIdx = 0;

    void writeTri(int a, int b, int c) {
      final ax = curX[a];
      final ay = curY[a];
      final bx = curX[b];
      final by = curY[b];
      final cx = curX[c];
      final cy = curY[c];

      pos[pIdx++] = ax;
      pos[pIdx++] = ay;
      pos[pIdx++] = bx;
      pos[pIdx++] = by;
      pos[pIdx++] = cx;
      pos[pIdx++] = cy;

      final midX = (ax + bx + cx) * (1.0 / 3.0);
      final midY = (ay + by + cy) * (1.0 / 3.0);
      final gradT = (midX * invW * 0.55 + midY * invH * 0.45);

      // Pseudo-normal facet tilt from edge vector orientation for crisp crystal
      // shading without needing 3D Z buffers.
      final edgeAngle = math.atan2(by - ay, bx - ax);
      final shade =
          math.sin(edgeAngle * 2.0 + t * 0.5 + (a + c) * 0.17) * lightIntensity;
      final argb = _shadeColor(_samplePalette(gradT), shade);

      colBuf[cIdx++] = argb;
      colBuf[cIdx++] = argb;
      colBuf[cIdx++] = argb;
    }

    for (var r = 0; r < rows; r++) {
      final rowStart = r * stride;
      final nextRow = (r + 1) * stride;
      for (var c = 0; c < cols; c++) {
        final tl = rowStart + c;
        final tr = tl + 1;
        final bl = nextRow + c;
        final br = bl + 1;
        // Alternate diagonal orientation to avoid regular striping artifacts.
        if (((r + c) & 1) == 0) {
          writeTri(tl, tr, br);
          writeTri(tl, br, bl);
        } else {
          writeTri(tl, tr, bl);
          writeTri(tr, br, bl);
        }
      }
    }

    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      pos,
      colors: colBuf,
    );
    canvas.drawVertices(vertices, ui.BlendMode.dst, _paint);
  }

  @override
  bool shouldRepaint(_EcLowPolyPainter oldDelegate) =>
      oldDelegate.mesh != mesh ||
      oldDelegate.colors != colors ||
      oldDelegate.cellSize != cellSize ||
      oldDelegate.jitter != jitter ||
      oldDelegate.lightIntensity != lightIntensity;
}
