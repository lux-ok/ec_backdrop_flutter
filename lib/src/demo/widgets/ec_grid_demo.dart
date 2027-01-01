// ec_grid_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const Color _kDefColor = Color(0x30FFFFFF);

/// Responsive property editor for [EcGridBackdrop].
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
        spacing: 12,
        runSpacing: 10,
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
      const SizedBox(height: 10),
      EcDemoColorPicker(
        label: 'color',
        color: color,
        onChanged: onColorChanged,
      ),
    ],
  );
}

/// Reactive demo model for [EcGridBackdrop].
class EcGridDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcGridDemoModel();

  EcGridPattern _pattern = .dots;
  double _spacing = 24.0;
  Color _color = _kDefColor;
  double _strokeWidth = 1.0;
  double _dotRadius = 1.5;
  double _crossSize = 5.0;

  @override
  String get name => 'Grid';

  @override
  String get factoryName => 'grid';

  @override
  void reset() {
    _pattern = .dots;
    _spacing = 24.0;
    _color = _kDefColor;
    _strokeWidth = 1.0;
    _dotRadius = 1.5;
    _crossSize = 5.0;
    resetOpacity();
    notifyListeners();
  }

  @override
  String buildCode() {
    final args = <String, String>{};
    if (_pattern != .dots) {
      args['pattern'] = '.${_pattern.name}';
    }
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
    appendOpacityCodeArg(args);
    return ecFormatBackdropCode('grid', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.grid(
    pattern: _pattern,
    spacing: _spacing,
    color: _color,
    strokeWidth: _strokeWidth,
    dotRadius: _dotRadius,
    crossSize: _crossSize,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcGridSettings(
    pattern: _pattern,
    onPatternChanged: (v) {
      _pattern = v;
      notifyListeners();
    },
    spacing: _spacing,
    onSpacingChanged: (v) {
      _spacing = v;
      notifyListeners();
    },
    color: _color,
    onColorChanged: (v) {
      _color = v;
      notifyListeners();
    },
    strokeWidth: _strokeWidth,
    onStrokeWidthChanged: (v) {
      _strokeWidth = v;
      notifyListeners();
    },
    dotRadius: _dotRadius,
    onDotRadiusChanged: (v) {
      _dotRadius = v;
      notifyListeners();
    },
    crossSize: _crossSize,
    onCrossSizeChanged: (v) {
      _crossSize = v;
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcGridBackdrop].
class const EcGridDemo({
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
  State<EcGridDemo> createState() => _EcGridDemoState();
}

class _EcGridDemoState extends State<EcGridDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcGridDemoModel(),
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
