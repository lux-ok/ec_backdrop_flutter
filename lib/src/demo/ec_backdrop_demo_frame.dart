// ec_backdrop_demo_frame.dart

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../../flutter_ec_backdrop.dart';
import 'ec_backdrop_controller_bar.dart';
import 'ec_backdrop_demo_model.dart';
import 'ec_demo_controls.dart';

enum _ColorSchemeRole {
  surfaceDim,
  surfaceContainerHighest,
  primary,
  secondary,
  tertiary,
  error,
  primaryContainer,
  secondaryContainer,
  tertiaryContainer,
  errorContainer,
}

Color _colorForRole(ColorScheme scheme, _ColorSchemeRole role) =>
    switch (role) {
      .surfaceDim => scheme.surfaceDim,
      .surfaceContainerHighest => scheme.surfaceContainerHighest,
      .primary => scheme.primary,
      .secondary => scheme.secondary,
      .tertiary => scheme.tertiary,
      .error => scheme.error,
      .primaryContainer => scheme.primaryContainer,
      .secondaryContainer => scheme.secondaryContainer,
      .tertiaryContainer => scheme.tertiaryContainer,
      .errorContainer => scheme.errorContainer,
    };

/// Reusable showcase shell for interactive `EcBackdrop` demos built directly
/// on [EcBackdropBox] and [EcBackdropContainer].
///
/// Uses [LayoutBuilder] to pass bounded parent dimensions into [EcBackdropBox],
/// places a tappable transparent auto-contrast grid pattern in
/// `EcBackdropBox.background`, hosts the live effect in
/// `EcBackdropBox.backdrop`, and composes all overlay controls (including the
/// top-left background tap counter) into a single foreground `child`.
///
/// Renders:
/// - A top-left translucent background tap counter (tap to reset) that proves
///   pointer events pass cleanly through decorative backdrops to `background`.
/// - A top-right translucent bar with independent Day/Night brightness toggle,
///   transparent contrast grid pattern toggle, and expandable 10-swatch
///   `ColorScheme` palette (`surfaceDim`, `surfaceContainerHighest`, `primary`,
///   `secondary`, `tertiary`, `error`, and their `Container` variants) plus Hex
///   input and default-surface reset.
/// - An independent translucent [EcBackdropControllerBar] directly beneath the
///   top bar whenever the active demo has a playback `controller`.
/// - A bottom-right translucent toggle button (`48×48`, `radius: 12`, `0.50`
///   resting opacity, `0.75` hover/focus opacity).
/// - A floating bottom settings box housing the single-line selectable Dart
///   snippet alongside the reset action, followed by scrollable effect-specific
///   controls sized responsively for touch on mobile viewports.
class const EcBackdropDemoFrame({
  super.key,

  /// Reactive active demo model rendered inside this frame.
  required final ValueListenable<EcBackdropDemoModel> demo,

  /// Initial Day/Night brightness when [brightness] is omitted. Defaults to
  /// [Brightness.dark].
  final Brightness initialBrightness = .dark,

  /// Initial visibility of the transparent contrast grid pattern when
  /// [showPattern] is omitted. Defaults to `false`.
  final bool initialShowPattern = false,

  /// Initial solid background color when [backgroundColor] is omitted.
  /// Defaults to `null` (uses the active [ColorScheme.surface]).
  final Color? initialBackgroundColor,

  /// Initial panel expansion state when [expanded] is omitted. Defaults to
  /// `false`.
  final bool initialExpanded = false,

  /// Optional external notifier controlling Day/Night brightness.
  final ValueNotifier<Brightness>? brightness,

  /// Optional external notifier controlling whether the transparent grid
  /// pattern is shown in `EcBackdropBox.background`.
  final ValueNotifier<bool>? showPattern,

  /// Optional external notifier controlling the solid background color applied
  /// to `EcBackdropBox.color`. A `null` value falls back to
  /// [ColorScheme.surface].
  final ValueNotifier<Color?>? backgroundColor,

  /// Optional external notifier controlling whether the bottom settings box is
  /// expanded.
  final ValueNotifier<bool>? expanded,
}) extends StatefulWidget {
  @override
  State<EcBackdropDemoFrame> createState() => _EcBackdropDemoFrameState();
}

