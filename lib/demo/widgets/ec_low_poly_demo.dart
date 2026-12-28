// ec_low_poly_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_demo_controls.dart';

const List<Color> _kDefColors = [
  Color(0xFF0F172A),
  Color(0xFF1E3A8A),
  Color(0xFF0284C7),
];

/// Compact property editor for [EcLowPolyBackdrop].
class const EcLowPolySettings({
  super.key,

  /// Current value of `colors`.
  required final List<Color> colors,

  /// Callback invoked when `colors` changes.
  required final ValueChanged<List<Color>> onColorsChanged,

  /// Current value of `cellSize`.
  required final double cellSize,

  /// Callback invoked when `cellSize` changes.
  required final ValueChanged<double> onCellSizeChanged,

  /// Current value of `jitter`.
  required final double jitter,

  /// Callback invoked when `jitter` changes.
  required final ValueChanged<double> onJitterChanged,

  /// Current value of `speed`.
  required final double speed,

  /// Callback invoked when `speed` changes.
  required final ValueChanged<double> onSpeedChanged,

  /// Current value of `lightIntensity`.
  required final double lightIntensity,

  /// Callback invoked when `lightIntensity` changes.
  required final ValueChanged<double> onLightIntensityChanged,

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
            min: 32.0,
            max: 140.0,
            decimals: 1,
            debounce: kEcDemoMeshDebounce,
            onChanged: onCellSizeChanged,
          ),
          EcDemoSlider(
            label: 'jitter',
            value: jitter,
            min: 0.0,
            max: 0.48,
            decimals: 2,
            onChanged: onJitterChanged,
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
            label: 'lightIntensity',
            value: lightIntensity,
            min: 0.0,
            max: 0.5,
            decimals: 2,
            onChanged: onLightIntensityChanged,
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

/// Interactive showcase widget for [EcLowPolyBackdrop].
class const EcLowPolyDemo({
  super.key,

  /// Whether the floating settings panel starts expanded. Defaults to `false`.
  final bool initialExpanded = false,

  /// Initial preview surface behind the backdrop. Defaults to [EcDemoSurface.dark].
  final EcDemoSurface initialSurface = .dark,
}) extends StatefulWidget {
  @override
  State<EcLowPolyDemo> createState() => _EcLowPolyDemoState();
}

class _EcLowPolyDemoState extends State<EcLowPolyDemo> {
  final EcBackdropController _controller = EcBackdropController();
  List<Color> _colors = _kDefColors;
  double _cellSize = 72.0;
  double _jitter = 0.4;
  double _speed = 0.6;
  double _lightIntensity = 0.18;
  int _seed = 53;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _reset() => setState(() {
    _colors = _kDefColors;
    _cellSize = 72.0;
    _jitter = 0.4;
    _speed = 0.6;
    _lightIntensity = 0.18;
    _seed = 53;
  });

  String _buildCode() {
    final args = <String, String>{};
    if (!ecColorListEquals(_colors, _kDefColors)) {
      args['colors'] = ecFmtColors(_colors);
    }
    if (ecDoubleChanged(_cellSize, 72.0)) {
      args['cellSize'] = ecFmtDouble(_cellSize, 2);
    }
    if (ecDoubleChanged(_jitter, 0.4)) args['jitter'] = ecFmtDouble(_jitter, 2);
    if (ecDoubleChanged(_speed, 0.6)) args['speed'] = ecFmtDouble(_speed, 2);
    if (ecDoubleChanged(_lightIntensity, 0.18)) {
      args['lightIntensity'] = ecFmtDouble(_lightIntensity, 2);
    }
    if (_seed != 53) args['seed'] = '$_seed';
    return ecFormatBackdropCode('lowPoly', args);
  }

  @override
  Widget build(BuildContext context) => EcBackdropDemoFrame(
    initialExpanded: widget.initialExpanded,
    initialSurface: widget.initialSurface,
    controller: _controller,
    onReset: _reset,
    code: _buildCode(),
    backdrop: EcBackdrop.lowPoly(
      colors: _colors,
      cellSize: _cellSize,
      jitter: _jitter,
      speed: _speed,
      lightIntensity: _lightIntensity,
      seed: _seed,
      controller: _controller,
    ),
    settings: EcLowPolySettings(
      colors: _colors,
      onColorsChanged: (v) => setState(() => _colors = v),
      cellSize: _cellSize,
      onCellSizeChanged: (v) => setState(() {
        _cellSize = v;
      }),
      jitter: _jitter,
      onJitterChanged: (v) => setState(() {
        _jitter = v;
      }),
      speed: _speed,
      onSpeedChanged: (v) => setState(() {
        _speed = v;
      }),
      lightIntensity: _lightIntensity,
      onLightIntensityChanged: (v) => setState(() {
        _lightIntensity = v;
      }),
      seed: _seed,
      onSeedChanged: (v) => setState(() => _seed = v),
    ),
  );
}
