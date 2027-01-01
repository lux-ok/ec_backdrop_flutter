// ec_backdrop_core.dart

/// Pure-Dart foundation shared by `flutter_ec_backdrop` and future Web/Jaspr
/// renderers.
///
/// Contains zero dependencies on `dart:ui`, Flutter widgets, or browser DOM
/// APIs so it remains safe for server-side rendering and pure-Dart tests.
library;

export 'ec_argb.dart';
export 'ec_backdrop_alignment.dart';
export 'ec_backdrop_enums.dart';
export 'ec_backdrop_playback_state.dart';
export 'math/ec_math_common.dart';
export 'math/ec_math_marching_squares.dart';
export 'math/ec_math_noise.dart';
export 'math/ec_math_spatial_hash.dart';
