// ec_vignette_backdrop.dart

import 'package:flutter/widgets.dart';

import '../core/sim/ec_sim_vignette.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Radial vignette backdrop that darkens or tints the outer edges while
/// keeping [center] clear.
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.vignette()
/// ```
///
/// ### Warm corner spotlight preset
/// ```dart
/// const EcBackdrop.vignette(
///   color: Color(0x881E1B4B),
///   center: Alignment.topLeft,
///   radius: 1.25,
///   innerStop: 0.2,
///   outerStop: 0.95,
/// )
/// ```
class const EcVignetteBackdrop({
  super.key,

  /// Outer edge tint color fading smoothly to transparent at [innerStop].
  /// Defaults to translucent black (`Color(0xA6000000)`).
  final Color color = const Color(EcSimVignetteDefaults.colorValue),

  /// Global opacity multiplier applied to [color]. Must be in `[0.0, 1.0]`.
  /// At `0.0`, painting is skipped completely. Defaults to `1.0`.
  @override final double opacity = EcSimVignetteDefaults.opacity,

  /// Focal point kept clear inside the vignette. Resolves against ambient
  /// [Directionality]. Defaults to [Alignment.center].
  final AlignmentGeometry center = Alignment.center,

  /// Normalized radial gradient radius relative to the shortest side.
  /// Must be positive. Defaults to `1.0`.
  final double radius = EcSimVignetteDefaults.radius,

  /// Stop position in `[0.0, outerStop]` where the gradient begins fading
  /// from transparent toward [color]. Defaults to `0.35`.
  final double innerStop = EcSimVignetteDefaults.innerStop,

  /// Stop position in `[innerStop, 1.0]` where the gradient reaches full
  /// [color]. Defaults to `1.0`.
  final double outerStop = EcSimVignetteDefaults.outerStop,
}) extends StatelessWidget implements EcBackdrop {
  this
    : assert(radius > 0.0, 'radius must be positive.'),
      assert(
        innerStop >= 0.0 && innerStop <= outerStop && outerStop <= 1.0,
        'Stops must satisfy 0.0 <= innerStop <= outerStop <= 1.0.',
      ),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  Widget build(BuildContext context) {
    if (opacity == 0.0) return const SizedBox.expand();
    final effectiveColor = ecScaleColorOpacity(color, opacity);
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: center,
            radius: radius,
            colors: [effectiveColor.withValues(alpha: 0.0), effectiveColor],
            stops: [innerStop, outerStop],
          ),
        ),
      ),
    );
  }
}
