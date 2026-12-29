// ec_backdrop_demo_frame.dart

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import 'ec_backdrop_controller_bar.dart';
import 'ec_backdrop_demo_model.dart';
import 'ec_demo_controls.dart';

/// Reusable unconstrained showcase shell for interactive `EcBackdrop` demos.
///
/// Expands to fill available parent constraints using a [Stack] and listens to
/// [demo] so a host page can swap backdrop effects without unmounting the
/// frame or losing the selected background surface and panel expansion state.
///
/// Renders:
/// - An independent translucent top bar for switching preview surfaces
///   (`dark`, `light`, `pattern`, and expandable `custom` solid color picker).
/// - An independent translucent [EcBackdropControllerBar] directly beneath the
///   top surface bar whenever the active demo has a playback `controller`.
/// - A bottom-right translucent toggle button (`48×48`, `radius: 12`, `0.50`
///   resting opacity, `0.75` hover/focus opacity).
/// - A floating bottom settings box housing the single-line selectable Dart
///   snippet alongside the reset action, followed by scrollable effect-specific
///   controls sized responsively for touch on mobile viewports.
class const EcBackdropDemoFrame({
  super.key,

  /// Reactive active demo model rendered inside this frame.
  required final ValueListenable<EcBackdropDemoModel> demo,

  /// Initial preview surface when [surface] is omitted. Defaults to
  /// [EcDemoSurface.dark].
  final EcDemoSurface initialSurface = .dark,

  /// Initial solid color used when [EcDemoSurface.custom] is selected and
  /// [customColor] is omitted. Defaults to `Color(0xFF0F172A)`.
  final Color initialCustomColor = const Color(0xFF0F172A),

  /// Initial panel expansion state when [expanded] is omitted. Defaults to
  /// `false`.
  final bool initialExpanded = false,

  /// Optional external notifier controlling the active preview surface.
  final ValueNotifier<EcDemoSurface>? surface,

  /// Optional external notifier controlling the custom background base color.
  final ValueNotifier<Color>? customColor,

  /// Optional external notifier controlling whether the bottom settings box is
  /// expanded.
  final ValueNotifier<bool>? expanded,
}) extends StatefulWidget {
  @override
  State<EcBackdropDemoFrame> createState() => _EcBackdropDemoFrameState();
}

