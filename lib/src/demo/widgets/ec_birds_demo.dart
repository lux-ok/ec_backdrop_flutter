// ec_birds_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const List<Color> _kDefColors = [
  Color(0xD9FFFFFF),
  Color(0xB3E2E8F0),
  Color(0x8CCBD5E1),
];

/// Responsive property editor for [EcBirdsBackdrop].
class const EcBirdsSettings({
  super.key,

  /// Current value of `birdCount`.
  required final int birdCount,

  /// Callback invoked when `birdCount` changes.
  required final ValueChanged<int> onBirdCountChanged,

  /// Current value of `colors`.
  required final List<Color> colors,

  /// Callback invoked when `colors` changes.
  required final ValueChanged<List<Color>> onColorsChanged,

  /// Current value of `shape`.
  required final EcBirdShape shape,

  /// Callback invoked when `shape` changes.
  required final ValueChanged<EcBirdShape> onShapeChanged,

  /// Current value of `boundary`.
  required final EcBirdsBoundary boundary,

  /// Callback invoked when `boundary` changes.
  required final ValueChanged<EcBirdsBoundary> onBoundaryChanged,

  /// Current value of `birdSize`.
  required final double birdSize,

  /// Callback invoked when `birdSize` changes.
  required final ValueChanged<double> onBirdSizeChanged,

  /// Current value of `speed`.
  required final double speed,

  /// Callback invoked when `speed` changes.
  required final ValueChanged<double> onSpeedChanged,

  /// Current value of `flapSpeed`.
  required final double flapSpeed,

  /// Callback invoked when `flapSpeed` changes.
  required final ValueChanged<double> onFlapSpeedChanged,

  /// Current value of `perceptionRadius`.
  required final double perceptionRadius,

  /// Callback invoked when `perceptionRadius` changes.
  required final ValueChanged<double> onPerceptionRadiusChanged,

  /// Current value of `separationWeight`.
  required final double separationWeight,

  /// Callback invoked when `separationWeight` changes.
  required final ValueChanged<double> onSeparationWeightChanged,

  /// Current value of `alignmentWeight`.
  required final double alignmentWeight,

  /// Callback invoked when `alignmentWeight` changes.
  required final ValueChanged<double> onAlignmentWeightChanged,

  /// Current value of `cohesionWeight`.
  required final double cohesionWeight,

  /// Callback invoked when `cohesionWeight` changes.
  required final ValueChanged<double> onCohesionWeightChanged,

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
            label: 'birdCount',
            value: birdCount.toDouble(),
            min: 1,
            max: 160,
            divisions: 159,
            isInt: true,
            onChanged: (v) => onBirdCountChanged(v.round()),
          ),
          EcDemoChoice<EcBirdShape>(
            label: 'shape',
            value: shape,
            options: const [
              ('silhouette', .silhouette),
              ('swift', .swift),
              ('origami', .origami),
              ('dart', .dart),
            ],
            onChanged: onShapeChanged,
          ),
          EcDemoChoice<EcBirdsBoundary>(
            label: 'boundary',
            value: boundary,
            options: const [('softTurn', .softTurn), ('wrap', .wrap)],
            onChanged: onBoundaryChanged,
          ),
          EcDemoSlider(
            label: 'birdSize',
            value: birdSize,
            min: 4.0,
            max: 24.0,
            decimals: 1,
            onChanged: onBirdSizeChanged,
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
            label: 'flapSpeed',
            value: flapSpeed,
            min: 0.0,
            max: 20.0,
            decimals: 1,
            onChanged: onFlapSpeedChanged,
          ),
          EcDemoSlider(
            label: 'perceptionRadius',
            value: perceptionRadius,
            min: 24.0,
            max: 160.0,
            decimals: 1,
            onChanged: onPerceptionRadiusChanged,
          ),
          EcDemoSlider(
            label: 'separationWeight',
            value: separationWeight,
            min: 0.0,
            max: 3.0,
            decimals: 2,
            onChanged: onSeparationWeightChanged,
          ),
          EcDemoSlider(
            label: 'alignmentWeight',
            value: alignmentWeight,
            min: 0.0,
            max: 3.0,
            decimals: 2,
            onChanged: onAlignmentWeightChanged,
          ),
          EcDemoSlider(
            label: 'cohesionWeight',
            value: cohesionWeight,
            min: 0.0,
            max: 3.0,
            decimals: 2,
            onChanged: onCohesionWeightChanged,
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

/// Reactive demo model for [EcBirdsBackdrop].
class EcBirdsDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcBirdsDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  int _birdCount = 48;
  List<Color> _colors = _kDefColors;
  EcBirdShape _shape = .silhouette;
  EcBirdsBoundary _boundary = .softTurn;
  double _birdSize = 10.0;
  double _speed = 1.0;
  double _flapSpeed = 8.0;
  double _perceptionRadius = 72.0;
  double _separationWeight = 1.4;
  double _alignmentWeight = 1.0;
  double _cohesionWeight = 0.85;
  int _seed = 7;

  @override
  String get name => 'Birds';

  @override
  String get factoryName => 'birds';

  @override
  void reset() {
    _birdCount = 48;
    _colors = _kDefColors;
    _shape = .silhouette;
    _boundary = .softTurn;
    _birdSize = 10.0;
    _speed = 1.0;
    _flapSpeed = 8.0;
    _perceptionRadius = 72.0;
    _separationWeight = 1.4;
    _alignmentWeight = 1.0;
    _cohesionWeight = 0.85;
    _seed = 7;
    resetOpacity();
    resetFadeDurations();
    notifyListeners();
  }

  @override
  String buildCode() {
    final args = <String, String>{};
    if (_birdCount != 48) {
      args['birdCount'] = '$_birdCount';
    }
    if (!ecColorListEquals(_colors, _kDefColors)) {
      args['colors'] = ecFmtColors(_colors);
    }
    if (_shape != .silhouette) {
      args['shape'] = '.${_shape.name}';
    }
    if (_boundary != .softTurn) {
      args['boundary'] = '.${_boundary.name}';
    }
    if (ecDoubleChanged(_birdSize, 10.0)) {
      args['birdSize'] = ecFmtDouble(_birdSize, 2);
    }
    if (ecDoubleChanged(_speed, 1.0)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (ecDoubleChanged(_flapSpeed, 8.0)) {
      args['flapSpeed'] = ecFmtDouble(_flapSpeed, 2);
    }
    if (ecDoubleChanged(_perceptionRadius, 72.0)) {
      args['perceptionRadius'] = ecFmtDouble(_perceptionRadius, 2);
    }
    if (ecDoubleChanged(_separationWeight, 1.4)) {
      args['separationWeight'] = ecFmtDouble(_separationWeight, 2);
    }
    if (ecDoubleChanged(_alignmentWeight, 1.0)) {
      args['alignmentWeight'] = ecFmtDouble(_alignmentWeight, 2);
    }
    if (ecDoubleChanged(_cohesionWeight, 0.85)) {
      args['cohesionWeight'] = ecFmtDouble(_cohesionWeight, 2);
    }
    if (_seed != 7) {
      args['seed'] = '$_seed';
    }
    appendOpacityCodeArg(args);
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('birds', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.birds(
    birdCount: _birdCount,
    colors: _colors,
    shape: _shape,
    boundary: _boundary,
    birdSize: _birdSize,
    speed: _speed,
    flapSpeed: _flapSpeed,
    perceptionRadius: _perceptionRadius,
    separationWeight: _separationWeight,
    alignmentWeight: _alignmentWeight,
    cohesionWeight: _cohesionWeight,
    seed: _seed,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcBirdsSettings(
    birdCount: _birdCount,
    onBirdCountChanged: (v) {
      _birdCount = v;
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
    boundary: _boundary,
    onBoundaryChanged: (v) {
      _boundary = v;
      notifyListeners();
    },
    birdSize: _birdSize,
    onBirdSizeChanged: (v) {
      _birdSize = v;
      notifyListeners();
    },
    speed: _speed,
    onSpeedChanged: (v) {
      _speed = v;
      notifyListeners();
    },
    flapSpeed: _flapSpeed,
    onFlapSpeedChanged: (v) {
      _flapSpeed = v;
      notifyListeners();
    },
    perceptionRadius: _perceptionRadius,
    onPerceptionRadiusChanged: (v) {
      _perceptionRadius = v;
      notifyListeners();
    },
    separationWeight: _separationWeight,
    onSeparationWeightChanged: (v) {
      _separationWeight = v;
      notifyListeners();
    },
    alignmentWeight: _alignmentWeight,
    onAlignmentWeightChanged: (v) {
      _alignmentWeight = v;
      notifyListeners();
    },
    cohesionWeight: _cohesionWeight,
    onCohesionWeightChanged: (v) {
      _cohesionWeight = v;
      notifyListeners();
    },
    seed: _seed,
    onSeedChanged: (v) {
      _seed = v;
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcBirdsBackdrop].
class const EcBirdsDemo({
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
  State<EcBirdsDemo> createState() => _EcBirdsDemoState();
}

class _EcBirdsDemoState extends State<EcBirdsDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcBirdsDemoModel(),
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
