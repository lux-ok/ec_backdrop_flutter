// ec_demo_controls.dart

import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Default debounce duration applied to heavy mesh/grid sliders such as
/// `resolution` and `cellSize`.
const Duration kEcDemoMeshDebounce = Duration(milliseconds: 80);

/// Curated high-contrast swatches offered by demo color and palette pickers.
const List<Color> kEcDemoSwatchColors = [
  Color(0xFFFFFFFF),
  Color(0xFF38BDF8),
  Color(0xFF818CF8),
  Color(0xFFA855F7),
  Color(0xFFF472B6),
  Color(0xFF34D399),
  Color(0xFFFDE047),
  Color(0xFFF97316),
  Color(0xFFEF4444),
  Color(0xFF0F172A),
];

/// Preset alignment options shared by demo widgets that accept an
/// [AlignmentGeometry].
const List<(String, Alignment)> kEcDemoAlignments = [
  ('center', Alignment.center),
  ('topLeft', Alignment.topLeft),
  ('topRight', Alignment.topRight),
  ('bottomLeft', Alignment.bottomLeft),
  ('bottomRight', Alignment.bottomRight),
];

/// Compact labeled slider with optional trailing debounce for heavy parameters.
class const EcDemoSlider({
  super.key,

  /// Short parameter label shown above the track.
  required final String label,

  /// Current committed parameter value.
  required final double value,

  /// Lower bound of the slider range.
  required final double min,

  /// Upper bound of the slider range.
  required final double max,

  /// Callback invoked when the slider value updates (debounced when [debounce]
  /// is non-null).
  required final ValueChanged<double> onChanged,

  /// Optional discrete division count along the slider track.
  final int? divisions,

  /// Decimal precision displayed when [isInt] is `false`. Defaults to `2`.
  final int decimals = 2,

  /// Formats the readout as an integer when `true`. Defaults to `false`.
  final bool isInt = false,

  /// Optional debounce interval before invoking [onChanged]. Defaults to `null`
  /// (immediate updates).
  final Duration? debounce,
}) extends StatefulWidget {
  @override
  State<EcDemoSlider> createState() => _EcDemoSliderState();
}

class _EcDemoSliderState extends State<EcDemoSlider> {
  late double _dragValue;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _dragValue = widget.value.clamp(widget.min, widget.max);
  }

  @override
  void didUpdateWidget(covariant EcDemoSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (ecDoubleChanged(oldWidget.value, widget.value) ||
        ecDoubleChanged(oldWidget.min, widget.min) ||
        ecDoubleChanged(oldWidget.max, widget.max)) {
      _debounceTimer?.cancel();
      _dragValue = widget.value.clamp(widget.min, widget.max);
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _handleChanged(double next) {
    setState(() => _dragValue = next);
    final delay = widget.debounce;
    if (delay == null) {
      widget.onChanged(next);
      return;
    }
    _debounceTimer?.cancel();
    _debounceTimer = Timer(delay, () {
      if (mounted) widget.onChanged(next);
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.isInt
        ? _dragValue.round().toString()
        : _dragValue.toStringAsFixed(widget.decimals);
    return SizedBox(
      width: 156,
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: Color(0xCCFFFFFF),
                  ),
                ),
              ),
              Text(
                text,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 10,
                  color: Color(0xFF7DD3FC),
                ),
              ),
            ],
          ),
          SizedBox(
            height: 22,
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 2.5,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 11),
              ),
              child: Slider(
                value: _dragValue.clamp(widget.min, widget.max),
                min: widget.min,
                max: widget.max,
                divisions: widget.divisions,
                onChanged: _handleChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact labeled boolean switch for demo settings panels.
class const EcDemoSwitch({
  super.key,

  /// Short parameter label.
  required final String label,

  /// Current toggle state.
  required final bool value,

  /// Callback invoked immediately on toggle.
  required final ValueChanged<bool> onChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: .min,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 10.5, color: Color(0xCCFFFFFF)),
      ),
      SizedBox(
        height: 24,
        child: Transform.scale(
          scale: 0.72,
          child: Switch(value: value, onChanged: onChanged),
        ),
      ),
    ],
  );
}

/// Compact pill-chip selector for enums and small option sets.
///
/// Uses [Wrap] instead of fixed-width segmented bars so narrow viewports never
/// overflow.
class const EcDemoChoice<T>({
  super.key,

  /// Short parameter label.
  required final String label,

  /// Currently selected value.
  required final T value,

  /// `(label, value)` entries rendered as compact selectable chips.
  required final List<(String, T)> options,

  /// Callback invoked immediately when an option is selected.
  required final ValueChanged<T> onChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 4,
    runSpacing: 4,
    crossAxisAlignment: .center,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 10.5, color: Color(0xCCFFFFFF)),
      ),
      for (final (text, option) in options)
        InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () => onChanged(option),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: option == value
                  ? const Color(0x4438BDF8)
                  : const Color(0x18FFFFFF),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: option == value
                    ? const Color(0xFF38BDF8)
                    : const Color(0x30FFFFFF),
              ),
            ),
            child: Text(
              text,
              style: TextStyle(
                fontSize: 10,
                color: option == value
                    ? const Color(0xFF7DD3FC)
                    : const Color(0xD9FFFFFF),
              ),
            ),
          ),
        ),
    ],
  );
}

