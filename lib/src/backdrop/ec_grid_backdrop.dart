// ec_grid_backdrop.dart

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Pattern style rendered by [EcGridBackdrop].
enum EcGridPattern {
  /// Evenly spaced circular dot matrix drawn with `canvas.drawRawPoints`.
  dots,

  /// Intersecting horizontal and vertical hairline grid lines.
  lines,

  /// Evenly spaced crosshair plus-marks centered across the viewport.
  crosses,
}

/// Geometric dot-matrix, hairline grid, or crosshair backdrop painted directly
/// onto a [Canvas].
///
/// Caches point buffers and batched [Path] geometry per viewport [Size] inside
/// a [RepaintBoundary] so static grids render in a single GPU draw call with
/// minimal allocations on repaint.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.grid()
/// ```
///
/// ### Blueprint hairline grid preset
/// ```dart
/// const EcBackdrop.grid(
///   pattern: .lines,
///   spacing: 32.0,
///   color: Color(0x2438BDF8),
///   strokeWidth: 0.75,
/// )
/// ```
class const EcGridBackdrop({
  super.key,

  /// Pattern style to render. See [EcGridPattern]. Defaults to
  /// [EcGridPattern.dots].
  final EcGridPattern pattern = .dots,

  /// Center-to-center spacing between grid elements in logical pixels.
  /// Must be positive. Defaults to `24.0`.
  final double spacing = 24.0,

  /// Foreground color of dots, lines, or crosshairs. Defaults to translucent
  /// white.
  final Color color = const Color(0x30FFFFFF),

  /// Global opacity multiplier applied to [color]. Must be in `[0.0, 1.0]`.
  /// At `0.0`, painting is skipped completely. Defaults to `1.0`.
  @override final double opacity = 1.0,

  /// Stroke width used by [EcGridPattern.lines] and [EcGridPattern.crosses]
  /// in logical pixels. Must be positive. Defaults to `1.0`.
  final double strokeWidth = 1.0,

  /// Dot radius used by [EcGridPattern.dots] in logical pixels. Must be
  /// positive. Defaults to `1.5`.
  final double dotRadius = 1.5,

  /// Full width and height of each crosshair mark in [EcGridPattern.crosses]
  /// in logical pixels. Must be positive. Defaults to `5.0`.
  final double crossSize = 5.0,
}) extends StatelessWidget implements EcBackdrop {
  this
    : assert(spacing > 0.0, 'spacing must be positive.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(dotRadius > 0.0, 'dotRadius must be positive.'),
      assert(crossSize > 0.0, 'crossSize must be positive.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  Widget build(BuildContext context) {
    if (opacity == 0.0) return const SizedBox.expand();
    return IgnorePointer(
      child: RepaintBoundary(
        child: ClipRect(
          child: CustomPaint(
            painter: _EcGridPainter(
              pattern: pattern,
              spacing: spacing,
              color: color,
              opacity: opacity,
              strokeWidth: strokeWidth,
              dotRadius: dotRadius,
              crossSize: crossSize,
            ),
          ),
        ),
      ),
    );
  }
}

class _EcGridPainter extends CustomPainter {
  _EcGridPainter({
    required this.pattern,
    required this.spacing,
    required this.color,
    required this.opacity,
    required this.strokeWidth,
    required this.dotRadius,
    required this.crossSize,
  }) {
    final effectiveColor = ecScaleColorOpacity(color, opacity);
    switch (pattern) {
      case .dots:
        _paint
          ..color = effectiveColor
          ..strokeWidth = dotRadius * 2.0
          ..strokeCap = .round;
      case .lines:
        _paint
          ..style = .stroke
          ..color = effectiveColor
          ..strokeWidth = strokeWidth;
      case .crosses:
        _paint
          ..style = .stroke
          ..color = effectiveColor
          ..strokeWidth = strokeWidth
          ..strokeCap = .round;
    }
  }

  final EcGridPattern pattern;
  final double spacing;
  final Color color;
  final double opacity;
  final double strokeWidth;
  final double dotRadius;
  final double crossSize;

  final Paint _paint = Paint();
  Size _cachedSize = Size.zero;
  Float32List? _cachedDots;
  Path? _cachedPath;

  void _rebuildCache(Size size) {
    _cachedSize = size;
    switch (pattern) {
      case .dots:
        final cols = (size.width / spacing).ceil();
        final rows = (size.height / spacing).ceil();
        final len = cols * rows * 2;
        final points = (_cachedDots != null && _cachedDots!.length == len)
            ? _cachedDots!
            : (_cachedDots = Float32List(len));
        var idx = 0;
        final offsetX = (size.width % spacing) * 0.5;
        final offsetY = (size.height % spacing) * 0.5;
        for (var r = 0; r < rows; r++) {
          final y = offsetY + r * spacing;
          for (var c = 0; c < cols; c++) {
            points[idx++] = offsetX + c * spacing;
            points[idx++] = y;
          }
        }

      case .lines:
        final path = (_cachedPath ??= Path())..reset();
        final half = spacing * 0.5;
        for (var x = half; x < size.width; x += spacing) {
          path
            ..moveTo(x, 0.0)
            ..lineTo(x, size.height);
        }
        for (var y = half; y < size.height; y += spacing) {
          path
            ..moveTo(0.0, y)
            ..lineTo(size.width, y);
        }

      case .crosses:
        final path = (_cachedPath ??= Path())..reset();
        final half = crossSize * 0.5;
        final offsetX = (size.width % spacing) * 0.5;
        final offsetY = (size.height % spacing) * 0.5;
        for (var y = offsetY; y <= size.height; y += spacing) {
          for (var x = offsetX; x <= size.width; x += spacing) {
            path
              ..moveTo(x - half, y)
              ..lineTo(x + half, y)
              ..moveTo(x, y - half)
              ..lineTo(x, y + half);
          }
        }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || opacity == 0.0) return;
    if (size != _cachedSize) {
      _rebuildCache(size);
    }

    switch (pattern) {
      case .dots:
        canvas.drawRawPoints(ui.PointMode.points, _cachedDots!, _paint);
      case .lines || .crosses:
        canvas.drawPath(_cachedPath!, _paint);
    }
  }

  @override
  bool shouldRepaint(_EcGridPainter oldDelegate) =>
      oldDelegate.pattern != pattern ||
      oldDelegate.spacing != spacing ||
      oldDelegate.color != color ||
      oldDelegate.opacity != opacity ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.dotRadius != dotRadius ||
      oldDelegate.crossSize != crossSize;
}
