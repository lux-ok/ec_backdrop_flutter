// ec_ripple_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const Color _kDefColor = Color(0x55FFFFFF);

/// Responsive property editor for [EcRippleBackdrop].
class const EcRippleSettings({
  super.key,

  /// Current value of `color`.
  required final Color color,

  /// Callback invoked when `color` changes.
  required final ValueChanged<Color> onColorChanged,

  /// Current value of `center`.
  required final Alignment center,

  /// Callback invoked when `center` changes.
  required final ValueChanged<Alignment> onCenterChanged,

  /// Current value of `ringCount`.
  required final int ringCount,

  /// Callback invoked when `ringCount` changes.
  required final ValueChanged<int> onRingCountChanged,

  /// Current value of `strokeWidth`.
  required final double strokeWidth,

  /// Callback invoked when `strokeWidth` changes.
  required final ValueChanged<double> onStrokeWidthChanged,

  /// Current value of `speed`.
  required final double speed,

  /// Callback invoked when `speed` changes.
  required final ValueChanged<double> onSpeedChanged,

  /// Current value of `fill`.
  required final bool fill,

  /// Callback invoked when `fill` changes.
  required final ValueChanged<bool> onFillChanged,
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
          EcDemoChoice<Alignment>(
            label: 'center',
            value: center,
            options: kEcDemoAlignments,
            onChanged: onCenterChanged,
          ),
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
            label: 'strokeWidth',
            value: strokeWidth,
            min: 0.5,
            max: 5.0,
            decimals: 2,
            onChanged: onStrokeWidthChanged,
          ),
          EcDemoSlider(
            label: 'speed',
            value: speed,
            min: 0.0,
            max: 2.0,
            decimals: 2,
            onChanged: onSpeedChanged,
          ),
          EcDemoSwitch(label: 'fill', value: fill, onChanged: onFillChanged),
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

/// Reactive demo model for [EcRippleBackdrop].
class EcRippleDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcRippleDemoModel({EcBackdropController? controller})
    : super(
        controller: controller ?? EcBackdropController(),
        ownsController: controller == null,
      );

  Color _color = _kDefColor;
  Alignment _center = Alignment.center;
  int _ringCount = 4;
  double _strokeWidth = 1.5;
  double _speed = 0.35;
  bool _fill = false;

  @override
  String get name => 'Ripple';

  @override
  String get factoryName => 'ripple';

  @override
  void reset() {
    _color = _kDefColor;
    _center = Alignment.center;
    _ringCount = 4;
    _strokeWidth = 1.5;
    _speed = 0.35;
    _fill = false;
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
    if (_center != Alignment.center) {
      args['center'] = ecFmtAlignment(_center);
    }
    if (_ringCount != 4) {
      args['ringCount'] = '$_ringCount';
    }
    if (ecDoubleChanged(_strokeWidth, 1.5)) {
      args['strokeWidth'] = ecFmtDouble(_strokeWidth, 2);
    }
    if (ecDoubleChanged(_speed, 0.35)) {
      args['speed'] = ecFmtDouble(_speed, 2);
    }
    if (_fill != false) {
      args['fill'] = '$_fill';
    }
    appendOpacityCodeArg(args);
    appendFadeCodeArgs(args);
    return ecFormatBackdropCode('ripple', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.ripple(
    color: _color,
    center: _center,
    ringCount: _ringCount,
    strokeWidth: _strokeWidth,
    speed: _speed,
    fill: _fill,
    controller: controller,
    fadeInDuration: fadeInDuration,
    fadeOutDuration: fadeOutDuration,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcRippleSettings(
    color: _color,
    onColorChanged: (v) {
      _color = v;
      notifyListeners();
    },
    center: _center,
    onCenterChanged: (v) {
      _center = v;
      notifyListeners();
    },
    ringCount: _ringCount,
    onRingCountChanged: (v) {
      _ringCount = v;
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
    fill: _fill,
    onFillChanged: (v) {
      _fill = v;
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcRippleBackdrop].
class const EcRippleDemo({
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
  State<EcRippleDemo> createState() => _EcRippleDemoState();
}

class _EcRippleDemoState extends State<EcRippleDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcRippleDemoModel(),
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
