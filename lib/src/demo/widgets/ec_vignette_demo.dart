// ec_vignette_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const Color _kDefColor = Color(0xA6000000);

/// Responsive property editor for [EcVignetteBackdrop].
class const EcVignetteSettings({
  super.key,

  /// Current value of `color`.
  required final Color color,

  /// Callback invoked when `color` changes.
  required final ValueChanged<Color> onColorChanged,

  /// Current value of `center`.
  required final Alignment center,

  /// Callback invoked when `center` changes.
  required final ValueChanged<Alignment> onCenterChanged,

  /// Current value of `radius`.
  required final double radius,

  /// Callback invoked when `radius` changes.
  required final ValueChanged<double> onRadiusChanged,

  /// Current value of `innerStop`.
  required final double innerStop,

  /// Callback invoked when `innerStop` changes.
  required final ValueChanged<double> onInnerStopChanged,

  /// Current value of `outerStop`.
  required final double outerStop,

  /// Callback invoked when `outerStop` changes.
  required final ValueChanged<double> onOuterStopChanged,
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
            label: 'radius',
            value: radius,
            min: 0.3,
            max: 2.0,
            decimals: 2,
            onChanged: onRadiusChanged,
          ),
          EcDemoSlider(
            label: 'innerStop',
            value: innerStop,
            min: 0.0,
            max: 1.0,
            decimals: 2,
            onChanged: onInnerStopChanged,
          ),
          EcDemoSlider(
            label: 'outerStop',
            value: outerStop,
            min: 0.0,
            max: 1.0,
            decimals: 2,
            onChanged: onOuterStopChanged,
          ),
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

/// Reactive demo model for [EcVignetteBackdrop].
class EcVignetteDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcVignetteDemoModel();

  Color _color = _kDefColor;
  Alignment _center = Alignment.center;
  double _radius = 1.0;
  double _innerStop = 0.35;
  double _outerStop = 1.0;

  @override
  String get name => 'Vignette';

  @override
  String get factoryName => 'vignette';

  @override
  Brightness get recommendedBrightness => .light;

  @override
  void reset() {
    _color = _kDefColor;
    _center = Alignment.center;
    _radius = 1.0;
    _innerStop = 0.35;
    _outerStop = 1.0;
    resetOpacity();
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
    if (ecDoubleChanged(_radius, 1.0)) {
      args['radius'] = ecFmtDouble(_radius, 2);
    }
    if (ecDoubleChanged(_innerStop, 0.35)) {
      args['innerStop'] = ecFmtDouble(_innerStop, 2);
    }
    if (ecDoubleChanged(_outerStop, 1.0)) {
      args['outerStop'] = ecFmtDouble(_outerStop, 2);
    }
    appendOpacityCodeArg(args);
    return ecFormatBackdropCode('vignette', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.vignette(
    color: _color,
    center: _center,
    radius: _radius,
    innerStop: _innerStop,
    outerStop: _outerStop,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcVignetteSettings(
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
    radius: _radius,
    onRadiusChanged: (v) {
      _radius = v;
      notifyListeners();
    },
    innerStop: _innerStop,
    onInnerStopChanged: (v) {
      _innerStop = v;
      if (_outerStop < v) {
        _outerStop = v;
      }
      notifyListeners();
    },
    outerStop: _outerStop,
    onOuterStopChanged: (v) {
      _outerStop = v;
      if (_innerStop > v) {
        _innerStop = v;
      }
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcVignetteBackdrop].
class const EcVignetteDemo({
  super.key,

  /// Whether the floating settings panel starts expanded. Defaults to `false`.
  final bool initialExpanded = false,

  /// Initial Day/Night brightness behind the backdrop. Defaults to
  /// [Brightness.light].
  final Brightness initialBrightness = .light,

  /// Whether the transparent contrast grid pattern is shown initially.
  /// Defaults to `false`.
  final bool initialShowPattern = false,
}) extends StatefulWidget {
  @override
  State<EcVignetteDemo> createState() => _EcVignetteDemoState();
}

class _EcVignetteDemoState extends State<EcVignetteDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcVignetteDemoModel(),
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
