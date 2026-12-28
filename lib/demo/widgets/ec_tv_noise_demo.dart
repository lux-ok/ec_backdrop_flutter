// ec_tv_noise_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_demo_controls.dart';

const Color _kDefBrightColor = Color(0x40FFFFFF);
const Color _kDefDimColor = Color(0x38000000);
const Color _kDefScanlineColor = Color(0x18000000);

/// Compact property editor for [EcTvNoiseBackdrop].
class const EcTvNoiseSettings({
  super.key,

  /// Current value of `fps`.
  required final double fps,

  /// Callback invoked when `fps` changes.
  required final ValueChanged<double> onFpsChanged,

  /// Current value of `density`.
  required final double density,

  /// Callback invoked when `density` changes.
  required final ValueChanged<double> onDensityChanged,

  /// Current value of `pointSize`.
  required final double pointSize,

  /// Callback invoked when `pointSize` changes.
  required final ValueChanged<double> onPointSizeChanged,

  /// Current value of `brightColor`.
  required final Color brightColor,

  /// Callback invoked when `brightColor` changes.
  required final ValueChanged<Color> onBrightColorChanged,

  /// Current value of `dimColor`.
  required final Color dimColor,

  /// Callback invoked when `dimColor` changes.
  required final ValueChanged<Color> onDimColorChanged,

  /// Current value of `scanlineColor`.
  required final Color scanlineColor,

  /// Callback invoked when `scanlineColor` changes.
  required final ValueChanged<Color> onScanlineColorChanged,

  /// Current value of `scanlineSpacing`.
  required final double scanlineSpacing,

  /// Callback invoked when `scanlineSpacing` changes.
  required final ValueChanged<double> onScanlineSpacingChanged,

  /// Current value of `showScanlines`.
  required final bool showScanlines,

  /// Callback invoked when `showScanlines` changes.
  required final ValueChanged<bool> onShowScanlinesChanged,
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
            label: 'fps',
            value: fps,
            min: 0.0,
            max: 60.0,
            decimals: 1,
            onChanged: onFpsChanged,
          ),
          EcDemoSlider(
            label: 'density',
            value: density,
            min: 0.2,
            max: 2.5,
            decimals: 2,
            onChanged: onDensityChanged,
          ),
          EcDemoSlider(
            label: 'pointSize',
            value: pointSize,
            min: 0.8,
            max: 4.0,
            decimals: 2,
            onChanged: onPointSizeChanged,
          ),
          EcDemoSlider(
            label: 'scanlineSpacing',
            value: scanlineSpacing,
            min: 1.5,
            max: 10.0,
            decimals: 1,
            onChanged: onScanlineSpacingChanged,
          ),
          EcDemoSwitch(
            label: 'showScanlines',
            value: showScanlines,
            onChanged: onShowScanlinesChanged,
          ),
        ],
      ),
      const SizedBox(height: 6),
      EcDemoColorPicker(
        label: 'brightColor',
        color: brightColor,
        onChanged: onBrightColorChanged,
      ),
      const SizedBox(height: 6),
      EcDemoColorPicker(
        label: 'dimColor',
        color: dimColor,
        onChanged: onDimColorChanged,
      ),
      const SizedBox(height: 6),
      EcDemoColorPicker(
        label: 'scanlineColor',
        color: scanlineColor,
        onChanged: onScanlineColorChanged,
      ),
    ],
  );
}

/// Interactive showcase widget for [EcTvNoiseBackdrop].
class const EcTvNoiseDemo({
  super.key,

  /// Whether the floating settings panel starts expanded. Defaults to `false`.
  final bool initialExpanded = false,

  /// Initial preview surface behind the backdrop. Defaults to [EcDemoSurface.dark].
  final EcDemoSurface initialSurface = .dark,
}) extends StatefulWidget {
  @override
  State<EcTvNoiseDemo> createState() => _EcTvNoiseDemoState();
}

class _EcTvNoiseDemoState extends State<EcTvNoiseDemo> {
  final EcBackdropController _controller = EcBackdropController();
  double _fps = 20.0;
  double _density = 1.0;
  double _pointSize = 1.6;
  Color _brightColor = _kDefBrightColor;
  Color _dimColor = _kDefDimColor;
  Color _scanlineColor = _kDefScanlineColor;
  double _scanlineSpacing = 3.0;
  bool _showScanlines = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _reset() => setState(() {
    _fps = 20.0;
    _density = 1.0;
    _pointSize = 1.6;
    _brightColor = _kDefBrightColor;
    _dimColor = _kDefDimColor;
    _scanlineColor = _kDefScanlineColor;
    _scanlineSpacing = 3.0;
    _showScanlines = true;
  });

  String _buildCode() {
    final args = <String, String>{};
    if (ecDoubleChanged(_fps, 20.0)) args['fps'] = ecFmtDouble(_fps, 2);
    if (ecDoubleChanged(_density, 1.0)) {
      args['density'] = ecFmtDouble(_density, 2);
    }
    if (ecDoubleChanged(_pointSize, 1.6)) {
      args['pointSize'] = ecFmtDouble(_pointSize, 2);
    }
    if (_brightColor.toARGB32() != _kDefBrightColor.toARGB32()) {
      args['brightColor'] = ecFmtColor(_brightColor);
    }
    if (_dimColor.toARGB32() != _kDefDimColor.toARGB32()) {
      args['dimColor'] = ecFmtColor(_dimColor);
    }
    if (_scanlineColor.toARGB32() != _kDefScanlineColor.toARGB32()) {
      args['scanlineColor'] = ecFmtColor(_scanlineColor);
    }
    if (ecDoubleChanged(_scanlineSpacing, 3.0)) {
      args['scanlineSpacing'] = ecFmtDouble(_scanlineSpacing, 2);
    }
    if (_showScanlines != true) args['showScanlines'] = '$_showScanlines';
    return ecFormatBackdropCode('tvNoise', args);
  }

  @override
  Widget build(BuildContext context) => EcBackdropDemoFrame(
    initialExpanded: widget.initialExpanded,
    initialSurface: widget.initialSurface,
    controller: _controller,
    onReset: _reset,
    code: _buildCode(),
    backdrop: EcBackdrop.tvNoise(
      fps: _fps,
      density: _density,
      pointSize: _pointSize,
      brightColor: _brightColor,
      dimColor: _dimColor,
      scanlineColor: _scanlineColor,
      scanlineSpacing: _scanlineSpacing,
      showScanlines: _showScanlines,
      controller: _controller,
    ),
    settings: EcTvNoiseSettings(
      fps: _fps,
      onFpsChanged: (v) => setState(() {
        _fps = v;
      }),
      density: _density,
      onDensityChanged: (v) => setState(() {
        _density = v;
      }),
      pointSize: _pointSize,
      onPointSizeChanged: (v) => setState(() {
        _pointSize = v;
      }),
      brightColor: _brightColor,
      onBrightColorChanged: (v) => setState(() => _brightColor = v),
      dimColor: _dimColor,
      onDimColorChanged: (v) => setState(() => _dimColor = v),
      scanlineColor: _scanlineColor,
      onScanlineColorChanged: (v) => setState(() => _scanlineColor = v),
      scanlineSpacing: _scanlineSpacing,
      onScanlineSpacingChanged: (v) => setState(() {
        _scanlineSpacing = v;
      }),
      showScanlines: _showScanlines,
      onShowScanlinesChanged: (v) => setState(() => _showScanlines = v),
    ),
  );
}