/// Compact single-color picker with curated swatches and inline Hex editing.
class const EcDemoColorPicker({
  super.key,

  /// Short parameter label.
  required final String label,

  /// Current selected color.
  required final Color color,

  /// Callback invoked when a swatch or valid Hex code is chosen.
  required final ValueChanged<Color> onChanged,
}) extends StatefulWidget {
  @override
  State<EcDemoColorPicker> createState() => _EcDemoColorPickerState();
}

class _EcDemoColorPickerState extends State<EcDemoColorPicker> {
  late final TextEditingController _hexController;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _hexController = TextEditingController(text: _toHex(widget.color));
  }

  @override
  void didUpdateWidget(covariant EcDemoColorPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.color != widget.color && !_focusNode.hasFocus) {
      _hexController.text = _toHex(widget.color);
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _hexController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 4,
    runSpacing: 4,
    crossAxisAlignment: .center,
    children: [
      Text(
        widget.label,
        style: const TextStyle(fontSize: 10.5, color: Color(0xCCFFFFFF)),
      ),
      _ColorDot(color: widget.color, size: 16, selected: true),
      for (final swatch in kEcDemoSwatchColors)
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            _hexController.text = _toHex(swatch);
            widget.onChanged(swatch);
          },
          child: _ColorDot(
            color: swatch,
            size: 15,
            selected: widget.color.toARGB32() == swatch.toARGB32(),
          ),
        ),
      _HexField(
        controller: _hexController,
        focusNode: _focusNode,
        onColorParsed: widget.onChanged,
      ),
    ],
  );
}

/// Compact multi-color palette picker supporting slot selection, add, remove,
/// swatches, and inline Hex editing.
class const EcDemoPalettePicker({
  super.key,

  /// Short parameter label.
  required final String label,

  /// Current color list.
  required final List<Color> colors,

  /// Callback invoked whenever the palette is updated.
  required final ValueChanged<List<Color>> onChanged,
}) extends StatefulWidget {
  @override
  State<EcDemoPalettePicker> createState() => _EcDemoPalettePickerState();
}

class _EcDemoPalettePickerState extends State<EcDemoPalettePicker> {
  int _selected = 0;
  late final TextEditingController _hexController;
  final FocusNode _focusNode = FocusNode();

  Color get _activeColor => widget.colors.isEmpty
      ? kEcDemoSwatchColors.first
      : widget.colors[_selected.clamp(0, widget.colors.length - 1)];

  @override
  void initState() {
    super.initState();
    _hexController = TextEditingController(text: _toHex(_activeColor));
  }

  @override
  void didUpdateWidget(covariant EcDemoPalettePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.colors.isNotEmpty && _selected >= widget.colors.length) {
      _selected = widget.colors.length - 1;
    }
    if (!ecColorListEquals(oldWidget.colors, widget.colors) &&
        !_focusNode.hasFocus) {
      _hexController.text = _toHex(_activeColor);
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _hexController.dispose();
    super.dispose();
  }

  void _updateSelected(Color next) {
    if (widget.colors.isEmpty) {
      widget.onChanged([next]);
      return;
    }
    final copy = List<Color>.of(widget.colors);
    copy[_selected] = next;
    widget.onChanged(copy);
  }

  void _selectIndex(int index) {
    setState(() {
      _selected = index;
      _hexController.text = _toHex(widget.colors[index]);
    });
  }

  void _removeAt(int index) {
    final copy = List<Color>.of(widget.colors)..removeAt(index);
    setState(() {
      if (_selected >= copy.length) {
        _selected = copy.isEmpty ? 0 : copy.length - 1;
      }
      if (copy.isNotEmpty) {
        _hexController.text = _toHex(copy[_selected]);
      }
    });
    widget.onChanged(copy);
  }

