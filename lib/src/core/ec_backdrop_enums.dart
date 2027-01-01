// ec_backdrop_enums.dart

/// Shared pure-Dart enums used across `ec_backdrop_core`, Flutter, and Web
/// renderers.
library;

/// Playback state tracked by an animated backdrop controller.
enum EcBackdropStatus {
  /// Stopped and hidden (fully transparent, unmounted layer) with no active
  /// frame loop, reset to frame 0 once any fade-out completes.
  stopped,

  /// Actively animating (when rate parameters such as `speed` are non-zero).
  running,

  /// Paused and frozen at the current frame with no active frame loop.
  paused,
}

/// Controls which slot determines the layout size of `EcBackdropBox` and
/// `EcBackdropContainer` along axes that are not tightly constrained.
///
/// The `backdrop` slot is always sized passively to match the resulting box
/// size. `padding` (and container `alignment`) always apply only to `child`,
/// never to `background` or `backdrop`.
enum EcBackdropSizeBehavior {
  /// Default behavior: uses `child` (including `padding`) as the size
  /// reference when non-null; falls back to `background` (full-bleed, without
  /// `padding`) when `child` is `null`; falls back to native empty-box sizing
  /// when both are `null`.
  fallback,

  /// Strictly uses `child` (including `padding`) as the size reference.
  ///
  /// When `child` is `null`, `background` is ignored for sizing and native
  /// empty-box sizing is used instead.
  child,

  /// Strictly uses `background` (full-bleed, without `padding`) as the size
  /// reference.
  ///
  /// When `child` is also provided, it is laid out within the resulting box
  /// size (deflated by `padding` and positioned with container `alignment` if
  /// set). When `background` is `null`, `child` is ignored for sizing and
  /// native empty-box sizing is used.
  background,
}

/// Primary orientation axis for directional backdrop geometry.
enum EcBackdropAxis {
  /// Laid out horizontally along the X axis.
  horizontal,

  /// Laid out vertically along the Y axis.
  vertical,
}

/// Built-in bird shapes rendered by the flocking birds backdrop.
enum EcBirdShape {
  /// Graceful curved gull/bird silhouette with animated flapping wings.
  silhouette,

  /// Sleek swept-wing swift with a forked swallow tail.
  swift,

  /// Crisp angular origami paper-bird polygon.
  origami,

  /// Minimalist chevron / paper-dart shape with subtle wing flex.
  dart,
}

/// Edge behavior for birds in the flocking birds backdrop.
enum EcBirdsBoundary {
  /// Birds steer smoothly inward as they approach canvas edges.
  softTurn,

  /// Birds wrap seamlessly from one edge to the opposite edge.
  wrap,
}

/// Lens aperture shape rendered by the bokeh backdrop.
enum EcBokehShape {
  /// Soft circular lens bokeh disc with delicate rim highlight.
  circle,

  /// Six-blade hexagonal camera-aperture bokeh polygon.
  hexagon,
}

/// Pattern style rendered by the static geometric grid backdrop.
enum EcGridPattern {
  /// Evenly spaced circular dot matrix.
  dots,

  /// Intersecting horizontal and vertical hairline grid lines.
  lines,

  /// Evenly spaced crosshair plus-marks centered across the viewport.
  crosses,
}

/// Built-in petal / leaf shapes rendered by the falling petals backdrop.
enum EcPetalShape {
  /// Soft notched sakura cherry-blossom petal.
  sakura,

  /// Tapered organic autumn leaf.
  leaf,

  /// Crisp geometric diamond confetti petal.
  diamond,
}
