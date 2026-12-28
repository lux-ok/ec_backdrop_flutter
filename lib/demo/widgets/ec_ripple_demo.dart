// ec_ripple_demo.dart

import 'package:material_ui/material_ui.dart';

import '../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_demo_controls.dart';

const Color _kDefColor = Color(0x55FFFFFF);

/// Compact property editor for [EcRippleBackdrop].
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
        spacing: 10,
        runSpacing: 6,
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
      const SizedBox(height: 6),
      EcDemoColorPicker(
        label: 'color',
        color: color,
        onChanged: onColorChanged,
      ),
    ],
  );
}

/// Interactive showcase widget for [EcRippleBackdrop].
class const EcRippleDemo({
  super.key,

  /// Whether the floating settings panel starts expanded. Defaults to `false`.
  final bool initialExpanded = false,

  /// Initial preview surface behind the backdrop. Defaults to [EcDemoSurface.dark].
  final EcDemoSurface initialSurface = .dark,
}) extends StatefulWidget {
  @override
  State<EcRippleDemo> createState() => _EcRippleDemoState();
}

class _EcRippleDemoState extends State<EcRippleDemo> {
  final EcBackdropController _controller = EcBackdropController();
  Color _color = _kDefColor;
  Alignment _center = Alignment.center;
  int _ringCount = 4;
  double _strokeWidth = 1.5;
  double _speed = 0.35;
  bool _fill = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _reset() => setState(() {
    _color = _kDefColor;
    _center = Alignment.center;
    _ringCount = 4;
    _strokeWidth = 1.5;
    _speed = 0.35;
    _fill = false;
  });

  String _buildCode() {
    final args = <String, String>{};
    if (_color.toARGB32() != _kDefColor.toARGB32()) {
      args['color'] = ecFmtColor(_color);
    }
    if (_center != Alignment.center) args['center'] = ecFmtAlignment(_center);
    if (_ringCount != 4) args['ringCount'] = '$_ringCount';
    if (ecDoubleChanged(_strokeWidth, 1.5)) {
      args['strokeWidth'] = ecFmtDouble(_strokeWidth, 2);
    }
    if (ecDoubleChanged(_speed, 0.35)) args['speed'] = ecFmtDouble(_speed, 2);
    if (_fill != false) args['fill'] = '$_fill';
    return ecFormatBackdropCode('ripple', args);
  }

  @override
  Widget build(BuildContext context) => EcBackdropDemoFrame(
    initialExpanded: widget.initialExpanded,
    initialSurface: widget.initialSurface,
    controller: _controller,
    onReset: _reset,
    code: _buildCode(),
    backdrop: EcBackdrop.ripple(
      color: _color,
      center: _center,
      ringCount: _ringCount,
      strokeWidth: _strokeWidth,
      speed: _speed,
      fill: _fill,
      controller: _controller,
    ),
    settings: EcRippleSettings(
      color: _color,
      onColorChanged: (v) => setState(() => _color = v),
      center: _center,
      onCenterChanged: (v) => setState(() => _center = v),
      ringCount: _ringCount,
      onRingCountChanged: (v) => setState(() => _ringCount = v),
      strokeWidth: _strokeWidth,
      onStrokeWidthChanged: (v) => setState(() {
        _strokeWidth = v;
      }),
      speed: _speed,
      onSpeedChanged: (v) => setState(() {
        _speed = v;
      }),
      fill: _fill,
      onFillChanged: (v) => setState(() => _fill = v),
    ),
  );
}
