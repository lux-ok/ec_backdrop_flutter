// ec_topographic_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_demo_controls.dart';

const Color _kDefColor = Color(0x6694A3B8);
const Color _kDefIndexColor = Color(0x9938BDF8);

/// Compact property editor for [EcTopographicBackdrop].
class const EcTopographicSettings({
  super.key,

  /// Current value of `color`.
  required final Color color,

  /// Callback invoked when `color` changes.
  required final ValueChanged<Color> onColorChanged,

  /// Current value of `indexColor`.
  required final Color indexColor,

  /// Callback invoked when `indexColor` changes.
  required final ValueChanged<Color> onIndexColorChanged,

  /// Current value of `levelCount`.
  required final int levelCount,

  /// Callback invoked when `levelCount` changes.
  required final ValueChanged<int> onLevelCountChanged,

  /// Current value of `resolution`.
  required final double resolution,

  /// Callback invoked when `resolution` changes.
  required final ValueChanged<double> onResolutionChanged,

  /// Current value of `noiseScale`.
  required final double noiseScale,

  /// Callback invoked when `noiseScale` changes.
  required final ValueChanged<double> onNoiseScaleChanged,

  /// Current value of `strokeWidth`.
  required final double strokeWidth,

  /// Callback invoked when `strokeWidth` changes.
  required final ValueChanged<double> onStrokeWidthChanged,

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
            label: 'levelCount',
            value: levelCount.toDouble(),
            min: 2,
            max: 16,
            divisions: 14,
            isInt: true,
            onChanged: (v) => onLevelCountChanged(v.round()),
          ),
          EcDemoSlider(
            label: 'resolution',
            value: resolution,
            min: 10.0,
            max: 40.0,
            decimals: 1,
            debounce: kEcDemoMeshDebounce,
            onChanged: onResolutionChanged,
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
            label: 'strokeWidth',
            value: strokeWidth,
            min: 0.5,
            max: 3.5,
            decimals: 2,
            onChanged: onStrokeWidthChanged,
          ),
          EcDemoSlider(
            label: 'speed',
            value: speed,
            min: 0.0,
            max: 2.0,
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
      EcDemoColorPicker(
        label: 'color',
        color: color,
        onChanged: onColorChanged,
      ),
      const SizedBox(height: 6),
      EcDemoColorPicker(
        label: 'indexColor',
        color: indexColor,
        onChanged: onIndexColorChanged,
      ),
    ],
  );
}

/// Interactive showcase widget for [EcTopographicBackdrop].
class const EcTopographicDemo({
  super.key,

  /// Whether the floating settings panel starts expanded. Defaults to `false`.
  final bool initialExpanded = false,

  /// Initial preview surface behind the backdrop. Defaults to [EcDemoSurface.dark].
  final EcDemoSurface initialSurface = .dark,
}) extends StatefulWidget {
  @override
  State<EcTopographicDemo> createState() => _EcTopographicDemoState();
}

class _EcTopographicDemoState extends State<EcTopographicDemo> {
  final EcBackdropController _controller = EcBackdropController();
  Color _color = _kDefColor;
  Color _indexColor = _kDefIndexColor;
  int _levelCount = 7;
  double _resolution = 18.0;
  double _noiseScale = 0.0045;
  double _strokeWidth = 1.0;
  double _speed = 0.35;
  int _seed = 97;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _reset() => setState(() {
    _color = _kDefColor;
    _indexColor = _kDefIndexColor;
    _levelCount = 7;
    _resolution = 18.0;
    _noiseScale = 0.0045;
    _strokeWidth = 1.0;
    _speed = 0.35;
    _seed = 97;
  });

  String _buildCode() {
    final args = <String, String>{};
    if (_color.toARGB32() != _kDefColor.toARGB32()) {
      args['color'] = ecFmtColor(_color);
    }
    if (_indexColor.toARGB32() != _kDefIndexColor.toARGB32()) {
      args['indexColor'] = ecFmtColor(_indexColor);
    }
    if (_levelCount != 7) args['levelCount'] = '$_levelCount';
    if (ecDoubleChanged(_resolution, 18.0)) {
      args['resolution'] = ecFmtDouble(_resolution, 2);
    }
    if (ecDoubleChanged(_noiseScale, 0.0045)) {
      args['noiseScale'] = ecFmtDouble(_noiseScale, 4);
    }
    if (ecDoubleChanged(_strokeWidth, 1.0)) {
      args['strokeWidth'] = ecFmtDouble(_strokeWidth, 2);
    }
    if (ecDoubleChanged(_speed, 0.35)) args['speed'] = ecFmtDouble(_speed, 2);
    if (_seed != 97) args['seed'] = '$_seed';
    return ecFormatBackdropCode('topographic', args);
  }

  @override
  Widget build(BuildContext context) => EcBackdropDemoFrame(
    initialExpanded: widget.initialExpanded,
    initialSurface: widget.initialSurface,
    controller: _controller,
    onReset: _reset,
    code: _buildCode(),
    backdrop: EcBackdrop.topographic(
      color: _color,
      indexColor: _indexColor,
      levelCount: _levelCount,
      resolution: _resolution,
      noiseScale: _noiseScale,
      strokeWidth: _strokeWidth,
      speed: _speed,
      seed: _seed,
      controller: _controller,
    ),
    settings: EcTopographicSettings(
      color: _color,
      onColorChanged: (v) => setState(() => _color = v),
      indexColor: _indexColor,
      onIndexColorChanged: (v) => setState(() => _indexColor = v),
      levelCount: _levelCount,
      onLevelCountChanged: (v) => setState(() => _levelCount = v),
      resolution: _resolution,
      onResolutionChanged: (v) => setState(() {
        _resolution = v;
      }),
      noiseScale: _noiseScale,
      onNoiseScaleChanged: (v) => setState(() {
        _noiseScale = v;
      }),
      strokeWidth: _strokeWidth,
      onStrokeWidthChanged: (v) => setState(() {
        _strokeWidth = v;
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
