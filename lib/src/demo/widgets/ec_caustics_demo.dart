// ec_caustics_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const Color _kDefColor = Color(0xB338BDF8);
const Color _kDefHighlightColor = Color(0xE6E0F2FE);

/// Responsive property editor for [EcCausticsBackdrop].
class const EcCausticsSettings({
  super.key,

  /// Current value of `cellCount`.
  required final int cellCount,

  /// Callback invoked when `cellCount` changes.
  required final ValueChanged<int> onCellCountChanged,

  /// Current value of `color`.
  required final Color color,

  /// Callback invoked when `color` changes.
  required final ValueChanged<Color> onColorChanged,

  /// Current value of `highlightColor`.
  required final Color highlightColor,

  /// Callback invoked when `highlightColor` changes.
  required final ValueChanged<Color> onHighlightColorChanged,

  /// Current value of `resolution`.
  required final double resolution,

  /// Callback invoked when `resolution` changes.
  required final ValueChanged<double> onResolutionChanged,

  /// Current value of `speed`.
  required final double speed,

  /// Callback invoked when `speed` changes.
  required final ValueChanged<double> onSpeedChanged,

  /// Current value of `intensity`.
  required final double intensity,

  /// Callback invoked when `intensity` changes.
  required final ValueChanged<double> onIntensityChanged,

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
            label: 'cellCount',
            value: cellCount.toDouble(),
            min: 3,
            max: 40,
            divisions: 37,
            isInt: true,
            onChanged: (v) => onCellCountChanged(v.round()),
          ),
          EcDemoSlider(
            label: 'resolution',
            value: resolution,
            min: 10.0,
            max: 48.0,
            decimals: 1,
            debounce: kEcDemoMeshDebounce,
            onChanged: onResolutionChanged,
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
            label: 'intensity',
            value: intensity,
            min: 0.2,
            max: 2.5,
            decimals: 2,
            onChanged: onIntensityChanged,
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
        label: 'highlightColor',
        color: highlightColor,
        onChanged: onHighlightColorChanged,
      ),
    ],
  );
}

/// Reactive demo model for [EcCausticsBackdrop].
class EcCausticsDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcCausticsDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  int _cellCount = 18;
  Color _color = _kDefColor;
  Color _highlightColor = _kDefHighlightColor;
  double _resolution = 22.0;
  double _speed = 0.7;
  double _intensity = 1.0;
  int _seed = 83;

  @override
  String get name => 'Caustics';

  @override
  String get factoryName => 'caustics';

  @override
  void reset() {
    _cellCount = 18;
    _color = _kDefColor;
    _highlightColor = _kDefHighlightColor;
    _resolution = 22.0;
    _speed = 0.7;
    _intensity = 1.0;
    _seed = 83;
    resetOpacity();
    resetFadeDurations();
    notifyListeners();
  }

  @override
  String buildCode() {
    final args = <String, String>{};
    if (_cellCount != 18) {
      args['cellCount'] = '$_cellCount';
    }
    if (_color.toARGB32() != _kDefColor.toARGB32()) {
      args['color'] = ecFmtColor(_color);
    }
    if (_highlightColor.toARGB32() != _kDefHighlightColor.toARGB32()) {
      args['highlightColor'] = ecFmtColor(_highlightColor);
    }
    if (ecDoubleChanged(_resolution, 22.0)) {
      args['resolution'] = ecFmtDouble(_resolution, 2);
    }
    if (ecDoubleChanged(_speed, 0.7)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (ecDoubleChanged(_intensity, 1.0)) {
      args['intensity'] = ecFmtDouble(_intensity, 2);
    }
    if (_seed != 83) {
      args['seed'] = '$_seed';
    }
    appendOpacityCodeArg(args);
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('caustics', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.caustics(
    cellCount: _cellCount,
    color: _color,
    highlightColor: _highlightColor,
    resolution: _resolution,
    speed: _speed,
    intensity: _intensity,
    seed: _seed,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcCausticsSettings(
    cellCount: _cellCount,
    onCellCountChanged: (v) {
      _cellCount = v;
      notifyListeners();
    },
    color: _color,
    onColorChanged: (v) {
      _color = v;
      notifyListeners();
    },
    highlightColor: _highlightColor,
    onHighlightColorChanged: (v) {
      _highlightColor = v;
      notifyListeners();
    },
    resolution: _resolution,
    onResolutionChanged: (v) {
      _resolution = v;
      notifyListeners();
    },
    speed: _speed,
    onSpeedChanged: (v) {
      _speed = v;
      notifyListeners();
    },
    intensity: _intensity,
    onIntensityChanged: (v) {
      _intensity = v;
      notifyListeners();
    },
    seed: _seed,
    onSeedChanged: (v) {
      _seed = v;
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcCausticsBackdrop].
class const EcCausticsDemo({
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
  State<EcCausticsDemo> createState() => _EcCausticsDemoState();
}

class _EcCausticsDemoState extends State<EcCausticsDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcCausticsDemoModel(),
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
