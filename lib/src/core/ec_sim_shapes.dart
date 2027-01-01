// ec_sim_shapes.dart

/// Pure-Dart geometric shape enums shared by simulation modules pending
/// extraction.
library;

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
