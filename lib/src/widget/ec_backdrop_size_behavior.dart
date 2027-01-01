// ec_backdrop_size_behavior.dart

/// @docImport 'package:flutter/widgets.dart';
/// @docImport 'ec_backdrop_box.dart';
/// @docImport 'ec_backdrop_container.dart';
library;

/// Controls which slot determines the layout size of [EcBackdropBox] and
/// [EcBackdropContainer] along axes that are not tightly constrained.
///
/// The `backdrop` slot is always sized passively to match the resulting box
/// size. `padding` (and [EcBackdropContainer.alignment]) always apply only to
/// `child`, never to `background` or `backdrop`.
enum EcBackdropSizeBehavior {
  /// Default behavior: uses `child` (including `padding`) as the size
  /// reference when non-null; falls back to `background` (full-bleed, without
  /// `padding`) when `child` is `null`; falls back to native [SizedBox] or
  /// [Container] empty-box sizing when both are `null`.
  fallback,

  /// Strictly uses `child` (including `padding`) as the size reference.
  ///
  /// When `child` is `null`, `background` is ignored for sizing and native
  /// [SizedBox] or [Container] empty-box sizing is used instead.
  child,

  /// Strictly uses `background` (full-bleed, without `padding`) as the size
  /// reference.
  ///
  /// When `child` is also provided, it is laid out within the resulting box
  /// size (deflated by `padding` and positioned with
  /// [EcBackdropContainer.alignment] if set). When `background` is `null`,
  /// `child` is ignored for sizing and native empty-box sizing is used.
  background,
}
