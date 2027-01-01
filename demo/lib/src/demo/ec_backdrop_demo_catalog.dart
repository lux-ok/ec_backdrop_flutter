// ec_backdrop_demo_catalog.dart

import 'package:ec_backdrop_flutter/ec_backdrop_flutter.dart';

import 'ec_backdrop_demo_model.dart';
import 'widgets/ec_aurora_demo.dart';
import 'widgets/ec_birds_demo.dart';
import 'widgets/ec_blur_demo.dart';
import 'widgets/ec_bokeh_demo.dart';
import 'widgets/ec_caustics_demo.dart';
import 'widgets/ec_dna_helix_demo.dart';
import 'widgets/ec_fireflies_demo.dart';
import 'widgets/ec_flow_field_demo.dart';
import 'widgets/ec_game_of_life_demo.dart';
import 'widgets/ec_grid_demo.dart';
import 'widgets/ec_halftone_demo.dart';
import 'widgets/ec_lightning_demo.dart';
import 'widgets/ec_lissajous_demo.dart';
import 'widgets/ec_low_poly_demo.dart';
import 'widgets/ec_matrix_rain_demo.dart';
import 'widgets/ec_metaballs_demo.dart';
import 'widgets/ec_petals_demo.dart';
import 'widgets/ec_plexus_demo.dart';
import 'widgets/ec_radar_demo.dart';
import 'widgets/ec_rain_demo.dart';
import 'widgets/ec_ripple_demo.dart';
import 'widgets/ec_snow_demo.dart';
import 'widgets/ec_starfield_demo.dart';
import 'widgets/ec_topographic_demo.dart';
import 'widgets/ec_tv_noise_demo.dart';
import 'widgets/ec_vignette_demo.dart';
import 'widgets/ec_warp_demo.dart';
import 'widgets/ec_wave_demo.dart';

/// Ordered catalog of all 28 backdrop demos (25 animated, 3 static).
const List<EcBackdropDemoDescriptor> kEcBackdropDemos = [
  EcBackdropDemoDescriptor(
    name: 'Aurora',
    factoryName: 'aurora',
    isStatic: false,
    createModel: EcAuroraDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Birds',
    factoryName: 'birds',
    isStatic: false,
    createModel: EcBirdsDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Bokeh',
    factoryName: 'bokeh',
    isStatic: false,
    createModel: EcBokehDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Caustics',
    factoryName: 'caustics',
    isStatic: false,
    createModel: EcCausticsDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'DNA Helix',
    factoryName: 'dnaHelix',
    isStatic: false,
    createModel: EcDnaHelixDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Fireflies',
    factoryName: 'fireflies',
    isStatic: false,
    createModel: EcFirefliesDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Flow Field',
    factoryName: 'flowField',
    isStatic: false,
    createModel: EcFlowFieldDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Game of Life',
    factoryName: 'gameOfLife',
    isStatic: false,
    createModel: EcGameOfLifeDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Halftone',
    factoryName: 'halftone',
    isStatic: false,
    createModel: EcHalftoneDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Lightning',
    factoryName: 'lightning',
    isStatic: false,
    createModel: EcLightningDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Lissajous',
    factoryName: 'lissajous',
    isStatic: false,
    createModel: EcLissajousDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Low Poly',
    factoryName: 'lowPoly',
    isStatic: false,
    createModel: EcLowPolyDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Matrix Rain',
    factoryName: 'matrixRain',
    isStatic: false,
    createModel: EcMatrixRainDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Metaballs',
    factoryName: 'metaballs',
    isStatic: false,
    createModel: EcMetaballsDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Petals',
    factoryName: 'petals',
    isStatic: false,
    createModel: EcPetalsDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Plexus',
    factoryName: 'plexus',
    isStatic: false,
    createModel: EcPlexusDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Radar',
    factoryName: 'radar',
    isStatic: false,
    createModel: EcRadarDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Rain',
    factoryName: 'rain',
    isStatic: false,
    createModel: EcRainDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Ripple',
    factoryName: 'ripple',
    isStatic: false,
    createModel: EcRippleDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Snow',
    factoryName: 'snow',
    isStatic: false,
    createModel: EcSnowDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Starfield',
    factoryName: 'starfield',
    isStatic: false,
    createModel: EcStarfieldDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Topographic',
    factoryName: 'topographic',
    isStatic: false,
    createModel: EcTopographicDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'TV Noise',
    factoryName: 'tvNoise',
    isStatic: false,
    createModel: EcTvNoiseDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Warp',
    factoryName: 'warp',
    isStatic: false,
    createModel: EcWarpDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Wave',
    factoryName: 'wave',
    isStatic: false,
    createModel: EcWaveDemoModel.new,
  ),
  EcBackdropDemoDescriptor(
    name: 'Blur',
    factoryName: 'blur',
    isStatic: true,
    createModel: _createBlurModel,
  ),
  EcBackdropDemoDescriptor(
    name: 'Grid',
    factoryName: 'grid',
    isStatic: true,
    createModel: _createGridModel,
  ),
  EcBackdropDemoDescriptor(
    name: 'Vignette',
    factoryName: 'vignette',
    isStatic: true,
    createModel: _createVignetteModel,
  ),
];

EcBackdropDemoModel _createBlurModel({EcBackdropController? controller}) =>
    EcBlurDemoModel();

EcBackdropDemoModel _createGridModel({EcBackdropController? controller}) =>
    EcGridDemoModel();

EcBackdropDemoModel _createVignetteModel({EcBackdropController? controller}) =>
    EcVignetteDemoModel();
