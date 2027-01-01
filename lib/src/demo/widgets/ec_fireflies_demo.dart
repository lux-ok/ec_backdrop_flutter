// ec_fireflies_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const List<Color> _kDefColors = [
  Color(0xFFFDE047),
  Color(0xFFBEF264),
  Color(0xFFFEF08A),
];

/// Responsive property editor for [EcFirefliesBackdrop].
class const EcFirefliesSettings({
  super.key,

  /// Current value of `count`.
  required final int count,

  /// Callback invoked when `count` changes.
  required final ValueChanged<int> onCountChanged,

  /// Current value of `colors`.
  required final List<Color> colors,

  /// Callback invoked when `colors` changes.
  required final ValueChanged<List<Color>> onColorsChanged,

  /// Current value of `maxRadius`.
  required final double maxRadius,

  /// Callback invoked when `maxRadius` changes.
  required final ValueChanged<double> onMaxRadiusChanged,

  /// Current value of `glowScale`.
  required final double glowScale,

  /// Callback invoked when `glowScale` changes.
  required final ValueChanged<double> onGlowScaleChanged,

  /// Current value of `speed`.
  required final double speed,

  /// Callback invoked when `speed` changes.
  required final ValueChanged<double> onSpeedChanged,

  /// Current value of `pulseSpeed`.
  required final double pulseSpeed,

  /// Callback invoked when `pulseSpeed` changes.
  required final ValueChanged<double> onPulseSpeedChanged,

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
            label: 'count',
            value: count.toDouble(),
            min: 1,
            max: 100,
            divisions: 99,
            isInt: true,
            onChanged: (v) => onCountChanged(v.round()),
          ),
          EcDemoSlider(
            label: 'maxRadius',
            value: maxRadius,
            min: 1.0,
            max: 8.0,
            decimals: 1,
            onChanged: onMaxRadiusChanged,
          ),
          EcDemoSlider(
            label: 'glowScale',
            value: glowScale,
            min: 1.0,
            max: 8.0,
            decimals: 1,
            onChanged: onGlowScaleChanged,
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
            label: 'pulseSpeed',
            value: pulseSpeed,
            min: 0.0,
            max: 4.0,
            decimals: 2,
            onChanged: onPulseSpeedChanged,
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

/// Reactive demo model for [EcFirefliesBackdrop].
class EcFirefliesDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcFirefliesDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  int _count = 36;
  List<Color> _colors = _kDefColors;
  double _maxRadius = 3.2;
  double _glowScale = 4.2;
  double _speed = 1.0;
  double _pulseSpeed = 1.6;
  int _seed = 29;

  @override
  String get name => 'Fireflies';

  @override
  String get factoryName => 'fireflies';

  @override
  void reset() {
    _count = 36;
    _colors = _kDefColors;
    _maxRadius = 3.2;
    _glowScale = 4.2;
    _speed = 1.0;
    _pulseSpeed = 1.6;
    _seed = 29;
    resetOpacity();
    resetFadeDurations();
    notifyListeners();
  }

  @override
  String buildCode() {
    final args = <String, String>{};
    if (_count != 36) {
      args['count'] = '$_count';
    }
    if (!ecColorListEquals(_colors, _kDefColors)) {
      args['colors'] = ecFmtColors(_colors);
    }
    if (ecDoubleChanged(_maxRadius, 3.2)) {
      args['maxRadius'] = ecFmtDouble(_maxRadius, 2);
    }
    if (ecDoubleChanged(_glowScale, 4.2)) {
      args['glowScale'] = ecFmtDouble(_glowScale, 2);
    }
    if (ecDoubleChanged(_speed, 1.0)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (ecDoubleChanged(_pulseSpeed, 1.6)) {
      args['pulseSpeed'] = ecFmtDouble(_pulseSpeed, 2);
    }
    if (_seed != 29) {
      args['seed'] = '$_seed';
    }
    appendOpacityCodeArg(args);
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('fireflies', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.fireflies(
    count: _count,
    colors: _colors,
    maxRadius: _maxRadius,
    glowScale: _glowScale,
    speed: _speed,
    pulseSpeed: _pulseSpeed,
    seed: _seed,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcFirefliesSettings(
    count: _count,
    onCountChanged: (v) {
      _count = v;
      notifyListeners();
    },
    colors: _colors,
    onColorsChanged: (v) {
      _colors = v;
      notifyListeners();
    },
    maxRadius: _maxRadius,
    onMaxRadiusChanged: (v) {
      _maxRadius = v;
      notifyListeners();
    },
    glowScale: _glowScale,
    onGlowScaleChanged: (v) {
      _glowScale = v;
      notifyListeners();
    },
    speed: _speed,
    onSpeedChanged: (v) {
      _speed = v;
      notifyListeners();
    },
    pulseSpeed: _pulseSpeed,
    onPulseSpeedChanged: (v) {
      _pulseSpeed = v;
      notifyListeners();
    },
    seed: _seed,
    onSeedChanged: (v) {
      _seed = v;
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcFirefliesBackdrop].
class const EcFirefliesDemo({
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
  State<EcFirefliesDemo> createState() => _EcFirefliesDemoState();
}

class _EcFirefliesDemoState extends State<EcFirefliesDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcFirefliesDemoModel(),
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
