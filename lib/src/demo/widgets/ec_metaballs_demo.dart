// ec_metaballs_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const List<Color> _kDefColors = [
  Color(0x9938BDF8),
  Color(0x99818CF8),
  Color(0x99F472B6),
];

/// Responsive property editor for [EcMetaballsBackdrop].
class const EcMetaballsSettings({
  super.key,

  /// Current value of `ballCount`.
  required final int ballCount,

  /// Callback invoked when `ballCount` changes.
  required final ValueChanged<int> onBallCountChanged,

  /// Current value of `colors`.
  required final List<Color> colors,

  /// Callback invoked when `colors` changes.
  required final ValueChanged<List<Color>> onColorsChanged,

  /// Current value of `minRadius`.
  required final double minRadius,

  /// Callback invoked when `minRadius` changes.
  required final ValueChanged<double> onMinRadiusChanged,

  /// Current value of `maxRadius`.
  required final double maxRadius,

  /// Callback invoked when `maxRadius` changes.
  required final ValueChanged<double> onMaxRadiusChanged,

  /// Current value of `resolution`.
  required final double resolution,

  /// Callback invoked when `resolution` changes.
  required final ValueChanged<double> onResolutionChanged,

  /// Current value of `threshold`.
  required final double threshold,

  /// Callback invoked when `threshold` changes.
  required final ValueChanged<double> onThresholdChanged,

  /// Current value of `filled`.
  required final bool filled,

  /// Callback invoked when `filled` changes.
  required final ValueChanged<bool> onFilledChanged,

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
            label: 'ballCount',
            value: ballCount.toDouble(),
            min: 1,
            max: 16,
            divisions: 15,
            isInt: true,
            onChanged: (v) => onBallCountChanged(v.round()),
          ),
          EcDemoSlider(
            label: 'minRadius',
            value: minRadius,
            min: 12.0,
            max: 60.0,
            decimals: 1,
            onChanged: onMinRadiusChanged,
          ),
          EcDemoSlider(
            label: 'maxRadius',
            value: maxRadius,
            min: 20.0,
            max: 110.0,
            decimals: 1,
            onChanged: onMaxRadiusChanged,
          ),
          EcDemoSlider(
            label: 'resolution',
            value: resolution,
            min: 8.0,
            max: 36.0,
            decimals: 1,
            debounce: kEcDemoMeshDebounce,
            onChanged: onResolutionChanged,
          ),
          EcDemoSlider(
            label: 'threshold',
            value: threshold,
            min: 0.4,
            max: 2.2,
            decimals: 2,
            onChanged: onThresholdChanged,
          ),
          EcDemoSwitch(
            label: 'filled',
            value: filled,
            onChanged: onFilledChanged,
          ),
          EcDemoSlider(
            label: 'strokeWidth',
            value: strokeWidth,
            min: 0.8,
            max: 6.0,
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

/// Reactive demo model for [EcMetaballsBackdrop].
class EcMetaballsDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcMetaballsDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  int _ballCount = 7;
  List<Color> _colors = _kDefColors;
  double _minRadius = 34.0;
  double _maxRadius = 66.0;
  double _resolution = 10.0;
  double _threshold = 1.0;
  bool _filled = true;
  double _strokeWidth = 2.0;
  double _speed = 1.0;
  int _seed = 71;

  @override
  String get name => 'Metaballs';

  @override
  String get factoryName => 'metaballs';

  @override
  void reset() {
    _ballCount = 7;
    _colors = _kDefColors;
    _minRadius = 34.0;
    _maxRadius = 66.0;
    _resolution = 10.0;
    _threshold = 1.0;
    _filled = true;
    _strokeWidth = 2.0;
    _speed = 1.0;
    _seed = 71;
    resetOpacity();
    resetFadeDurations();
    notifyListeners();
  }

  @override
  String buildCode() {
    final args = <String, String>{};
    if (_ballCount != 7) {
      args['ballCount'] = '$_ballCount';
    }
    if (!ecColorListEquals(_colors, _kDefColors)) {
      args['colors'] = ecFmtColors(_colors);
    }
    if (ecDoubleChanged(_minRadius, 34.0)) {
      args['minRadius'] = ecFmtDouble(_minRadius, 2);
    }
    if (ecDoubleChanged(_maxRadius, 66.0)) {
      args['maxRadius'] = ecFmtDouble(_maxRadius, 2);
    }
    if (ecDoubleChanged(_resolution, 10.0)) {
      args['resolution'] = ecFmtDouble(_resolution, 2);
    }
    if (ecDoubleChanged(_threshold, 1.0)) {
      args['threshold'] = ecFmtDouble(_threshold, 2);
    }
    if (_filled != true) {
      args['filled'] = '$_filled';
    }
    if (ecDoubleChanged(_strokeWidth, 2.0)) {
      args['strokeWidth'] = ecFmtDouble(_strokeWidth, 2);
    }
    if (ecDoubleChanged(_speed, 1.0)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (_seed != 71) {
      args['seed'] = '$_seed';
    }
    appendOpacityCodeArg(args);
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('metaballs', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.metaballs(
    ballCount: _ballCount,
    colors: _colors,
    minRadius: _minRadius,
    maxRadius: _maxRadius,
    resolution: _resolution,
    threshold: _threshold,
    filled: _filled,
    strokeWidth: _strokeWidth,
    speed: _speed,
    seed: _seed,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcMetaballsSettings(
    ballCount: _ballCount,
    onBallCountChanged: (v) {
      _ballCount = v;
      notifyListeners();
    },
    colors: _colors,
    onColorsChanged: (v) {
      _colors = v;
      notifyListeners();
    },
    minRadius: _minRadius,
    onMinRadiusChanged: (v) {
      _minRadius = v;
      if (_maxRadius < v) {
        _maxRadius = v;
      }
      notifyListeners();
    },
    maxRadius: _maxRadius,
    onMaxRadiusChanged: (v) {
      _maxRadius = v;
      if (_minRadius > v) {
        _minRadius = v;
      }
      notifyListeners();
    },
    resolution: _resolution,
    onResolutionChanged: (v) {
      _resolution = v;
      notifyListeners();
    },
    threshold: _threshold,
    onThresholdChanged: (v) {
      _threshold = v;
      notifyListeners();
    },
    filled: _filled,
    onFilledChanged: (v) {
      _filled = v;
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

/// Interactive showcase widget for [EcMetaballsBackdrop].
class const EcMetaballsDemo({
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
  State<EcMetaballsDemo> createState() => _EcMetaballsDemoState();
}

class _EcMetaballsDemoState extends State<EcMetaballsDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcMetaballsDemoModel(),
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
