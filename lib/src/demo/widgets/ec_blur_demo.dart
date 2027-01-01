// ec_blur_demo.dart

import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../flutter_ec_backdrop.dart';
import '../ec_backdrop_demo_frame.dart';
import '../ec_backdrop_demo_model.dart';
import '../ec_demo_controls.dart';

const Color _kDefTint = Color(0x330F172A);

/// Responsive property editor for [EcBlurBackdrop].
class const EcBlurSettings({
  super.key,

  /// Current horizontal blur sigma.
  required final double sigmaX,

  /// Callback invoked when [sigmaX] changes.
  required final ValueChanged<double> onSigmaXChanged,

  /// Whether a custom vertical blur sigma overrides [sigmaX].
  required final bool useCustomSigmaY,

  /// Callback invoked when [useCustomSigmaY] toggles.
  required final ValueChanged<bool> onUseCustomSigmaYChanged,

  /// Current vertical blur sigma used when [useCustomSigmaY] is `true`.
  required final double sigmaY,

  /// Callback invoked when [sigmaY] changes.
  required final ValueChanged<double> onSigmaYChanged,

  /// Current edge sampling mode.
  required final ui.TileMode tileMode,

  /// Callback invoked when [tileMode] changes.
  required final ValueChanged<ui.TileMode> onTileModeChanged,

  /// Whether a translucent tint overlay color is applied.
  required final bool useTint,

  /// Callback invoked when [useTint] toggles.
  required final ValueChanged<bool> onUseTintChanged,

  /// Current tint color applied when [useTint] is `true`.
  required final Color color,

  /// Callback invoked when [color] changes.
  required final ValueChanged<Color> onColorChanged,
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
            label: 'sigmaX',
            value: sigmaX,
            min: 0.0,
            max: 32.0,
            decimals: 1,
            onChanged: onSigmaXChanged,
          ),
          EcDemoSwitch(
            label: 'custom sigmaY',
            value: useCustomSigmaY,
            onChanged: onUseCustomSigmaYChanged,
          ),
          if (useCustomSigmaY)
            EcDemoSlider(
              label: 'sigmaY',
              value: sigmaY,
              min: 0.0,
              max: 32.0,
              decimals: 1,
              onChanged: onSigmaYChanged,
            ),
          EcDemoChoice<ui.TileMode>(
            label: 'tileMode',
            value: tileMode,
            options: const [
              ('clamp', .clamp),
              ('repeated', .repeated),
              ('mirror', .mirror),
              ('decal', .decal),
            ],
            onChanged: onTileModeChanged,
          ),
          EcDemoSwitch(
            label: 'tint',
            value: useTint,
            onChanged: onUseTintChanged,
          ),
        ],
      ),
      if (useTint) ...[
        const SizedBox(height: 10),
        EcDemoColorPicker(
          label: 'color',
          color: color,
          onChanged: onColorChanged,
        ),
      ],
    ],
  );
}

/// Reactive demo model for [EcBlurBackdrop].
class EcBlurDemoModel extends EcBackdropDemoModel {
  /// Creates a demo model with default parameter values.
  EcBlurDemoModel();

  double _sigmaX = 10.0;
  bool _useCustomSigmaY = false;
  double _sigmaY = 10.0;
  ui.TileMode _tileMode = .clamp;
  bool _useTint = false;
  Color _color = _kDefTint;

  @override
  String get name => 'Blur';

  @override
  String get factoryName => 'blur';

  @override
  bool get recommendedShowPattern => true;

  @override
  void reset() {
    _sigmaX = 10.0;
    _useCustomSigmaY = false;
    _sigmaY = 10.0;
    _tileMode = .clamp;
    _useTint = false;
    _color = _kDefTint;
    resetOpacity();
    notifyListeners();
  }

  @override
  String buildCode() {
    final args = <String, String>{};
    if (ecDoubleChanged(_sigmaX, 10.0)) {
      args['sigmaX'] = ecFmtDouble(_sigmaX, 2);
    }
    if (_useCustomSigmaY) {
      args['sigmaY'] = ecFmtDouble(_sigmaY, 2);
    }
    if (_tileMode != .clamp) {
      args['tileMode'] = '.${_tileMode.name}';
    }
    if (_useTint) {
      args['color'] = ecFmtColor(_color);
    }
    appendOpacityCodeArg(args);
    return ecFormatBackdropCode('blur', args);
  }

  @override
  Widget buildBackdrop(BuildContext context) => EcBackdrop.blur(
    sigmaX: _sigmaX,
    sigmaY: _useCustomSigmaY ? _sigmaY : null,
    tileMode: _tileMode,
    color: _useTint ? _color : null,
    opacity: opacity,
  );

  @override
  Widget buildSettings(BuildContext context) => EcBlurSettings(
    sigmaX: _sigmaX,
    onSigmaXChanged: (v) {
      _sigmaX = v;
      notifyListeners();
    },
    useCustomSigmaY: _useCustomSigmaY,
    onUseCustomSigmaYChanged: (v) {
      _useCustomSigmaY = v;
      notifyListeners();
    },
    sigmaY: _sigmaY,
    onSigmaYChanged: (v) {
      _sigmaY = v;
      notifyListeners();
    },
    tileMode: _tileMode,
    onTileModeChanged: (v) {
      _tileMode = v;
      notifyListeners();
    },
    useTint: _useTint,
    onUseTintChanged: (v) {
      _useTint = v;
      notifyListeners();
    },
    color: _color,
    onColorChanged: (v) {
      _color = v;
      notifyListeners();
    },
  );
}

/// Interactive showcase widget for [EcBlurBackdrop].
class const EcBlurDemo({
  super.key,

  /// Whether the floating settings panel starts expanded. Defaults to `false`.
  final bool initialExpanded = false,

  /// Initial Day/Night brightness behind the backdrop. Defaults to
  /// [Brightness.dark].
  final Brightness initialBrightness = .dark,

  /// Whether the transparent contrast grid pattern is shown initially.
  /// Defaults to  so frosted blur is immediately visible.
  final bool initialShowPattern = true,
}) extends StatefulWidget {
  @override
  State<EcBlurDemo> createState() => _EcBlurDemoState();
}

class _EcBlurDemoState extends State<EcBlurDemo> {
  late final ValueNotifier<EcBackdropDemoModel> _demo = ValueNotifier(
    EcBlurDemoModel(),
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