class _EcBackdropDemoFrameState extends State<EcBackdropDemoFrame> {
  static const Color _kSeedColor = Color(0xFF38BDF8);

  static final ThemeData _demoDarkTheme = ThemeData.from(
    colorScheme: const ColorScheme.dark(
      primary: _kSeedColor,
      surface: Color(0xFF0F172A),
    ),
    useMaterial3: true,
  );

  ValueNotifier<Brightness>? _ownedBrightness;
  ValueNotifier<bool>? _ownedShowPattern;
  ValueNotifier<Color?>? _ownedBackgroundColor;
  ValueNotifier<bool>? _ownedExpanded;
  final ValueNotifier<int> _backgroundTapCount = ValueNotifier<int>(0);
  _ColorSchemeRole? _selectedColorRole;
  bool _paletteOpen = false;

  ValueNotifier<Brightness> get _brightnessNotifier =>
      widget.brightness ?? _ownedBrightness!;

  ValueNotifier<bool> get _showPatternNotifier =>
      widget.showPattern ?? _ownedShowPattern!;

  ValueNotifier<Color?> get _backgroundColorNotifier =>
      widget.backgroundColor ?? _ownedBackgroundColor!;

  ValueNotifier<bool> get _expandedNotifier =>
      widget.expanded ?? _ownedExpanded!;

  @override
  void initState() {
    super.initState();
    if (widget.brightness == null) {
      _ownedBrightness = ValueNotifier<Brightness>(widget.initialBrightness);
    }
    if (widget.showPattern == null) {
      _ownedShowPattern = ValueNotifier<bool>(widget.initialShowPattern);
    }
    if (widget.backgroundColor == null) {
      _ownedBackgroundColor = ValueNotifier<Color?>(
        widget.initialBackgroundColor,
      );
    }
    if (widget.expanded == null) {
      _ownedExpanded = ValueNotifier<bool>(widget.initialExpanded);
    }
  }

