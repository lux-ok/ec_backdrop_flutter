// ec_aurora_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const List<Color> _kDefColors = [
  Color(0xFF38BDF8),
  Color(0xFFA855F7),
  Color(0xFFF472B6),
];

/// Responsive property editor for [EcAuroraBackdrop].
class const EcAuroraSettings({
  super.key,

  /// Current value of `colors`.
  required final List<Color> colors,

  /// Callback invoked when `colors` changes.
  required final ValueChanged<List<Color>> onColorsChanged,

  /// Current value of `opacity`.
  required final double opacity,

  /// Callback invoked when `opacity` changes.
  required final ValueChanged<double> onOpacityChanged,

  /// Current value of `speed`.
  required final double speed,

  /// Callback invoked when `speed` changes.
  required final ValueChanged<double> onSpeedChanged,

  /// Current value of `blurSigma`.
  required final double blurSigma,

  /// Callback invoked when `blurSigma` changes.
  required final ValueChanged<double> onBlurSigmaChanged,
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
            label: 'speed',
            value: speed,
            min: 0.0,
            max: 3.0,
            decimals: 2,
            onChanged: onSpeedChanged,
          ),
          EcDemoSlider(
            label: 'blurSigma',
            value: blurSigma,
            min: 0.0,
            max: 120.0,
            decimals: 1,
            onChanged: onBlurSigmaChanged,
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

/// Reactive demo model for [EcAuroraBackdrop].
class EcAuroraDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcAuroraDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  List<Color> _colors = _kDefColors;
  double _opacity = 0.35;
  double _speed = 0.6;
  double _blurSigma = 56.0;

  @override
  String get name => 'Aurora';

  @override
  String get factoryName => 'aurora';

  @override
  void reset() {
    _colors = _kDefColors;
    _opacity = 0.35;
    _speed = 0.6;
    _blurSigma = 56.0;
    resetFadeDurations();
    notifyListeners();
  }

  @override
  String buildCode() {
    final args = <String, String>{};
    if (!ecColorListEquals(_colors, _kDefColors)) {
      args['colors'] = ecFmtColors(_colors);
    }
    if (ecDoubleChanged(_opacity, 0.35)) {
      args['opacity'] = ecFmtDouble(_opacity, 2);
    }
    if (ecDoubleChanged(_speed, 0.6)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (ecDoubleChanged(_blurSigma, 56.0)) {
      args['blurSigma'] = ecFmtDouble(_blurSigma, 2);
    }
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('aurora', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.aurora(
    colors: _colors,
    opacity: _opacity,
    speed: _speed,
    blurSigma: _blurSigma,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
  );

  @override
  Widget buildSettings(BuildContext context) => EcAuroraSettings(
    colors: _colors,
    onColorsChanged: (v) {
      _colors = v;
      notifyListeners();
    },
    opacity: _opacity,
    onOpacityChanged: (v) {
      _opacity = v;
      notifyListeners();
    },
    speed: _speed,
    onSpeedChanged: (v) {
      _speed = v;
      notifyListeners();
    },
    blurSigma: _blurSigma,
    onBlurSigmaChanged: (v) {
      _blurSigma = v;
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcAuroraBackdrop].
class const EcAuroraDemo({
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
  State<EcAuroraDemo> createState() => _EcAuroraDemoState();
}

class _EcAuroraDemoState extends State<EcAuroraDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcAuroraDemoModel(),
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
