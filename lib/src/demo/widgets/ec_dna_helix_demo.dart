// ec_dna_helix_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const Color _kDefStrandColorA = Color(0xCC38BDF8);
const Color _kDefStrandColorB = Color(0xCCF472B6);
const Color _kDefRungColor = Color(0x55E2E8F0);

/// Responsive property editor for [EcDnaHelixBackdrop].
class const EcDnaHelixSettings({
  super.key,

  /// Current value of `strandColorA`.
  required final Color strandColorA,

  /// Callback invoked when `strandColorA` changes.
  required final ValueChanged<Color> onStrandColorAChanged,

  /// Current value of `strandColorB`.
  required final Color strandColorB,

  /// Callback invoked when `strandColorB` changes.
  required final ValueChanged<Color> onStrandColorBChanged,

  /// Current value of `rungColor`.
  required final Color rungColor,

  /// Callback invoked when `rungColor` changes.
  required final ValueChanged<Color> onRungColorChanged,

  /// Current value of `pairCount`.
  required final int pairCount,

  /// Callback invoked when `pairCount` changes.
  required final ValueChanged<int> onPairCountChanged,

  /// Current value of `turns`.
  required final double turns,

  /// Callback invoked when `turns` changes.
  required final ValueChanged<double> onTurnsChanged,

  /// Current value of `amplitude`.
  required final double amplitude,

  /// Callback invoked when `amplitude` changes.
  required final ValueChanged<double> onAmplitudeChanged,

  /// Current value of `nodeRadius`.
  required final double nodeRadius,

  /// Callback invoked when `nodeRadius` changes.
  required final ValueChanged<double> onNodeRadiusChanged,

  /// Current value of `speed`.
  required final double speed,

  /// Callback invoked when `speed` changes.
  required final ValueChanged<double> onSpeedChanged,

  /// Current value of `axis`.
  required final Axis axis,

  /// Callback invoked when `axis` changes.
  required final ValueChanged<Axis> onAxisChanged,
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
            label: 'pairCount',
            value: pairCount.toDouble(),
            min: 4,
            max: 48,
            divisions: 44,
            isInt: true,
            onChanged: (v) => onPairCountChanged(v.round()),
          ),
          EcDemoSlider(
            label: 'turns',
            value: turns,
            min: 0.5,
            max: 5.0,
            decimals: 2,
            onChanged: onTurnsChanged,
          ),
          EcDemoSlider(
            label: 'amplitude',
            value: amplitude,
            min: 0.05,
            max: 0.48,
            decimals: 2,
            onChanged: onAmplitudeChanged,
          ),
          EcDemoSlider(
            label: 'nodeRadius',
            value: nodeRadius,
            min: 1.5,
            max: 10.0,
            decimals: 1,
            onChanged: onNodeRadiusChanged,
          ),
          EcDemoSlider(
            label: 'speed',
            value: speed,
            min: 0.0,
            max: 4.0,
            decimals: 2,
            onChanged: onSpeedChanged,
          ),
          EcDemoChoice<Axis>(
            label: 'axis',
            value: axis,
            options: const [
              ('vertical', .vertical),
              ('horizontal', .horizontal),
            ],
            onChanged: onAxisChanged,
          ),
        ],
      ),
      const SizedBox(height: 10),
      EcDemoColorPicker(
        label: 'strandColorA',
        color: strandColorA,
        onChanged: onStrandColorAChanged,
      ),
      const SizedBox(height: 10),
      EcDemoColorPicker(
        label: 'strandColorB',
        color: strandColorB,
        onChanged: onStrandColorBChanged,
      ),
      const SizedBox(height: 10),
      EcDemoColorPicker(
        label: 'rungColor',
        color: rungColor,
        onChanged: onRungColorChanged,
      ),
    ],
  );
}

