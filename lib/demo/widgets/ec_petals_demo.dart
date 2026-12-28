// ec_petals_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_demo_controls.dart';

const List<Color> _kDefColors = [
  Color(0xE6FBCFE8),
  Color(0xD9F9A8D4),
  Color(0xCCF472B6),
];

/// Compact property editor for [EcPetalsBackdrop].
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
        spacing: 10,
        runSpacing: 6,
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
      const SizedBox(height: 6),
      EcDemoPalettePicker(
        label: 'colors',
        colors: colors,
        onChanged: onColorsChanged,
      ),
    ],
  );
}

/// Interactive showcase widget for [EcPetalsBackdrop].
class const EcPetalsDemo({
  super.key,

  /// Whether the floating settings panel starts expanded. Defaults to `false`.
  final bool initialExpanded = false,

  /// Initial preview surface behind the backdrop. Defaults to [EcDemoSurface.dark].
  final EcDemoSurface initialSurface = .dark,
}) extends StatefulWidget {
  @override
  State<EcPetalsDemo> createState() => _EcPetalsDemoState();
}

class _EcPetalsDemoState extends State<EcPetalsDemo> {
  final EcBackdropController _controller = EcBackdropController();
  int _petalCount = 42;
  List<Color> _colors = _kDefColors;
  EcPetalShape _shape = .sakura;
  double _petalSize = 9.0;
  double _speed = 1.0;
  double _wind = 0.45;
  int _seed = 37;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _reset() => setState(() {
    _petalCount = 42;
    _colors = _kDefColors;
    _shape = .sakura;
    _petalSize = 9.0;
    _speed = 1.0;
    _wind = 0.45;
    _seed = 37;
  });

  String _buildCode() {
    final args = <String, String>{};
    if (_petalCount != 42) args['petalCount'] = '$_petalCount';
    if (!ecColorListEquals(_colors, _kDefColors)) {
      args['colors'] = ecFmtColors(_colors);
    }
    if (_shape != .sakura) args['shape'] = '.${_shape.name}';
    if (ecDoubleChanged(_petalSize, 9.0)) {
      args['petalSize'] = ecFmtDouble(_petalSize, 2);
    }
    if (ecDoubleChanged(_speed, 1.0)) args['speed'] = ecFmtDouble(_speed, 2);
    if (ecDoubleChanged(_wind, 0.45)) args['wind'] = ecFmtDouble(_wind, 2);
    if (_seed != 37) args['seed'] = '$_seed';
    return ecFormatBackdropCode('petals', args);
  }

  @override
  Widget build(BuildContext context) => EcBackdropDemoFrame(
    initialExpanded: widget.initialExpanded,
    initialSurface: widget.initialSurface,
    controller: _controller,
    onReset: _reset,
    code: _buildCode(),
    backdrop: EcBackdrop.petals(
      petalCount: _petalCount,
      colors: _colors,
      shape: _shape,
      petalSize: _petalSize,
      speed: _speed,
      wind: _wind,
      seed: _seed,
      controller: _controller,
    ),
    settings: EcPetalsSettings(
      petalCount: _petalCount,
      onPetalCountChanged: (v) => setState(() => _petalCount = v),
      colors: _colors,
      onColorsChanged: (v) => setState(() => _colors = v),
      shape: _shape,
      onShapeChanged: (v) => setState(() => _shape = v),
      petalSize: _petalSize,
      onPetalSizeChanged: (v) => setState(() {
        _petalSize = v;
      }),
      speed: _speed,
      onSpeedChanged: (v) => setState(() {
        _speed = v;
      }),
      wind: _wind,
      onWindChanged: (v) => setState(() {
        _wind = v;
      }),
      seed: _seed,
      onSeedChanged: (v) => setState(() => _seed = v),
    ),
  );
}
