// ec_game_of_life_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../core/sim/ec_sim_game_of_life.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Conway's Game of Life cellular automaton backdrop with smooth fade trails.
///
/// Uses double-buffered [Uint8List] cell grids (pure `B3/S23` rules on a
/// toroidal grid) paired with a [Float32List] fade buffer so discrete
/// generation steps render as soft, organic glowing pixels at 60fps. When
/// [autoReseed] is `true` (default), a colliding pair of Conway Gliders is
/// launched whenever the board dies out or enters a period-1 or period-2
/// stagnant loop; set [autoReseed] to `false` for strictly non-intervening
/// `B3/S23` evolution.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.gameOfLife()
/// ```
///
/// ### Customizing cell size, palette, and generation rate
/// ```dart
/// const EcBackdrop.gameOfLife(
///   cellSize: 16.0,
///   aliveColor: Color(0xCC38BDF8),
///   trailColor: Color(0x450284C7),
///   stepRate: 8.0,
///   density: 0.25,
/// )
/// ```
///
/// Set [stepRate] to `0.0` for a frozen cell pattern with no active [Ticker].
class const EcGameOfLifeBackdrop({
  super.key,

  /// Width and height of each square cell in logical pixels. Must be `>= 4.0`.
  /// Defaults to `14.0`.
  final double cellSize = EcSimGameOfLifeDefaults.cellSize,

  /// Color of currently living cells. Defaults to translucent emerald green.
  final Color aliveColor = const Color(EcSimGameOfLifeDefaults.aliveColor),

  /// Color of recently vacated cells as their fade trail decays.
  final Color trailColor = const Color(EcSimGameOfLifeDefaults.trailColor),

  /// Initial fraction of living cells in `(0.0, 1.0)`. Defaults to `0.22`.
  ///
  /// Under `B3/S23` rules, values around `0.20`–`0.45` sustain the liveliest
  /// evolution, while values above `0.55` rapidly die off on the first
  /// generation due to overpopulation (`>= 4` live neighbors).
  final double density = EcSimGameOfLifeDefaults.density,

  /// Number of cellular automaton generations per second. Set to `0.0` to
  /// freeze with no active [Ticker]. Defaults to `6.0`.
  final double stepRate = EcSimGameOfLifeDefaults.stepRate,

  /// Gap inset on each side of a cell in logical pixels. Must be `>= 0.0`.
  /// Defaults to `1.5`.
  final double cellPadding = EcSimGameOfLifeDefaults.cellPadding,

  /// Corner radius of each cell tile in logical pixels. Must be `>= 0.0`.
  /// Defaults to `2.5`.
  final double borderRadius = EcSimGameOfLifeDefaults.borderRadius,

  /// Deterministic random seed for initial board population. Defaults to `61`.
  final int seed = EcSimGameOfLifeDefaults.seed,

  /// Whether to automatically launch a colliding pair of Conway Gliders when
  /// the board dies out or settles into a period-1 or period-2 stagnant loop.
  ///
  /// Set to `false` for strictly pure `B3/S23` evolution without intervention.
  /// Defaults to `true`.
  final bool autoReseed = EcSimGameOfLifeDefaults.autoReseed,

  /// Global opacity multiplier applied to all rendered colors. Must be in
  /// `[0.0, 1.0]`. At `0.0`, painting is skipped and the internal [Ticker] is
  /// disposed for zero idle CPU cost. Defaults to `1.0`.
  @override final double opacity = EcSimGameOfLifeDefaults.opacity,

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
    : assert(cellSize >= 4.0, 'cellSize must be at least 4.0.'),
      assert(
        density > 0.0 && density < 1.0,
        'density must be between 0.0 and 1.0.',
      ),
      assert(stepRate >= 0.0, 'stepRate must be non-negative.'),
      assert(cellPadding >= 0.0, 'cellPadding must be non-negative.'),
      assert(borderRadius >= 0.0, 'borderRadius must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  State<EcGameOfLifeBackdrop> createState() => _EcGameOfLifeBackdropState();
}

class _EcGameOfLifeBackdropState extends State<EcGameOfLifeBackdrop>
    with TickerProviderStateMixin, EcBackdropTickerMixin {
  final EcBackdropRepaintNotifier _repaint = EcBackdropRepaintNotifier();
  late final EcSimGameOfLife _sim;

  @override
  EcBackdropController? get backdropController => widget.controller;

  @override
  bool get backdropAutoStart => widget.autoStart;

  @override
  bool get backdropHasActiveRate => widget.stepRate > 0.0;

  @override
  double get backdropOpacity => widget.opacity;

  @override
  Duration get backdropFadeInDuration => widget.fadeInDuration;

  @override
  Duration get backdropFadeOutDuration => widget.fadeOutDuration;

  @override
  void onBackdropTick(double dt) {
    _sim.step(dt, stepRate: widget.stepRate);
    _repaint.notify();
  }

  @override
  void onBackdropReset() {
    _sim.reset(density: widget.density, seed: widget.seed);
    _repaint.notify();
  }

  @override
  void initState() {
    super.initState();
    _sim = EcSimGameOfLife(
      density: widget.density,
      seed: widget.seed,
      autoReseed: widget.autoReseed,
    );
    initBackdropPlayback();
  }

  @override
  void didUpdateWidget(covariant EcGameOfLifeBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.autoReseed != widget.autoReseed) {
      _sim.autoReseed = widget.autoReseed;
    }
    if (oldWidget.cellSize != widget.cellSize ||
        oldWidget.density != widget.density ||
        oldWidget.seed != widget.seed) {
      _sim.reset(density: widget.density, seed: widget.seed);
      _repaint.notify();
    }
    updateBackdropPlayback(
      oldController: oldWidget.controller,
      oldAutoStart: oldWidget.autoStart,
      rateChanged:
          oldWidget.stepRate != widget.stepRate ||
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
          painter: _EcGameOfLifePainter(
            repaint: _repaint,
            sim: _sim,
            cellSize: widget.cellSize,
            aliveColor: ecScaleColorOpacity(widget.aliveColor, widget.opacity),
            trailColor: ecScaleColorOpacity(widget.trailColor, widget.opacity),
            cellPadding: widget.cellPadding,
            borderRadius: widget.borderRadius,
          ),
        ),
      ),
    ),
  );
}

