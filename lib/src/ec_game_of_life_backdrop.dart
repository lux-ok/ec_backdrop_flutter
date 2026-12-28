// ec_game_of_life_backdrop.dart

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';

/// Conway's Game of Life cellular automaton backdrop with smooth fade trails.
///
/// Uses double-buffered [Uint8List] cell grids (`B3/S23` rules on a toroidal
/// grid) paired with a [Float32List] fade buffer so discrete generation steps
/// render as soft, organic glowing pixels at 60fps. Automatically injects a
/// small live cluster if the board stagnates or dies out.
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
  final double cellSize = 14.0,

  /// Color of currently living cells. Defaults to translucent emerald green.
  final Color aliveColor = const Color(0xB334D399),

  /// Color of recently vacated cells as their fade trail decays.
  final Color trailColor = const Color(0x40059669),

  /// Initial fraction of living cells in `(0.0, 1.0)`. Defaults to `0.22`.
  final double density = 0.22,

  /// Number of cellular automaton generations per second. Set to `0.0` to
  /// freeze with no active [Ticker]. Defaults to `6.0`.
  final double stepRate = 6.0,

  /// Gap inset on each side of a cell in logical pixels. Must be `>= 0.0`.
  /// Defaults to `1.5`.
  final double cellPadding = 1.5,

  /// Corner radius of each cell tile in logical pixels. Must be `>= 0.0`.
  /// Defaults to `2.5`.
  final double borderRadius = 2.5,

  /// Deterministic random seed for initial board population. Defaults to `61`.
  final int seed = 61,
}) extends StatefulWidget implements EcBackdrop {
  this
    : assert(cellSize >= 4.0, 'cellSize must be at least 4.0.'),
      assert(
        density > 0.0 && density < 1.0,
        'density must be between 0.0 and 1.0.',
      ),
      assert(stepRate >= 0.0, 'stepRate must be non-negative.'),
      assert(cellPadding >= 0.0, 'cellPadding must be non-negative.'),
      assert(borderRadius >= 0.0, 'borderRadius must be non-negative.');

  @override
  State<EcGameOfLifeBackdrop> createState() => _EcGameOfLifeBackdropState();
}

