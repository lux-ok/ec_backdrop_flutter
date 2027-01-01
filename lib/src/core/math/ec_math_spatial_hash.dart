// ec_math_spatial_hash.dart

import 'dart:math' as math;
import 'dart:typed_data';

/// Zero-allocation 2D uniform spatial hash grid backed by flat [Int32List]
/// linked lists.
///
/// Reuses internal buffers across frames and reallocates only when the cell
/// grid or item capacity grows.
class EcMathSpatialHashGrid {
  Int32List _cellHead = Int32List(0);
  Int32List _nextItem = Int32List(0);
  int _cols = 0;
  int _rows = 0;
  int _totalCells = 0;
  double _invCellSize = 1.0;

  /// Number of columns in the current grid.
  int get cols => _cols;

  /// Number of rows in the current grid.
  int get rows => _rows;

  /// Total number of active cells (`cols * rows`).
  int get totalCells => _totalCells;

  /// Reciprocal of the cell size used in the last [rebuild].
  double get invCellSize => _invCellSize;

  /// Raw per-cell head-index buffer (`-1` marks an empty cell).
  ///
  /// Only indices `0..totalCells - 1` hold valid entries for the current frame.
  Int32List get cellHead => _cellHead;

  /// Raw singly-linked next-item index buffer (`-1` terminates each cell list).
  Int32List get nextItem => _nextItem;

  /// Rebuilds the grid from the first [count] positions in [xs] and [ys] over
  /// a [width] by [height] region divided into cells of size [cellSize].
  void rebuild({
    required double width,
    required double height,
    required double cellSize,
    required Float64List xs,
    required Float64List ys,
    required int count,
  }) {
    final safeCellSize = cellSize > 0.0 ? cellSize : 1.0;
    final invCell = 1.0 / safeCellSize;
    final cols = math.max(1, (width * invCell).ceil());
    final rows = math.max(1, (height * invCell).ceil());
    final totalCells = cols * rows;

    if (_cellHead.length < totalCells) {
      _cellHead = Int32List(totalCells);
    }
    if (_nextItem.length < count) {
      _nextItem = Int32List(count);
    }

    _cols = cols;
    _rows = rows;
    _totalCells = totalCells;
    _invCellSize = invCell;

    _cellHead.fillRange(0, totalCells, -1);

    for (var i = 0; i < count; i++) {
      final cx = cellX(xs[i]);
      final cy = cellY(ys[i]);
      final cell = cy * cols + cx;
      _nextItem[i] = _cellHead[cell];
      _cellHead[cell] = i;
    }
  }

  /// Maps logical coordinate [x] to a clamped column index in `[0, cols - 1]`.
  int cellX(double x) {
    if (_cols <= 0) return 0;
    final cx = (x * _invCellSize).floor();
    if (cx < 0) return 0;
    if (cx >= _cols) return _cols - 1;
    return cx;
  }

  /// Maps logical coordinate [y] to a clamped row index in `[0, rows - 1]`.
  int cellY(double y) {
    if (_rows <= 0) return 0;
    final cy = (y * _invCellSize).floor();
    if (cy < 0) return 0;
    if (cy >= _rows) return _rows - 1;
    return cy;
  }

  /// Calls [visit] for every item residing in the 3x3 cell neighborhood around
  /// ([x], [y]).
  ///
  /// When [wrap] is `true`, neighbor offsets wrap toroidally across grid
  /// boundaries while deduplicating cells on small grids (`cols < 3` or
  /// `rows < 3`) so no item is visited more than once.
  void forEachNeighbor(
    double x,
    double y,
    void Function(int index) visit, {
    bool wrap = false,
  }) {
    if (_totalCells == 0) return;

    final cx = cellX(x);
    final cy = cellY(y);
    final cols = _cols;
    final rows = _rows;

    final minDy = wrap ? (rows == 1 ? 0 : -1) : (cy > 0 ? -1 : 0);
    final maxDy = wrap ? (rows <= 2 ? (rows - 1) : 1) : (cy < rows - 1 ? 1 : 0);
    final minDx = wrap ? (cols == 1 ? 0 : -1) : (cx > 0 ? -1 : 0);
    final maxDx = wrap ? (cols <= 2 ? (cols - 1) : 1) : (cx < cols - 1 ? 1 : 0);

    // On 2-column or 2-row wrapped grids, iterate exact indices 0..1 to avoid
    // visiting the same wrapped cell twice.
    final wrapAllRows = wrap && rows <= 2;
    final wrapAllCols = wrap && cols <= 2;

    for (var oy = wrapAllRows ? 0 : minDy; oy <= maxDy; oy++) {
      var ny = wrapAllRows ? oy : cy + oy;
      if (wrap && !wrapAllRows) {
        if (ny < 0) {
          ny += rows;
        } else if (ny >= rows) {
          ny -= rows;
        }
      }
      final rowOffset = ny * cols;

      for (var ox = wrapAllCols ? 0 : minDx; ox <= maxDx; ox++) {
        var nx = wrapAllCols ? ox : cx + ox;
        if (wrap && !wrapAllCols) {
          if (nx < 0) {
            nx += cols;
          } else if (nx >= cols) {
            nx -= cols;
          }
        }

        var index = _cellHead[rowOffset + nx];
        while (index != -1) {
          visit(index);
          index = _nextItem[index];
        }
      }
    }
  }
}