class _EcBackdropDemoFrameState extends State<EcBackdropDemoFrame> {
  static final ThemeData _demoDarkTheme = ThemeData.from(
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF38BDF8),
      surface: Color(0xFF0F172A),
    ),
    useMaterial3: true,
  );

  ValueNotifier<EcDemoSurface>? _ownedSurface;
  ValueNotifier<Color>? _ownedCustomColor;
  ValueNotifier<bool>? _ownedExpanded;
  bool _customPickerOpen = false;

  ValueNotifier<EcDemoSurface> get _surfaceNotifier =>
      widget.surface ?? _ownedSurface!;

  ValueNotifier<Color> get _customColorNotifier =>
      widget.customColor ?? _ownedCustomColor!;

  ValueNotifier<bool> get _expandedNotifier =>
      widget.expanded ?? _ownedExpanded!;

  @override
  void initState() {
    super.initState();
    if (widget.surface == null) {
      _ownedSurface = ValueNotifier<EcDemoSurface>(widget.initialSurface);
    }
    if (widget.customColor == null) {
      _ownedCustomColor = ValueNotifier<Color>(widget.initialCustomColor);
    }
    if (widget.expanded == null) {
      _ownedExpanded = ValueNotifier<bool>(widget.initialExpanded);
    }
  }

  @override
  void didUpdateWidget(covariant EcBackdropDemoFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.surface != widget.surface) {
      if (widget.surface != null) {
        _ownedSurface?.dispose();
        _ownedSurface = null;
      } else {
        _ownedSurface ??= ValueNotifier<EcDemoSurface>(
          oldWidget.surface?.value ?? widget.initialSurface,
        );
      }
    }
    if (oldWidget.customColor != widget.customColor) {
      if (widget.customColor != null) {
        _ownedCustomColor?.dispose();
        _ownedCustomColor = null;
      } else {
        _ownedCustomColor ??= ValueNotifier<Color>(
          oldWidget.customColor?.value ?? widget.initialCustomColor,
        );
      }
    }
    if (oldWidget.expanded != widget.expanded) {
      if (widget.expanded != null) {
        _ownedExpanded?.dispose();
        _ownedExpanded = null;
      } else {
        _ownedExpanded ??= ValueNotifier<bool>(
          oldWidget.expanded?.value ?? widget.initialExpanded,
        );
      }
    }
  }

  @override
  void dispose() {
    _ownedSurface?.dispose();
    _ownedCustomColor?.dispose();
    _ownedExpanded?.dispose();
    super.dispose();
  }

  void _handleSurfaceSelected(EcDemoSurface next) {
    if (next == .custom) {
      if (_surfaceNotifier.value != .custom) {
        _surfaceNotifier.value = .custom;
        setState(() => _customPickerOpen = true);
      } else {
        setState(() => _customPickerOpen = !_customPickerOpen);
      }
      return;
    }
    _surfaceNotifier.value = next;
    if (_customPickerOpen) {
      setState(() => _customPickerOpen = false);
    }
  }

  void _handleCustomColorChanged(Color color) {
    _customColorNotifier.value = color;
    if (_surfaceNotifier.value != .custom) {
      _surfaceNotifier.value = .custom;
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxWidth < 600;
      final padding = MediaQuery.paddingOf(context);
      final topEdge = 12.0 + padding.top;
      final bottomEdge = 12.0 + padding.bottom;
      final contentWidth = math.max(
        120.0,
        constraints.maxWidth - (compact ? 52.0 : 104.0),
      );

      final hasHeight =
          constraints.hasBoundedHeight && constraints.maxHeight.isFinite;

      final surfaceListenable = Listenable.merge([
        _surfaceNotifier,
        _customColorNotifier,
      ]);

      return Stack(
        fit: .expand,
        children: [
          Positioned.fill(
            child: ListenableBuilder(
              listenable: surfaceListenable,
              builder: (context, _) => _EcDemoSurfaceCanvas(
                surface: _surfaceNotifier.value,
                customColor: _customColorNotifier.value,
              ),
            ),
          ),
          Positioned.fill(
            child: ValueListenableBuilder<EcBackdropDemoModel>(
              valueListenable: widget.demo,
              builder: (context, model, _) => ListenableBuilder(
                listenable: model,
                builder: (context, _) => KeyedSubtree(
                  key: ValueKey(model),
                  child: model.buildBackdrop(context),
                ),
              ),
            ),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: _expandedNotifier,
            builder: (context, expanded, _) {
              if (!expanded) {
                return const SizedBox.shrink();
              }
              return Positioned(
                left: 12,
                right: compact ? 12 : 68,
                bottom: compact ? bottomEdge + 56 : bottomEdge,
                child: Theme(
                  data: _demoDarkTheme,
                  child: _EcDemoTranslucentSurface(
                    child: ValueListenableBuilder<EcBackdropDemoModel>(
                      valueListenable: widget.demo,
                      builder: (context, model, _) {
                        final hasController = model.controller != null;
                        final topReservation = hasController ? 110.0 : 56.0;
                        final double maxHeight;
                        if (!hasHeight) {
                          maxHeight = compact ? 460.0 : 400.0;
                        } else if (compact) {
                          final available = math.max(
                            96.0,
                            constraints.maxHeight -
                                topEdge -
                                bottomEdge -
                                topReservation -
                                56.0,
                          );
                          final desired = math
                              .max(220.0, constraints.maxHeight * 0.56)
                              .clamp(160.0, 460.0);
                          maxHeight = math.min(available, desired);
                        } else {
                          final available = math.max(
                            96.0,
                            constraints.maxHeight -
                                topEdge -
                                bottomEdge -
                                topReservation,
                          );
                          final desired = math
                              .max(200.0, constraints.maxHeight * 0.48)
                              .clamp(180.0, 400.0);
                          maxHeight = math.min(available, desired);
                        }

                        return ConstrainedBox(
                          constraints: BoxConstraints(maxHeight: maxHeight),
                          child: EcDemoMetrics(
                            compact: compact,
                            contentWidth: contentWidth,
                            child: Padding(
                              padding: EdgeInsets.all(compact ? 12 : 10),
                              child: ListenableBuilder(
                                listenable: model,
                                builder: (context, _) => Column(
                                  mainAxisSize: .min,
                                  crossAxisAlignment: .stretch,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 8,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF1E293B),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: const Color(0x33FFFFFF),
                                              ),
                                            ),
                                            child: SelectionArea(
                                              child: SingleChildScrollView(
                                                scrollDirection: .horizontal,
                                                child: Text(
                                                  model.buildCode(),
                                                  maxLines: 1,
                                                  softWrap: false,
                                                  style: TextStyle(
                                                    fontFamily: 'monospace',
                                                    fontSize: compact
                                                        ? 12
                                                        : 11.5,
                                                    color: const Color(
                                                      0xFFE2E8F0,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        SizedBox.square(
                                          dimension: 40,
                                          child: IconButton(
                                            tooltip: 'Reset defaults',
                                            padding: EdgeInsets.zero,
                                            iconSize: 20,
                                            onPressed: model.reset,
                                            icon: const Icon(
                                              Icons.refresh_rounded,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Flexible(
                                      child: SingleChildScrollView(
                                        key: ValueKey(model),
                                        child: model.isStatic
                                            ? model.buildSettings(context)
                                            : Column(
                                                mainAxisSize: .min,
                                                crossAxisAlignment: .start,
                                                children: [
                                                  model.buildSettings(context),
                                                  const SizedBox(height: 10),
                                                  Wrap(
                                                    spacing: 12,
                                                    runSpacing: 10,
                                                    crossAxisAlignment: .center,
                                                    children: [
                                                      EcDemoSlider(
                                                        label: 'fadeInDuration',
                                                        value: model
                                                            .fadeInDuration
                                                            .inMilliseconds
                                                            .toDouble(),
                                                        min: 0,
                                                        max: 1000,
                                                        divisions: 20,
                                                        isInt: true,
                                                        suffix: ' ms',
                                                        onChanged: (v) =>
                                                            model.fadeInDuration =
                                                                Duration(
                                                                  milliseconds:
                                                                      v.round(),
                                                                ),
                                                      ),
                                                      EcDemoSlider(
                                                        label:
                                                            'fadeOutDuration',
                                                        value: model
                                                            .fadeOutDuration
                                                            .inMilliseconds
                                                            .toDouble(),
                                                        min: 0,
                                                        max: 1000,
                                                        divisions: 20,
                                                        isInt: true,
                                                        suffix: ' ms',
                                                        onChanged: (v) =>
                                                            model.fadeOutDuration =
                                                                Duration(
                                                                  milliseconds:
                                                                      v.round(),
                                                                ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
          Positioned(
            right: 12,
            bottom: bottomEdge,
            child: ValueListenableBuilder<bool>(
              valueListenable: _expandedNotifier,
              builder: (context, expanded, _) => Theme(
                data: _demoDarkTheme,
                child: _EcDemoTranslucentSurface(
                  child: SizedBox.square(
                    dimension: 48,
                    child: IconButton(
                      tooltip: expanded ? 'Close settings' : 'Open settings',
                      padding: EdgeInsets.zero,
                      iconSize: 24,
                      onPressed: () => _expandedNotifier.value = !expanded,
                      icon: Icon(
                        expanded ? Icons.close_rounded : Icons.settings_rounded,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: topEdge,
            left: 12,
            right: 12,
            child: Theme(
              data: _demoDarkTheme,
              child: Column(
                mainAxisSize: .min,
                crossAxisAlignment: .end,
                children: [
                  ListenableBuilder(
                    listenable: surfaceListenable,
                    builder: (context, _) => Column(
                      mainAxisSize: .min,
                      crossAxisAlignment: .end,
                      children: [
                        _EcDemoTranslucentSurface(
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: _TopSurfaceBar(
                              selected: _surfaceNotifier.value,
                              customColor: _customColorNotifier.value,
                              onSelected: _handleSurfaceSelected,
                            ),
                          ),
                        ),
                        if (_customPickerOpen) ...[
                          const SizedBox(height: 6),
                          _EcDemoTranslucentSurface(
                            child: EcDemoMetrics(
                              compact: compact,
                              contentWidth: contentWidth,
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: _CustomSurfaceColorStrip(
                                  color: _customColorNotifier.value,
                                  compact: compact,
                                  onChanged: _handleCustomColorChanged,
                                  onClose: () =>
                                      setState(() => _customPickerOpen = false),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  ValueListenableBuilder<EcBackdropDemoModel>(
                    valueListenable: widget.demo,
                    builder: (context, model, _) {
                      final ctrl = model.controller;
                      if (ctrl == null) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: _EcDemoTranslucentSurface(
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: SingleChildScrollView(
                              scrollDirection: .horizontal,
                              child: EcBackdropControllerBar(
                                key: ValueKey(ctrl),
                                controller: ctrl,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );
}

class const _TopSurfaceBar({
  required final EcDemoSurface selected,
  required final Color customColor,
  required final ValueChanged<EcDemoSurface> onSelected,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final paletteIconColor = customColor.computeLuminance() > 0.5
        ? const Color(0xFF0F172A)
        : const Color(0xFFFFFFFF);
    return Row(
      mainAxisSize: .min,
      children: [
        for (final surface in EcDemoSurface.values)
          Tooltip(
            message: 'Surface: ${surface.name}',
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => onSelected(surface),
              child: SizedBox.square(
                dimension: 40,
                child: Center(
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: selected == surface
                            ? const Color(0xFF38BDF8)
                            : const Color(0x66FFFFFF),
                        width: selected == surface ? 2.2 : 1.0,
                      ),
                      color: switch (surface) {
                        .dark => const Color(0xFF0B1120),
                        .light => const Color(0xFFF8FAFC),
                        .pattern => null,
                        .custom => customColor,
                      },
                      gradient: surface == .pattern
                          ? const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF38BDF8),
                                Color(0xFFA855F7),
                                Color(0xFFF59E0B),
                              ],
                            )
                          : null,
                    ),
                    child: surface == .custom
                        ? Icon(
                            Icons.palette_rounded,
                            size: 14,
                            color: paletteIconColor,
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class const _CustomSurfaceColorStrip({
  required final Color color,
  required final bool compact,
  required final ValueChanged<Color> onChanged,
  required final VoidCallback onClose,
}) extends StatefulWidget {
  @override
  State<_CustomSurfaceColorStrip> createState() =>
      _CustomSurfaceColorStripState();
}

class _CustomSurfaceColorStripState extends State<_CustomSurfaceColorStrip> {
  late final TextEditingController _hexController;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _hexController = TextEditingController(text: ecToHexColor(widget.color));
  }

  @override
  void didUpdateWidget(covariant _CustomSurfaceColorStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.color != widget.color && !_focusNode.hasFocus) {
      _hexController.text = ecToHexColor(widget.color);
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _hexController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final swatchSize = widget.compact ? 30.0 : 24.0;
    return Wrap(
      spacing: widget.compact ? 8 : 6,
      runSpacing: widget.compact ? 8 : 6,
      crossAxisAlignment: .center,
      children: [
        for (final swatch in kEcDemoSurfaceColors)
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              _hexController.text = ecToHexColor(swatch);
              widget.onChanged(swatch);
            },
            child: Container(
              width: swatchSize,
              height: swatchSize,
              decoration: BoxDecoration(
                color: swatch,
                shape: .circle,
                border: Border.all(
                  color: widget.color.toARGB32() == swatch.toARGB32()
                      ? const Color(0xFF38BDF8)
                      : const Color(0x66FFFFFF),
                  width: widget.color.toARGB32() == swatch.toARGB32()
                      ? 2.2
                      : 1.0,
                ),
              ),
            ),
          ),
        EcDemoHexField(
          controller: _hexController,
          focusNode: _focusNode,
          onColorParsed: widget.onChanged,
        ),
        SizedBox.square(
          dimension: 32,
          child: IconButton(
            tooltip: 'Close color picker',
            padding: EdgeInsets.zero,
            iconSize: 18,
            onPressed: widget.onClose,
            icon: const Icon(Icons.close_rounded),
          ),
        ),
      ],
    );
  }
}

class const _EcDemoTranslucentSurface({required final Widget child})
    extends StatefulWidget {
  @override
  State<_EcDemoTranslucentSurface> createState() =>
      _EcDemoTranslucentSurfaceState();
}

class _EcDemoTranslucentSurfaceState extends State<_EcDemoTranslucentSurface> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hovered = true),
    onExit: (_) => setState(() => _hovered = false),
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (hasFocus) => setState(() => _focused = hasFocus),
      child: AnimatedOpacity(
        opacity: (_hovered || _focused) ? 0.75 : 0.50,
        duration: const Duration(milliseconds: 140),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Material(
            color: const Color(0xFF0F172A),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0x40FFFFFF)),
            ),
            child: widget.child,
          ),
        ),
      ),
    ),
  );
}

class const _EcDemoSurfaceCanvas({
  required final EcDemoSurface surface,
  required final Color customColor,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => switch (surface) {
    .dark => const ColoredBox(color: Color(0xFF0B1120)),
    .light => const ColoredBox(color: Color(0xFFF8FAFC)),
    .pattern => const RepaintBoundary(
      child: CustomPaint(painter: _EcDemoPatternPainter()),
    ),
    .custom => ColoredBox(color: customColor),
  };
}

class _EcDemoPatternPainter extends CustomPainter {
  const _EcDemoPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }
    final rect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF0F172A),
          Color(0xFF1E3A8A),
          Color(0xFF7C3AED),
          Color(0xFFEC4899),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    final shapePaint = Paint()..isAntiAlias = true;
    shapePaint.color = const Color(0x6638BDF8);
    canvas.drawCircle(
      Offset(size.width * 0.24, size.height * 0.30),
      math.min(size.width, size.height) * 0.22,
      shapePaint,
    );
    shapePaint.color = const Color(0x66FBBF24);
    canvas.drawCircle(
      Offset(size.width * 0.72, size.height * 0.62),
      math.min(size.width, size.height) * 0.25,
      shapePaint,
    );
    shapePaint.color = const Color(0x5534D399);
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width * 0.50, size.height * 0.45),
        width: size.width * 0.32,
        height: size.height * 0.28,
      ),
      shapePaint,
    );

    final gridPaint = Paint()
      ..color = const Color(0x22FFFFFF)
      ..strokeWidth = 1.0;
    const step = 32.0;
    for (var x = 0.0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = 0.0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(_EcDemoPatternPainter oldDelegate) => false;
}
