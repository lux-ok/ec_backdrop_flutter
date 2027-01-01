// ec_sim_argb.dart

/// Pure-Dart 32-bit ARGB color representation and opacity utilities.
///
/// Compiled as a zero-overhead `int` representation so procedural simulations
/// and defaults stay independent of Flutter's `dart:ui` `Color` and Web/Jaspr
/// CSS color types.
library;

import 'dart:math' as math;

/// Zero-overhead wrapper around a packed 32-bit `0xAARRGGBB` color integer.
extension type const EcSimArgb(int value) implements int {
  /// Packs 8-bit [a], [r], [g], and [b] channels into an [EcSimArgb] value.
  ///
  /// Each channel is masked to the low 8 bits (`0xFF`).
  const new fromARGB(int a, int r, int g, int b)
    : this(
        ((a & 0xFF) << 24) |
            ((r & 0xFF) << 16) |
            ((g & 0xFF) << 8) |
            (b & 0xFF),
      );

  /// The 8-bit alpha channel in `[0, 255]`.
  int get alpha => (value >> 24) & 0xFF;

  /// The 8-bit red channel in `[0, 255]`.
  int get red => (value >> 16) & 0xFF;

  /// The 8-bit green channel in `[0, 255]`.
  int get green => (value >> 8) & 0xFF;

  /// The 8-bit blue channel in `[0, 255]`.
  int get blue => value & 0xFF;

  /// The alpha channel normalized to `[0.0, 1.0]`.
  double get alphaNormalized => alpha / 255.0;

  /// Returns a copy with its alpha channel replaced by [a] clamped to
  /// `[0, 255]`.
  EcSimArgb withAlpha(int a) {
    final clamped = a.clamp(0, 255);
    return EcSimArgb(((clamped & 0xFF) << 24) | (value & 0x00FFFFFF));
  }

  /// Returns a copy with its alpha channel set to [factor] in `[0.0, 1.0]`.
  EcSimArgb withAlphaFactor(double factor) =>
      withAlpha((factor.clamp(0.0, 1.0) * 255.0).round());

  /// Returns a copy with its alpha channel multiplied by [opacity] in
  /// `[0.0, 1.0]`.
  ///
  /// Returns `this` unchanged when [opacity] is `>= 1.0`, and preserves RGB
  /// channels with zero alpha when [opacity] is `<= 0.0`.
  EcSimArgb scaleOpacity(double opacity) {
    if (opacity >= 1.0) return this;
    if (opacity <= 0.0) return EcSimArgb(value & 0x00FFFFFF);
    final scaledAlpha = (alpha * opacity).round().clamp(0, 255);
    return EcSimArgb((scaledAlpha << 24) | (value & 0x00FFFFFF));
  }

  /// Formats this color as a CSS `rgba(r, g, b, a)` string.
  String toCssRgba() {
    final a = alpha;
    final aStr = a == 0
        ? '0'
        : a == 255
        ? '1'
        : (a / 255.0).toStringAsFixed(4);
    return 'rgba($red, $green, $blue, $aStr)';
  }
}

/// Scales [color]'s alpha channel by [opacity], clamping to `[0.0, 1.0]`.
EcSimArgb ecSimScaleArgbOpacity(EcSimArgb color, double opacity) =>
    color.scaleOpacity(opacity);

/// Scales the alpha channel of every color in [colors] by [opacity].
///
/// Returns [colors] unchanged when [opacity] is `>= 1.0` or [colors] is empty
/// to avoid unnecessary allocations.
List<EcSimArgb> ecSimScaleArgbsOpacity(List<EcSimArgb> colors, double opacity) {
  if (opacity >= 1.0 || colors.isEmpty) return colors;
  return List<EcSimArgb>.generate(
    colors.length,
    (i) => ecSimScaleArgbOpacity(colors[i], opacity),
    growable: false,
  );
}

/// Deterministically assigns palette indices in `[0, colorCount)` into
/// `target[0..count - 1]`.
///
/// When [colorCount] is `<= 0`, fills the first [count] slots with `0`.
void ecSimAssignColorIndices(
  List<int> target, {
  required int count,
  required int colorCount,
  required int seed,
  int salt = 0x27D4EB2D,
}) {
  if (colorCount <= 0) {
    for (var i = 0; i < count; i++) {
      target[i] = 0;
    }
    return;
  }
  final rng = math.Random(seed ^ salt);
  for (var i = 0; i < count; i++) {
    target[i] = rng.nextInt(colorCount);
  }
}
