// ec_game_of_life_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const Color _kDefAliveColor = Color(0xB334D399);
const Color _kDefTrailColor = Color(0x40059669);

/// Responsive property editor for [EcGameOfLifeBackdrop].
class const EcGameOfLifeSettings({
  super.key,

  /// Current value of `cellSize`.
  required final double cellSize,

  /// Callback invoked when `cellSize` changes.
  required final ValueChanged<double> onCellSizeChanged,

  /// Current value of `aliveColor`.
  required final Color aliveColor,

  /// Callback invoked when `aliveColor` changes.
  required final ValueChanged<Color> onAliveColorChanged,

  /// Current value of `trailColor`.
  required final Color trailColor,

  /// Callback invoked when `trailColor` changes.
  required final ValueChanged<Color> onTrailColorChanged,

  /// Current value of `density`.
  required final double density,

  /// Callback invoked when `density` changes.
  required final ValueChanged<double> onDensityChanged,

  /// Current value of `stepRate`.
  required final double stepRate,

  /// Callback invoked when `stepRate` changes.
  required final ValueChanged<double> onStepRateChanged,

  /// Current value of `cellPadding`.
  required final double cellPadding,

  /// Callback invoked when `cellPadding` changes.
  required final ValueChanged<double> onCellPaddingChanged,

  /// Current value of `borderRadius`.
  required final double borderRadius,

  /// Callback invoked when `borderRadius` changes.
  required final ValueChanged<double> onBorderRadiusChanged,

  /// Current value of `seed`.
  required final int seed,

  /// Callback invoked when `seed` changes.
  required final ValueChanged<int> onSeedChanged,

  /// Current value of `autoReseed`.
  required final bool autoReseed,

  /// Callback invoked when `autoReseed` changes.
  required final ValueChanged<bool> onAutoReseedChanged,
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
            label: 'cellSize',
            value: cellSize,
            min: 6.0,
            max: 36.0,
            decimals: 1,
            debounce: kEcDemoMeshDebounce,
            onChanged: onCellSizeChanged,
          ),
          EcDemoSlider(
            label: 'density',
            value: density,
            min: 0.05,
            max: 0.55,
            decimals: 2,
            debounce: kEcDemoMeshDebounce,
            onChanged: onDensityChanged,
          ),
          EcDemoSlider(
            label: 'stepRate',
            value: stepRate,
            min: 0.0,
            max: 20.0,
            decimals: 1,
            onChanged: onStepRateChanged,
          ),
          EcDemoSlider(
            label: 'cellPadding',
            value: cellPadding,
            min: 0.0,
            max: 6.0,
            decimals: 1,
            onChanged: onCellPaddingChanged,
          ),
          EcDemoSlider(
            label: 'borderRadius',
            value: borderRadius,
            min: 0.0,
            max: 10.0,
            decimals: 1,
            onChanged: onBorderRadiusChanged,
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
          EcDemoSwitch(
            label: 'autoReseed',
            value: autoReseed,
            onChanged: onAutoReseedChanged,
          ),
        ],
      ),
      const SizedBox(height: 10),
      EcDemoColorPicker(
        label: 'aliveColor',
        color: aliveColor,
        onChanged: onAliveColorChanged,
      ),
      const SizedBox(height: 10),
      EcDemoColorPicker(
        label: 'trailColor',
        color: trailColor,
        onChanged: onTrailColorChanged,
      ),
    ],
  );
}

/// Reactive demo model for [EcGameOfLifeBackdrop].
class EcGameOfLifeDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcGameOfLifeDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  double _cellSize = 14.0;
  Color _aliveColor = _kDefAliveColor;
  Color _trailColor = _kDefTrailColor;
  double _density = 0.22;
  double _stepRate = 6.0;
  double _cellPadding = 1.5;
  double _borderRadius = 2.5;
  int _seed = 61;
  bool _autoReseed = true;

  @override
  String get name => 'Game of Life';

  @override
  String get factoryName => 'gameOfLife';

  @override
  void reset() {
    _cellSize = 14.0;
    _aliveColor = _kDefAliveColor;
    _trailColor = _kDefTrailColor;
    _density = 0.22;
    _stepRate = 6.0;
    _cellPadding = 1.5;
    _borderRadius = 2.5;
    _seed = 61;
    _autoReseed = true;
    resetOpacity();
    resetFadeDurations();
    notifyListeners();
  }

  @override
  String buildCode() {
    final args = <String, String>{};
    if (ecDoubleChanged(_cellSize, 14.0)) {
      args['cellSize'] = ecFmtDouble(_cellSize, 2);
    }
    if (_aliveColor.toARGB32() != _kDefAliveColor.toARGB32()) {
      args['aliveColor'] = ecFmtColor(_aliveColor);
    }
    if (_trailColor.toARGB32() != _kDefTrailColor.toARGB32()) {
      args['trailColor'] = ecFmtColor(_trailColor);
    }
    if (ecDoubleChanged(_density, 0.22)) {
      args['density'] = ecFmtDouble(_density, 2);
    }
    if (ecDoubleChanged(_stepRate, 6.0)) {
      args['stepRate'] = ecFmtDouble(_stepRate, 2);
    }
    if (ecDoubleChanged(_cellPadding, 1.5)) {
      args['cellPadding'] = ecFmtDouble(_cellPadding, 2);
    }
    if (ecDoubleChanged(_borderRadius, 2.5)) {
      args['borderRadius'] = ecFmtDouble(_borderRadius, 2);
    }
    if (_seed != 61) {
      args['seed'] = '$_seed';
    }
    if (!_autoReseed) {
      args['autoReseed'] = 'false';
    }
    appendOpacityCodeArg(args);
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('gameOfLife', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.gameOfLife(
    cellSize: _cellSize,
    aliveColor: _aliveColor,
    trailColor: _trailColor,
    density: _density,
    stepRate: _stepRate,
    cellPadding: _cellPadding,
    borderRadius: _borderRadius,
    seed: _seed,
    autoReseed: _autoReseed,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcGameOfLifeSettings(
    cellSize: _cellSize,
    onCellSizeChanged: (v) {
      _cellSize = v;
      notifyListeners();
    },
    aliveColor: _aliveColor,
    onAliveColorChanged: (v) {
      _aliveColor = v;
      notifyListeners();
    },
    trailColor: _trailColor,
    onTrailColorChanged: (v) {
      _trailColor = v;
      notifyListeners();
    },
    density: _density,
    onDensityChanged: (v) {
      _density = v;
      notifyListeners();
    },
    stepRate: _stepRate,
    onStepRateChanged: (v) {
      _stepRate = v;
      notifyListeners();
    },
    cellPadding: _cellPadding,
    onCellPaddingChanged: (v) {
      _cellPadding = v;
      notifyListeners();
    },
    borderRadius: _borderRadius,
    onBorderRadiusChanged: (v) {
      _borderRadius = v;
      notifyListeners();
    },
    seed: _seed,
    onSeedChanged: (v) {
      _seed = v;
      notifyListeners();
    },
    autoReseed: _autoReseed,
    onAutoReseedChanged: (v) {
      _autoReseed = v;
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcGameOfLifeBackdrop].
class const EcGameOfLifeDemo({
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
  State<EcGameOfLifeDemo> createState() => _EcGameOfLifeDemoState();
}

class _EcGameOfLifeDemoState extends State<EcGameOfLifeDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcGameOfLifeDemoModel(),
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
