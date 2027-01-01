// ec_halftone_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const Color _kDefColor = Color(0x7038BDF8);
const Color _kDefSecondaryColor = Color(0x99818CF8);

/// Responsive property editor for [EcHalftoneBackdrop].
class const EcHalftoneSettings({
  super.key,

  /// Current value of `spacing`.
  required final double spacing,

  /// Callback invoked when `spacing` changes.
  required final ValueChanged<double> onSpacingChanged,

  /// Current value of `minRadius`.
  required final double minRadius,

  /// Callback invoked when `minRadius` changes.
  required final ValueChanged<double> onMinRadiusChanged,

  /// Current value of `maxRadius`.
  required final double maxRadius,

  /// Callback invoked when `maxRadius` changes.
  required final ValueChanged<double> onMaxRadiusChanged,

  /// Current value of `color`.
  required final Color color,

  /// Callback invoked when `color` changes.
  required final ValueChanged<Color> onColorChanged,

  /// Current value of `secondaryColor`.
  required final Color secondaryColor,

  /// Callback invoked when `secondaryColor` changes.
  required final ValueChanged<Color> onSecondaryColorChanged,

  /// Current value of `speed`.
  required final double speed,

  /// Callback invoked when `speed` changes.
  required final ValueChanged<double> onSpeedChanged,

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
            label: 'spacing',
            value: spacing,
            min: 8.0,
            max: 48.0,
            decimals: 1,
            onChanged: onSpacingChanged,
          ),
          EcDemoSlider(
            label: 'minRadius',
            value: minRadius,
            min: 0.0,
            max: 8.0,
            decimals: 1,
            onChanged: onMinRadiusChanged,
          ),
          EcDemoSlider(
            label: 'maxRadius',
            value: maxRadius,
            min: 1.0,
            max: 14.0,
            decimals: 1,
            onChanged: onMaxRadiusChanged,
          ),
          EcDemoSlider(
            label: 'speed',
            value: speed,
            min: 0.0,
            max: 4.0,
            decimals: 2,
            onChanged: onSpeedChanged,
          ),
          EcDemoSlider(
            label: 'frequency',
            value: frequency,
            min: 0.005,
            max: 0.06,
            decimals: 3,
            onChanged: onFrequencyChanged,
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
        label: 'secondaryColor',
        color: secondaryColor,
        onChanged: onSecondaryColorChanged,
      ),
    ],
  );
}

/// Reactive demo model for [EcHalftoneBackdrop].
class EcHalftoneDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcHalftoneDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  double _spacing = 18.0;
  double _minRadius = 1.0;
  double _maxRadius = 6.2;
  Color _color = _kDefColor;
  Color _secondaryColor = _kDefSecondaryColor;
  double _speed = 1.2;
  double _frequency = 0.022;

  @override
  String get name => 'Halftone';

  @override
  String get factoryName => 'halftone';

  @override
  void reset() {
    _spacing = 18.0;
    _minRadius = 1.0;
    _maxRadius = 6.2;
    _color = _kDefColor;
    _secondaryColor = _kDefSecondaryColor;
    _speed = 1.2;
    _frequency = 0.022;
    resetOpacity();
    resetFadeDurations();
    notifyListeners();
  }

  @override
  String buildCode() {
    final args = <String, String>{};
    if (ecDoubleChanged(_spacing, 18.0)) {
      args['spacing'] = ecFmtDouble(_spacing, 2);
    }
    if (ecDoubleChanged(_minRadius, 1.0)) {
      args['minRadius'] = ecFmtDouble(_minRadius, 2);
    }
    if (ecDoubleChanged(_maxRadius, 6.2)) {
      args['maxRadius'] = ecFmtDouble(_maxRadius, 2);
    }
    if (_color.toARGB32() != _kDefColor.toARGB32()) {
      args['color'] = ecFmtColor(_color);
    }
    if (_secondaryColor.toARGB32() != _kDefSecondaryColor.toARGB32()) {
      args['secondaryColor'] = ecFmtColor(_secondaryColor);
    }
    if (ecDoubleChanged(_speed, 1.2)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (ecDoubleChanged(_frequency, 0.022)) {
      args['frequency'] = ecFmtDouble(_frequency, 3);
    }
    appendOpacityCodeArg(args);
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('halftone', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.halftone(
    spacing: _spacing,
    minRadius: _minRadius,
    maxRadius: _maxRadius,
    color: _color,
    secondaryColor: _secondaryColor,
    speed: _speed,
    frequency: _frequency,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcHalftoneSettings(
    spacing: _spacing,
    onSpacingChanged: (v) {
      _spacing = v;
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
    color: _color,
    onColorChanged: (v) {
      _color = v;
      notifyListeners();
    },
    secondaryColor: _secondaryColor,
    onSecondaryColorChanged: (v) {
      _secondaryColor = v;
      notifyListeners();
    },
    speed: _speed,
    onSpeedChanged: (v) {
      _speed = v;
      notifyListeners();
    },
    frequency: _frequency,
    onFrequencyChanged: (v) {
      _frequency = v;
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcHalftoneBackdrop].
class const EcHalftoneDemo({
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
  State<EcHalftoneDemo> createState() => _EcHalftoneDemoState();
}

class _EcHalftoneDemoState extends State<EcHalftoneDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcHalftoneDemoModel(),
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
