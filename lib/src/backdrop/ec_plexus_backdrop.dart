// ec_plexus_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Drifting constellation / plexus network backdrop with proximity-faded edges.
///
/// Uses flat [Float64List] node buffers, a zero-allocation spatial hash grid
/// ([Int32List]) for neighbor edge discovery, 4 distance-alpha batched [Path]
/// buckets, and `canvas.drawRawPoints` for nodes so frames stay fast and
/// GC-free.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.plexus()
/// ```
///
/// ### Customizing colors, link distance, and density
/// ```dart
/// const EcBackdrop.plexus(
///   nodeCount: 70,
///   maxDistance: 120.0,
///   nodeColor: Color(0xE638BDF8),
///   lineColor: Color(0x99818CF8),
///   nodeRadius: 2.5,
///   strokeWidth: 1.1,
/// )
/// ```
///
/// Set [speed] to `0.0` for a static constellation with no active [Ticker].
class const EcPlexusBackdrop({
  super.key,

  /// Number of network nodes. Must be positive. Defaults to `55`.
  final int nodeCount = 55,

  /// Maximum distance in logical pixels between two nodes to draw a connecting
  /// edge. Must be positive. Defaults to `110.0`.
  final double maxDistance = 110.0,

  /// Color of the circular node dots. Defaults to translucent sky blue.
  final Color nodeColor = const Color(0xCC93C5FD),

  /// Base color of connecting edges (alpha fades smoothly with distance).
  final Color lineColor = const Color(0x8838BDF8),

  /// Radius of each node dot in logical pixels. Must be positive.
  /// Defaults to `2.2`.
  final double nodeRadius = 2.2,

  /// Stroke width of connecting edges in logical pixels. Must be positive.
  /// Defaults to `1.0`.
  final double strokeWidth = 1.0,

  /// Node drift speed multiplier. Set to `0.0` for a static network with no
  /// active [Ticker]. Defaults to `1.0`.
  final double speed = 1.0,

  /// Deterministic random seed for initial node positions and velocities.
  /// Defaults to `41`.
  final int seed = 41,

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
    : assert(nodeCount > 0, 'nodeCount must be positive.'),
      assert(maxDistance > 0.0, 'maxDistance must be positive.'),
      assert(nodeRadius > 0.0, 'nodeRadius must be positive.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(speed >= 0.0, 'speed must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcPlexusBackdrop> createState() => _EcPlexusBackdropState();
}

class _EcPlexusBackdropState extends State<EcPlexusBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  late final _PlexusSim _sim;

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
    _sim.reallocate(count: widget.nodeCount, seed: widget.seed);
  }

  @override
  void initState() {
    super.initState();
    _sim = _PlexusSim(count: widget.nodeCount, seed: widget.seed);
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcPlexusBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.nodeCount != widget.nodeCount ||
        oldWidget.seed != widget.seed) {
      _sim.reallocate(count: widget.nodeCount, seed: widget.seed);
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
          painter: _EcPlexusPainter(
            sim: _sim,
            maxDistance: widget.maxDistance,
            nodeColor: ecScaleColorOpacity(widget.nodeColor, widget.opacity),
            lineColor: ecScaleColorOpacity(widget.lineColor, widget.opacity),
            nodeRadius: widget.nodeRadius,
            strokeWidth: widget.strokeWidth,
          ),
        ),
      ),
    ),
  );
}

class _PlexusSim extends ChangeNotifier {
  _PlexusSim({required int count, required int seed}) {
    _initBuffers(count, seed);
  }

  late int count;
  late Float64List x;
  late Float64List y;
  late Float64List vx;
  late Float64List vy;
  late Float32List pointBuffer;

  // Spatial hash grid buffers (reused across frames).
  Int32List cellHead = Int32List(0);
  late Int32List nextNode;

  double _width = 0.0;
  double _height = 0.0;
  bool _initialized = false;

