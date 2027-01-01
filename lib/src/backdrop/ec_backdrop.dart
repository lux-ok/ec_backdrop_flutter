// ec_backdrop.dart

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'ec_aurora_backdrop.dart';
import 'ec_backdrop_controller.dart';
import 'ec_birds_backdrop.dart';
import 'ec_blur_backdrop.dart';
import 'ec_bokeh_backdrop.dart';
import 'ec_caustics_backdrop.dart';
import 'ec_dna_helix_backdrop.dart';
import 'ec_fireflies_backdrop.dart';
import 'ec_flow_field_backdrop.dart';
import 'ec_game_of_life_backdrop.dart';
import 'ec_grid_backdrop.dart';
import 'ec_halftone_backdrop.dart';
import 'ec_lightning_backdrop.dart';
import 'ec_lissajous_backdrop.dart';
import 'ec_low_poly_backdrop.dart';
import 'ec_matrix_rain_backdrop.dart';
import 'ec_metaballs_backdrop.dart';
import 'ec_petals_backdrop.dart';
import 'ec_plexus_backdrop.dart';
import 'ec_radar_backdrop.dart';
import 'ec_rain_backdrop.dart';
import 'ec_ripple_backdrop.dart';
import 'ec_snow_backdrop.dart';
import 'ec_starfield_backdrop.dart';
import 'ec_topographic_backdrop.dart';
import 'ec_tv_noise_backdrop.dart';
import 'ec_vignette_backdrop.dart';
import 'ec_warp_backdrop.dart';
import 'ec_wave_backdrop.dart';

/// Decorative backdrop widgets usable in `EcBackdropBox`,
/// `EcBackdropContainer`, `EcDrawerScrim.background`, `EcDrawer.background`,
/// `EcFlexItem.background`, or standalone.
abstract interface class EcBackdrop implements Widget {
  /// Global opacity / intensity multiplier in `[0.0, 1.0]`.
  ///
  /// At `0.0`, painting is skipped completely (and animated backdrops dispose
  /// their internal [Ticker] for zero idle CPU cost).
  double get opacity;

  /// Soft drifting aurora / ambient mesh-glow backdrop.
  ///
  /// See [EcAuroraBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.aurora({
    Key? key,
    List<Color> colors,
    double opacity,
    double speed,
    double blurSigma,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcAuroraBackdrop;

  /// Flocking birds backdrop powered by a zero-allocation Boids simulation.
  ///
  /// Customize bird colors via [colors], pick a built-in animated [shape]
  /// ([EcBirdShape]) or supply a custom [birdPainter], and tune flocking
  /// dynamics with [perceptionRadius], [separationWeight], [alignmentWeight],
  /// and [cohesionWeight]. See [EcBirdsBackdrop] for full parameter docs and
  /// examples.
  const factory EcBackdrop.birds({
    Key? key,
    int birdCount,
    List<Color> colors,
    double opacity,
    EcBirdShape shape,
    EcBirdPainter? birdPainter,
    EcBirdsBoundary boundary,
    double birdSize,
    double speed,
    double flapSpeed,
    double perceptionRadius,
    double separationWeight,
    double alignmentWeight,
    double cohesionWeight,
    int seed,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcBirdsBackdrop;

  /// Frosted glass blur backdrop powered by [BackdropFilter].
  ///
  /// See [EcBlurBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.blur({
    Key? key,
    double sigmaX,
    double? sigmaY,
    ui.TileMode tileMode,
    Color? color,
    double opacity,
  }) = EcBlurBackdrop;

  /// Shallow depth-of-field lens bokeh backdrop with soft-rim discs or
  /// hexagons.
  ///
  /// See [EcBokehBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.bokeh({
    Key? key,
    int count,
    List<Color> colors,
    double opacity,
    EcBokehShape shape,
    double minRadius,
    double maxRadius,
    double speed,
    int seed,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcBokehBackdrop;

  /// Shimmering underwater Voronoi caustics light-web backdrop.
  ///
  /// See [EcCausticsBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.caustics({
    Key? key,
    int cellCount,
    Color color,
    Color highlightColor,
    double opacity,
    double resolution,
    double speed,
    double intensity,
    int seed,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcCausticsBackdrop;

