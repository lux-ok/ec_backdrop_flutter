// ec_lissajous_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const List<Color> _kDefColors = [
  Color(0x8838BDF8),
  Color(0x7A818CF8),
  Color(0x6EC084FC),
];

/// Responsive property editor for [EcLissajousBackdrop].
class const EcLissajousSettings({
  super.key,

  /// Current value of `colors`.
  required final List<Color> colors,

  /// Callback invoked when `colors` changes.
  required final ValueChanged<List<Color>> onColorsChanged,

  /// Current value of `ribbonCount`.
  required final int ribbonCount,

  /// Callback invoked when `ribbonCount` changes.
  required final ValueChanged<int> onRibbonCountChanged,

  /// Current value of `freqX`.
  required final double freqX,

  /// Callback invoked when `freqX` changes.
  required final ValueChanged<double> onFreqXChanged,

  /// Current value of `freqY`.
  required final double freqY,

  /// Callback invoked when `freqY` changes.
  required final ValueChanged<double> onFreqYChanged,

  /// Current value of `strokeWidth`.
  required final double strokeWidth,

  /// Callback invoked when `strokeWidth` changes.
  required final ValueChanged<double> onStrokeWidthChanged,

  /// Current value of `speed`.
  required final double speed,

  /// Callback invoked when `speed` changes.
  required final ValueChanged<double> onSpeedChanged,

  /// Current value of `samples`.
  required final int samples,

  /// Callback invoked when `samples` changes.
  required final ValueChanged<int> onSamplesChanged,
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
            label: 'ribbonCount',
            value: ribbonCount.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            isInt: true,
            onChanged: (v) => onRibbonCountChanged(v.round()),
          ),
          EcDemoSlider(
            label: 'freqX',
            value: freqX,
            min: 1.0,
            max: 8.0,
            decimals: 1,
            onChanged: onFreqXChanged,
          ),
          EcDemoSlider(
            label: 'freqY',
            value: freqY,
            min: 1.0,
            max: 8.0,
            decimals: 1,
            onChanged: onFreqYChanged,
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
            label: 'samples',
            value: samples.toDouble(),
            min: 32,
            max: 320,
            divisions: 288,
            isInt: true,
            onChanged: (v) => onSamplesChanged(v.round()),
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

/// Reactive demo model for [EcLissajousBackdrop].
class EcLissajousDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcLissajousDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  List<Color> _colors = _kDefColors;
  int _ribbonCount = 4;
  double _freqX = 3.0;
  double _freqY = 2.0;
  double _strokeWidth = 1.6;
  double _speed = 0.45;
  int _samples = 180;

  @override
  String get name => 'Lissajous';

  @override
  String get factoryName => 'lissajous';

  @override
  void reset() {
    _colors = _kDefColors;
    _ribbonCount = 4;
    _freqX = 3.0;
    _freqY = 2.0;
    _strokeWidth = 1.6;
    _speed = 0.45;
    _samples = 180;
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
    if (_ribbonCount != 4) {
      args['ribbonCount'] = '$_ribbonCount';
    }
    if (ecDoubleChanged(_freqX, 3.0)) {
      args['freqX'] = ecFmtDouble(_freqX, 2);
    }
    if (ecDoubleChanged(_freqY, 2.0)) {
      args['freqY'] = ecFmtDouble(_freqY, 2);
    }
    if (ecDoubleChanged(_strokeWidth, 1.6)) {
      args['strokeWidth'] = ecFmtDouble(_strokeWidth, 2);
    }
    if (ecDoubleChanged(_speed, 0.45)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (_samples != 180) {
      args['samples'] = '$_samples';
    }
    appendOpacityCodeArg(args);
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('lissajous', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.lissajous(
    colors: _colors,
    ribbonCount: _ribbonCount,
    freqX: _freqX,
    freqY: _freqY,
    strokeWidth: _strokeWidth,
    speed: _speed,
    samples: _samples,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcLissajousSettings(
    colors: _colors,
    onColorsChanged: (v) {
      _colors = v;
      notifyListeners();
    },
    ribbonCount: _ribbonCount,
    onRibbonCountChanged: (v) {
      _ribbonCount = v;
      notifyListeners();
    },
    freqX: _freqX,
    onFreqXChanged: (v) {
      _freqX = v;
      notifyListeners();
    },
    freqY: _freqY,
    onFreqYChanged: (v) {
      _freqY = v;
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
    samples: _samples,
    onSamplesChanged: (v) {
      _samples = v;
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcLissajousBackdrop].
class const EcLissajousDemo({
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
  State<EcLissajousDemo> createState() => _EcLissajousDemoState();
}

class _EcLissajousDemoState extends State<EcLissajousDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcLissajousDemoModel(),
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