class _EcGameOfLifeBackdropState extends State<EcGameOfLifeBackdrop>
    with SingleTickerProviderStateMixin {
  late final _LifeSim _sim;
  Ticker? _ticker;
  Duration _lastElapsed = Duration.zero;

  void _syncTicker() {
    if (widget.stepRate == 0.0) {
      _ticker?.dispose();
      _ticker = null;
      _lastElapsed = Duration.zero;
      return;
    }
    if (_ticker != null) return;
    _lastElapsed = Duration.zero;
    _ticker = createTicker((elapsed) {
      final dt = _lastElapsed == Duration.zero
          ? (1.0 / 60.0)
          : (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
      _lastElapsed = elapsed;
      if (dt <= 0.0) return;
      _sim.tick(dt: dt > 0.05 ? 0.05 : dt, stepRate: widget.stepRate);
    })..start();
  }

  @override
  void initState() {
    super.initState();
    _sim = _LifeSim(density: widget.density, seed: widget.seed);
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant EcGameOfLifeBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cellSize != widget.cellSize ||
        oldWidget.density != widget.density ||
        oldWidget.seed != widget.seed) {
      _sim.reset(density: widget.density, seed: widget.seed);
    }
    if (oldWidget.stepRate != widget.stepRate) {
      _syncTicker();
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _sim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ClipRect(
      child: CustomPaint(
        painter: _EcGameOfLifePainter(
          sim: _sim,
          cellSize: widget.cellSize,
          aliveColor: widget.aliveColor,
          trailColor: widget.trailColor,
          cellPadding: widget.cellPadding,
          borderRadius: widget.borderRadius,
        ),
      ),
    ),
  );
}

class _LifeSim extends ChangeNotifier {
  _LifeSim({required double density, required int seed})
    : _density = density,
      _seed = seed,
      _rng = math.Random(seed);

  double _density;
  int _seed;
  math.Random _rng;

  int cols = 0;
  int rows = 0;
  Uint8List curr = Uint8List(0);
  Uint8List next = Uint8List(0);
  Float32List fade = Float32List(0);

  double _accum = 0.0;
  int _stagnantSteps = 0;

  void reset({required double density, required int seed}) {
    _density = density;
    _seed = seed;
    _rng = math.Random(seed);
    cols = 0;
    rows = 0;
    _accum = 0.0;
    _stagnantSteps = 0;
    notifyListeners();
  }

  void ensureGrid(Size size, double cellSize) {
    final newCols = math.max(4, (size.width / cellSize).ceil());
    final newRows = math.max(4, (size.height / cellSize).ceil());
    if (newCols == cols && newRows == rows) return;

    cols = newCols;
    rows = newRows;
    final total = cols * rows;
    curr = Uint8List(total);
    next = Uint8List(total);
    fade = Float32List(total);
    _rng = math.Random(_seed);

    for (var i = 0; i < total; i++) {
      final alive = _rng.nextDouble() < _density ? 1 : 0;
      curr[i] = alive;
      fade[i] = alive == 1 ? 1.0 : 0.0;
    }
    _stagnantSteps = 0;
  }

  void tick({required double dt, required double stepRate}) {
    if (cols == 0 || rows == 0) return;

    final total = cols * rows;
    final fadeRate = math.max(2.5, stepRate * 0.75) * dt;

    _accum += dt * stepRate;
    if (_accum >= 1.0) {
      _accum -= _accum.floorToDouble();
      _stepGeneration();
    }

    for (var i = 0; i < total; i++) {
      if (curr[i] == 1) {
        final v = fade[i] + fadeRate * 2.2;
        fade[i] = v > 1.0 ? 1.0 : v;
      } else if (fade[i] > 0.0) {
        final v = fade[i] - fadeRate;
        fade[i] = v < 0.0 ? 0.0 : v;
      }
    }

    notifyListeners();
  }

  void _stepGeneration() {
    final c = cols;
    final r = rows;
    var changed = 0;
    var aliveTotal = 0;

    for (var y = 0; y < r; y++) {
      final ym = (y == 0 ? r - 1 : y - 1) * c;
      final y0 = y * c;
      final yp = (y == r - 1 ? 0 : y + 1) * c;

      for (var x = 0; x < c; x++) {
        final xm = x == 0 ? c - 1 : x - 1;
        final xp = x == c - 1 ? 0 : x + 1;

        final neighbors =
            curr[ym + xm] +
            curr[ym + x] +
            curr[ym + xp] +
            curr[y0 + xm] +
            curr[y0 + xp] +
            curr[yp + xm] +
            curr[yp + x] +
            curr[yp + xp];

        final idx = y0 + x;
        final wasAlive = curr[idx];
        final isAlive =
            (wasAlive == 1 && (neighbors == 2 || neighbors == 3)) ||
                (wasAlive == 0 && neighbors == 3)
            ? 1
            : 0;
        next[idx] = isAlive;
        if (isAlive != wasAlive) changed++;
        aliveTotal += isAlive;
      }
    }

    // Swap double buffers without allocation.
    final tmp = curr;
    curr = next;
    next = tmp;

    // Auto-seed a small R-pentomino / cluster if the board dies or freezes.
    if (aliveTotal < 6 || changed <= 2) {
      _stagnantSteps++;
      if (_stagnantSteps >= 8) {
        _stagnantSteps = 0;
        final cx = _rng.nextInt(c);
        final cy = _rng.nextInt(r);
        for (var dy = -2; dy <= 2; dy++) {
          final ny = (cy + dy + r) % r;
          for (var dx = -2; dx <= 2; dx++) {
            if (_rng.nextDouble() < 0.5) {
              final nx = (cx + dx + c) % c;
              curr[ny * c + nx] = 1;
            }
          }
        }
      }
    } else {
      _stagnantSteps = 0;
    }
  }
}

class _EcGameOfLifePainter extends CustomPainter {
  _EcGameOfLifePainter({
    required this.sim,
    required this.cellSize,
    required this.aliveColor,
    required this.trailColor,
    required this.cellPadding,
    required this.borderRadius,
  }) : super(repaint: sim);

  final _LifeSim sim;
  final double cellSize;
  final Color aliveColor;
  final Color trailColor;
  final double cellPadding;
  final double borderRadius;

  final Paint _paint = Paint()..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    sim.ensureGrid(size, cellSize);

    final cols = sim.cols;
    final rows = sim.rows;
    final curr = sim.curr;
    final fade = sim.fade;
    final tileExtent = math.max(1.0, cellSize - cellPadding * 2.0);
    final radius = Radius.circular(borderRadius);
    final hasRadius = borderRadius > 0.0;

    for (var y = 0; y < rows; y++) {
      final top = y * cellSize + cellPadding;
      final rowOffset = y * cols;
      for (var x = 0; x < cols; x++) {
        final idx = rowOffset + x;
        final f = fade[idx];
        if (f <= 0.01) continue;

        if (curr[idx] == 1) {
          _paint.color = aliveColor.withValues(
            alpha: (aliveColor.a * f).clamp(0.0, 1.0),
          );
        } else {
          _paint.color = trailColor.withValues(
            alpha: (trailColor.a * f).clamp(0.0, 1.0),
          );
        }

        final rect = Rect.fromLTWH(
          x * cellSize + cellPadding,
          top,
          tileExtent,
          tileExtent,
        );
        if (hasRadius) {
          canvas.drawRRect(RRect.fromRectAndRadius(rect, radius), _paint);
        } else {
          canvas.drawRect(rect, _paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_EcGameOfLifePainter oldDelegate) =>
      oldDelegate.sim != sim ||
      oldDelegate.cellSize != cellSize ||
      oldDelegate.aliveColor != aliveColor ||
      oldDelegate.trailColor != trailColor ||
      oldDelegate.cellPadding != cellPadding ||
      oldDelegate.borderRadius != borderRadius;
}
