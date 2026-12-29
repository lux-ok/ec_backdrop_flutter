// ec_backdrop_demo_model.dart

import 'package:flutter/widgets.dart';

import '../../flutter_ec_backdrop.dart';
import 'ec_demo_controls.dart' show ecFmtDuration;

/// Preview surface painted behind a backdrop inside `EcBackdropDemoFrame`.
enum EcDemoSurface {
  /// Deep navy solid canvas ideal for bright translucent effects.
  dark,

  /// Soft light slate canvas ideal for dark strokes and vignettes.
  light,

  /// High-contrast gradient and geometric pattern ideal for frosted blur.
  pattern,

  /// User-selected solid base color.
  custom,
}

/// Curated background colors offered by the custom surface color strip.
const List<Color> kEcDemoSurfaceColors = [
  Color(0xFF000000),
  Color(0xFF0B1120),
  Color(0xFF1E293B),
  Color(0xFF1E1B4B),
  Color(0xFF052E16),
  Color(0xFF4C0519),
  Color(0xFF0284C7),
  Color(0xFF6D28D9),
  Color(0xFFE2E8F0),
  Color(0xFFFFFFFF),
];

/// Reactive state model representing one interactive backdrop demo.
///
/// Allows a page-level `EcBackdropDemoFrame` to stay mounted across effect
/// switches while preserving surface and panel state.
abstract class EcBackdropDemoModel extends ChangeNotifier {
  /// Creates a demo model with an optional playback [controller].
  ///
  /// When [ownsController] is `false` (for example, when a gallery page passes
  /// a single shared controller), [dispose] leaves [controller] alive.
  EcBackdropDemoModel({this.controller, this._ownsController = true});

  /// Default fade-in and fade-out duration shown in interactive demos.
  static const Duration defaultFadeDuration = Duration(milliseconds: 300);

  /// Playback controller for animated backdrops, or `null` for static ones.
  final EcBackdropController? controller;

  final bool _ownsController;
  Duration _fadeInDuration = defaultFadeDuration;
  Duration _fadeOutDuration = defaultFadeDuration;

  /// Opacity fade-in duration applied to animated backdrops.
  Duration get fadeInDuration => _fadeInDuration;

  set fadeInDuration(Duration value) {
    if (_fadeInDuration == value) return;
    _fadeInDuration = value;
    notifyListeners();
  }

  /// Opacity fade-out duration applied to animated backdrops.
  Duration get fadeOutDuration => _fadeOutDuration;

  set fadeOutDuration(Duration value) {
    if (_fadeOutDuration == value) return;
    _fadeOutDuration = value;
    notifyListeners();
  }

  /// Appends non-default fade duration arguments to [args] for [buildCode].
  void appendFadeCodeArgs(Map<String, String> args) {
    if (_fadeInDuration != defaultFadeDuration) {
      args['fadeInDuration'] = ecFmtDuration(_fadeInDuration);
    }
    if (_fadeOutDuration != defaultFadeDuration) {
      args['fadeOutDuration'] = ecFmtDuration(_fadeOutDuration);
    }
  }

  /// Resets [fadeInDuration] and [fadeOutDuration] to [defaultFadeDuration].
  @protected
  void resetFadeDurations() {
    _fadeInDuration = defaultFadeDuration;
    _fadeOutDuration = defaultFadeDuration;
  }

  /// Human-readable display title of this backdrop.
  String get name;

  /// Factory member name on `EcBackdrop` (e.g. `'aurora'`).
  String get factoryName;

  /// Whether this backdrop is static (has no playback [controller]).
  bool get isStatic => controller == null;

  /// Recommended default preview surface for this backdrop.
  EcDemoSurface get recommendedSurface => .dark;

  /// Builds the live backdrop widget using current parameter values.
  Widget buildBackdrop(BuildContext context);

  /// Builds the effect-specific property editor widget.
  Widget buildSettings(BuildContext context);

  /// Builds a compact single-line Dart snippet reflecting non-default values.
  String buildCode();

  /// Restores all parameters to their default values and notifies listeners.
  void reset();

  @override
  void dispose() {
    if (_ownsController) {
      controller?.dispose();
    }
    super.dispose();
  }
}

/// Metadata and lazy factory for registering a backdrop demo in a catalog.
class const EcBackdropDemoDescriptor({
  /// Human-readable display title of the backdrop.
  required final String name,

  /// Factory member name on `EcBackdrop`.
  required final String factoryName,

  /// Whether the backdrop is static (no animation ticker).
  required final bool isStatic,

  /// Factory creating a fresh [EcBackdropDemoModel] instance, optionally
  /// wired to a shared [EcBackdropController].
  required final EcBackdropDemoModel Function({
    EcBackdropController? controller,
  })
  createModel,
});
