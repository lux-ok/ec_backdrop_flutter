// ec_birds_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_demo_controls.dart';

const List<Color> _kDefColors = [
  Color(0xD9FFFFFF),
  Color(0xB3E2E8F0),
  Color(0x8CCBD5E1),
];

/// Compact property editor for [EcBirdsBackdrop].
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
        spacing: 10,
        runSpacing: 6,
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
      const SizedBox(height: 6),
      EcDemoPalettePicker(
        label: 'colors',
        colors: colors,
        onChanged: onColorsChanged,
      ),
    ],
  );
}

/// Interactive showcase widget for [EcBirdsBackdrop].
class const EcBirdsDemo({
  super.key,

  /// Whether the floating settings panel starts expanded. Defaults to `false`.
  final bool initialExpanded = false,

  /// Initial preview surface behind the backdrop. Defaults to [EcDemoSurface.dark].
  final EcDemoSurface initialSurface = .dark,
}) extends StatefulWidget {
  @override
  State<EcBirdsDemo> createState() => _EcBirdsDemoState();
}

class _EcBirdsDemoState extends State<EcBirdsDemo> {
  final EcBackdropController _controller = EcBackdropController();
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
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _reset() => setState(() {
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
  });

  String _buildCode() {
    final args = <String, String>{};
    if (_birdCount != 48) args['birdCount'] = '$_birdCount';
    if (!ecColorListEquals(_colors, _kDefColors)) {
      args['colors'] = ecFmtColors(_colors);
    }
    if (_shape != .silhouette) args['shape'] = '.${_shape.name}';
    if (_boundary != .softTurn) args['boundary'] = '.${_boundary.name}';
    if (ecDoubleChanged(_birdSize, 10.0)) {
      args['birdSize'] = ecFmtDouble(_birdSize, 2);
    }
    if (ecDoubleChanged(_speed, 1.0)) args['speed'] = ecFmtDouble(_speed, 2);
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
    if (_seed != 7) args['seed'] = '$_seed';
    return ecFormatBackdropCode('birds', args);
  }

  @override
  Widget build(BuildContext context) => EcBackdropDemoFrame(
    initialExpanded: widget.initialExpanded,
    initialSurface: widget.initialSurface,
    controller: _controller,
    onReset: _reset,
    code: _buildCode(),
    backdrop: EcBackdrop.birds(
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
      controller: _controller,
    ),
    settings: EcBirdsSettings(
      birdCount: _birdCount,
      onBirdCountChanged: (v) => setState(() => _birdCount = v),
      colors: _colors,
      onColorsChanged: (v) => setState(() => _colors = v),
      shape: _shape,
      onShapeChanged: (v) => setState(() => _shape = v),
      boundary: _boundary,
      onBoundaryChanged: (v) => setState(() => _boundary = v),
      birdSize: _birdSize,
      onBirdSizeChanged: (v) => setState(() {
        _birdSize = v;
      }),
      speed: _speed,
      onSpeedChanged: (v) => setState(() {
        _speed = v;
      }),
      flapSpeed: _flapSpeed,
      onFlapSpeedChanged: (v) => setState(() {
        _flapSpeed = v;
      }),
      perceptionRadius: _perceptionRadius,
      onPerceptionRadiusChanged: (v) => setState(() {
        _perceptionRadius = v;
      }),
      separationWeight: _separationWeight,
      onSeparationWeightChanged: (v) => setState(() {
        _separationWeight = v;
      }),
      alignmentWeight: _alignmentWeight,
      onAlignmentWeightChanged: (v) => setState(() {
        _alignmentWeight = v;
      }),
      cohesionWeight: _cohesionWeight,
      onCohesionWeightChanged: (v) => setState(() {
        _cohesionWeight = v;
      }),
      seed: _seed,
      onSeedChanged: (v) => setState(() => _seed = v),
    ),
  );
}