/// Reactive demo model for [EcDnaHelixBackdrop].
class EcDnaHelixDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcDnaHelixDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  Color _strandColorA = _kDefStrandColorA;
  Color _strandColorB = _kDefStrandColorB;
  Color _rungColor = _kDefRungColor;
  int _pairCount = 22;
  double _turns = 2.2;
  double _amplitude = 0.18;
  double _nodeRadius = 4.2;
  double _speed = 1.2;
  Axis _axis = .vertical;

  @override
  String get name => 'DNA Helix';

  @override
  String get factoryName => 'dnaHelix';

  @override
  void reset() {
    _strandColorA = _kDefStrandColorA;
    _strandColorB = _kDefStrandColorB;
    _rungColor = _kDefRungColor;
    _pairCount = 22;
    _turns = 2.2;
    _amplitude = 0.18;
    _nodeRadius = 4.2;
    _speed = 1.2;
    _axis = .vertical;
    resetOpacity();
    resetFadeDurations();
    notifyListeners();
  }

  @override
  String buildCode() {
    final args = <String, String>{};
    if (_strandColorA.toARGB32() != _kDefStrandColorA.toARGB32()) {
      args['strandColorA'] = ecFmtColor(_strandColorA);
    }
    if (_strandColorB.toARGB32() != _kDefStrandColorB.toARGB32()) {
      args['strandColorB'] = ecFmtColor(_strandColorB);
    }
    if (_rungColor.toARGB32() != _kDefRungColor.toARGB32()) {
      args['rungColor'] = ecFmtColor(_rungColor);
    }
    if (_pairCount != 22) {
      args['pairCount'] = '$_pairCount';
    }
    if (ecDoubleChanged(_turns, 2.2)) {
      args['turns'] = ecFmtDouble(_turns, 2);
    }
    if (ecDoubleChanged(_amplitude, 0.18)) {
      args['amplitude'] = ecFmtDouble(_amplitude, 2);
    }
    if (ecDoubleChanged(_nodeRadius, 4.2)) {
      args['nodeRadius'] = ecFmtDouble(_nodeRadius, 2);
    }
    if (ecDoubleChanged(_speed, 1.2)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (_axis != .vertical) {
      args['axis'] = '.${_axis.name}';
    }
    appendOpacityCodeArg(args);
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('dnaHelix', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.dnaHelix(
    strandColorA: _strandColorA,
    strandColorB: _strandColorB,
    rungColor: _rungColor,
    pairCount: _pairCount,
    turns: _turns,
    amplitude: _amplitude,
    nodeRadius: _nodeRadius,
    speed: _speed,
    axis: _axis,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcDnaHelixSettings(
    strandColorA: _strandColorA,
    onStrandColorAChanged: (v) {
      _strandColorA = v;
      notifyListeners();
    },
    strandColorB: _strandColorB,
    onStrandColorBChanged: (v) {
      _strandColorB = v;
      notifyListeners();
    },
    rungColor: _rungColor,
    onRungColorChanged: (v) {
      _rungColor = v;
      notifyListeners();
    },
    pairCount: _pairCount,
    onPairCountChanged: (v) {
      _pairCount = v;
      notifyListeners();
    },
    turns: _turns,
    onTurnsChanged: (v) {
      _turns = v;
      notifyListeners();
    },
    amplitude: _amplitude,
    onAmplitudeChanged: (v) {
      _amplitude = v;
      notifyListeners();
    },
    nodeRadius: _nodeRadius,
    onNodeRadiusChanged: (v) {
      _nodeRadius = v;
      notifyListeners();
    },
    speed: _speed,
    onSpeedChanged: (v) {
      _speed = v;
      notifyListeners();
    },
    axis: _axis,
    onAxisChanged: (v) {
      _axis = v;
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcDnaHelixBackdrop].
class const EcDnaHelixDemo({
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
  State<EcDnaHelixDemo> createState() => _EcDnaHelixDemoState();
}

class _EcDnaHelixDemoState extends State<EcDnaHelixDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcDnaHelixDemoModel(),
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
