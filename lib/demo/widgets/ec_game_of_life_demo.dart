// ec_game_of_life_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_demo_controls.dart';

const Color _kDefAliveColor = Color(0xB334D399);
const Color _kDefTrailColor = Color(0x40059669);

/// Compact property editor for [EcGameOfLifeBackdrop].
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
            max: 0.9,
            decimals: 2,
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
        ],
      ),
      const SizedBox(height: 6),
      EcDemoColorPicker(
        label: 'aliveColor',
        color: aliveColor,
        onChanged: onAliveColorChanged,
      ),
      const SizedBox(height: 6),
      EcDemoColorPicker(
        label: 'trailColor',
        color: trailColor,
        onChanged: onTrailColorChanged,
      ),
    ],
  );
}

/// Interactive showcase widget for [EcGameOfLifeBackdrop].
class const EcGameOfLifeDemo({
  super.key,

  /// Whether the floating settings panel starts expanded. Defaults to `false`.
  final bool initialExpanded = false,

  /// Initial preview surface behind the backdrop. Defaults to [EcDemoSurface.dark].
  final EcDemoSurface initialSurface = .dark,
}) extends StatefulWidget {
  @override
  State<EcGameOfLifeDemo> createState() => _EcGameOfLifeDemoState();
}

class _EcGameOfLifeDemoState extends State<EcGameOfLifeDemo> {
  final EcBackdropController _controller = EcBackdropController();
  double _cellSize = 14.0;
  Color _aliveColor = _kDefAliveColor;
  Color _trailColor = _kDefTrailColor;
  double _density = 0.22;
  double _stepRate = 6.0;
  double _cellPadding = 1.5;
  double _borderRadius = 2.5;
  int _seed = 61;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _reset() => setState(() {
    _cellSize = 14.0;
    _aliveColor = _kDefAliveColor;
    _trailColor = _kDefTrailColor;
    _density = 0.22;
    _stepRate = 6.0;
    _cellPadding = 1.5;
    _borderRadius = 2.5;
    _seed = 61;
  });

  String _buildCode() {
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
    if (_seed != 61) args['seed'] = '$_seed';
    return ecFormatBackdropCode('gameOfLife', args);
  }

  @override
  Widget build(BuildContext context) => EcBackdropDemoFrame(
    initialExpanded: widget.initialExpanded,
    initialSurface: widget.initialSurface,
    controller: _controller,
    onReset: _reset,
    code: _buildCode(),
    backdrop: EcBackdrop.gameOfLife(
      cellSize: _cellSize,
      aliveColor: _aliveColor,
      trailColor: _trailColor,
      density: _density,
      stepRate: _stepRate,
      cellPadding: _cellPadding,
      borderRadius: _borderRadius,
      seed: _seed,
      controller: _controller,
    ),
    settings: EcGameOfLifeSettings(
      cellSize: _cellSize,
      onCellSizeChanged: (v) => setState(() {
        _cellSize = v;
      }),
      aliveColor: _aliveColor,
      onAliveColorChanged: (v) => setState(() => _aliveColor = v),
      trailColor: _trailColor,
      onTrailColorChanged: (v) => setState(() => _trailColor = v),
      density: _density,
      onDensityChanged: (v) => setState(() {
        _density = v;
      }),
      stepRate: _stepRate,
      onStepRateChanged: (v) => setState(() {
        _stepRate = v;
      }),
      cellPadding: _cellPadding,
      onCellPaddingChanged: (v) => setState(() {
        _cellPadding = v;
      }),
      borderRadius: _borderRadius,
      onBorderRadiusChanged: (v) => setState(() {
        _borderRadius = v;
      }),
      seed: _seed,
      onSeedChanged: (v) => setState(() => _seed = v),
    ),
  );
}
