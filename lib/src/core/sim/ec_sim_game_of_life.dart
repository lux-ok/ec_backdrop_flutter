// ec_sim_game_of_life.dart

/// Pure-Dart defaults and double-buffered Conway's Game of Life (`B3/S23`)
/// simulation with smooth fade trails and optional glider reseeding.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../ec_sim_argb.dart';

/// Canonical default parameter values for [EcSimGameOfLife].
abstract final class EcSimGameOfLifeDefaults {
  /// Default square cell width and height in logical pixels.
  static const double cellSize = 14.0;

  /// Default living cell color.
  static const EcSimArgb aliveColor = EcSimArgb(0xB334D399);

  /// Default decaying trail cell color.
  static const EcSimArgb trailColor = EcSimArgb(0x40059669);

  /// Default initial fraction of living cells.
  static const double density = 0.22;

  /// Default generations per second.
  static const double stepRate = 6.0;

  /// Default gap inset on each side of a cell in logical pixels.
  static const double cellPadding = 1.5;

  /// Default corner radius of each cell tile in logical pixels.
  static const double borderRadius = 2.5;

  /// Default deterministic random seed.
  static const int seed = 61;

  /// Whether colliding Conway Gliders are injected on stagnation by default.
  static const bool autoReseed = true;

  /// Default global opacity multiplier.
  static const double opacity = 1.0;
}

/// Zero-allocation toroidal Conway's Game of Life cellular automaton simulation.
class EcSimGameOfLife {
  /// Creates a Game of Life simulation seeded with [seed].
  EcSimGameOfLife({
    required this._density,
    required this._seed,
    required this.autoReseed,
  }) : _rng = math.Random(_seed);

  // Pair of Conway Gliders (SE + NW phase 1) verified in all 4 mirror
  // orientations to collide head-on and bloom to ~123 cells for ~298 steps.
  static const List<int> _kGliderA = <int>[1, 0, 2, 1, 0, 2, 1, 2, 2, 2];
  static const List<int> _kGliderB = <int>[9, 4, 8, 5, 9, 5, 8, 6, 10, 6];

  double _density;
  int _seed;

  /// Whether to inject a colliding pair of Conway Gliders when the board dies
  /// out or enters a period-1 or period-2 stagnant loop.
  bool autoReseed;
  math.Random _rng;

  /// Number of grid columns.
  int cols = 0;

  /// Number of grid rows.
  int rows = 0;

  /// Current generation binary cell grid (`0` dead, `1` alive).
  Uint8List curr = Uint8List(0);

  /// Back-buffer cell grid (holds generation `t - 2` before swap).
  Uint8List next = Uint8List(0);

  /// Per-cell smooth fade intensity in `[0.0, 1.0]`.
  Float32List fade = Float32List(0);

  double _accum = 0.0;
  int _stagnantSteps = 0;
  int _genCount = 0;

  /// Number of generations elapsed since initialization or last reseed.
  int get generationCount => _genCount;

  /// Clears grid dimensions and resets deterministic seeding state.
  void reset({required double density, required int seed}) {
    _density = density;
    _seed = seed;
    _rng = math.Random(seed);
    cols = 0;
    rows = 0;
    _accum = 0.0;
    _stagnantSteps = 0;
    _genCount = 0;
  }

  /// Ensures cell buffers match logical dimensions [width] by [height] at
  /// [cellSize], re-populating deterministically when dimensions change.
  void ensureGrid(double width, double height, double cellSize) {
    if (width <= 0.0 || height <= 0.0) {
      cols = 0;
      rows = 0;
      return;
    }
    final newCols = math.max(4, (width / cellSize).ceil());
    final newRows = math.max(4, (height / cellSize).ceil());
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
    _genCount = 0;
  }

  /// Advances generation accumulator and per-cell fade intensities by [dt]
  /// seconds.
  void step(double dt, {required double stepRate}) {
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
  }

  void _stepGeneration() {
    final c = cols;
    final r = rows;
    final canCheckPrev2 = _genCount >= 2;
    var changed = 0;
    var changedPrev2 = 0;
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
        if (isAlive != wasAlive) changed++;
        // Before overwriting, `next` holds generation t - 2.
        if (canCheckPrev2 && isAlive != next[idx]) changedPrev2++;
        next[idx] = isAlive;
        aliveTotal += isAlive;
      }
    }

    // Swap double buffers without allocation.
    final tmp = curr;
    curr = next;
    next = tmp;
    _genCount++;

    if (!autoReseed) {
      _stagnantSteps = 0;
      return;
    }

    // Launch colliding Gliders if the board dies out or locks in period 1/2.
    if (aliveTotal < 6 ||
        changed <= 2 ||
        (canCheckPrev2 && changedPrev2 == 0)) {
      _stagnantSteps++;
      if (_stagnantSteps >= 8) {
        _stagnantSteps = 0;
        _genCount = 0;
        _injectGliders(c, r);
      }
    } else {
      _stagnantSteps = 0;
    }
  }

  void _injectGliders(int c, int r) {
    final cx = _rng.nextInt(c);
    final cy = _rng.nextInt(r);
    final fx = _rng.nextBool() ? 1 : -1;
    final fy = _rng.nextBool() ? 1 : -1;

    // Clear a 1-cell border around Glider A and stamp it cleanly.
    for (var dy = -1; dy <= 3; dy++) {
      final ny = (cy + fy * dy) % r;
      final rowOffset = ny * c;
      for (var dx = -1; dx <= 3; dx++) {
        curr[rowOffset + ((cx + fx * dx) % c)] = 0;
      }
    }
    for (var i = 0; i < _kGliderA.length; i += 2) {
      final nx = (cx + fx * _kGliderA[i]) % c;
      final ny = (cy + fy * _kGliderA[i + 1]) % r;
      curr[ny * c + nx] = 1;
    }

    // Stamp Glider B on a head-on collision course when the board is large enough.
    if (c >= 14 && r >= 10) {
      for (var dy = 3; dy <= 7; dy++) {
        final ny = (cy + fy * dy) % r;
        final rowOffset = ny * c;
        for (var dx = 7; dx <= 11; dx++) {
          curr[rowOffset + ((cx + fx * dx) % c)] = 0;
        }
      }
      for (var i = 0; i < _kGliderB.length; i += 2) {
        final nx = (cx + fx * _kGliderB[i]) % c;
        final ny = (cy + fy * _kGliderB[i + 1]) % r;
        curr[ny * c + nx] = 1;
      }
    }
  }
}
