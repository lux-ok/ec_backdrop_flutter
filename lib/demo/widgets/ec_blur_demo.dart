// ec_blur_demo.dart

import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_demo_controls.dart';

const Color _kDefTint = Color(0x330F172A);

/// Compact property editor for [EcBlurBackdrop].
class const EcBlurSettings({
  super.key,

  /// Current horizontal blur sigma.
  required final double sigmaX,

  /// Callback invoked when [sigmaX] changes.
  required final ValueChanged<double> onSigmaXChanged,

  /// Whether a custom vertical blur sigma overrides [sigmaX].
  required final bool useCustomSigmaY,

  /// Callback invoked when [useCustomSigmaY] toggles.
  required final ValueChanged<bool> onUseCustomSigmaYChanged,

  /// Current vertical blur sigma used when [useCustomSigmaY] is `true`.
  required final double sigmaY,

  /// Callback invoked when [sigmaY] changes.
  required final ValueChanged<double> onSigmaYChanged,

  /// Current edge sampling mode.
  required final ui.TileMode tileMode,

  /// Callback invoked when [tileMode] changes.
  required final ValueChanged<ui.TileMode> onTileModeChanged,

  /// Whether a translucent tint overlay color is applied.
  required final bool useTint,

  /// Callback invoked when [useTint] toggles.
  required final ValueChanged<bool> onUseTintChanged,

  /// Current tint color applied when [useTint] is `true`.
  required final Color color,

  /// Callback invoked when [color] changes.
  required final ValueChanged<Color> onColorChanged,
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
            label: 'sigmaX',
            value: sigmaX,
            min: 0.0,
            max: 32.0,
            decimals: 1,
            onChanged: onSigmaXChanged,
          ),
          EcDemoSwitch(
            label: 'custom sigmaY',
            value: useCustomSigmaY,
            onChanged: onUseCustomSigmaYChanged,
          ),
          if (useCustomSigmaY)
            EcDemoSlider(
              label: 'sigmaY',
              value: sigmaY,
              min: 0.0,
              max: 32.0,
              decimals: 1,
              onChanged: onSigmaYChanged,
            ),
          EcDemoChoice<ui.TileMode>(
            label: 'tileMode',
            value: tileMode,
            options: const [
              ('clamp', .clamp),
              ('repeated', .repeated),
              ('mirror', .mirror),
              ('decal', .decal),
            ],
            onChanged: onTileModeChanged,
          ),
          EcDemoSwitch(
            label: 'tint',
            value: useTint,
            onChanged: onUseTintChanged,
          ),
        ],
      ),
      if (useTint) ...[
        const SizedBox(height: 6),
        EcDemoColorPicker(
          label: 'color',
          color: color,
          onChanged: onColorChanged,
        ),
      ],
    ],
  );
}

/// Interactive showcase widget for [EcBlurBackdrop].
class const EcBlurDemo({
  super.key,

  /// Whether the floating settings panel starts expanded. Defaults to `false`.
  final bool initialExpanded = false,

  /// Initial preview surface behind the backdrop. Defaults to
  /// [EcDemoSurface.pattern] so frosted blur is immediately visible.
  final EcDemoSurface initialSurface = .pattern,
}) extends StatefulWidget {
  @override
  State<EcBlurDemo> createState() => _EcBlurDemoState();
}

class _EcBlurDemoState extends State<EcBlurDemo> {
  double _sigmaX = 10.0;
  bool _useCustomSigmaY = false;
  double _sigmaY = 10.0;
  ui.TileMode _tileMode = .clamp;
  bool _useTint = false;
  Color _color = _kDefTint;

  void _reset() => setState(() {
    _sigmaX = 10.0;
    _useCustomSigmaY = false;
    _sigmaY = 10.0;
    _tileMode = .clamp;
    _useTint = false;
    _color = _kDefTint;
  });

  String _buildCode() {
    final args = <String, String>{};
    if (ecDoubleChanged(_sigmaX, 10.0)) {
      args['sigmaX'] = ecFmtDouble(_sigmaX, 2);
    }
    if (_useCustomSigmaY) args['sigmaY'] = ecFmtDouble(_sigmaY, 2);
    if (_tileMode != .clamp) args['tileMode'] = '.${_tileMode.name}';
    if (_useTint) args['color'] = ecFmtColor(_color);
    return ecFormatBackdropCode('blur', args);
  }

  @override
  Widget build(BuildContext context) => EcBackdropDemoFrame(
    initialExpanded: widget.initialExpanded,
    initialSurface: widget.initialSurface,
    onReset: _reset,
    code: _buildCode(),
    backdrop: EcBackdrop.blur(
      sigmaX: _sigmaX,
      sigmaY: _useCustomSigmaY ? _sigmaY : null,
      tileMode: _tileMode,
      color: _useTint ? _color : null,
    ),
    settings: EcBlurSettings(
      sigmaX: _sigmaX,
      onSigmaXChanged: (v) => setState(() => _sigmaX = v),
      useCustomSigmaY: _useCustomSigmaY,
      onUseCustomSigmaYChanged: (v) => setState(() => _useCustomSigmaY = v),
      sigmaY: _sigmaY,
      onSigmaYChanged: (v) => setState(() => _sigmaY = v),
      tileMode: _tileMode,
      onTileModeChanged: (v) => setState(() => _tileMode = v),
      useTint: _useTint,
      onUseTintChanged: (v) => setState(() => _useTint = v),
      color: _color,
      onColorChanged: (v) => setState(() => _color = v),
    ),
  );
}