  /// 3D projected rotating DNA double-helix particle ribbon backdrop.
  ///
  /// See [EcDnaHelixBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.dnaHelix({
    Key? key,
    Color strandColorA,
    Color strandColorB,
    Color rungColor,
    double opacity,
    int pairCount,
    double turns,
    double amplitude,
    double nodeRadius,
    double speed,
    Axis axis,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcDnaHelixBackdrop;

  /// Bioluminescent fireflies backdrop with smooth Brownian drift and breathing
  /// halos.
  ///
  /// See [EcFirefliesBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.fireflies({
    Key? key,
    int count,
    List<Color> colors,
    double opacity,
    double maxRadius,
    double glowScale,
    double speed,
    double pulseSpeed,
    int seed,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcFirefliesBackdrop;

  /// Flowing silk-ribbon particle backdrop driven by a 2D smooth-noise vector
  /// field.
  ///
  /// See [EcFlowFieldBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.flowField({
    Key? key,
    int particleCount,
    int trailLength,
    List<Color> colors,
    double opacity,
    double strokeWidth,
    double speed,
    double noiseScale,
    int seed,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcFlowFieldBackdrop;

  /// Conway's Game of Life cellular automaton backdrop with smooth fade trails.
  ///
  /// See [EcGameOfLifeBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.gameOfLife({
    Key? key,
    double cellSize,
    Color aliveColor,
    Color trailColor,
    double opacity,
    double density,
    double stepRate,
    double cellPadding,
    double borderRadius,
    int seed,
    bool autoReseed,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcGameOfLifeBackdrop;

