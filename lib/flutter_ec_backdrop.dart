// flutter_ec_backdrop.dart

/// High-performance, zero-`setState` procedural backdrop widgets for Flutter.
///
/// Provides 28 declarative backdrop effects exposed through the unified
/// [EcBackdrop] factory namespace (with the [EcAnimatedBackdrop] contract for
/// animated effects and uniform zero-`saveLayer` `opacity` across all 28),
/// built with pure Flutter `Canvas` primitives, `RepaintBoundary` isolation,
/// pre-allocated typed-data buffers, and automatic idle `Ticker` disposal when
/// rates or `opacity` are set to `0.0`.
///
/// Also includes two standalone single-`RenderBox` host widgets —
/// [EcBackdropBox] (aligned with `SizedBox`) and [EcBackdropContainer]
/// (aligned with `Container`) — for layering `color`/`decoration`,
/// `background`, `backdrop`, and `child` with configurable
/// [EcBackdropSizeBehavior] without stacking extra wrapper widgets.
library;

export 'src/backdrop/ec_aurora_backdrop.dart';
export 'src/backdrop/ec_backdrop.dart';
export 'src/backdrop/ec_backdrop_controller.dart'
    show EcBackdropController, EcBackdropStatus;
export 'src/backdrop/ec_birds_backdrop.dart';
export 'src/backdrop/ec_blur_backdrop.dart';
export 'src/backdrop/ec_bokeh_backdrop.dart';
export 'src/backdrop/ec_caustics_backdrop.dart';
export 'src/backdrop/ec_dna_helix_backdrop.dart';
export 'src/backdrop/ec_fireflies_backdrop.dart';
export 'src/backdrop/ec_flow_field_backdrop.dart';
export 'src/backdrop/ec_game_of_life_backdrop.dart';
export 'src/backdrop/ec_grid_backdrop.dart';
export 'src/backdrop/ec_halftone_backdrop.dart';
export 'src/backdrop/ec_lightning_backdrop.dart';
export 'src/backdrop/ec_lissajous_backdrop.dart';
export 'src/backdrop/ec_low_poly_backdrop.dart';
export 'src/backdrop/ec_matrix_rain_backdrop.dart';
export 'src/backdrop/ec_metaballs_backdrop.dart';
export 'src/backdrop/ec_petals_backdrop.dart';
export 'src/backdrop/ec_plexus_backdrop.dart';
export 'src/backdrop/ec_radar_backdrop.dart';
export 'src/backdrop/ec_rain_backdrop.dart';
export 'src/backdrop/ec_ripple_backdrop.dart';
export 'src/backdrop/ec_snow_backdrop.dart';
export 'src/backdrop/ec_starfield_backdrop.dart';
export 'src/backdrop/ec_topographic_backdrop.dart';
export 'src/backdrop/ec_tv_noise_backdrop.dart';
export 'src/backdrop/ec_vignette_backdrop.dart';
export 'src/backdrop/ec_warp_backdrop.dart';
export 'src/backdrop/ec_wave_backdrop.dart';
export 'src/widget/ec_backdrop_box.dart';
export 'src/widget/ec_backdrop_container.dart';
export 'src/widget/ec_backdrop_size_behavior.dart';
