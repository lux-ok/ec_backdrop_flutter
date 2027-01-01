// ec_matrix_rain_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const Color _kDefColor = Color(0xFF34D399);

/// Responsive property editor for [EcMatrixRainBackdrop].
class const EcMatrixRainSettings({
  super.key,

  /// Current value of `color`.
  required final Color color,

  /// Callback invoked when `color` changes.
  required final ValueChanged<Color> onColorChanged,

  /// Current value of `opacity`.
  required final double opacity,

  /// Callback invoked when `opacity` changes.
  required final ValueChanged<double> onOpacityChanged,

  /// Current value of `columnCount`.
  required final int columnCount,

  /// Callback invoked when `columnCount` changes.
  required final ValueChanged<int> onColumnCountChanged,

  /// Current value of `speed`.
  required final double speed,

  /// Callback invoked when `speed` changes.
  required final ValueChanged<double> onSpeedChanged,

  /// Current value of `strokeWidth`.
  required final double strokeWidth,

  /// Callback invoked when `strokeWidth` changes.
  required final ValueChanged<double> onStrokeWidthChanged,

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
        spacing: 12,
        runSpacing: 10,
        crossAxisAlignment: .center,
        children: [
          EcDemoSlider(
            label: 'opacity',
            value: opacity,
            min: 0.0,
            max: 1.0,
            decimals: 2,
            onChanged: onOpacityChanged,
          ),
          EcDemoSlider(
            label: 'columnCount',
            value: columnCount.toDouble(),
            min: 4,
            max: 80,
            divisions: 76,
            isInt: true,
            onChanged: (v) => onColumnCountChanged(v.round()),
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
            label: 'strokeWidth',
            value: strokeWidth,
            min: 1.0,
            max: 6.0,
            decimals: 2,
            onChanged: onStrokeWidthChanged,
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
      const SizedBox(height: 10),
      EcDemoColorPicker(
        label: 'color',
        color: color,
        onChanged: onColorChanged,
      ),
    ],
  );
}

/// Reactive demo model for [EcMatrixRainBackdrop].
class EcMatrixRainDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcMatrixRainDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  Color _color = _kDefColor;
  double _opacity = 0.65;
  int _columnCount = 28;
  double _speed = 1.0;
  double _strokeWidth = 2.0;
  int _seed = 7;

  @override
  String get name => 'Matrix Rain';

  @override
  String get factoryName => 'matrixRain';

  @override
  void reset() {
    _color = _kDefColor;
    _opacity = 0.65;
    _columnCount = 28;
    _speed = 1.0;
    _strokeWidth = 2.0;
    _seed = 7;
    resetFadeDurations();
    notifyListeners();
  }

  @override
  String buildCode() {
    final args = <String, String>{};
    if (_color.toARGB32() != _kDefColor.toARGB32()) {
      args['color'] = ecFmtColor(_color);
    }
    if (ecDoubleChanged(_opacity, 0.65)) {
      args['opacity'] = ecFmtDouble(_opacity, 2);
    }
    if (_columnCount != 28) {
      args['columnCount'] = '$_columnCount';
    }
    if (ecDoubleChanged(_speed, 1.0)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (ecDoubleChanged(_strokeWidth, 2.0)) {
      args['strokeWidth'] = ecFmtDouble(_strokeWidth, 2);
    }
    if (_seed != 7) {
      args['seed'] = '$_seed';
    }
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('matrixRain', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.matrixRain(
    color: _color,
    opacity: _opacity,
    columnCount: _columnCount,
    speed: _speed,
    strokeWidth: _strokeWidth,
    seed: _seed,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
  );

  @override
  Widget buildSettings(BuildContext context) => EcMatrixRainSettings(
    color: _color,
    onColorChanged: (v) {
      _color = v;
      notifyListeners();
    },
    opacity: _opacity,
    onOpacityChanged: (v) {
      _opacity = v;
      notifyListeners();
    },
    columnCount: _columnCount,
    onColumnCountChanged: (v) {
      _columnCount = v;
      notifyListeners();
    },
    speed: _speed,
    onSpeedChanged: (v) {
      _speed = v;
      notifyListeners();
    },
    strokeWidth: _strokeWidth,
    onStrokeWidthChanged: (v) {
      _strokeWidth = v;
      notifyListeners();
    },
    seed: _seed,
    onSeedChanged: (v) {
      _seed = v;
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcMatrixRainBackdrop].
class const EcMatrixRainDemo({
  super.key,

  /// Whether the floating settings panel starts expanded. Defaults to `false`.
  final bool initialExpanded = false,

  /// Initial Day/Night brightness behind the backdrop. Defaults to
  /// [Brightness.dark].
  final Brightness initialBrightness = .dark,

  /// Whether the transparent contrast grid pattern is shown initially.
  /// Defaults to .
  final bool initialShowPattern = false,
}) extends StatefulWidget {
  @override
  State<EcMatrixRainDemo> createState() => _EcMatrixRainDemoState();
}

class _EcMatrixRainDemoState extends State<EcMatrixRainDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcMatrixRainDemoModel(),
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
