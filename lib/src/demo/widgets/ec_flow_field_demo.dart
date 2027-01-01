// ec_flow_field_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const List<Color> _kDefColors = [
  Color(0x7A38BDF8),
  Color(0x70818CF8),
  Color(0x66C084FC),
];

/// Responsive property editor for [EcFlowFieldBackdrop].
class const EcFlowFieldSettings({
  super.key,

  /// Current value of `particleCount`.
  required final int particleCount,

  /// Callback invoked when `particleCount` changes.
  required final ValueChanged<int> onParticleCountChanged,

  /// Current value of `trailLength`.
  required final int trailLength,

  /// Callback invoked when `trailLength` changes.
  required final ValueChanged<int> onTrailLengthChanged,

  /// Current value of `colors`.
  required final List<Color> colors,

  /// Callback invoked when `colors` changes.
  required final ValueChanged<List<Color>> onColorsChanged,

  /// Current value of `strokeWidth`.
  required final double strokeWidth,

  /// Callback invoked when `strokeWidth` changes.
  required final ValueChanged<double> onStrokeWidthChanged,

  /// Current value of `speed`.
  required final double speed,

  /// Callback invoked when `speed` changes.
  required final ValueChanged<double> onSpeedChanged,

  /// Current value of `noiseScale`.
  required final double noiseScale,

  /// Callback invoked when `noiseScale` changes.
  required final ValueChanged<double> onNoiseScaleChanged,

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
            label: 'particleCount',
            value: particleCount.toDouble(),
            min: 10,
            max: 200,
            divisions: 190,
            isInt: true,
            onChanged: (v) => onParticleCountChanged(v.round()),
          ),
          EcDemoSlider(
            label: 'trailLength',
            value: trailLength.toDouble(),
            min: 2,
            max: 32,
            divisions: 30,
            isInt: true,
            onChanged: (v) => onTrailLengthChanged(v.round()),
          ),
          EcDemoSlider(
            label: 'strokeWidth',
            value: strokeWidth,
            min: 0.5,
            max: 5.0,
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
            label: 'noiseScale',
            value: noiseScale,
            min: 0.001,
            max: 0.015,
            decimals: 4,
            onChanged: onNoiseScaleChanged,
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

/// Reactive demo model for [EcFlowFieldBackdrop].
class EcFlowFieldDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcFlowFieldDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  int _particleCount = 90;
  int _trailLength = 12;
  List<Color> _colors = _kDefColors;
  double _strokeWidth = 1.6;
  double _speed = 1.0;
  double _noiseScale = 0.0035;
  int _seed = 19;

  @override
  String get name => 'Flow Field';

  @override
  String get factoryName => 'flowField';

  @override
  void reset() {
    _particleCount = 90;
    _trailLength = 12;
    _colors = _kDefColors;
    _strokeWidth = 1.6;
    _speed = 1.0;
    _noiseScale = 0.0035;
    _seed = 19;
    resetOpacity();
    resetFadeDurations();
    notifyListeners();
  }

  @override
  String buildCode() {
    final args = <String, String>{};
    if (_particleCount != 90) {
      args['particleCount'] = '$_particleCount';
    }
    if (_trailLength != 12) {
      args['trailLength'] = '$_trailLength';
    }
    if (!ecColorListEquals(_colors, _kDefColors)) {
      args['colors'] = ecFmtColors(_colors);
    }
    if (ecDoubleChanged(_strokeWidth, 1.6)) {
      args['strokeWidth'] = ecFmtDouble(_strokeWidth, 2);
    }
    if (ecDoubleChanged(_speed, 1.0)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (ecDoubleChanged(_noiseScale, 0.0035)) {
      args['noiseScale'] = ecFmtDouble(_noiseScale, 4);
    }
    if (_seed != 19) {
      args['seed'] = '$_seed';
    }
    appendOpacityCodeArg(args);
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('flowField', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.flowField(
    particleCount: _particleCount,
    trailLength: _trailLength,
    colors: _colors,
    strokeWidth: _strokeWidth,
    speed: _speed,
    noiseScale: _noiseScale,
    seed: _seed,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcFlowFieldSettings(
    particleCount: _particleCount,
    onParticleCountChanged: (v) {
      _particleCount = v;
      notifyListeners();
    },
    trailLength: _trailLength,
    onTrailLengthChanged: (v) {
      _trailLength = v;
      notifyListeners();
    },
    colors: _colors,
    onColorsChanged: (v) {
      _colors = v;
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
    noiseScale: _noiseScale,
    onNoiseScaleChanged: (v) {
      _noiseScale = v;
      notifyListeners();
    },
    seed: _seed,
    onSeedChanged: (v) {
      _seed = v;
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcFlowFieldBackdrop].
class const EcFlowFieldDemo({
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
  State<EcFlowFieldDemo> createState() => _EcFlowFieldDemoState();
}

class _EcFlowFieldDemoState extends State<EcFlowFieldDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcFlowFieldDemoModel(),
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