  /// Geometric dot-matrix, hairline grid, or crosshair backdrop.
  ///
  /// See [EcGridBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.grid({
    Key? key,
    EcGridPattern pattern,
    double spacing,
    Color color,
    double opacity,
    double strokeWidth,
    double dotRadius,
    double crossSize,
  }) = EcGridBackdrop;

  /// Dynamic halftone dot-matrix backdrop pulsing across a 2D interference wave
  /// field.
  ///
  /// See [EcHalftoneBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.halftone({
    Key? key,
    double spacing,
    double minRadius,
    double maxRadius,
    Color color,
    Color secondaryColor,
    double opacity,
    double speed,
    double frequency,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcHalftoneBackdrop;

  /// Fractal lightning / plasma-arc backdrop generated via midpoint
  /// displacement.
  ///
  /// See [EcLightningBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.lightning({
    Key? key,
    Color color,
    Color coreColor,
    double opacity,
    int boltCount,
    double frequency,
    double strokeWidth,
    double speed,
    int seed,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcLightningBackdrop;

  /// Mathematical Lissajous / Harmonograph glowing silk-ribbon backdrop.
  ///
  /// See [EcLissajousBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.lissajous({
    Key? key,
    List<Color> colors,
    double opacity,
    int ribbonCount,
    double freqX,
    double freqY,
    double strokeWidth,
    double speed,
    int samples,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcLissajousBackdrop;

  /// Animated low-poly faceted triangular mesh backdrop rendered via
  /// `canvas.drawVertices`.
  ///
  /// See [EcLowPolyBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.lowPoly({
    Key? key,
    List<Color> colors,
    double opacity,
    double cellSize,
    double jitter,
    double speed,
    double lightIntensity,
    int seed,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcLowPolyBackdrop;

  /// Cyberpunk glowing digital rain-streaks backdrop.
  ///
  /// See [EcMatrixRainBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.matrixRain({
    Key? key,
    Color color,
    double opacity,
    int columnCount,
    double speed,
    double strokeWidth,
    int seed,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcMatrixRainBackdrop;

  /// Organic liquid-glass / lava-lamp metaballs backdrop powered by Marching
  /// Squares iso-contouring.
  ///
  /// See [EcMetaballsBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.metaballs({
    Key? key,
    int ballCount,
    List<Color> colors,
    double opacity,
    double minRadius,
    double maxRadius,
    double resolution,
    double threshold,
    bool filled,
    double strokeWidth,
    double speed,
    int seed,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcMetaballsBackdrop;

  /// 3D tumbling falling petals / leaves backdrop with wind gusts.
  ///
  /// See [EcPetalsBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.petals({
    Key? key,
    int petalCount,
    List<Color> colors,
    double opacity,
    EcPetalShape shape,
    double petalSize,
    double speed,
    double wind,
    int seed,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcPetalsBackdrop;

  /// Drifting constellation / plexus network backdrop with proximity-faded
  /// edges.
  ///
  /// See [EcPlexusBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.plexus({
    Key? key,
    int nodeCount,
    double maxDistance,
    Color nodeColor,
    Color lineColor,
    double opacity,
    double nodeRadius,
    double strokeWidth,
    double speed,
    int seed,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcPlexusBackdrop;

  /// Rotating radar sweep backdrop with concentric rings and phosphor blips.
  ///
  /// See [EcRadarBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.radar({
    Key? key,
    Color color,
    double opacity,
    int ringCount,
    int blipCount,
    double sweepAngle,
    double speed,
    bool showCrosshair,
    int seed,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcRadarBackdrop;

  /// Slanted parallax rainfall backdrop with ground-impact splash ripples.
  ///
  /// See [EcRainBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.rain({
    Key? key,
    int dropCount,
    Color color,
    Color splashColor,
    double opacity,
    double speed,
    double angle,
    double strokeWidth,
    bool showSplashes,
    int seed,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcRainBackdrop;

  /// Expanding concentric sonar / water-ripple backdrop.
  ///
  /// See [EcRippleBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.ripple({
    Key? key,
    Color color,
    double opacity,
    AlignmentGeometry center,
    int ringCount,
    double strokeWidth,
    double speed,
    bool fill,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcRippleBackdrop;

  /// Gently falling parallax snowflakes backdrop.
  ///
  /// See [EcSnowBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.snow({
    Key? key,
    int flakeCount,
    Color color,
    double opacity,
    double speed,
    double wind,
    double maxRadius,
    int seed,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcSnowBackdrop;

  /// Drifting twinkling starfield backdrop with subtle starlight glints.
  ///
  /// See [EcStarfieldBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.starfield({
    Key? key,
    int starCount,
    Color color,
    double opacity,
    double speed,
    double twinkleSpeed,
    double maxRadius,
    bool showGlint,
    int seed,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcStarfieldBackdrop;

  /// Animated topographic map contour-lines backdrop powered by Marching
  /// Squares.
  ///
  /// See [EcTopographicBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.topographic({
    Key? key,
    Color color,
    Color indexColor,
    double opacity,
    int levelCount,
    double resolution,
    double noiseScale,
    double strokeWidth,
    double speed,
    int seed,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcTopographicBackdrop;

  /// Vintage CRT television static noise and scanline backdrop.
  ///
  /// See [EcTvNoiseBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.tvNoise({
    Key? key,
    double fps,
    double density,
    double pointSize,
    Color brightColor,
    Color dimColor,
    Color scanlineColor,
    double opacity,
    double scanlineSpacing,
    bool showScanlines,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcTvNoiseBackdrop;

  /// Radial vignette backdrop that darkens or tints outer edges.
  ///
  /// See [EcVignetteBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.vignette({
    Key? key,
    Color color,
    double opacity,
    AlignmentGeometry center,
    double radius,
    double innerStop,
    double outerStop,
  }) = EcVignetteBackdrop;

  /// 3D perspective hyperspace warp-speed star-streak tunnel backdrop.
  ///
  /// See [EcWarpBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.warp({
    Key? key,
    int starCount,
    List<Color> colors,
    double opacity,
    double speed,
    double streakLength,
    double strokeWidth,
    int seed,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcWarpBackdrop;

  /// Layered translucent fluid sine-wave backdrop.
  ///
  /// See [EcWaveBackdrop] for full parameter docs and examples.
  const factory EcBackdrop.wave({
    Key? key,
    List<Color> colors,
    double opacity,
    double speed,
    double amplitude,
    double heightFactor,
    double frequency,
    EcBackdropController? controller,
    bool autoStart,
    Duration fadeInDuration,
    Duration fadeOutDuration,
  }) = EcWaveBackdrop;
}

/// Contract implemented by all animated [EcBackdrop] widgets supporting
/// unified playback control and optional fade transitions.
abstract interface class EcAnimatedBackdrop implements EcBackdrop {
  /// Optional imperative playback controller.
  EcBackdropController? get controller;

  /// Whether animation starts automatically when mounted (ignored if
  /// [controller] already has an explicit playback status).
  bool get autoStart;

  /// Duration of the opacity fade-in when transitioning from stopped to
  /// visible.
  Duration get fadeInDuration;

  /// Duration of the opacity fade-out when transitioning from visible to
  /// stopped.
  Duration get fadeOutDuration;
}
