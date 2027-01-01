// ec_sim_blur.dart

/// Pure-Dart defaults and effective parameter calculation for frosted-glass
/// Gaussian blur effects.
library;

import '../ec_sim_argb.dart';

/// Canonical default parameter values for [EcSimBlur].
abstract final class EcSimBlurDefaults {
  /// Default horizontal Gaussian blur sigma.
  static const double sigmaX = 10.0;

  /// Default global opacity / blur intensity multiplier.
  static const double opacity = 1.0;
}

/// Pure-Dart specification computing effective blur sigmas and tint color.
class const EcSimBlur({
  /// Horizontal Gaussian blur sigma.
  final double sigmaX = EcSimBlurDefaults.sigmaX,

  /// Optional vertical Gaussian blur sigma (defaults to [sigmaX]).
  final double? sigmaY,

  /// Optional translucent tint color.
  final EcSimArgb? color,

  /// Global blur strength and tint opacity multiplier in `[0.0, 1.0]`.
  final double opacity = EcSimBlurDefaults.opacity,
}) {
  /// Whether the blur layer produces any visible effect.
  bool get isVisible => opacity > 0.0;

  /// Effective horizontal blur sigma scaled by [opacity].
  double get effectiveSigmaX => sigmaX * opacity;

  /// Effective vertical blur sigma scaled by [opacity].
  double get effectiveSigmaY => (sigmaY ?? sigmaX) * opacity;

  /// Effective tint color with alpha scaled by [opacity], or `null` when
  /// [color] is `null`.
  EcSimArgb? get effectiveColor => color?.scaleOpacity(opacity);

  /// Formats the effective blur filter as a CSS `backdrop-filter` value.
  String toCssBackdropFilter() =>
      isVisible ? 'blur(${effectiveSigmaX.toStringAsFixed(2)}px)' : 'none';
}
