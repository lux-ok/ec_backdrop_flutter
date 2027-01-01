// ec_petals_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const List<Color> _kDefColors = [
  Color(0xE6FBCFE8),
  Color(0xD9F9A8D4),
  Color(0xCCF472B6),
];

/// Responsive property editor for [EcPetalsBackdrop].
class const EcPetalsSettings({
  super.key,

  /// Current value of `petalCount`.
  required final int petalCount,

  /// Callback invoked when `petalCount` changes.
  required final ValueChanged<int> onPetalCountChanged,

  /// Current value of `colors`.
  required final List<Color> colors,

  /// Callback invoked when `colors` changes.
  required final ValueChanged<List<Color>> onColorsChanged,

  /// Current value of `shape`.
  required final EcPetalShape shape,

  /// Callback invoked when `shape` changes.
  required final ValueChanged<EcPetalShape> onShapeChanged,

  /// Current value of `petalSize`.
  required final double petalSize,

  /// Callback invoked when `petalSize` changes.
  required final ValueChanged<double> onPetalSizeChanged,

  /// Current value of `speed`.
  required final double speed,

  /// Callback invoked when `speed` changes.
  required final ValueChanged<double> onSpeedChanged,

  /// Current value of `wind`.
  required final double wind,

  /// Callback invoked when `wind` changes.
  required final ValueChanged<double> onWindChanged,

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
            label: 'petalCount',
            value: petalCount.toDouble(),
            min: 4,
            max: 120,
            divisions: 116,
            isInt: true,
            onChanged: (v) => onPetalCountChanged(v.round()),
          ),
          EcDemoChoice<EcPetalShape>(
            label: 'shape',
            value: shape,
            options: const [
              ('sakura', .sakura),
              ('leaf', .leaf),
              ('diamond', .diamond),
            ],
            onChanged: onShapeChanged,
          ),
          EcDemoSlider(
            label: 'petalSize',
            value: petalSize,
            min: 4.0,
            max: 20.0,
            decimals: 1,
            onChanged: onPetalSizeChanged,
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
      EcDemoPalettePicker(
        label: 'colors',
        colors: colors,
        onChanged: onColorsChanged,
      ),
    ],
  );
}

/// Reactive demo model for [EcPetalsBackdrop].
class EcPetalsDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcPetalsDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  int _petalCount = 42;
  List<Color> _colors = _kDefColors;
  EcPetalShape _shape = .sakura;
  double _petalSize = 9.0;
  double _speed = 1.0;
  double _wind = 0.45;
  int _seed = 37;

  @override
  String get name => 'Petals';

  @override
  String get factoryName => 'petals';

  @override
  void reset() {
    _petalCount = 42;
    _colors = _kDefColors;
    _shape = .sakura;
    _petalSize = 9.0;
    _speed = 1.0;
    _wind = 0.45;
    _seed = 37;
    resetOpacity();
    resetFadeDurations();
    notifyListeners();
  }

  @override
  String buildCode() {
    final args = <String, String>{};
    if (_petalCount != 42) {
      args['petalCount'] = '$_petalCount';
    }
    if (!ecColorListEquals(_colors, _kDefColors)) {
      args['colors'] = ecFmtColors(_colors);
    }
    if (_shape != .sakura) {
      args['shape'] = '.${_shape.name}';
    }
    if (ecDoubleChanged(_petalSize, 9.0)) {
      args['petalSize'] = ecFmtDouble(_petalSize, 2);
    }
    if (ecDoubleChanged(_speed, 1.0)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (ecDoubleChanged(_wind, 0.45)) {
      args['wind'] = ecFmtDouble(_wind, 2);
    }
    if (_seed != 37) {
      args['seed'] = '$_seed';
    }
    appendOpacityCodeArg(args);
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('petals', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.petals(
    petalCount: _petalCount,
    colors: _colors,
    shape: _shape,
    petalSize: _petalSize,
    speed: _speed,
    wind: _wind,
    seed: _seed,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcPetalsSettings(
    petalCount: _petalCount,
    onPetalCountChanged: (v) {
      _petalCount = v;
      notifyListeners();
    },
    colors: _colors,
    onColorsChanged: (v) {
      _colors = v;
      notifyListeners();
    },
    shape: _shape,
    onShapeChanged: (v) {
      _shape = v;
      notifyListeners();
    },
    petalSize: _petalSize,
    onPetalSizeChanged: (v) {
      _petalSize = v;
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
    seed: _seed,
    onSeedChanged: (v) {
      _seed = v;
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcPetalsBackdrop].
class const EcPetalsDemo({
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
  State<EcPetalsDemo> createState() => _EcPetalsDemoState();
}

class _EcPetalsDemoState extends State<EcPetalsDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcPetalsDemoModel(),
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
