// ec_topographic_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const Color _kDefColor = Color(0x6694A3B8);
const Color _kDefIndexColor = Color(0x9938BDF8);

/// Responsive property editor for [EcTopographicBackdrop].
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
        spacing: 12,
        runSpacing: 10,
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
      const SizedBox(height: 10),
      EcDemoColorPicker(
        label: 'color',
        color: color,
        onChanged: onColorChanged,
      ),
      const SizedBox(height: 10),
      EcDemoColorPicker(
        label: 'indexColor',
        color: indexColor,
        onChanged: onIndexColorChanged,
      ),
    ],
  );
}

/// Reactive demo model for [EcTopographicBackdrop].
class EcTopographicDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcTopographicDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  Color _color = _kDefColor;
  Color _indexColor = _kDefIndexColor;
  int _levelCount = 7;
  double _resolution = 18.0;
  double _noiseScale = 0.0045;
  double _strokeWidth = 1.0;
  double _speed = 0.35;
  int _seed = 97;

  @override
  String get name => 'Topographic';

  @override
  String get factoryName => 'topographic';

  @override
  void reset() {
    _color = _kDefColor;
    _indexColor = _kDefIndexColor;
    _levelCount = 7;
    _resolution = 18.0;
    _noiseScale = 0.0045;
    _strokeWidth = 1.0;
    _speed = 0.35;
    _seed = 97;
    resetOpacity();
    resetFadeDurations();
    notifyListeners();
  }

  @override
  String buildCode() {
    final args = <String, String>{};
    if (_color.toARGB32() != _kDefColor.toARGB32()) {
      args['color'] = ecFmtColor(_color);
    }
    if (_indexColor.toARGB32() != _kDefIndexColor.toARGB32()) {
      args['indexColor'] = ecFmtColor(_indexColor);
    }
    if (_levelCount != 7) {
      args['levelCount'] = '$_levelCount';
    }
    if (ecDoubleChanged(_resolution, 18.0)) {
      args['resolution'] = ecFmtDouble(_resolution, 2);
    }
    if (ecDoubleChanged(_noiseScale, 0.0045)) {
      args['noiseScale'] = ecFmtDouble(_noiseScale, 4);
    }
    if (ecDoubleChanged(_strokeWidth, 1.0)) {
      args['strokeWidth'] = ecFmtDouble(_strokeWidth, 2);
    }
    if (ecDoubleChanged(_speed, 0.35)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (_seed != 97) {
      args['seed'] = '$_seed';
    }
    appendOpacityCodeArg(args);
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('topographic', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.topographic(
    color: _color,
    indexColor: _indexColor,
    levelCount: _levelCount,
    resolution: _resolution,
    noiseScale: _noiseScale,
    strokeWidth: _strokeWidth,
    speed: _speed,
    seed: _seed,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcTopographicSettings(
    color: _color,
    onColorChanged: (v) {
      _color = v;
      notifyListeners();
    },
    indexColor: _indexColor,
    onIndexColorChanged: (v) {
      _indexColor = v;
      notifyListeners();
    },
    levelCount: _levelCount,
    onLevelCountChanged: (v) {
      _levelCount = v;
      notifyListeners();
    },
    resolution: _resolution,
    onResolutionChanged: (v) {
      _resolution = v;
      notifyListeners();
    },
    noiseScale: _noiseScale,
    onNoiseScaleChanged: (v) {
      _noiseScale = v;
      notifyListeners();
    },
    strokeWidth: _strokeWidth,
    onStrokeWidthChanged: (v) {
      _strokeWidth = v;
      notifyListeners();
    },
    speed: _speed,
    onSpeedChanged: (v) {
      _speed = v;
      notifyListeners();
    },
    seed: _seed,
    onSeedChanged: (v) {
      _seed = v;
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcTopographicBackdrop].
class const EcTopographicDemo({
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
  State<EcTopographicDemo> createState() => _EcTopographicDemoState();
}

class _EcTopographicDemoState extends State<EcTopographicDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcTopographicDemoModel(),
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
