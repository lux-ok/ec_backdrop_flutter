// ec_sim_shapes.dart

/// Pure-Dart geometric shape and boundary enums shared by simulation modules
/// pending extraction.
library;

/// Built-in bird shapes rendered by the flocking birds simulation.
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

/// Edge behavior for birds in the flocking birds simulation.
enum EcBirdsBoundary {
  /// Birds steer smoothly inward as they approach simulation bounds.
  softTurn,

  /// Birds wrap seamlessly from one edge to the opposite edge.
  wrap,
}

/// Lens aperture shape rendered by the bokeh simulation.
enum EcBokehShape {
  /// Soft circular lens bokeh disc with delicate rim highlight.
  circle,

  /// Six-blade hexagonal camera-aperture bokeh polygon.
  hexagon,
}

/// Built-in petal / leaf shapes rendered by the falling petals simulation.
enum EcPetalShape {
  /// Soft notched sakura cherry-blossom petal.
  sakura,

  /// Tapered organic autumn leaf.
  leaf,

  /// Crisp geometric diamond confetti petal.
  diamond,
}
