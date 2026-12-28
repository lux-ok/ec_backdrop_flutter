// ec_dna_helix_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_demo_controls.dart';

const Color _kDefStrandColorA = Color(0xCC38BDF8);
const Color _kDefStrandColorB = Color(0xCCF472B6);
const Color _kDefRungColor = Color(0x55E2E8F0);

/// Compact property editor for [EcDnaHelixBackdrop].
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
        spacing: 10,
        runSpacing: 6,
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
      const SizedBox(height: 6),
      EcDemoColorPicker(
        label: 'strandColorA',
        color: strandColorA,
        onChanged: onStrandColorAChanged,
      ),
      const SizedBox(height: 6),
      EcDemoColorPicker(
        label: 'strandColorB',
        color: strandColorB,
        onChanged: onStrandColorBChanged,
      ),
      const SizedBox(height: 6),
      EcDemoColorPicker(
        label: 'rungColor',
        color: rungColor,
        onChanged: onRungColorChanged,
      ),
    ],
  );
}

/// Interactive showcase widget for [EcDnaHelixBackdrop].
class const EcDnaHelixDemo({
  super.key,

  /// Whether the floating settings panel starts expanded. Defaults to `false`.
  final bool initialExpanded = false,

  /// Initial preview surface behind the backdrop. Defaults to [EcDemoSurface.dark].
  final EcDemoSurface initialSurface = .dark,
}) extends StatefulWidget {
  @override
  State<EcDnaHelixDemo> createState() => _EcDnaHelixDemoState();
}

class _EcDnaHelixDemoState extends State<EcDnaHelixDemo> {
  final EcBackdropController _controller = EcBackdropController();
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
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _reset() => setState(() {
    _strandColorA = _kDefStrandColorA;
    _strandColorB = _kDefStrandColorB;
    _rungColor = _kDefRungColor;
    _pairCount = 22;
    _turns = 2.2;
    _amplitude = 0.18;
    _nodeRadius = 4.2;
    _speed = 1.2;
    _axis = .vertical;
  });

  String _buildCode() {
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
    if (_pairCount != 22) args['pairCount'] = '$_pairCount';
    if (ecDoubleChanged(_turns, 2.2)) args['turns'] = ecFmtDouble(_turns, 2);
    if (ecDoubleChanged(_amplitude, 0.18)) {
      args['amplitude'] = ecFmtDouble(_amplitude, 2);
    }
    if (ecDoubleChanged(_nodeRadius, 4.2)) {
      args['nodeRadius'] = ecFmtDouble(_nodeRadius, 2);
    }
    if (ecDoubleChanged(_speed, 1.2)) args['speed'] = ecFmtDouble(_speed, 2);
    if (_axis != .vertical) args['axis'] = '.${_axis.name}';
    return ecFormatBackdropCode('dnaHelix', args);
  }

  @override
  Widget build(BuildContext context) => EcBackdropDemoFrame(
    initialExpanded: widget.initialExpanded,
    initialSurface: widget.initialSurface,
    controller: _controller,
    onReset: _reset,
    code: _buildCode(),
    backdrop: EcBackdrop.dnaHelix(
      strandColorA: _strandColorA,
      strandColorB: _strandColorB,
      rungColor: _rungColor,
      pairCount: _pairCount,
      turns: _turns,
      amplitude: _amplitude,
      nodeRadius: _nodeRadius,
      speed: _speed,
      axis: _axis,
      controller: _controller,
    ),
    settings: EcDnaHelixSettings(
      strandColorA: _strandColorA,
      onStrandColorAChanged: (v) => setState(() => _strandColorA = v),
      strandColorB: _strandColorB,
      onStrandColorBChanged: (v) => setState(() => _strandColorB = v),
      rungColor: _rungColor,
      onRungColorChanged: (v) => setState(() => _rungColor = v),
      pairCount: _pairCount,
      onPairCountChanged: (v) => setState(() => _pairCount = v),
      turns: _turns,
      onTurnsChanged: (v) => setState(() {
        _turns = v;
      }),
      amplitude: _amplitude,
      onAmplitudeChanged: (v) => setState(() {
        _amplitude = v;
      }),
      nodeRadius: _nodeRadius,
      onNodeRadiusChanged: (v) => setState(() {
        _nodeRadius = v;
      }),
      speed: _speed,
      onSpeedChanged: (v) => setState(() {
        _speed = v;
      }),
      axis: _axis,
      onAxisChanged: (v) => setState(() => _axis = v),
    ),
  );
}