  void _addColor() {
    final next =
        kEcDemoSwatchColors[widget.colors.length % kEcDemoSwatchColors.length];
    final copy = List<Color>.of(widget.colors)..add(next);
    setState(() {
      _selected = copy.length - 1;
      _hexController.text = _toHex(next);
    });
    widget.onChanged(copy);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: .min,
    crossAxisAlignment: .start,
    children: [
      Wrap(
        spacing: 4,
        runSpacing: 4,
        crossAxisAlignment: .center,
        children: [
          Text(
            widget.label,
            style: const TextStyle(fontSize: 10.5, color: Color(0xCCFFFFFF)),
          ),
          for (var i = 0; i < widget.colors.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: i == _selected
                    ? const Color(0x3838BDF8)
                    : const Color(0x18FFFFFF),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: i == _selected
                      ? const Color(0xFF38BDF8)
                      : const Color(0x30FFFFFF),
                ),
              ),
              child: Row(
                mainAxisSize: .min,
                children: [
                  InkWell(
                    onTap: () => _selectIndex(i),
                    child: _ColorDot(
                      color: widget.colors[i],
                      size: 13,
                      selected: i == _selected,
                    ),
                  ),
                  const SizedBox(width: 3),
                  InkWell(
                    onTap: () => _removeAt(i),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 12,
                      color: Color(0xB3FFFFFF),
                    ),
                  ),
                ],
              ),
            ),
          InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: _addColor,
            child: Container(
              width: 22,
              height: 20,
              decoration: BoxDecoration(
                color: const Color(0x1FFFFFFF),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0x40FFFFFF)),
              ),
              child: const Icon(
                Icons.add_rounded,
                size: 14,
                color: Color(0xE6FFFFFF),
              ),
            ),
          ),
        ],
      ),
      if (widget.colors.isNotEmpty) ...[
        const SizedBox(height: 4),
        Wrap(
          spacing: 4,
          runSpacing: 4,
          crossAxisAlignment: .center,
          children: [
            for (final swatch in kEcDemoSwatchColors)
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () {
                  _hexController.text = _toHex(swatch);
                  _updateSelected(swatch);
                },
                child: _ColorDot(
                  color: swatch,
                  size: 14,
                  selected: _activeColor.toARGB32() == swatch.toARGB32(),
                ),
              ),
            _HexField(
              controller: _hexController,
              focusNode: _focusNode,
              onColorParsed: _updateSelected,
            ),
          ],
        ),
      ],
    ],
  );
}

class const _ColorDot({
  required final Color color,
  required final double size,
  required final bool selected,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color,
      shape: .circle,
      border: Border.all(
        color: selected ? const Color(0xFF38BDF8) : const Color(0x55FFFFFF),
        width: selected ? 1.8 : 0.8,
      ),
    ),
  );
}

class const _HexField({
  required final TextEditingController controller,
  required final FocusNode focusNode,
  required final ValueChanged<Color> onColorParsed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 74,
    height: 22,
    child: TextField(
      controller: controller,
      focusNode: focusNode,
      style: const TextStyle(
        fontFamily: 'monospace',
        fontSize: 10,
        color: Color(0xE6FFFFFF),
      ),
      decoration: InputDecoration(
        isDense: true,
        hintText: '#AARRGGBB',
        hintStyle: const TextStyle(fontSize: 9, color: Color(0x66FFFFFF)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
        filled: true,
        fillColor: const Color(0x28000000),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0x40FFFFFF)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0x40FFFFFF)),
        ),
      ),
      onChanged: (raw) {
        final parsed = _parseHex(raw);
        if (parsed != null) onColorParsed(parsed);
      },
      onSubmitted: (raw) {
        final parsed = _parseHex(raw);
        if (parsed != null) {
          controller.text = _toHex(parsed);
          onColorParsed(parsed);
        }
      },
    ),
  );
}

String _toHex(Color c) {
  final argb = c.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
  return '#$argb';
}

Color? _parseHex(String raw) {
  var s = raw.trim();
  if (s.startsWith('#')) {
    s = s.substring(1);
  } else if (s.startsWith('0x') || s.startsWith('0X')) {
    s = s.substring(2);
  }
  if (s.length == 6) {
    s = 'FF$s';
  }
  if (s.length != 8) return null;
  final value = int.tryParse(s, radix: 16);
  return value == null ? null : Color(value);
}

/// Formats a floating-point number cleanly for compact Dart code snippets.
String ecFmtDouble(double v, [int maxDecimals = 4]) {
  var s = v.toStringAsFixed(maxDecimals);
  if (s.contains('.')) {
    s = s.replaceAll(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = '${s}0';
  }
  return s;
}

/// Formats a [Color] literal as `Color(0xAARRGGBB)`.
String ecFmtColor(Color c) {
  final hex = c.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
  return 'Color(0x$hex)';
}

/// Formats a color palette list as `[Color(0x...), ...]`.
String ecFmtColors(List<Color> colors) =>
    '[${colors.map(ecFmtColor).join(', ')}]';

/// Formats a preset [AlignmentGeometry] to its constant Dart expression.
String ecFmtAlignment(AlignmentGeometry alignment) => switch (alignment) {
  Alignment.center => 'Alignment.center',
  Alignment.topLeft => 'Alignment.topLeft',
  Alignment.topRight => 'Alignment.topRight',
  Alignment.bottomLeft => 'Alignment.bottomLeft',
  Alignment.bottomRight => 'Alignment.bottomRight',
  _ => alignment.toString(),
};

/// Returns `true` when two doubles differ beyond floating-point noise.
bool ecDoubleChanged(double a, double b) => (a - b).abs() > 1e-6;

/// Compares two [Color] lists by length and ARGB32 value.
bool ecColorListEquals(List<Color> a, List<Color> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i].toARGB32() != b[i].toARGB32()) return false;
  }
  return true;
}

/// Builds a compact single-line `const EcBackdrop.<factoryName>(...)` snippet
/// from only the non-default [args].
String ecFormatBackdropCode(String factoryName, Map<String, String> args) {
  if (args.isEmpty) return 'const EcBackdrop.$factoryName()';
  final body = args.entries.map((e) => '${e.key}: ${e.value}').join(', ');
  return 'const EcBackdrop.$factoryName($body)';
}
