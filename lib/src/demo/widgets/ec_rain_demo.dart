// ec_rain_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const Color _kDefColor = Color(0x9993C5FD);
const Color _kDefSplashColor = Color(0x66BAE6FD);

/// Responsive property editor for [EcRainBackdrop].
class const EcRainSettings({
  super.key,

  /// Current value of `dropCount`.
  required final int dropCount,

  /// Callback invoked when `dropCount` changes.
  required final ValueChanged<int> onDropCountChanged,

  /// Current value of `color`.
  required final Color color,

  /// Callback invoked when `color` changes.
  required final ValueChanged<Color> onColorChanged,

  /// Current value of `splashColor`.
  required final Color splashColor,

  /// Callback invoked when `splashColor` changes.
  required final ValueChanged<Color> onSplashColorChanged,

  /// Current value of `speed`.
  required final double speed,

  /// Callback invoked when `speed` changes.
  required final ValueChanged<double> onSpeedChanged,

  /// Current value of `angle`.
  required final double angle,

  /// Callback invoked when `angle` changes.
  required final ValueChanged<double> onAngleChanged,

  /// Current value of `strokeWidth`.
  required final double strokeWidth,

  /// Callback invoked when `strokeWidth` changes.
  required final ValueChanged<double> onStrokeWidthChanged,

  /// Current value of `showSplashes`.
  required final bool showSplashes,

  /// Callback invoked when `showSplashes` changes.
  required final ValueChanged<bool> onShowSplashesChanged,

  /// Current value of `seed`.
  required final int seed,

  /// Callback invoked when `seed` changes.
  required final ValueChanged<int> onSeedChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: .min,
    crossAxisAlignment: .start,
    children: [
      Wrap(
        spacing: 12,
        runSpacing: 10,
        crossAxisAlignment: .center,
        children: [
          EcDemoSlider(
            label: 'dropCount',
            value: dropCount.toDouble(),
            min: 10,
            max: 200,
            divisions: 190,
            isInt: true,
            onChanged: (v) => onDropCountChanged(v.round()),
          ),
          EcDemoSlider(
            label: 'speed',
            value: speed,
            min: 0.0,
            max: 3.0,
            decimals: 2,
            onChanged: onSpeedChanged,
          ),
          EcDemoSlider(
            label: 'angle',
            value: angle,
            min: -0.6,
            max: 0.6,
            decimals: 2,
            onChanged: onAngleChanged,
          ),
          EcDemoSlider(
            label: 'strokeWidth',
            value: strokeWidth,
            min: 0.5,
            max: 4.0,
            decimals: 2,
            onChanged: onStrokeWidthChanged,
          ),
          EcDemoSwitch(
            label: 'showSplashes',
            value: showSplashes,
            onChanged: onShowSplashesChanged,
          ),
          EcDemoSlider(
            label: 'seed',
            value: seed.toDouble(),
            min: 0,
            max: 200,
            divisions: 200,
            isInt: true,
            onChanged: (v) => onSeedChanged(v.round()),
          ),
        ],
      ),
      const SizedBox(height: 10),
      EcDemoColorPicker(
        label: 'color',
        color: color,
        onChanged: onColorChanged,
      ),
      const SizedBox(height: 10),
      EcDemoColorPicker(
        label: 'splashColor',
        color: splashColor,
        onChanged: onSplashColorChanged,
      ),
    ],
  );
}

/// Reactive demo model for [EcRainBackdrop].
class EcRainDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcRainDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  int _dropCount = 95;
  Color _color = _kDefColor;
  Color _splashColor = _kDefSplashColor;
  double _speed = 1.0;
  double _angle = 0.18;
  double _strokeWidth = 1.2;
  bool _showSplashes = true;
  int _seed = 109;

  @override
  String get name => 'Rain';

  @override
  String get factoryName => 'rain';

  @override
  void reset() {
    _dropCount = 95;
    _color = _kDefColor;
    _splashColor = _kDefSplashColor;
    _speed = 1.0;
    _angle = 0.18;
    _strokeWidth = 1.2;
    _showSplashes = true;
    _seed = 109;
    resetOpacity();
    resetFadeDurations();
    notifyListeners();
  }

  @override
  String buildCode() {
    final args = <String, String>{};
    if (_dropCount != 95) {
      args['dropCount'] = '$_dropCount';
    }
    if (_color.toARGB32() != _kDefColor.toARGB32()) {
      args['color'] = ecFmtColor(_color);
    }
    if (_splashColor.toARGB32() != _kDefSplashColor.toARGB32()) {
      args['splashColor'] = ecFmtColor(_splashColor);
    }
    if (ecDoubleChanged(_speed, 1.0)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (ecDoubleChanged(_angle, 0.18)) {
      args['angle'] = ecFmtDouble(_angle, 2);
    }
    if (ecDoubleChanged(_strokeWidth, 1.2)) {
      args['strokeWidth'] = ecFmtDouble(_strokeWidth, 2);
    }
    if (_showSplashes != true) {
      args['showSplashes'] = '$_showSplashes';
    }
    if (_seed != 109) {
      args['seed'] = '$_seed';
    }
    appendOpacityCodeArg(args);
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('rain', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.rain(
    dropCount: _dropCount,
    color: _color,
    splashColor: _splashColor,
    speed: _speed,
    angle: _angle,
    strokeWidth: _strokeWidth,
    showSplashes: _showSplashes,
    seed: _seed,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcRainSettings(
    dropCount: _dropCount,
    onDropCountChanged: (v) {
      _dropCount = v;
      notifyListeners();
    },
    color: _color,
    onColorChanged: (v) {
      _color = v;
      notifyListeners();
    },
    splashColor: _splashColor,
    onSplashColorChanged: (v) {
      _splashColor = v;
      notifyListeners();
    },
    speed: _speed,
    onSpeedChanged: (v) {
      _speed = v;
      notifyListeners();
    },
    angle: _angle,
    onAngleChanged: (v) {
      _angle = v;
      notifyListeners();
    },
    strokeWidth: _strokeWidth,
    onStrokeWidthChanged: (v) {
      _strokeWidth = v;
      notifyListeners();
    },
    showSplashes: _showSplashes,
    onShowSplashesChanged: (v) {
      _showSplashes = v;
      notifyListeners();
    },
    seed: _seed,
    onSeedChanged: (v) {
      _seed = v;
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcRainBackdrop].
class const EcRainDemo({
  super.key,

  /// Whether the floating settings panel starts expanded. Defaults to `false`.
  final bool initialExpanded = false,

  /// Initial Day/Night brightness behind the backdrop. Defaults to
  /// [Brightness.dark].
  final Brightness initialBrightness = .dark,

  /// Whether the transparent contrast grid pattern is shown initially.
  /// Defaults to `false`.
  final bool initialShowPattern = false,
}) extends StatefulWidget {
  @override
  State<EcRainDemo> createState() => _EcRainDemoState();
}

class _EcRainDemoState extends State<EcRainDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcRainDemoModel(),
  );

  @override
  void dispose() {
    _demo.value.dispose();
    _demo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EcBackdropDemoFrame(
    demo: _demo,
    initialExpanded: widget.initialExpanded,
    initialBrightness: widget.initialBrightness,
    initialShowPattern: widget.initialShowPattern,
  );
}
