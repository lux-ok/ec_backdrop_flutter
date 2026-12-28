// ec_bokeh_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_demo_controls.dart';

const List<Color> _kDefColors = [
  Color(0x3838BDF8),
  Color(0x33F472B6),
  Color(0x33FBBF24),
  Color(0x33A78BFA),
];

/// Compact property editor for [EcBokehBackdrop].
class const EcBokehSettings({
  super.key,

  /// Current value of `count`.
  required final int count,

  /// Callback invoked when `count` changes.
  required final ValueChanged<int> onCountChanged,

  /// Current value of `colors`.
  required final List<Color> colors,

  /// Callback invoked when `colors` changes.
  required final ValueChanged<List<Color>> onColorsChanged,

  /// Current value of `shape`.
  required final EcBokehShape shape,

  /// Callback invoked when `shape` changes.
  required final ValueChanged<EcBokehShape> onShapeChanged,

  /// Current value of `minRadius`.
  required final double minRadius,

  /// Callback invoked when `minRadius` changes.
  required final ValueChanged<double> onMinRadiusChanged,

  /// Current value of `maxRadius`.
  required final double maxRadius,

  /// Callback invoked when `maxRadius` changes.
  required final ValueChanged<double> onMaxRadiusChanged,

  /// Current value of `speed`.
  required final double speed,

  /// Callback invoked when `speed` changes.
  required final ValueChanged<double> onSpeedChanged,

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
            label: 'count',
            value: count.toDouble(),
            min: 1,
            max: 80,
            divisions: 79,
            isInt: true,
            onChanged: (v) => onCountChanged(v.round()),
          ),
          EcDemoChoice<EcBokehShape>(
            label: 'shape',
            value: shape,
            options: const [('circle', .circle), ('hexagon', .hexagon)],
            onChanged: onShapeChanged,
          ),
          EcDemoSlider(
            label: 'minRadius',
            value: minRadius,
            min: 4.0,
            max: 60.0,
            decimals: 1,
            onChanged: onMinRadiusChanged,
          ),
          EcDemoSlider(
            label: 'maxRadius',
            value: maxRadius,
            min: 8.0,
            max: 120.0,
            decimals: 1,
            onChanged: onMaxRadiusChanged,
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

/// Interactive showcase widget for [EcBokehBackdrop].
class const EcBokehDemo({
  super.key,

  /// Whether the floating settings panel starts expanded. Defaults to `false`.
  final bool initialExpanded = false,

  /// Initial preview surface behind the backdrop. Defaults to [EcDemoSurface.dark].
  final EcDemoSurface initialSurface = .dark,
}) extends StatefulWidget {
  @override
  State<EcBokehDemo> createState() => _EcBokehDemoState();
}

class _EcBokehDemoState extends State<EcBokehDemo> {
  final EcBackdropController _controller = EcBackdropController();
  int _count = 24;
  List<Color> _colors = _kDefColors;
  EcBokehShape _shape = .circle;
  double _minRadius = 18.0;
  double _maxRadius = 56.0;
  double _speed = 0.6;
  int _seed = 101;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _reset() => setState(() {
    _count = 24;
    _colors = _kDefColors;
    _shape = .circle;
    _minRadius = 18.0;
    _maxRadius = 56.0;
    _speed = 0.6;
    _seed = 101;
  });

  String _buildCode() {
    final args = <String, String>{};
    if (_count != 24) args['count'] = '$_count';
    if (!ecColorListEquals(_colors, _kDefColors)) {
      args['colors'] = ecFmtColors(_colors);
    }
    if (_shape != .circle) args['shape'] = '.${_shape.name}';
    if (ecDoubleChanged(_minRadius, 18.0)) {
      args['minRadius'] = ecFmtDouble(_minRadius, 2);
    }
    if (ecDoubleChanged(_maxRadius, 56.0)) {
      args['maxRadius'] = ecFmtDouble(_maxRadius, 2);
    }
    if (ecDoubleChanged(_speed, 0.6)) args['speed'] = ecFmtDouble(_speed, 2);
    if (_seed != 101) args['seed'] = '$_seed';
    return ecFormatBackdropCode('bokeh', args);
  }

  @override
  Widget build(BuildContext context) => EcBackdropDemoFrame(
    initialExpanded: widget.initialExpanded,
    initialSurface: widget.initialSurface,
    controller: _controller,
    onReset: _reset,
    code: _buildCode(),
    backdrop: EcBackdrop.bokeh(
      count: _count,
      colors: _colors,
      shape: _shape,
      minRadius: _minRadius,
      maxRadius: _maxRadius,
      speed: _speed,
      seed: _seed,
      controller: _controller,
    ),
    settings: EcBokehSettings(
      count: _count,
      onCountChanged: (v) => setState(() => _count = v),
      colors: _colors,
      onColorsChanged: (v) => setState(() => _colors = v),
      shape: _shape,
      onShapeChanged: (v) => setState(() => _shape = v),
      minRadius: _minRadius,
      onMinRadiusChanged: (v) => setState(() {
        _minRadius = v;
        if (_maxRadius < v) _maxRadius = v;
      }),
      maxRadius: _maxRadius,
      onMaxRadiusChanged: (v) => setState(() {
        _maxRadius = v;
        if (_minRadius > v) _minRadius = v;
      }),
      speed: _speed,
      onSpeedChanged: (v) => setState(() {
        _speed = v;
      }),
      seed: _seed,
      onSeedChanged: (v) => setState(() => _seed = v),
    ),
  );
}
