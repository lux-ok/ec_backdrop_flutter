// ec_warp_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const List<Color> _kDefColors = [
  Color(0xE6FFFFFF),
  Color(0xCC93C5FD),
  Color(0xB3C4B5FD),
];

/// Responsive property editor for [EcWarpBackdrop].
class const EcWarpSettings({
  super.key,

  /// Current value of `starCount`.
  required final int starCount,

  /// Callback invoked when `starCount` changes.
  required final ValueChanged<int> onStarCountChanged,

  /// Current value of `colors`.
  required final List<Color> colors,

  /// Callback invoked when `colors` changes.
  required final ValueChanged<List<Color>> onColorsChanged,

  /// Current value of `speed`.
  required final double speed,

  /// Callback invoked when `speed` changes.
  required final ValueChanged<double> onSpeedChanged,

  /// Current value of `streakLength`.
  required final double streakLength,

  /// Callback invoked when `streakLength` changes.
  required final ValueChanged<double> onStreakLengthChanged,

  /// Current value of `strokeWidth`.
  required final double strokeWidth,

  /// Callback invoked when `strokeWidth` changes.
  required final ValueChanged<double> onStrokeWidthChanged,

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
            min: 20,
            max: 240,
            divisions: 220,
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
            label: 'streakLength',
            value: streakLength,
            min: 0.2,
            max: 3.0,
            decimals: 2,
            onChanged: onStreakLengthChanged,
          ),
          EcDemoSlider(
            label: 'strokeWidth',
            value: strokeWidth,
            min: 0.5,
            max: 4.0,
            decimals: 2,
            onChanged: onStrokeWidthChanged,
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

/// Reactive demo model for [EcWarpBackdrop].
class EcWarpDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcWarpDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  int _starCount = 110;
  List<Color> _colors = _kDefColors;
  double _speed = 1.0;
  double _streakLength = 1.0;
  double _strokeWidth = 1.5;
  int _seed = 131;

  @override
  String get name => 'Warp';

  @override
  String get factoryName => 'warp';

  @override
  void reset() {
    _starCount = 110;
    _colors = _kDefColors;
    _speed = 1.0;
    _streakLength = 1.0;
    _strokeWidth = 1.5;
    _seed = 131;
    resetOpacity();
    resetFadeDurations();
    notifyListeners();
  }

  @override
  String buildCode() {
    final args = <String, String>{};
    if (_starCount != 110) {
      args['starCount'] = '$_starCount';
    }
    if (!ecColorListEquals(_colors, _kDefColors)) {
      args['colors'] = ecFmtColors(_colors);
    }
    if (ecDoubleChanged(_speed, 1.0)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (ecDoubleChanged(_streakLength, 1.0)) {
      args['streakLength'] = ecFmtDouble(_streakLength, 2);
    }
    if (ecDoubleChanged(_strokeWidth, 1.5)) {
      args['strokeWidth'] = ecFmtDouble(_strokeWidth, 2);
    }
    if (_seed != 131) {
      args['seed'] = '$_seed';
    }
    appendOpacityCodeArg(args);
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('warp', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.warp(
    starCount: _starCount,
    colors: _colors,
    speed: _speed,
    streakLength: _streakLength,
    strokeWidth: _strokeWidth,
    seed: _seed,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcWarpSettings(
    starCount: _starCount,
    onStarCountChanged: (v) {
      _starCount = v;
      notifyListeners();
    },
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
    streakLength: _streakLength,
    onStreakLengthChanged: (v) {
      _streakLength = v;
      notifyListeners();
    },
    strokeWidth: _strokeWidth,
    onStrokeWidthChanged: (v) {
      _strokeWidth = v;
      notifyListeners();
    },
    seed: _seed,
    onSeedChanged: (v) {
      _seed = v;
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcWarpBackdrop].
class const EcWarpDemo({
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
  State<EcWarpDemo> createState() => _EcWarpDemoState();
}

class _EcWarpDemoState extends State<EcWarpDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcWarpDemoModel(),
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