class _EcGameOfLifePainter extends CustomPainter {
  _EcGameOfLifePainter({
    required this.repaint,
    required this.sim,
    required this.cellSize,
    required this.aliveColor,
    required this.trailColor,
    required this.cellPadding,
    required this.borderRadius,
  }) : super(repaint: repaint) {
    final baseAliveAlpha = aliveColor.a;
    final baseTrailAlpha = trailColor.a;
    _aliveColors = List<Color>.generate(_fadeBuckets, (b) {
      if (b == _fadeBuckets - 1) return aliveColor;
      final factor = (b + 0.5) / _fadeBuckets;
      return aliveColor.withValues(
        alpha: (baseAliveAlpha * factor).clamp(0.0, 1.0),
      );
    }, growable: false);
    _trailColors = List<Color>.generate(_fadeBuckets, (b) {
      final factor = (b + 0.5) / _fadeBuckets;
      return trailColor.withValues(
        alpha: (baseTrailAlpha * factor).clamp(0.0, 1.0),
      );
    }, growable: false);
  }

  static const int _fadeBuckets = 4;

  final EcBackdropRepaintNotifier repaint;
  final EcSimGameOfLife sim;
  final double cellSize;
  final Color aliveColor;
  final Color trailColor;
  final double cellPadding;
  final double borderRadius;

  final Paint _paint = Paint()..isAntiAlias = true;
  final List<Path> _alivePaths = List<Path>.generate(
    _fadeBuckets,
    (_) => Path(),
    growable: false,
  );
  final List<Path> _trailPaths = List<Path>.generate(
    _fadeBuckets,
    (_) => Path(),
    growable: false,
  );
  final Uint8List _aliveHasAny = Uint8List(_fadeBuckets);
  final Uint8List _trailHasAny = Uint8List(_fadeBuckets);
  late final List<Color> _aliveColors;
  late final List<Color> _trailColors;

  static void _addRect(Path path, double l, double t, double r, double b) {
    path
      ..moveTo(l, t)
      ..lineTo(r, t)
      ..lineTo(r, b)
      ..lineTo(l, b)
      ..close();
  }

  static void _addRoundedRect(
    Path path,
    double l,
    double t,
    double r,
    double b,
    double rad,
  ) {
    path
      ..moveTo(l + rad, t)
      ..lineTo(r - rad, t)
      ..quadraticBezierTo(r, t, r, t + rad)
      ..lineTo(r, b - rad)
      ..quadraticBezierTo(r, b, r - rad, b)
      ..lineTo(l + rad, b)
      ..quadraticBezierTo(l, b, l, b - rad)
      ..lineTo(l, t + rad)
      ..quadraticBezierTo(l, t, l + rad, t)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    sim.ensureGrid(size.width, size.height, cellSize);

    final cols = sim.cols;
    final rows = sim.rows;
    final curr = sim.curr;
    final fade = sim.fade;
    final tileExtent = math.max(1.0, cellSize - cellPadding * 2.0);
    final rad = math.min(borderRadius, tileExtent * 0.5);
    final hasRadius = rad > 0.0;

    for (var b = 0; b < _fadeBuckets; b++) {
      _alivePaths[b].reset();
      _trailPaths[b].reset();
    }
    _aliveHasAny.fillRange(0, _fadeBuckets, 0);
    _trailHasAny.fillRange(0, _fadeBuckets, 0);

    for (var y = 0; y < rows; y++) {
      final top = y * cellSize + cellPadding;
      final bottom = top + tileExtent;
      final rowOffset = y * cols;
      for (var x = 0; x < cols; x++) {
        final idx = rowOffset + x;
        final f = fade[idx];
        if (f <= 0.01) continue;

        final bucket = (f * _fadeBuckets).floor().clamp(0, _fadeBuckets - 1);
        final Path target;
        if (curr[idx] == 1) {
          target = _alivePaths[bucket];
          _aliveHasAny[bucket] = 1;
        } else {
          target = _trailPaths[bucket];
          _trailHasAny[bucket] = 1;
        }

        final left = x * cellSize + cellPadding;
        final right = left + tileExtent;
        if (hasRadius) {
          _addRoundedRect(target, left, top, right, bottom, rad);
        } else {
          _addRect(target, left, top, right, bottom);
        }
      }
    }

    for (var b = 0; b < _fadeBuckets; b++) {
      if (_trailHasAny[b] != 0) {
        _paint.color = _trailColors[b];
        canvas.drawPath(_trailPaths[b], _paint);
      }
    }
    for (var b = 0; b < _fadeBuckets; b++) {
      if (_aliveHasAny[b] != 0) {
        _paint.color = _aliveColors[b];
        canvas.drawPath(_alivePaths[b], _paint);
      }
    }
  }

  @override
  bool shouldRepaint(_EcGameOfLifePainter oldDelegate) =>
      oldDelegate.repaint != repaint ||
      oldDelegate.sim != sim ||
      oldDelegate.cellSize != cellSize ||
      oldDelegate.aliveColor != aliveColor ||
      oldDelegate.trailColor != trailColor ||
      oldDelegate.cellPadding != cellPadding ||
      oldDelegate.borderRadius != borderRadius;
}
