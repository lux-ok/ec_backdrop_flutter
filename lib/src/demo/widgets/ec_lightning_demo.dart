// ec_lightning_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const Color _kDefColor = Color(0xFF38BDF8);
const Color _kDefCoreColor = Color(0xF2F8FAFC);

/// Responsive property editor for [EcLightningBackdrop].
class const EcLightningSettings({
  super.key,

  /// Current value of `color`.
  required final Color color,

  /// Callback invoked when `color` changes.
  required final ValueChanged<Color> onColorChanged,

  /// Current value of `coreColor`.
  required final Color coreColor,

  /// Callback invoked when `coreColor` changes.
  required final ValueChanged<Color> onCoreColorChanged,

  /// Current value of `boltCount`.
  required final int boltCount,

  /// Callback invoked when `boltCount` changes.
  required final ValueChanged<int> onBoltCountChanged,

  /// Current value of `frequency`.
  required final double frequency,

  /// Callback invoked when `frequency` changes.
  required final ValueChanged<double> onFrequencyChanged,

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
            label: 'boltCount',
            value: boltCount.toDouble(),
            min: 1,
            max: 6,
            divisions: 5,
            isInt: true,
            onChanged: (v) => onBoltCountChanged(v.round()),
          ),
          EcDemoSlider(
            label: 'frequency',
            value: frequency,
            min: 0.2,
            max: 3.0,
            decimals: 2,
            onChanged: onFrequencyChanged,
          ),
          EcDemoSlider(
            label: 'strokeWidth',
            value: strokeWidth,
            min: 0.8,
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
        label: 'coreColor',
        color: coreColor,
        onChanged: onCoreColorChanged,
      ),
    ],
  );
}

/// Reactive demo model for [EcLightningBackdrop].
class EcLightningDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcLightningDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  Color _color = _kDefColor;
  Color _coreColor = _kDefCoreColor;
  int _boltCount = 2;
  double _frequency = 0.65;
  double _strokeWidth = 2.0;
  double _speed = 1.0;
  int _seed = 113;

  @override
  String get name => 'Lightning';

  @override
  String get factoryName => 'lightning';

  @override
  void reset() {
    _color = _kDefColor;
    _coreColor = _kDefCoreColor;
    _boltCount = 2;
    _frequency = 0.65;
    _strokeWidth = 2.0;
    _speed = 1.0;
    _seed = 113;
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
    if (_coreColor.toARGB32() != _kDefCoreColor.toARGB32()) {
      args['coreColor'] = ecFmtColor(_coreColor);
    }
    if (_boltCount != 2) {
      args['boltCount'] = '$_boltCount';
    }
    if (ecDoubleChanged(_frequency, 0.65)) {
      args['frequency'] = ecFmtDouble(_frequency, 2);
    }
    if (ecDoubleChanged(_strokeWidth, 2.0)) {
      args['strokeWidth'] = ecFmtDouble(_strokeWidth, 2);
    }
    if (ecDoubleChanged(_speed, 1.0)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (_seed != 113) {
      args['seed'] = '$_seed';
    }
    appendOpacityCodeArg(args);
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('lightning', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.lightning(
    color: _color,
    coreColor: _coreColor,
    boltCount: _boltCount,
    frequency: _frequency,
    strokeWidth: _strokeWidth,
    speed: _speed,
    seed: _seed,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcLightningSettings(
    color: _color,
    onColorChanged: (v) {
      _color = v;
      notifyListeners();
    },
    coreColor: _coreColor,
    onCoreColorChanged: (v) {
      _coreColor = v;
      notifyListeners();
    },
    boltCount: _boltCount,
    onBoltCountChanged: (v) {
      _boltCount = v;
      notifyListeners();
    },
    frequency: _frequency,
    onFrequencyChanged: (v) {
      _frequency = v;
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

/// Interactive showcase widget for [EcLightningBackdrop].
class const EcLightningDemo({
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
  State<EcLightningDemo> createState() => _EcLightningDemoState();
}

class _EcLightningDemoState extends State<EcLightningDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcLightningDemoModel(),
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
