// ec_blur_backdrop.dart

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';

/// Frosted glass blur backdrop powered by [BackdropFilter].
///
/// Wraps [BackdropFilter] in a [ClipRect] so the blur stays cleanly within the
/// enclosing bounds (e.g., `EcDrawerScrim.background`, `EcDrawer.background`,
/// or `EcFlexItem.background`).
class const EcBlurBackdrop({
  super.key,
  final double sigmaX = 10.0,
  final double? sigmaY,
  final ui.TileMode tileMode = .clamp,
  final Color? color,
  final Widget? child,
}) extends StatelessWidget implements EcBackdrop {
  this
    : assert(sigmaX >= 0.0, 'sigmaX must be non-negative.'),
      assert(sigmaY == null || sigmaY >= 0.0, 'sigmaY must be non-negative.');

  @override
  Widget build(BuildContext context) {
    final effectiveChild = switch ((color, child)) {
      (final c?, final ch?) => ColoredBox(color: c, child: ch),
      (final c?, null) => ColoredBox(color: c),
      (null, final ch?) => ch,
      (null, null) => const SizedBox.expand(),
    };

    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(
          sigmaX: sigmaX,
          sigmaY: sigmaY ?? sigmaX,
          tileMode: tileMode,
        ),
        child: effectiveChild,
      ),
    );
  }
}