  void _initBuffers(int n, int seed) {
    count = n;
    x = Float64List(n);
    y = Float64List(n);
    vx = Float64List(n);
    vy = Float64List(n);
    pointBuffer = Float32List(n * 2);
    nextNode = Int32List(n);

    final rng = math.Random(seed);
    for (var i = 0; i < n; i++) {
      x[i] = rng.nextDouble();
      y[i] = rng.nextDouble();
      final angle = rng.nextDouble() * math.pi * 2.0;
      final spd = 14.0 + rng.nextDouble() * 24.0;
      vx[i] = math.cos(angle) * spd;
      vy[i] = math.sin(angle) * spd;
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

  void reallocate({required int count, required int seed}) {
    _initBuffers(count, seed);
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

  void step({required double dt, required double speed}) {
    if (!_initialized || _width <= 0.0 || _height <= 0.0) return;

    final w = _width;
    final h = _height;
    for (var i = 0; i < count; i++) {
      var nx = x[i] + vx[i] * speed * dt;
      var ny = y[i] + vy[i] * speed * dt;
      if (nx < 0.0) {
        nx = 0.0;
        vx[i] = vx[i].abs();
      } else if (nx > w) {
        nx = w;
        vx[i] = -vx[i].abs();
      }
      if (ny < 0.0) {
        ny = 0.0;
        vy[i] = vy[i].abs();
      } else if (ny > h) {
        ny = h;
        vy[i] = -vy[i].abs();
      }
      x[i] = nx;
      y[i] = ny;
    }

    notifyListeners();
  }
}

class _EcPlexusPainter extends CustomPainter {
  _EcPlexusPainter({
    required this.sim,
    required this.maxDistance,
    required this.nodeColor,
    required this.lineColor,
    required this.nodeRadius,
    required this.strokeWidth,
  }) : super(repaint: sim) {
    final baseLineAlpha = lineColor.a;
    _bucketColors = List<Color>.generate(_bucketCount, (b) {
      final alphaFactor = (b + 0.65) / _bucketCount;
      return lineColor.withValues(
        alpha: (baseLineAlpha * alphaFactor).clamp(0.0, 1.0),
      );
    }, growable: false);
  }

  final _PlexusSim sim;
  final double maxDistance;
  final Color nodeColor;
  final Color lineColor;
  final double nodeRadius;
  final double strokeWidth;

  static const int _bucketCount = 4;
  final List<Path> _buckets = List.generate(_bucketCount, (_) => Path());
  final Uint8List _bucketHasEdges = Uint8List(_bucketCount);
  late final List<Color> _bucketColors;
  final Paint _linePaint = Paint()
    ..style = .stroke
    ..strokeCap = .round
    ..isAntiAlias = true;
  final Paint _nodePaint = Paint()
    ..strokeCap = .round
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    sim.ensureSize(size);

    final n = sim.count;
    final x = sim.x;
    final y = sim.y;
    final pts = sim.pointBuffer;

    for (var b = 0; b < _bucketCount; b++) {
      _buckets[b].reset();
    }

    // Build spatial hash grid with cell size == maxDistance.
    final invCell = 1.0 / maxDistance;
    final cols = math.max(1, (size.width * invCell).ceil());
    final rows = math.max(1, (size.height * invCell).ceil());
    final totalCells = cols * rows;
    if (sim.cellHead.length < totalCells) {
      sim.cellHead = Int32List(totalCells);
    }
    final cellHead = sim.cellHead;
    final nextNode = sim.nextNode;
    cellHead.fillRange(0, totalCells, -1);

    for (var i = 0; i < n; i++) {
      final xi = x[i];
      final yi = y[i];
      pts[i * 2] = xi;
      pts[i * 2 + 1] = yi;

      var cx = (xi * invCell).floor();
      var cy = (yi * invCell).floor();
      if (cx < 0) {
        cx = 0;
      } else if (cx >= cols) {
        cx = cols - 1;
      }
      if (cy < 0) {
        cy = 0;
      } else if (cy >= rows) {
        cy = rows - 1;
      }
      final cell = cy * cols + cx;
      nextNode[i] = cellHead[cell];
      cellHead[cell] = i;
    }

    final maxDistSq = maxDistance * maxDistance;
    final invMaxDist = 1.0 / maxDistance;
    _bucketHasEdges.fillRange(0, _bucketCount, 0);

    for (var i = 0; i < n; i++) {
      final xi = x[i];
      final yi = y[i];
      var cx = (xi * invCell).floor();
      var cy = (yi * invCell).floor();
      if (cx < 0) {
        cx = 0;
      } else if (cx >= cols) {
        cx = cols - 1;
      }
      if (cy < 0) {
        cy = 0;
      } else if (cy >= rows) {
        cy = rows - 1;
      }

      final minY = cy > 0 ? cy - 1 : 0;
      final maxY = cy < rows - 1 ? cy + 1 : rows - 1;
      final minX = cx > 0 ? cx - 1 : 0;
      final maxX = cx < cols - 1 ? cx + 1 : cols - 1;

      for (var ny = minY; ny <= maxY; ny++) {
        final rowOffset = ny * cols;
        for (var nx = minX; nx <= maxX; nx++) {
          var j = cellHead[rowOffset + nx];
          while (j != -1) {
            // Only visit each undirected pair once (j > i).
            if (j > i) {
              final dx = x[j] - xi;
              final dy = y[j] - yi;
              final distSq = dx * dx + dy * dy;
              if (distSq < maxDistSq) {
                final t = 1.0 - math.sqrt(distSq) * invMaxDist;
                var bucket = (t * _bucketCount).floor();
                if (bucket >= _bucketCount) bucket = _bucketCount - 1;
                if (bucket < 0) bucket = 0;
                _buckets[bucket]
                  ..moveTo(xi, yi)
                  ..lineTo(x[j], y[j]);
                _bucketHasEdges[bucket] = 1;
              }
            }
            j = nextNode[j];
          }
        }
      }
    }

    _linePaint.strokeWidth = strokeWidth;
    for (var b = 0; b < _bucketCount; b++) {
      if (_bucketHasEdges[b] == 0) continue;
      _linePaint.color = _bucketColors[b];
      canvas.drawPath(_buckets[b], _linePaint);
    }

    _nodePaint
      ..color = nodeColor
      ..strokeWidth = nodeRadius * 2.0;
    canvas.drawRawPoints(ui.PointMode.points, pts, _nodePaint);
  }

  @override
  bool shouldRepaint(_EcPlexusPainter oldDelegate) =>
      oldDelegate.sim != sim ||
      oldDelegate.maxDistance != maxDistance ||
      oldDelegate.nodeColor != nodeColor ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.nodeRadius != nodeRadius ||
      oldDelegate.strokeWidth != strokeWidth;
}
