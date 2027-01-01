// ec_low_poly_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const List<Color> _kDefColors = [
  Color(0xFF0F172A),
  Color(0xFF1E3A8A),
  Color(0xFF0284C7),
];

/// Responsive property editor for [EcLowPolyBackdrop].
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
        spacing: 12,
        runSpacing: 10,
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
      const SizedBox(height: 10),
      EcDemoPalettePicker(
        label: 'colors',
        colors: colors,
        onChanged: onColorsChanged,
      ),
    ],
  );
}

/// Reactive demo model for [EcLowPolyBackdrop].
class EcLowPolyDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcLowPolyDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  List<Color> _colors = _kDefColors;
  double _cellSize = 72.0;
  double _jitter = 0.4;
  double _speed = 0.6;
  double _lightIntensity = 0.18;
  int _seed = 53;

  @override
  String get name => 'Low Poly';

  @override
  String get factoryName => 'lowPoly';

  @override
  void reset() {
    _colors = _kDefColors;
    _cellSize = 72.0;
    _jitter = 0.4;
    _speed = 0.6;
    _lightIntensity = 0.18;
    _seed = 53;
    resetOpacity();
    resetFadeDurations();
    notifyListeners();
  }

  @override
  String buildCode() {
    final args = <String, String>{};
    if (!ecColorListEquals(_colors, _kDefColors)) {
      args['colors'] = ecFmtColors(_colors);
    }
    if (ecDoubleChanged(_cellSize, 72.0)) {
      args['cellSize'] = ecFmtDouble(_cellSize, 2);
    }
    if (ecDoubleChanged(_jitter, 0.4)) {
      args['jitter'] = ecFmtDouble(_jitter, 2);
    }
    if (ecDoubleChanged(_speed, 0.6)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (ecDoubleChanged(_lightIntensity, 0.18)) {
      args['lightIntensity'] = ecFmtDouble(_lightIntensity, 2);
    }
    if (_seed != 53) {
      args['seed'] = '$_seed';
    }
    appendOpacityCodeArg(args);
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('lowPoly', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.lowPoly(
    colors: _colors,
    cellSize: _cellSize,
    jitter: _jitter,
    speed: _speed,
    lightIntensity: _lightIntensity,
    seed: _seed,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcLowPolySettings(
    colors: _colors,
    onColorsChanged: (v) {
      _colors = v;
      notifyListeners();
    },
    cellSize: _cellSize,
    onCellSizeChanged: (v) {
      _cellSize = v;
      notifyListeners();
    },
    jitter: _jitter,
    onJitterChanged: (v) {
      _jitter = v;
      notifyListeners();
    },
    speed: _speed,
    onSpeedChanged: (v) {
      _speed = v;
      notifyListeners();
    },
    lightIntensity: _lightIntensity,
    onLightIntensityChanged: (v) {
      _lightIntensity = v;
      notifyListeners();
    },
    seed: _seed,
    onSeedChanged: (v) {
      _seed = v;
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcLowPolyBackdrop].
class const EcLowPolyDemo({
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
  State<EcLowPolyDemo> createState() => _EcLowPolyDemoState();
}

class _EcLowPolyDemoState extends State<EcLowPolyDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcLowPolyDemoModel(),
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
