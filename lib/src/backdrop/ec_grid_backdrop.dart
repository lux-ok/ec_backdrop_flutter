// ec_grid_backdrop.dart

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ec_sim_dart/ec_sim_dart.dart';
import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

export 'package:ec_sim_dart/ec_sim_dart.dart' show EcGridPattern;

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
  final EcGridPattern pattern = EcSimGridDefaults.pattern,

  /// Center-to-center spacing between grid elements in logical pixels.
  /// Must be positive. Defaults to `24.0`.
  final double spacing = EcSimGridDefaults.spacing,

  /// Foreground color of dots, lines, or crosshairs. Defaults to translucent
  /// white.
  final Color color = const Color(EcSimGridDefaults.color),

  /// Global opacity multiplier applied to [color]. Must be in `[0.0, 1.0]`.
  /// At `0.0`, painting is skipped completely. Defaults to `1.0`.
  @override final double opacity = EcSimGridDefaults.opacity,

  /// Stroke width used by [EcGridPattern.lines] and [EcGridPattern.crosses]
  /// in logical pixels. Must be positive. Defaults to `1.0`.
  final double strokeWidth = EcSimGridDefaults.strokeWidth,

  /// Dot radius used by [EcGridPattern.dots] in logical pixels. Must be
  /// positive. Defaults to `1.5`.
  final double dotRadius = EcSimGridDefaults.dotRadius,

  /// Full width and height of each crosshair mark in [EcGridPattern.crosses]
  /// in logical pixels. Must be positive. Defaults to `5.0`.
  final double crossSize = EcSimGridDefaults.crossSize,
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

class _EcGridPainter({
  required final EcGridPattern pattern,
  required final double spacing,
  required final Color color,
  required final double opacity,
  required final double strokeWidth,
  required final double dotRadius,
  required final double crossSize,
}) extends CustomPainter {
  this {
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

  final Paint _paint = Paint();
  final EcSimGrid _geometry = EcSimGrid();
  Path? _cachedPath;

  void _rebuildPath(Size size) {
    final changed = _geometry.ensureGeometry(
      width: size.width,
      height: size.height,
      pattern: pattern,
      spacing: spacing,
      crossSize: crossSize,
    );
    if (!changed) return;

    switch (pattern) {
      case .dots:
        break;
      case .lines || .crosses:
        final path = (_cachedPath ??= Path())..reset();
        final segs = _geometry.segments;
        final count = _geometry.segmentFloatCount;
        for (var i = 0; i < count; i += 4) {
          path
            ..moveTo(segs[i], segs[i + 1])
            ..lineTo(segs[i + 2], segs[i + 3]);
        }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || opacity == 0.0) return;
    _rebuildPath(size);

    switch (pattern) {
      case .dots:
        final len = _geometry.pointFloatCount;
        if (len == 0) return;
        canvas.drawRawPoints(
          ui.PointMode.points,
          Float32List.sublistView(_geometry.dotPoints, 0, len),
          _paint,
        );
      case .lines || .crosses:
        final path = _cachedPath;
        if (path == null) return;
        canvas.drawPath(path, _paint);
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
