// ec_sim_vignette.dart

/// Pure-Dart defaults and CSS radial-gradient specification for radial edge
/// vignettes.
library;

import '../ec_sim_alignment.dart';
import '../ec_sim_argb.dart';

/// Canonical default parameter values for [EcSimVignette].
abstract final class EcSimVignetteDefaults {
  /// Packed ARGB value for the default translucent black edge tint.
  static const int colorValue = 0xA6000000;

  /// Default outer edge tint color.
  static const EcSimArgb color = EcSimArgb(colorValue);

  /// Default global opacity multiplier.
  static const double opacity = 1.0;

  /// Default clear focal point alignment.
  static const EcSimAlignment center = .center;

  /// Default normalized radial gradient radius.
  static const double radius = 1.0;

  /// Default stop position where fading begins.
  static const double innerStop = 0.35;

  /// Default stop position where full edge tint is reached.
  static const double outerStop = 1.0;
}

/// Pure-Dart specification computing effective color and CSS gradient output
/// for a radial vignette.
class const EcSimVignette({
  /// Outer edge tint color.
  final EcSimArgb color = EcSimVignetteDefaults.color,

  /// Global opacity multiplier in `[0.0, 1.0]`.
  final double opacity = EcSimVignetteDefaults.opacity,

  /// Focal point kept clear inside the vignette.
  final EcSimAlignment center = EcSimVignetteDefaults.center,

  /// Normalized radial gradient radius relative to the shortest side.
  final double radius = EcSimVignetteDefaults.radius,

  /// Stop position where fading begins from transparent toward [color].
  final double innerStop = EcSimVignetteDefaults.innerStop,

  /// Stop position where the gradient reaches full [color].
  final double outerStop = EcSimVignetteDefaults.outerStop,
}) {
  /// Whether the vignette produces any visible output.
  bool get isVisible => opacity > 0.0;

  /// Effective outer edge tint color with alpha scaled by [opacity].
  EcSimArgb get effectiveColor => color.scaleOpacity(opacity);

  /// Formats this vignette as a CSS `radial-gradient(...)` value.
  String toCssRadialGradient() {
    final effective = effectiveColor;
    final innerPct = (innerStop * 100.0).toStringAsFixed(1);
    final outerPct = (outerStop * 100.0).toStringAsFixed(1);
    return 'radial-gradient(circle at ${center.toCssPosition()}, '
        '${effective.withAlpha(0).toCssRgba()} $innerPct%, '
        '${effective.toCssRgba()} $outerPct%)';
  }
}
