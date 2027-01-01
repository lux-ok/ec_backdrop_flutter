// ec_radar_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const Color _kDefColor = Color(0xFF34D399);

/// Responsive property editor for [EcRadarBackdrop].
class const EcRadarSettings({
  super.key,

  /// Current value of `color`.
  required final Color color,

  /// Callback invoked when `color` changes.
  required final ValueChanged<Color> onColorChanged,

  /// Current value of `ringCount`.
  required final int ringCount,

  /// Callback invoked when `ringCount` changes.
  required final ValueChanged<int> onRingCountChanged,

  /// Current value of `blipCount`.
  required final int blipCount,

  /// Callback invoked when `blipCount` changes.
  required final ValueChanged<int> onBlipCountChanged,

  /// Current value of `sweepAngle`.
  required final double sweepAngle,

  /// Callback invoked when `sweepAngle` changes.
  required final ValueChanged<double> onSweepAngleChanged,

  /// Current value of `speed`.
  required final double speed,

  /// Callback invoked when `speed` changes.
  required final ValueChanged<double> onSpeedChanged,

  /// Current value of `showCrosshair`.
  required final bool showCrosshair,

  /// Callback invoked when `showCrosshair` changes.
  required final ValueChanged<bool> onShowCrosshairChanged,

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
            label: 'ringCount',
            value: ringCount.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            isInt: true,
            onChanged: (v) => onRingCountChanged(v.round()),
          ),
          EcDemoSlider(
            label: 'blipCount',
            value: blipCount.toDouble(),
            min: 0,
            max: 40,
            divisions: 40,
            isInt: true,
            onChanged: (v) => onBlipCountChanged(v.round()),
          ),
          EcDemoSlider(
            label: 'sweepAngle',
            value: sweepAngle,
            min: 0.15,
            max: 6.1,
            decimals: 2,
            onChanged: onSweepAngleChanged,
          ),
          EcDemoSlider(
            label: 'speed',
            value: speed,
            min: 0.0,
            max: 4.0,
            decimals: 2,
            onChanged: onSpeedChanged,
          ),
          EcDemoSwitch(
            label: 'showCrosshair',
            value: showCrosshair,
            onChanged: onShowCrosshairChanged,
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

/// Reactive demo model for [EcRadarBackdrop].
class EcRadarDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcRadarDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  Color _color = _kDefColor;
  int _ringCount = 4;
  int _blipCount = 12;
  double _sweepAngle = 0.85;
  double _speed = 1.1;
  bool _showCrosshair = true;
  int _seed = 127;

  @override
  String get name => 'Radar';

  @override
  String get factoryName => 'radar';

  @override
  void reset() {
    _color = _kDefColor;
    _ringCount = 4;
    _blipCount = 12;
    _sweepAngle = 0.85;
    _speed = 1.1;
    _showCrosshair = true;
    _seed = 127;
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
    if (_ringCount != 4) {
      args['ringCount'] = '$_ringCount';
    }
    if (_blipCount != 12) {
      args['blipCount'] = '$_blipCount';
    }
    if (ecDoubleChanged(_sweepAngle, 0.85)) {
      args['sweepAngle'] = ecFmtDouble(_sweepAngle, 2);
    }
    if (ecDoubleChanged(_speed, 1.1)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (_showCrosshair != true) {
      args['showCrosshair'] = '$_showCrosshair';
    }
    if (_seed != 127) {
      args['seed'] = '$_seed';
    }
    appendOpacityCodeArg(args);
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('radar', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.radar(
    color: _color,
    ringCount: _ringCount,
    blipCount: _blipCount,
    sweepAngle: _sweepAngle,
    speed: _speed,
    showCrosshair: _showCrosshair,
    seed: _seed,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcRadarSettings(
    color: _color,
    onColorChanged: (v) {
      _color = v;
      notifyListeners();
    },
    ringCount: _ringCount,
    onRingCountChanged: (v) {
      _ringCount = v;
      notifyListeners();
    },
    blipCount: _blipCount,
    onBlipCountChanged: (v) {
      _blipCount = v;
      notifyListeners();
    },
    sweepAngle: _sweepAngle,
    onSweepAngleChanged: (v) {
      _sweepAngle = v;
      notifyListeners();
    },
    speed: _speed,
    onSpeedChanged: (v) {
      _speed = v;
      notifyListeners();
    },
    showCrosshair: _showCrosshair,
    onShowCrosshairChanged: (v) {
      _showCrosshair = v;
      notifyListeners();
    },
    seed: _seed,
    onSeedChanged: (v) {
      _seed = v;
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcRadarBackdrop].
class const EcRadarDemo({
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
  State<EcRadarDemo> createState() => _EcRadarDemoState();
}

class _EcRadarDemoState extends State<EcRadarDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcRadarDemoModel(),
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
