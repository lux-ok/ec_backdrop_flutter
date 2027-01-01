// ec_wave_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const List<Color> _kDefColors = [
  Color(0x4538BDF8),
  Color(0x38818CF8),
  Color(0x30C084FC),
];

/// Responsive property editor for [EcWaveBackdrop].
class const EcWaveSettings({
  super.key,

  /// Current value of `colors`.
  required final List<Color> colors,

  /// Callback invoked when `colors` changes.
  required final ValueChanged<List<Color>> onColorsChanged,

  /// Current value of `speed`.
  required final double speed,

  /// Callback invoked when `speed` changes.
  required final ValueChanged<double> onSpeedChanged,

  /// Current value of `amplitude`.
  required final double amplitude,

  /// Callback invoked when `amplitude` changes.
  required final ValueChanged<double> onAmplitudeChanged,

  /// Current value of `heightFactor`.
  required final double heightFactor,

  /// Callback invoked when `heightFactor` changes.
  required final ValueChanged<double> onHeightFactorChanged,

  /// Current value of `frequency`.
  required final double frequency,

  /// Callback invoked when `frequency` changes.
  required final ValueChanged<double> onFrequencyChanged,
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
            label: 'speed',
            value: speed,
            min: 0.0,
            max: 3.0,
            decimals: 2,
            onChanged: onSpeedChanged,
          ),
          EcDemoSlider(
            label: 'amplitude',
            value: amplitude,
            min: 0.0,
            max: 60.0,
            decimals: 1,
            onChanged: onAmplitudeChanged,
          ),
          EcDemoSlider(
            label: 'heightFactor',
            value: heightFactor,
            min: 0.1,
            max: 0.95,
            decimals: 2,
            onChanged: onHeightFactorChanged,
          ),
          EcDemoSlider(
            label: 'frequency',
            value: frequency,
            min: 0.5,
            max: 4.0,
            decimals: 2,
            onChanged: onFrequencyChanged,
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

/// Reactive demo model for [EcWaveBackdrop].
class EcWaveDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcWaveDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  List<Color> _colors = _kDefColors;
  double _speed = 0.8;
  double _amplitude = 26.0;
  double _heightFactor = 0.45;
  double _frequency = 1.5;

  @override
  String get name => 'Wave';

  @override
  String get factoryName => 'wave';

  @override
  void reset() {
    _colors = _kDefColors;
    _speed = 0.8;
    _amplitude = 26.0;
    _heightFactor = 0.45;
    _frequency = 1.5;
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
    if (ecDoubleChanged(_speed, 0.8)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (ecDoubleChanged(_amplitude, 26.0)) {
      args['amplitude'] = ecFmtDouble(_amplitude, 2);
    }
    if (ecDoubleChanged(_heightFactor, 0.45)) {
      args['heightFactor'] = ecFmtDouble(_heightFactor, 2);
    }
    if (ecDoubleChanged(_frequency, 1.5)) {
      args['frequency'] = ecFmtDouble(_frequency, 2);
    }
    appendOpacityCodeArg(args);
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('wave', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.wave(
    colors: _colors,
    speed: _speed,
    amplitude: _amplitude,
    heightFactor: _heightFactor,
    frequency: _frequency,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcWaveSettings(
    colors: _colors,
    onColorsChanged: (v) {
      _colors = v;
      notifyListeners();
    },
    speed: _speed,
    onSpeedChanged: (v) {
      _speed = v;
      notifyListeners();
    },
    amplitude: _amplitude,
    onAmplitudeChanged: (v) {
      _amplitude = v;
      notifyListeners();
    },
    heightFactor: _heightFactor,
    onHeightFactorChanged: (v) {
      _heightFactor = v;
      notifyListeners();
    },
    frequency: _frequency,
    onFrequencyChanged: (v) {
      _frequency = v;
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcWaveBackdrop].
class const EcWaveDemo({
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
  State<EcWaveDemo> createState() => _EcWaveDemoState();
}

class _EcWaveDemoState extends State<EcWaveDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcWaveDemoModel(),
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
