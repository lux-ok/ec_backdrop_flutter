// ec_grid_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_demo_controls.dart';

const Color _kDefColor = Color(0x30FFFFFF);

/// Compact property editor for [EcGridBackdrop].
class const EcGridSettings({
  super.key,

  /// Current value of `pattern`.
  required final EcGridPattern pattern,

  /// Callback invoked when `pattern` changes.
  required final ValueChanged<EcGridPattern> onPatternChanged,

  /// Current value of `spacing`.
  required final double spacing,

  /// Callback invoked when `spacing` changes.
  required final ValueChanged<double> onSpacingChanged,

  /// Current value of `color`.
  required final Color color,

  /// Callback invoked when `color` changes.
  required final ValueChanged<Color> onColorChanged,

  /// Current value of `strokeWidth`.
  required final double strokeWidth,

  /// Callback invoked when `strokeWidth` changes.
  required final ValueChanged<double> onStrokeWidthChanged,

  /// Current value of `dotRadius`.
  required final double dotRadius,

  /// Callback invoked when `dotRadius` changes.
  required final ValueChanged<double> onDotRadiusChanged,

  /// Current value of `crossSize`.
  required final double crossSize,

  /// Callback invoked when `crossSize` changes.
  required final ValueChanged<double> onCrossSizeChanged,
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
          EcDemoChoice<EcGridPattern>(
            label: 'pattern',
            value: pattern,
            options: const [
              ('dots', .dots),
              ('lines', .lines),
              ('crosses', .crosses),
            ],
            onChanged: onPatternChanged,
          ),
          EcDemoSlider(
            label: 'spacing',
            value: spacing,
            min: 8.0,
            max: 64.0,
            decimals: 1,
            onChanged: onSpacingChanged,
          ),
          EcDemoSlider(
            label: 'strokeWidth',
            value: strokeWidth,
            min: 0.5,
            max: 4.0,
            decimals: 2,
            onChanged: onStrokeWidthChanged,
          ),
          EcDemoSlider(
            label: 'dotRadius',
            value: dotRadius,
            min: 0.5,
            max: 6.0,
            decimals: 2,
            onChanged: onDotRadiusChanged,
          ),
          EcDemoSlider(
            label: 'crossSize',
            value: crossSize,
            min: 2.0,
            max: 16.0,
            decimals: 1,
            onChanged: onCrossSizeChanged,
          ),
        ],
      ),
      const SizedBox(height: 6),
      EcDemoColorPicker(
        label: 'color',
        color: color,
        onChanged: onColorChanged,
      ),
    ],
  );
}

/// Interactive showcase widget for [EcGridBackdrop].
class const EcGridDemo({
  super.key,

  /// Whether the floating settings panel starts expanded. Defaults to `false`.
  final bool initialExpanded = false,

  /// Initial preview surface behind the backdrop. Defaults to [EcDemoSurface.dark].
  final EcDemoSurface initialSurface = .dark,
}) extends StatefulWidget {
  @override
  State<EcGridDemo> createState() => _EcGridDemoState();
}

class _EcGridDemoState extends State<EcGridDemo> {
  EcGridPattern _pattern = .dots;
  double _spacing = 24.0;
  Color _color = _kDefColor;
  double _strokeWidth = 1.0;
  double _dotRadius = 1.5;
  double _crossSize = 5.0;

  void _reset() => setState(() {
    _pattern = .dots;
    _spacing = 24.0;
    _color = _kDefColor;
    _strokeWidth = 1.0;
    _dotRadius = 1.5;
    _crossSize = 5.0;
  });

  String _buildCode() {
    final args = <String, String>{};
    if (_pattern != .dots) args['pattern'] = '.${_pattern.name}';
    if (ecDoubleChanged(_spacing, 24.0)) {
      args['spacing'] = ecFmtDouble(_spacing, 2);
    }
    if (_color.toARGB32() != _kDefColor.toARGB32()) {
      args['color'] = ecFmtColor(_color);
    }
    if (ecDoubleChanged(_strokeWidth, 1.0)) {
      args['strokeWidth'] = ecFmtDouble(_strokeWidth, 2);
    }
    if (ecDoubleChanged(_dotRadius, 1.5)) {
      args['dotRadius'] = ecFmtDouble(_dotRadius, 2);
    }
    if (ecDoubleChanged(_crossSize, 5.0)) {
      args['crossSize'] = ecFmtDouble(_crossSize, 2);
    }
    return ecFormatBackdropCode('grid', args);
  }

  @override
  Widget build(BuildContext context) => EcBackdropDemoFrame(
    initialExpanded: widget.initialExpanded,
    initialSurface: widget.initialSurface,
    onReset: _reset,
    code: _buildCode(),
    backdrop: EcBackdrop.grid(
      pattern: _pattern,
      spacing: _spacing,
      color: _color,
      strokeWidth: _strokeWidth,
      dotRadius: _dotRadius,
      crossSize: _crossSize,
    ),
    settings: EcGridSettings(
      pattern: _pattern,
      onPatternChanged: (v) => setState(() => _pattern = v),
      spacing: _spacing,
      onSpacingChanged: (v) => setState(() {
        _spacing = v;
      }),
      color: _color,
      onColorChanged: (v) => setState(() => _color = v),
      strokeWidth: _strokeWidth,
      onStrokeWidthChanged: (v) => setState(() {
        _strokeWidth = v;
      }),
      dotRadius: _dotRadius,
      onDotRadiusChanged: (v) => setState(() {
        _dotRadius = v;
      }),
      crossSize: _crossSize,
      onCrossSizeChanged: (v) => setState(() {
        _crossSize = v;
      }),
    ),
  );
}
