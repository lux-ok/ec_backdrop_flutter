// ec_blur_backdrop.dart

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'ec_backdrop.dart';

/// Frosted glass blur backdrop powered by [BackdropFilter].
///
/// Blurs all pixels painted behind it and wraps the [BackdropFilter] in a
/// [ClipRect] so the blur stays cleanly within the enclosing bounds. Wrapped in
/// [IgnorePointer] so pointer events pass through to underlying widgets.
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
  final double sigmaX = 10.0,

  /// Vertical Gaussian blur sigma. Must be `>= 0.0` when provided.
  /// Defaults to [sigmaX] when `null`.
  final double? sigmaY,

  /// Edge sampling mode passed to [ui.ImageFilter.blur].
  /// Defaults to [ui.TileMode.clamp].
  final ui.TileMode tileMode = .clamp,

  /// Optional translucent tint painted over the blurred region.
  /// Defaults to `null` (untinted).
  final Color? color,
}) extends StatelessWidget implements EcBackdrop {
  this
    : assert(sigmaX >= 0.0, 'sigmaX must be non-negative.'),
      assert(sigmaY == null || sigmaY >= 0.0, 'sigmaY must be non-negative.');

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(
          sigmaX: sigmaX,
          sigmaY: sigmaY ?? sigmaX,
          tileMode: tileMode,
        ),
        child: color != null
            ? ColoredBox(color: color!)
            : const SizedBox.expand(),
      ),
    ),
  );
}
