// ec_vignette_backdrop.dart

import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';

/// Radial vignette backdrop that darkens or tints the outer edges while
/// keeping [center] clear.
class const EcVignetteBackdrop({
  super.key,
  final Color color = const Color(0xA6000000),
  final AlignmentGeometry center = Alignment.center,
  final double radius = 1.0,
  final double innerStop = 0.35,
  final double outerStop = 1.0,
}) extends StatelessWidget implements EcBackdrop {
  this
    : assert(radius > 0.0, 'radius must be positive.'),
      assert(
        innerStop >= 0.0 && innerStop <= outerStop && outerStop <= 1.0,
        'Stops must satisfy 0.0 <= innerStop <= outerStop <= 1.0.',
      );

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: RadialGradient(
        center: center,
        radius: radius,
        colors: [color.withValues(alpha: 0.0), color],
        stops: [innerStop, outerStop],
      ),
    ),
  );
}
