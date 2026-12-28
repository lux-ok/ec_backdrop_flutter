// flutter_ec_backdrop.dart

/// High-performance, zero-`setState` procedural backdrop widgets for Flutter.
///
/// Provides 28 declarative backdrop effects exposed through the unified
/// [EcBackdrop] factory namespace, built with pure Flutter `Canvas` primitives,
/// `RepaintBoundary` isolation, pre-allocated typed-data buffers, and automatic
/// idle `Ticker` disposal when rates are set to `0.0`.
library;

export 'src/ec_aurora_backdrop.dart';
export 'src/ec_backdrop.dart';
export 'src/ec_backdrop_controller.dart'
    show EcBackdropController, EcBackdropStatus;
export 'src/ec_birds_backdrop.dart';
export 'src/ec_blur_backdrop.dart';
export 'src/ec_bokeh_backdrop.dart';
export 'src/ec_caustics_backdrop.dart';
export 'src/ec_dna_helix_backdrop.dart';
export 'src/ec_fireflies_backdrop.dart';
export 'src/ec_flow_field_backdrop.dart';
export 'src/ec_game_of_life_backdrop.dart';
export 'src/ec_grid_backdrop.dart';
export 'src/ec_halftone_backdrop.dart';
export 'src/ec_lightning_backdrop.dart';
export 'src/ec_lissajous_backdrop.dart';
export 'src/ec_low_poly_backdrop.dart';
export 'src/ec_matrix_rain_backdrop.dart';
export 'src/ec_metaballs_backdrop.dart';
export 'src/ec_petals_backdrop.dart';
export 'src/ec_plexus_backdrop.dart';
export 'src/ec_radar_backdrop.dart';
export 'src/ec_rain_backdrop.dart';
export 'src/ec_ripple_backdrop.dart';
export 'src/ec_snow_backdrop.dart';
export 'src/ec_starfield_backdrop.dart';
export 'src/ec_topographic_backdrop.dart';
export 'src/ec_tv_noise_backdrop.dart';
export 'src/ec_vignette_backdrop.dart';
export 'src/ec_warp_backdrop.dart';
export 'src/ec_wave_backdrop.dart';
