// ec_grid_backdrop.dart

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';

/// Pattern style rendered by [EcGridBackdrop].
enum EcGridPattern { dots, lines, crosses }

/// Geometric dot-matrix, hairline grid, or crosshair backdrop painted directly
/// onto a [Canvas].
class const EcGridBackdrop({
  super.key,
  final EcGridPattern pattern = .dots,
  final double spacing = 24.0,
  final Color color = const Color(0x30FFFFFF),
  final double strokeWidth = 1.0,
  final double dotRadius = 1.5,
  final double crossSize = 5.0,
}) extends StatelessWidget implements EcBackdrop {
  this
    : assert(spacing > 0.0, 'spacing must be positive.'),
      assert(strokeWidth > 0.0, 'strokeWidth must be positive.'),
      assert(dotRadius > 0.0, 'dotRadius must be positive.'),
      assert(crossSize > 0.0, 'crossSize must be positive.');

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _EcGridPainter(
      pattern: pattern,
      spacing: spacing,
      color: color,
      strokeWidth: strokeWidth,
      dotRadius: dotRadius,
      crossSize: crossSize,
    ),
  );
}

class const _EcGridPainter({
  required final EcGridPattern pattern,
  required final double spacing,
  required final Color color,
  required final double strokeWidth,
  required final double dotRadius,
  required final double crossSize,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    switch (pattern) {
      case .dots:
        final cols = (size.width / spacing).ceil();
        final rows = (size.height / spacing).ceil();
        final points = Float32List(cols * rows * 2);
        var idx = 0;
        final offsetX = (size.width % spacing) / 2;
        final offsetY = (size.height % spacing) / 2;
        for (var r = 0; r < rows; r++) {
          final y = offsetY + r * spacing;
          for (var c = 0; c < cols; c++) {
            points[idx++] = offsetX + c * spacing;
            points[idx++] = y;
          }
        }
        canvas.drawRawPoints(
          ui.PointMode.points,
          points,
          Paint()
            ..color = color
            ..strokeWidth = dotRadius * 2
            ..strokeCap = .round,
        );

      case .lines:
        final paint = Paint()
          ..color = color
          ..strokeWidth = strokeWidth;
        for (var x = spacing / 2; x < size.width; x += spacing) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
        }
        for (var y = spacing / 2; y < size.height; y += spacing) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
        }

      case .crosses:
        final paint = Paint()
          ..color = color
          ..strokeWidth = strokeWidth
          ..strokeCap = .round;
        final half = crossSize / 2;
        final offsetX = (size.width % spacing) / 2;
        final offsetY = (size.height % spacing) / 2;
        for (var y = offsetY; y <= size.height; y += spacing) {
          for (var x = offsetX; x <= size.width; x += spacing) {
            canvas.drawLine(Offset(x - half, y), Offset(x + half, y), paint);
            canvas.drawLine(Offset(x, y - half), Offset(x, y + half), paint);
          }
        }
    }
  }

  @override
  bool shouldRepaint(_EcGridPainter oldDelegate) =>
      oldDelegate.pattern != pattern ||
      oldDelegate.spacing != spacing ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.dotRadius != dotRadius ||
      oldDelegate.crossSize != crossSize;
}
