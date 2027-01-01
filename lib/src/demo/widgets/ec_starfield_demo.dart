// ec_starfield_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const Color _kDefColor = Color(0xCCFFFFFF);

/// Responsive property editor for [EcStarfieldBackdrop].
class const EcStarfieldSettings({
  super.key,

  /// Current value of `starCount`.
  required final int starCount,

  /// Callback invoked when `starCount` changes.
  required final ValueChanged<int> onStarCountChanged,

  /// Current value of `color`.
  required final Color color,

  /// Callback invoked when `color` changes.
  required final ValueChanged<Color> onColorChanged,

  /// Current value of `speed`.
  required final double speed,

  /// Callback invoked when `speed` changes.
  required final ValueChanged<double> onSpeedChanged,

  /// Current value of `twinkleSpeed`.
  required final double twinkleSpeed,

  /// Callback invoked when `twinkleSpeed` changes.
  required final ValueChanged<double> onTwinkleSpeedChanged,

  /// Current value of `maxRadius`.
  required final double maxRadius,

  /// Callback invoked when `maxRadius` changes.
  required final ValueChanged<double> onMaxRadiusChanged,

  /// Current value of `showGlint`.
  required final bool showGlint,

  /// Callback invoked when `showGlint` changes.
  required final ValueChanged<bool> onShowGlintChanged,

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
            label: 'starCount',
            value: starCount.toDouble(),
            min: 10,
            max: 200,
            divisions: 190,
            isInt: true,
            onChanged: (v) => onStarCountChanged(v.round()),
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
            label: 'twinkleSpeed',
            value: twinkleSpeed,
            min: 0.0,
            max: 4.0,
            decimals: 2,
            onChanged: onTwinkleSpeedChanged,
          ),
          EcDemoSlider(
            label: 'maxRadius',
            value: maxRadius,
            min: 0.8,
            max: 5.0,
            decimals: 1,
            onChanged: onMaxRadiusChanged,
          ),
          EcDemoSwitch(
            label: 'showGlint',
            value: showGlint,
            onChanged: onShowGlintChanged,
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

/// Reactive demo model for [EcStarfieldBackdrop].
class EcStarfieldDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcStarfieldDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  int _starCount = 90;
  Color _color = _kDefColor;
  double _speed = 0.35;
  double _twinkleSpeed = 1.4;
  double _maxRadius = 2.0;
  bool _showGlint = true;
  int _seed = 42;

  @override
  String get name => 'Starfield';

  @override
  String get factoryName => 'starfield';

  @override
  void reset() {
    _starCount = 90;
    _color = _kDefColor;
    _speed = 0.35;
    _twinkleSpeed = 1.4;
    _maxRadius = 2.0;
    _showGlint = true;
    _seed = 42;
    resetOpacity();
    resetFadeDurations();
    notifyListeners();
  }

  @override
  String buildCode() {
    final args = <String, String>{};
    if (_starCount != 90) {
      args['starCount'] = '$_starCount';
    }
    if (_color.toARGB32() != _kDefColor.toARGB32()) {
      args['color'] = ecFmtColor(_color);
    }
    if (ecDoubleChanged(_speed, 0.35)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (ecDoubleChanged(_twinkleSpeed, 1.4)) {
      args['twinkleSpeed'] = ecFmtDouble(_twinkleSpeed, 2);
    }
    if (ecDoubleChanged(_maxRadius, 2.0)) {
      args['maxRadius'] = ecFmtDouble(_maxRadius, 2);
    }
    if (_showGlint != true) {
      args['showGlint'] = '$_showGlint';
    }
    if (_seed != 42) {
      args['seed'] = '$_seed';
    }
    appendOpacityCodeArg(args);
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('starfield', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.starfield(
    starCount: _starCount,
    color: _color,
    speed: _speed,
    twinkleSpeed: _twinkleSpeed,
    maxRadius: _maxRadius,
    showGlint: _showGlint,
    seed: _seed,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcStarfieldSettings(
    starCount: _starCount,
    onStarCountChanged: (v) {
      _starCount = v;
      notifyListeners();
    },
    color: _color,
    onColorChanged: (v) {
      _color = v;
      notifyListeners();
    },
    speed: _speed,
    onSpeedChanged: (v) {
      _speed = v;
      notifyListeners();
    },
    twinkleSpeed: _twinkleSpeed,
    onTwinkleSpeedChanged: (v) {
      _twinkleSpeed = v;
      notifyListeners();
    },
    maxRadius: _maxRadius,
    onMaxRadiusChanged: (v) {
      _maxRadius = v;
      notifyListeners();
    },
    showGlint: _showGlint,
    onShowGlintChanged: (v) {
      _showGlint = v;
      notifyListeners();
    },
    seed: _seed,
    onSeedChanged: (v) {
      _seed = v;
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcStarfieldBackdrop].
class const EcStarfieldDemo({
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
  State<EcStarfieldDemo> createState() => _EcStarfieldDemoState();
}

class _EcStarfieldDemoState extends State<EcStarfieldDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcStarfieldDemoModel(),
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
