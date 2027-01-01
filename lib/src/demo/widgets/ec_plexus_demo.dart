// ec_plexus_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const Color _kDefNodeColor = Color(0xCC93C5FD);
const Color _kDefLineColor = Color(0x8838BDF8);

/// Responsive property editor for [EcPlexusBackdrop].
class const EcPlexusSettings({
  super.key,

  /// Current value of `nodeCount`.
  required final int nodeCount,

  /// Callback invoked when `nodeCount` changes.
  required final ValueChanged<int> onNodeCountChanged,

  /// Current value of `maxDistance`.
  required final double maxDistance,

  /// Callback invoked when `maxDistance` changes.
  required final ValueChanged<double> onMaxDistanceChanged,

  /// Current value of `nodeColor`.
  required final Color nodeColor,

  /// Callback invoked when `nodeColor` changes.
  required final ValueChanged<Color> onNodeColorChanged,

  /// Current value of `lineColor`.
  required final Color lineColor,

  /// Callback invoked when `lineColor` changes.
  required final ValueChanged<Color> onLineColorChanged,

  /// Current value of `nodeRadius`.
  required final double nodeRadius,

  /// Callback invoked when `nodeRadius` changes.
  required final ValueChanged<double> onNodeRadiusChanged,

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
            label: 'nodeCount',
            value: nodeCount.toDouble(),
            min: 5,
            max: 120,
            divisions: 115,
            isInt: true,
            onChanged: (v) => onNodeCountChanged(v.round()),
          ),
          EcDemoSlider(
            label: 'maxDistance',
            value: maxDistance,
            min: 40.0,
            max: 220.0,
            decimals: 1,
            onChanged: onMaxDistanceChanged,
          ),
          EcDemoSlider(
            label: 'nodeRadius',
            value: nodeRadius,
            min: 1.0,
            max: 6.0,
            decimals: 2,
            onChanged: onNodeRadiusChanged,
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
        label: 'nodeColor',
        color: nodeColor,
        onChanged: onNodeColorChanged,
      ),
      const SizedBox(height: 10),
      EcDemoColorPicker(
        label: 'lineColor',
        color: lineColor,
        onChanged: onLineColorChanged,
      ),
    ],
  );
}

/// Reactive demo model for [EcPlexusBackdrop].
class EcPlexusDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcPlexusDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  int _nodeCount = 55;
  double _maxDistance = 110.0;
  Color _nodeColor = _kDefNodeColor;
  Color _lineColor = _kDefLineColor;
  double _nodeRadius = 2.2;
  double _strokeWidth = 1.0;
  double _speed = 1.0;
  int _seed = 41;

  @override
  String get name => 'Plexus';

  @override
  String get factoryName => 'plexus';

  @override
  void reset() {
    _nodeCount = 55;
    _maxDistance = 110.0;
    _nodeColor = _kDefNodeColor;
    _lineColor = _kDefLineColor;
    _nodeRadius = 2.2;
    _strokeWidth = 1.0;
    _speed = 1.0;
    _seed = 41;
    resetOpacity();
    resetFadeDurations();
    notifyListeners();
  }

  @override
  String buildCode() {
    final args = <String, String>{};
    if (_nodeCount != 55) {
      args['nodeCount'] = '$_nodeCount';
    }
    if (ecDoubleChanged(_maxDistance, 110.0)) {
      args['maxDistance'] = ecFmtDouble(_maxDistance, 2);
    }
    if (_nodeColor.toARGB32() != _kDefNodeColor.toARGB32()) {
      args['nodeColor'] = ecFmtColor(_nodeColor);
    }
    if (_lineColor.toARGB32() != _kDefLineColor.toARGB32()) {
      args['lineColor'] = ecFmtColor(_lineColor);
    }
    if (ecDoubleChanged(_nodeRadius, 2.2)) {
      args['nodeRadius'] = ecFmtDouble(_nodeRadius, 2);
    }
    if (ecDoubleChanged(_strokeWidth, 1.0)) {
      args['strokeWidth'] = ecFmtDouble(_strokeWidth, 2);
    }
    if (ecDoubleChanged(_speed, 1.0)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (_seed != 41) {
      args['seed'] = '$_seed';
    }
    appendOpacityCodeArg(args);
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('plexus', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.plexus(
    nodeCount: _nodeCount,
    maxDistance: _maxDistance,
    nodeColor: _nodeColor,
    lineColor: _lineColor,
    nodeRadius: _nodeRadius,
    strokeWidth: _strokeWidth,
    speed: _speed,
    seed: _seed,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcPlexusSettings(
    nodeCount: _nodeCount,
    onNodeCountChanged: (v) {
      _nodeCount = v;
      notifyListeners();
    },
    maxDistance: _maxDistance,
    onMaxDistanceChanged: (v) {
      _maxDistance = v;
      notifyListeners();
    },
    nodeColor: _nodeColor,
    onNodeColorChanged: (v) {
      _nodeColor = v;
      notifyListeners();
    },
    lineColor: _lineColor,
    onLineColorChanged: (v) {
      _lineColor = v;
      notifyListeners();
    },
    nodeRadius: _nodeRadius,
    onNodeRadiusChanged: (v) {
      _nodeRadius = v;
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

/// Interactive showcase widget for [EcPlexusBackdrop].
class const EcPlexusDemo({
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
  State<EcPlexusDemo> createState() => _EcPlexusDemoState();
}

class _EcPlexusDemoState extends State<EcPlexusDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcPlexusDemoModel(),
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