  @override
  void didUpdateWidget(covariant EcBackdropDemoFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.brightness != widget.brightness) {
      if (widget.brightness != null) {
        _ownedBrightness?.dispose();
        _ownedBrightness = null;
      } else {
        _ownedBrightness ??= ValueNotifier<Brightness>(
          oldWidget.brightness?.value ?? widget.initialBrightness,
        );
      }
    }
    if (oldWidget.showPattern != widget.showPattern) {
      if (widget.showPattern != null) {
        _ownedShowPattern?.dispose();
        _ownedShowPattern = null;
      } else {
        _ownedShowPattern ??= ValueNotifier<bool>(
          oldWidget.showPattern?.value ?? widget.initialShowPattern,
        );
      }
    }
    if (oldWidget.backgroundColor != widget.backgroundColor) {
      if (widget.backgroundColor != null) {
        _ownedBackgroundColor?.dispose();
        _ownedBackgroundColor = null;
      } else {
        _ownedBackgroundColor ??= ValueNotifier<Color?>(
          oldWidget.backgroundColor?.value ?? widget.initialBackgroundColor,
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
    _ownedBrightness?.dispose();
    _ownedShowPattern?.dispose();
    _ownedBackgroundColor?.dispose();
    _ownedExpanded?.dispose();
    _backgroundTapCount.dispose();
    super.dispose();
  }

  ColorScheme _resolveColorScheme(BuildContext context, Brightness target) {
    final themeScheme = Theme.of(context).colorScheme;
    if (themeScheme.brightness == target) {
      return themeScheme;
    }
    return ColorScheme.fromSeed(
      seedColor: _kSeedColor,
      brightness: target,
      dynamicSchemeVariant: .vibrant,
    );
  }

  void _handleBrightnessToggle(BuildContext context) {
    final next = _brightnessNotifier.value == .dark
        ? Brightness.light
        : Brightness.dark;
    _brightnessNotifier.value = next;

    final role = _selectedColorRole;
    if (role != null) {
      _backgroundColorNotifier.value = _colorForRole(
        _resolveColorScheme(context, next),
        role,
      );
    } else if (_backgroundColorNotifier.value != null) {
      _backgroundColorNotifier.value = null;
    }
  }

  void _handlePatternToggle() {
    _showPatternNotifier.value = !_showPatternNotifier.value;
  }

  void _handlePaletteToggle() {
    setState(() => _paletteOpen = !_paletteOpen);
  }

  void _handleRoleSelected(ColorScheme scheme, _ColorSchemeRole role) {
    _selectedColorRole = role;
    _backgroundColorNotifier.value = _colorForRole(scheme, role);
  }

  void _handleHexColorChanged(Color color) {
    _selectedColorRole = null;
    _backgroundColorNotifier.value = color;
  }

  void _handleResetSurfaceColor() {
    _selectedColorRole = null;
    _backgroundColorNotifier.value = null;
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

      final hasWidth =
          constraints.hasBoundedWidth && constraints.maxWidth.isFinite;
      final hasHeight =
          constraints.hasBoundedHeight && constraints.maxHeight.isFinite;

      final surfaceListenable = Listenable.merge([
        _brightnessNotifier,
        _showPatternNotifier,
        _backgroundColorNotifier,
      ]);

      // Keep the backdrop subtree outside surface rebuilds so switching colors
      // or patterns never resets simulation state.
      final backdropWidget = ValueListenableBuilder<EcBackdropDemoModel>(
        valueListenable: widget.demo,
        builder: (context, model, _) => ListenableBuilder(
          listenable: model,
          builder: (context, _) => KeyedSubtree(
            key: ValueKey(model),
            child: model.buildBackdrop(context),
          ),
        ),
      );

      final foreground = Stack(
        fit: .expand,
        children: [
          Positioned(
            top: topEdge,
            left: 12,
            child: Theme(
              data: _demoDarkTheme,
              child: _EcDemoTranslucentSurface(
                child: ValueListenableBuilder<int>(
                  valueListenable: _backgroundTapCount,
                  builder: (context, count, _) => Tooltip(
                    message: 'Background taps (tap to reset)',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _backgroundTapCount.value = 0,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            mainAxisSize: .min,
                            children: [
                              const Icon(
                                Icons.touch_app_rounded,
                                size: 16,
                                color: Color(0xFF38BDF8),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '$count',
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFE2E8F0),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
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
                                        child: Column(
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
                                                  label: 'opacity',
                                                  value: model.opacity,
                                                  min: 0.0,
                                                  max: 1.0,
                                                  decimals: 2,
                                                  onChanged: (v) =>
                                                      model.opacity = v,
                                                ),
                                                if (!model.isStatic) ...[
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
                                                              milliseconds: v
                                                                  .round(),
                                                            ),
                                                  ),
                                                  EcDemoSlider(
                                                    label: 'fadeOutDuration',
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
                                                              milliseconds: v
                                                                  .round(),
                                                            ),
                                                  ),
                                                ],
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
            right: 12,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: math.max(120.0, constraints.maxWidth - 24.0),
              ),
              child: Theme(
                data: _demoDarkTheme,
                child: Column(
                  mainAxisSize: .min,
                  crossAxisAlignment: .end,
                  children: [
                    ListenableBuilder(
                      listenable: surfaceListenable,
                      builder: (context, _) {
                        final brightness = _brightnessNotifier.value;
                        final showPattern = _showPatternNotifier.value;
                        final colorScheme = _resolveColorScheme(
                          context,
                          brightness,
                        );
                        final resolvedColor =
                            _backgroundColorNotifier.value ??
                            colorScheme.surface;

                        return Column(
                          mainAxisSize: .min,
                          crossAxisAlignment: .end,
                          children: [
                            _EcDemoTranslucentSurface(
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: _TopSurfaceBar(
                                  brightness: brightness,
                                  showPattern: showPattern,
                                  paletteOpen: _paletteOpen,
                                  activeColor: resolvedColor,
                                  onToggleBrightness: () =>
                                      _handleBrightnessToggle(context),
                                  onTogglePattern: _handlePatternToggle,
                                  onTogglePalette: _handlePaletteToggle,
                                ),
                              ),
                            ),
                            if (_paletteOpen) ...[
                              const SizedBox(height: 6),
                              _EcDemoTranslucentSurface(
                                child: EcDemoMetrics(
                                  compact: compact,
                                  contentWidth: contentWidth,
                                  child: Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: _ColorSchemePaletteStrip(
                                      colorScheme: colorScheme,
                                      selectedColor: resolvedColor,
                                      hasCustomColor:
                                          _backgroundColorNotifier.value !=
                                          null,
                                      compact: compact,
                                      onRoleSelected: (role) =>
                                          _handleRoleSelected(
                                            colorScheme,
                                            role,
                                          ),
                                      onHexColorChanged: _handleHexColorChanged,
                                      onResetColor: _handleResetSurfaceColor,
                                      onClose: () =>
                                          setState(() => _paletteOpen = false),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        );
                      },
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
          ),
        ],
      );

      return ListenableBuilder(
        listenable: surfaceListenable,
        builder: (context, _) {
          final brightness = _brightnessNotifier.value;
          final showPattern = _showPatternNotifier.value;
          final colorScheme = _resolveColorScheme(context, brightness);
          final resolvedColor =
              _backgroundColorNotifier.value ?? colorScheme.surface;
          final gridLineColor = resolvedColor.computeLuminance() > 0.45
              ? const Color(0x2E0F172A)
              : const Color(0x33FFFFFF);

          return EcBackdropBox(
            width: hasWidth ? constraints.maxWidth : null,
            height: hasHeight ? constraints.maxHeight : null,
            color: resolvedColor,
            background: GestureDetector(
              behavior: .opaque,
              onTap: () => _backgroundTapCount.value++,
              child: showPattern
                  ? RepaintBoundary(
                      child: CustomPaint(
                        painter: _EcDemoGridPatternPainter(
                          lineColor: gridLineColor,
                        ),
                      ),
                    )
                  : const SizedBox.expand(),
            ),
            backdrop: backdropWidget,
            child: foreground,
          );
        },
      );
    },
  );
}

class const _TopSurfaceBar({
  required final Brightness brightness,
  required final bool showPattern,
  required final bool paletteOpen,
  required final Color activeColor,
  required final VoidCallback onToggleBrightness,
  required final VoidCallback onTogglePattern,
  required final VoidCallback onTogglePalette,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final paletteIconColor = activeColor.computeLuminance() > 0.5
        ? const Color(0xFF0F172A)
        : const Color(0xFFFFFFFF);
    return Row(
      mainAxisSize: .min,
      children: [
        Tooltip(
          message: showPattern
              ? 'Background pattern: on'
              : 'Background pattern: off',
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onTogglePattern,
            child: SizedBox.square(
              dimension: 40,
              child: Center(
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(
                      color: showPattern
                          ? const Color(0xFF38BDF8)
                          : const Color(0x66FFFFFF),
                      width: showPattern ? 2.0 : 1.0,
                    ),
                    color: showPattern
                        ? const Color(0x3338BDF8)
                        : const Color(0x00000000),
                  ),
                  child: Icon(
                    Icons.grid_4x4_rounded,
                    size: 16,
                    color: showPattern
                        ? const Color(0xFF38BDF8)
                        : const Color(0xB3E2E8F0),
                  ),
                ),
              ),
            ),
          ),
        ),
        Tooltip(
          message: 'Background color',
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onTogglePalette,
            child: SizedBox.square(
              dimension: 40,
              child: Center(
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(
                      color: paletteOpen
                          ? const Color(0xFF38BDF8)
                          : const Color(0x66FFFFFF),
                      width: paletteOpen ? 2.2 : 1.0,
                    ),
                    color: activeColor,
                  ),
                  child: Icon(
                    Icons.palette_rounded,
                    size: 14,
                    color: paletteIconColor,
                  ),
                ),
              ),
            ),
          ),
        ),
        Tooltip(
          message: brightness == .dark
              ? 'Brightness: dark'
              : 'Brightness: light',
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onToggleBrightness,
            child: SizedBox.square(
              dimension: 40,
              child: Center(
                child: Icon(
                  brightness == .dark
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  size: 20,
                  color: brightness == .dark
                      ? const Color(0xFFE2E8F0)
                      : const Color(0xFFFBBF24),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class const _ColorSchemePaletteStrip({
  required final ColorScheme colorScheme,
  required final Color selectedColor,
  required final bool hasCustomColor,
  required final bool compact,
  required final ValueChanged<_ColorSchemeRole> onRoleSelected,
  required final ValueChanged<Color> onHexColorChanged,
  required final VoidCallback onResetColor,
  required final VoidCallback onClose,
}) extends StatefulWidget {
  @override
  State<_ColorSchemePaletteStrip> createState() =>
      _ColorSchemePaletteStripState();
}

class _ColorSchemePaletteStripState extends State<_ColorSchemePaletteStrip> {
  late final TextEditingController _hexController;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _hexController = TextEditingController(
      text: ecToHexColor(widget.selectedColor),
    );
  }

  @override
  void didUpdateWidget(covariant _ColorSchemePaletteStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedColor != widget.selectedColor &&
        !_focusNode.hasFocus) {
      _hexController.text = ecToHexColor(widget.selectedColor);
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
        for (final role in _ColorSchemeRole.values)
          Builder(
            builder: (context) {
              final swatch = _colorForRole(widget.colorScheme, role);
              final isSelected =
                  widget.selectedColor.toARGB32() == swatch.toARGB32();
              return Tooltip(
                message: 'Color: ${role.name}',
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    _hexController.text = ecToHexColor(swatch);
                    widget.onRoleSelected(role);
                  },
                  child: Container(
                    width: swatchSize,
                    height: swatchSize,
                    decoration: BoxDecoration(
                      color: swatch,
                      shape: .circle,
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF38BDF8)
                            : const Color(0x66FFFFFF),
                        width: isSelected ? 2.2 : 1.0,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        SizedBox.square(
          dimension: 32,
          child: IconButton(
            tooltip: 'Default surface color',
            padding: EdgeInsets.zero,
            iconSize: 18,
            onPressed: hasResetEnabled ? widget.onResetColor : null,
            icon: const Icon(Icons.format_color_reset_rounded),
          ),
        ),
        EcDemoHexField(
          controller: _hexController,
          focusNode: _focusNode,
          onColorParsed: widget.onHexColorChanged,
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

  bool get hasResetEnabled => widget.hasCustomColor;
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
        child: EcBackdropContainer(
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0x40FFFFFF)),
          ),
          clipBehavior: .antiAlias,
          child: Material(type: .transparency, child: widget.child),
        ),
      ),
    ),
  );
}

class _EcDemoGridPatternPainter extends CustomPainter {
  const _EcDemoGridPatternPainter({required this.lineColor});

  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }

    const step = 28.0;
    const majorEvery = 4;

    final minorPaint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.0;
    final majorPaint = Paint()
      ..color = lineColor.withValues(alpha: (lineColor.a * 1.6).clamp(0.0, 1.0))
      ..strokeWidth = 1.25;

    var col = 0;
    for (var x = 0.0; x <= size.width; x += step, col++) {
      canvas.drawLine(
        Offset(x, 0.0),
        Offset(x, size.height),
        col % majorEvery == 0 ? majorPaint : minorPaint,
      );
    }

    var row = 0;
    for (var y = 0.0; y <= size.height; y += step, row++) {
      canvas.drawLine(
        Offset(0.0, y),
        Offset(size.width, y),
        row % majorEvery == 0 ? majorPaint : minorPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_EcDemoGridPatternPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor;
}
