// ec_backdrop_demo_model.dart

import 'package:flutter/widgets.dart';

import '../../flutter_ec_backdrop.dart';
import 'ec_demo_controls.dart' show ecFmtDuration;

/// Reactive state model representing one interactive backdrop demo.
///
/// Allows a page-level `EcBackdropDemoFrame` to stay mounted across effect
/// switches while preserving brightness, pattern, color, and panel state.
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
  late double _opacity = defaultOpacity;
  Duration _fadeInDuration = defaultFadeDuration;
  Duration _fadeOutDuration = defaultFadeDuration;

  /// Default global opacity shown and restored by [resetOpacity].
  ///
  /// Defaults to `1.0`. Subclasses whose backdrop uses a lower default (such
  /// as `aurora` or `matrixRain`) override this getter.
  double get defaultOpacity => 1.0;

  /// Global opacity multiplier applied to the rendered backdrop in `[0.0, 1.0]`.
  double get opacity => _opacity;

  set opacity(double value) {
    final clamped = value.clamp(0.0, 1.0);
    if (_opacity == clamped) return;
    _opacity = clamped;
    notifyListeners();
  }

  /// Appends a non-default `opacity` argument to [args] for [buildCode].
  void appendOpacityCodeArg(Map<String, String> args) {
    if ((_opacity - defaultOpacity).abs() > 0.005) {
      args['opacity'] = _opacity.toStringAsFixed(2);
    }
  }

  /// Resets [opacity] to [defaultOpacity].
  @protected
  void resetOpacity() {
    _opacity = defaultOpacity;
  }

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

  /// Recommended default brightness for previewing this backdrop.
  Brightness get recommendedBrightness => .dark;

  /// Whether the transparent contrast grid pattern is recommended by default.
  bool get recommendedShowPattern => false;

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
