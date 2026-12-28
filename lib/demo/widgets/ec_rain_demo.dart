// ec_rain_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_demo_controls.dart';

const Color _kDefColor = Color(0x9993C5FD);
const Color _kDefSplashColor = Color(0x66BAE6FD);

/// Compact property editor for [EcRainBackdrop].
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
        spacing: 10,
        runSpacing: 6,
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
      const SizedBox(height: 6),
      EcDemoColorPicker(
        label: 'color',
        color: color,
        onChanged: onColorChanged,
      ),
      const SizedBox(height: 6),
      EcDemoColorPicker(
        label: 'splashColor',
        color: splashColor,
        onChanged: onSplashColorChanged,
      ),
    ],
  );
}

/// Interactive showcase widget for [EcRainBackdrop].
class const EcRainDemo({
  super.key,

  /// Whether the floating settings panel starts expanded. Defaults to `false`.
  final bool initialExpanded = false,

  /// Initial preview surface behind the backdrop. Defaults to [EcDemoSurface.dark].
  final EcDemoSurface initialSurface = .dark,
}) extends StatefulWidget {
  @override
  State<EcRainDemo> createState() => _EcRainDemoState();
}

class _EcRainDemoState extends State<EcRainDemo> {
  final EcBackdropController _controller = EcBackdropController();
  int _dropCount = 95;
  Color _color = _kDefColor;
  Color _splashColor = _kDefSplashColor;
  double _speed = 1.0;
  double _angle = 0.18;
  double _strokeWidth = 1.2;
  bool _showSplashes = true;
  int _seed = 109;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _reset() => setState(() {
    _dropCount = 95;
    _color = _kDefColor;
    _splashColor = _kDefSplashColor;
    _speed = 1.0;
    _angle = 0.18;
    _strokeWidth = 1.2;
    _showSplashes = true;
    _seed = 109;
  });

  String _buildCode() {
    final args = <String, String>{};
    if (_dropCount != 95) args['dropCount'] = '$_dropCount';
    if (_color.toARGB32() != _kDefColor.toARGB32()) {
      args['color'] = ecFmtColor(_color);
    }
    if (_splashColor.toARGB32() != _kDefSplashColor.toARGB32()) {
      args['splashColor'] = ecFmtColor(_splashColor);
    }
    if (ecDoubleChanged(_speed, 1.0)) args['speed'] = ecFmtDouble(_speed, 2);
    if (ecDoubleChanged(_angle, 0.18)) args['angle'] = ecFmtDouble(_angle, 2);
    if (ecDoubleChanged(_strokeWidth, 1.2)) {
      args['strokeWidth'] = ecFmtDouble(_strokeWidth, 2);
    }
    if (_showSplashes != true) args['showSplashes'] = '$_showSplashes';
    if (_seed != 109) args['seed'] = '$_seed';
    return ecFormatBackdropCode('rain', args);
  }

  @override
  Widget build(BuildContext context) => EcBackdropDemoFrame(
    initialExpanded: widget.initialExpanded,
    initialSurface: widget.initialSurface,
    controller: _controller,
    onReset: _reset,
    code: _buildCode(),
    backdrop: EcBackdrop.rain(
      dropCount: _dropCount,
      color: _color,
      splashColor: _splashColor,
      speed: _speed,
      angle: _angle,
      strokeWidth: _strokeWidth,
      showSplashes: _showSplashes,
      seed: _seed,
      controller: _controller,
    ),
    settings: EcRainSettings(
      dropCount: _dropCount,
      onDropCountChanged: (v) => setState(() => _dropCount = v),
      color: _color,
      onColorChanged: (v) => setState(() => _color = v),
      splashColor: _splashColor,
      onSplashColorChanged: (v) => setState(() => _splashColor = v),
      speed: _speed,
      onSpeedChanged: (v) => setState(() {
        _speed = v;
      }),
      angle: _angle,
      onAngleChanged: (v) => setState(() {
        _angle = v;
      }),
      strokeWidth: _strokeWidth,
      onStrokeWidthChanged: (v) => setState(() {
        _strokeWidth = v;
      }),
      showSplashes: _showSplashes,
      onShowSplashesChanged: (v) => setState(() => _showSplashes = v),
      seed: _seed,
      onSeedChanged: (v) => setState(() => _seed = v),
    ),
  );
}
