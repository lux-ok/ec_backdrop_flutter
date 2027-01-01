// ec_backdrop_alignment.dart

/// Pure-Dart normalized alignment coordinates used by radial/focal backdrop
/// algorithms without depending on Flutter's `AlignmentGeometry`.
library;

/// Normalized point within a rectangle using `[-1.0, 1.0]` coordinates.
///
/// `(-1.0, -1.0)` is the top-left corner, `(0.0, 0.0)` is the center, and
/// `(1.0, 1.0)` is the bottom-right corner.
class const EcBackdropAlignment(final double x, final double y) {
  /// The top-left corner `(-1.0, -1.0)`.
  static const topLeft = EcBackdropAlignment(-1.0, -1.0);

  /// The center point along the top edge `(0.0, -1.0)`.
  static const topCenter = EcBackdropAlignment(0.0, -1.0);

  /// The top-right corner `(1.0, -1.0)`.
  static const topRight = EcBackdropAlignment(1.0, -1.0);

  /// The center point along the left edge `(-1.0, 0.0)`.
  static const centerLeft = EcBackdropAlignment(-1.0, 0.0);

  /// The center point `(0.0, 0.0)`.
  static const center = EcBackdropAlignment(0.0, 0.0);

  /// The center point along the right edge `(1.0, 0.0)`.
  static const centerRight = EcBackdropAlignment(1.0, 0.0);

  /// The bottom-left corner `(-1.0, 1.0)`.
  static const bottomLeft = EcBackdropAlignment(-1.0, 1.0);

  /// The center point along the bottom edge `(0.0, 1.0)`.
  static const bottomCenter = EcBackdropAlignment(0.0, 1.0);

  /// The bottom-right corner `(1.0, 1.0)`.
  static const bottomRight = EcBackdropAlignment(1.0, 1.0);

  /// Resolves this alignment to logical pixel coordinates `(cx, cy)` inside a
  /// rectangle of size [width] by [height].
  (double, double) alongSize(double width, double height) =>
      ((x + 1.0) * 0.5 * width, (y + 1.0) * 0.5 * height);

  /// Formats this alignment as a CSS percentage position pair (for example,
  /// `'50% 50%'` or `'25.5% 75%'`).
  String toCssPosition() =>
      '${_formatPercent((x + 1.0) * 50.0)}% ${_formatPercent((y + 1.0) * 50.0)}%';

  static String _formatPercent(double value) {
    final rounded = value.roundToDouble();
    if (value == rounded) return rounded.toInt().toString();
    var text = value.toStringAsFixed(2);
    while (text.endsWith('0')) {
      text = text.substring(0, text.length - 1);
    }
    if (text.endsWith('.')) {
      text = text.substring(0, text.length - 1);
    }
    return text;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EcBackdropAlignment && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'EcBackdropAlignment($x, $y)';
}
