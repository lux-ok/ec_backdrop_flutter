// ec_blur_backdrop.dart

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../core/ec_sim_argb.dart';
import '../core/sim/ec_sim_blur.dart';
import 'ec_backdrop.dart';
import 'ec_backdrop_controller.dart';

/// Frosted glass blur backdrop powered by [BackdropFilter].
///
/// Blurs all pixels painted behind it and wraps the [BackdropFilter] in a
/// [ClipRect] so the blur stays cleanly within the enclosing bounds. Wrapped in
/// [IgnorePointer] so pointer events pass through to underlying widgets.
///
/// Scaling [opacity] adjusts `sigmaX * opacity`, `(sigmaY ?? sigmaX) * opacity`,
/// and any tint [color]'s alpha channel without introducing an offscreen
/// `saveLayer` pass. At `0.0`, the [BackdropFilter] is skipped completely.
///
/// To place foreground content cleanly above the frosted glass surface, host
/// this widget inside `EcBackdropBox` or `EcBackdropContainer` (or a `Stack`).
///
/// ### Basic usage
/// ```dart
/// const EcBackdrop.blur()
/// ```
///
/// ### Tinted frosted glass preset
/// ```dart
/// const EcBackdrop.blur(
///   sigmaX: 16.0,
///   sigmaY: 16.0,
///   color: Color(0x330F172A),
/// )
/// ```
class const EcBlurBackdrop({
  super.key,

  /// Horizontal Gaussian blur sigma. Must be `>= 0.0`. Defaults to `10.0`.
  final double sigmaX = EcSimBlurDefaults.sigmaX,

  /// Vertical Gaussian blur sigma. Must be `>= 0.0` when provided.
  /// Defaults to [sigmaX] when `null`.
  final double? sigmaY,

  /// Edge sampling mode passed to [ui.ImageFilter.blur].
  /// Defaults to [ui.TileMode.clamp].
  final ui.TileMode tileMode = .clamp,

  /// Optional translucent tint painted over the blurred region.
  /// Defaults to `null` (untinted).
  final Color? color,

  /// Global blur strength and tint opacity multiplier in `[0.0, 1.0]`.
  /// At `0.0`, [BackdropFilter] is skipped completely. Defaults to `1.0`.
  @override final double opacity = EcSimBlurDefaults.opacity,
}) extends StatelessWidget implements EcBackdrop {
  this
    : assert(sigmaX >= 0.0, 'sigmaX must be non-negative.'),
      assert(sigmaY == null || sigmaY >= 0.0, 'sigmaY must be non-negative.'),
      assert(
        opacity >= 0.0 && opacity <= 1.0,
        'opacity must be between 0.0 and 1.0.',
      );

  @override
  Widget build(BuildContext context) {
    final spec = EcSimBlur(
      sigmaX: sigmaX,
      sigmaY: sigmaY,
      color: color != null ? EcSimArgb(color!.toARGB32()) : null,
      opacity: opacity,
    );
    if (!spec.isVisible) return const SizedBox.expand();
    final effectiveColor = color != null
        ? ecScaleColorOpacity(color!, opacity)
        : null;
    return IgnorePointer(
      child: ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(
            sigmaX: spec.effectiveSigmaX,
            sigmaY: spec.effectiveSigmaY,
            tileMode: tileMode,
          ),
          child: effectiveColor != null
              ? ColoredBox(color: effectiveColor)
              : const SizedBox.expand(),
        ),
      ),
    );
  }
}
