// ec_snow_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const Color _kDefColor = Color(0xD9FFFFFF);

/// Responsive property editor for [EcSnowBackdrop].
class const EcSnowSettings({
  super.key,

  /// Current value of `flakeCount`.
  required final int flakeCount,

  /// Callback invoked when `flakeCount` changes.
  required final ValueChanged<int> onFlakeCountChanged,

  /// Current value of `color`.
  required final Color color,

  /// Callback invoked when `color` changes.
  required final ValueChanged<Color> onColorChanged,

  /// Current value of `speed`.
  required final double speed,

  /// Callback invoked when `speed` changes.
  required final ValueChanged<double> onSpeedChanged,

  /// Current value of `wind`.
  required final double wind,

  /// Callback invoked when `wind` changes.
  required final ValueChanged<double> onWindChanged,

  /// Current value of `maxRadius`.
  required final double maxRadius,

  /// Callback invoked when `maxRadius` changes.
  required final ValueChanged<double> onMaxRadiusChanged,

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
            label: 'flakeCount',
            value: flakeCount.toDouble(),
            min: 10,
            max: 200,
            divisions: 190,
            isInt: true,
            onChanged: (v) => onFlakeCountChanged(v.round()),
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
            label: 'wind',
            value: wind,
            min: -2.0,
            max: 2.0,
            decimals: 2,
            onChanged: onWindChanged,
          ),
          EcDemoSlider(
            label: 'maxRadius',
            value: maxRadius,
            min: 1.0,
            max: 8.0,
            decimals: 1,
            onChanged: onMaxRadiusChanged,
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
    ],
  );
}

/// Reactive demo model for [EcSnowBackdrop].
class EcSnowDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcSnowDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  int _flakeCount = 80;
  Color _color = _kDefColor;
  double _speed = 0.6;
  double _wind = 0.25;
  double _maxRadius = 3.2;
  int _seed = 13;

  @override
  String get name => 'Snow';

  @override
  String get factoryName => 'snow';

  @override
  void reset() {
    _flakeCount = 80;
    _color = _kDefColor;
    _speed = 0.6;
    _wind = 0.25;
    _maxRadius = 3.2;
    _seed = 13;
    resetOpacity();
    resetFadeDurations();
    notifyListeners();
  }

  @override
  String buildCode() {
    final args = <String, String>{};
    if (_flakeCount != 80) {
      args['flakeCount'] = '$_flakeCount';
    }
    if (_color.toARGB32() != _kDefColor.toARGB32()) {
      args['color'] = ecFmtColor(_color);
    }
    if (ecDoubleChanged(_speed, 0.6)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (ecDoubleChanged(_wind, 0.25)) {
      args['wind'] = ecFmtDouble(_wind, 2);
    }
    if (ecDoubleChanged(_maxRadius, 3.2)) {
      args['maxRadius'] = ecFmtDouble(_maxRadius, 2);
    }
    if (_seed != 13) {
      args['seed'] = '$_seed';
    }
    appendOpacityCodeArg(args);
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('snow', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.snow(
    flakeCount: _flakeCount,
    color: _color,
    speed: _speed,
    wind: _wind,
    maxRadius: _maxRadius,
    seed: _seed,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcSnowSettings(
    flakeCount: _flakeCount,
    onFlakeCountChanged: (v) {
      _flakeCount = v;
      notifyListeners();
    },
    color: _color,
    onColorChanged: (v) {
      _color = v;
      notifyListeners();
    },
    speed: _speed,
    onSpeedChanged: (v) {
      _speed = v;
      notifyListeners();
    },
    wind: _wind,
    onWindChanged: (v) {
      _wind = v;
      notifyListeners();
    },
    maxRadius: _maxRadius,
    onMaxRadiusChanged: (v) {
      _maxRadius = v;
      notifyListeners();
    },
    seed: _seed,
    onSeedChanged: (v) {
      _seed = v;
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcSnowBackdrop].
class const EcSnowDemo({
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
  State<EcSnowDemo> createState() => _EcSnowDemoState();
}

class _EcSnowDemoState extends State<EcSnowDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcSnowDemoModel(),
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
