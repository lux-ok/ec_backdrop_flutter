// ec_bokeh_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const List<Color> _kDefColors = [
  Color(0x3838BDF8),
  Color(0x33F472B6),
  Color(0x33FBBF24),
  Color(0x33A78BFA),
];

/// Responsive property editor for [EcBokehBackdrop].
class const EcBokehSettings({
  super.key,

  /// Current value of `count`.
  required final int count,

  /// Callback invoked when `count` changes.
  required final ValueChanged<int> onCountChanged,

  /// Current value of `colors`.
  required final List<Color> colors,

  /// Callback invoked when `colors` changes.
  required final ValueChanged<List<Color>> onColorsChanged,

  /// Current value of `shape`.
  required final EcBokehShape shape,

  /// Callback invoked when `shape` changes.
  required final ValueChanged<EcBokehShape> onShapeChanged,

  /// Current value of `minRadius`.
  required final double minRadius,

  /// Callback invoked when `minRadius` changes.
  required final ValueChanged<double> onMinRadiusChanged,

  /// Current value of `maxRadius`.
  required final double maxRadius,

  /// Callback invoked when `maxRadius` changes.
  required final ValueChanged<double> onMaxRadiusChanged,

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
            label: 'count',
            value: count.toDouble(),
            min: 1,
            max: 80,
            divisions: 79,
            isInt: true,
            onChanged: (v) => onCountChanged(v.round()),
          ),
          EcDemoChoice<EcBokehShape>(
            label: 'shape',
            value: shape,
            options: const [('circle', .circle), ('hexagon', .hexagon)],
            onChanged: onShapeChanged,
          ),
          EcDemoSlider(
            label: 'minRadius',
            value: minRadius,
            min: 4.0,
            max: 60.0,
            decimals: 1,
            onChanged: onMinRadiusChanged,
          ),
          EcDemoSlider(
            label: 'maxRadius',
            value: maxRadius,
            min: 8.0,
            max: 120.0,
            decimals: 1,
            onChanged: onMaxRadiusChanged,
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
      EcDemoPalettePicker(
        label: 'colors',
        colors: colors,
        onChanged: onColorsChanged,
      ),
    ],
  );
}

/// Reactive demo model for [EcBokehBackdrop].
class EcBokehDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcBokehDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  int _count = 24;
  List<Color> _colors = _kDefColors;
  EcBokehShape _shape = .circle;
  double _minRadius = 18.0;
  double _maxRadius = 56.0;
  double _speed = 0.6;
  int _seed = 101;

  @override
  String get name => 'Bokeh';

  @override
  String get factoryName => 'bokeh';

  @override
  void reset() {
    _count = 24;
    _colors = _kDefColors;
    _shape = .circle;
    _minRadius = 18.0;
    _maxRadius = 56.0;
    _speed = 0.6;
    _seed = 101;
    resetOpacity();
    resetFadeDurations();
    notifyListeners();
  }

  @override
  String buildCode() {
    final args = <String, String>{};
    if (_count != 24) {
      args['count'] = '$_count';
    }
    if (!ecColorListEquals(_colors, _kDefColors)) {
      args['colors'] = ecFmtColors(_colors);
    }
    if (_shape != .circle) {
      args['shape'] = '.${_shape.name}';
    }
    if (ecDoubleChanged(_minRadius, 18.0)) {
      args['minRadius'] = ecFmtDouble(_minRadius, 2);
    }
    if (ecDoubleChanged(_maxRadius, 56.0)) {
      args['maxRadius'] = ecFmtDouble(_maxRadius, 2);
    }
    if (ecDoubleChanged(_speed, 0.6)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (_seed != 101) {
      args['seed'] = '$_seed';
    }
    appendOpacityCodeArg(args);
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('bokeh', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.bokeh(
    count: _count,
    colors: _colors,
    shape: _shape,
    minRadius: _minRadius,
    maxRadius: _maxRadius,
    speed: _speed,
    seed: _seed,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcBokehSettings(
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
    shape: _shape,
    onShapeChanged: (v) {
      _shape = v;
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

/// Interactive showcase widget for [EcBokehBackdrop].
class const EcBokehDemo({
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
  State<EcBokehDemo> createState() => _EcBokehDemoState();
}

class _EcBokehDemoState extends State<EcBokehDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcBokehDemoModel(),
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
