// ec_flow_field_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_demo_controls.dart';

const List<Color> _kDefColors = [
  Color(0x7A38BDF8),
  Color(0x70818CF8),
  Color(0x66C084FC),
];

/// Compact property editor for [EcFlowFieldBackdrop].
class const EcFlowFieldSettings({
  super.key,

  /// Current value of `particleCount`.
  required final int particleCount,

  /// Callback invoked when `particleCount` changes.
  required final ValueChanged<int> onParticleCountChanged,

  /// Current value of `trailLength`.
  required final int trailLength,

  /// Callback invoked when `trailLength` changes.
  required final ValueChanged<int> onTrailLengthChanged,

  /// Current value of `colors`.
  required final List<Color> colors,

  /// Callback invoked when `colors` changes.
  required final ValueChanged<List<Color>> onColorsChanged,

  /// Current value of `strokeWidth`.
  required final double strokeWidth,

  /// Callback invoked when `strokeWidth` changes.
  required final ValueChanged<double> onStrokeWidthChanged,

  /// Current value of `speed`.
  required final double speed,

  /// Callback invoked when `speed` changes.
  required final ValueChanged<double> onSpeedChanged,

  /// Current value of `noiseScale`.
  required final double noiseScale,

  /// Callback invoked when `noiseScale` changes.
  required final ValueChanged<double> onNoiseScaleChanged,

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
            label: 'particleCount',
            value: particleCount.toDouble(),
            min: 10,
            max: 200,
            divisions: 190,
            isInt: true,
            onChanged: (v) => onParticleCountChanged(v.round()),
          ),
          EcDemoSlider(
            label: 'trailLength',
            value: trailLength.toDouble(),
            min: 2,
            max: 32,
            divisions: 30,
            isInt: true,
            onChanged: (v) => onTrailLengthChanged(v.round()),
          ),
          EcDemoSlider(
            label: 'strokeWidth',
            value: strokeWidth,
            min: 0.5,
            max: 5.0,
            decimals: 2,
            onChanged: onStrokeWidthChanged,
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
            label: 'noiseScale',
            value: noiseScale,
            min: 0.001,
            max: 0.015,
            decimals: 4,
            onChanged: onNoiseScaleChanged,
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

/// Interactive showcase widget for [EcFlowFieldBackdrop].
class const EcFlowFieldDemo({
  super.key,

  /// Whether the floating settings panel starts expanded. Defaults to `false`.
  final bool initialExpanded = false,

  /// Initial preview surface behind the backdrop. Defaults to [EcDemoSurface.dark].
  final EcDemoSurface initialSurface = .dark,
}) extends StatefulWidget {
  @override
  State<EcFlowFieldDemo> createState() => _EcFlowFieldDemoState();
}

class _EcFlowFieldDemoState extends State<EcFlowFieldDemo> {
  final EcBackdropController _controller = EcBackdropController();
  int _particleCount = 90;
  int _trailLength = 12;
  List<Color> _colors = _kDefColors;
  double _strokeWidth = 1.6;
  double _speed = 1.0;
  double _noiseScale = 0.0035;
  int _seed = 19;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _reset() => setState(() {
    _particleCount = 90;
    _trailLength = 12;
    _colors = _kDefColors;
    _strokeWidth = 1.6;
    _speed = 1.0;
    _noiseScale = 0.0035;
    _seed = 19;
  });

  String _buildCode() {
    final args = <String, String>{};
    if (_particleCount != 90) args['particleCount'] = '$_particleCount';
    if (_trailLength != 12) args['trailLength'] = '$_trailLength';
    if (!ecColorListEquals(_colors, _kDefColors)) {
      args['colors'] = ecFmtColors(_colors);
    }
    if (ecDoubleChanged(_strokeWidth, 1.6)) {
      args['strokeWidth'] = ecFmtDouble(_strokeWidth, 2);
    }
    if (ecDoubleChanged(_speed, 1.0)) args['speed'] = ecFmtDouble(_speed, 2);
    if (ecDoubleChanged(_noiseScale, 0.0035)) {
      args['noiseScale'] = ecFmtDouble(_noiseScale, 4);
    }
    if (_seed != 19) args['seed'] = '$_seed';
    return ecFormatBackdropCode('flowField', args);
  }

  @override
  Widget build(BuildContext context) => EcBackdropDemoFrame(
    initialExpanded: widget.initialExpanded,
    initialSurface: widget.initialSurface,
    controller: _controller,
    onReset: _reset,
    code: _buildCode(),
    backdrop: EcBackdrop.flowField(
      particleCount: _particleCount,
      trailLength: _trailLength,
      colors: _colors,
      strokeWidth: _strokeWidth,
      speed: _speed,
      noiseScale: _noiseScale,
      seed: _seed,
      controller: _controller,
    ),
    settings: EcFlowFieldSettings(
      particleCount: _particleCount,
      onParticleCountChanged: (v) => setState(() => _particleCount = v),
      trailLength: _trailLength,
      onTrailLengthChanged: (v) => setState(() => _trailLength = v),
      colors: _colors,
      onColorsChanged: (v) => setState(() => _colors = v),
      strokeWidth: _strokeWidth,
      onStrokeWidthChanged: (v) => setState(() {
        _strokeWidth = v;
      }),
      speed: _speed,
      onSpeedChanged: (v) => setState(() {
        _speed = v;
      }),
      noiseScale: _noiseScale,
      onNoiseScaleChanged: (v) => setState(() {
        _noiseScale = v;
      }),
      seed: _seed,
      onSeedChanged: (v) => setState(() => _seed = v),
    ),
  );
}
