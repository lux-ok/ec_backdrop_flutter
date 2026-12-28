// ec_backdrop_demo_frame.dart

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../flutter_ec_backdrop.dart';
import 'ec_backdrop_controller_bar.dart';

/// Preview surface painted behind a backdrop inside [EcBackdropDemoFrame].
enum EcDemoSurface {
  /// Deep navy solid canvas ideal for bright translucent effects.
  dark,

  /// Soft light slate canvas ideal for dark strokes and vignettes.
  light,

  /// High-contrast gradient and geometric pattern ideal for frosted blur.
  pattern,
}

/// Reusable unconstrained showcase shell for interactive `EcBackdrop` demos.
///
/// Expands to fill available parent constraints using a [Stack]. Starts
/// collapsed with a bottom-right translucent settings button (`radius: 12`,
/// `0.50` resting opacity, `0.75` hover/focus opacity). Opening it toggles the
/// button to a close icon and reveals a floating bottom settings panel housing
/// optional [EcBackdropControllerBar], surface switcher, reset action,
/// single-line selectable Dart code, and [settings].
class const EcBackdropDemoFrame({
  super.key,

  /// Live backdrop widget previewed across the full available area.
  required final Widget backdrop,

  /// Effect-specific property editor rendered inside the floating settings box.
  required final Widget settings,

  /// Compact single-line Dart snippet representing the current configuration.
  required final String code,

  /// Optional playback controller displayed in the settings box header.
  final EcBackdropController? controller,

  /// Optional callback invoked by the header reset button to restore defaults.
  final VoidCallback? onReset,

  /// Initial preview surface behind [backdrop]. Defaults to
  /// [EcDemoSurface.dark].
  final EcDemoSurface initialSurface = .dark,

  /// Whether the settings panel starts expanded. Defaults to `false`.
  final bool initialExpanded = false,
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

  late bool _expanded;
  late EcDemoSurface _surface;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initialExpanded;
    _surface = widget.initialSurface;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final hasHeight =
          constraints.hasBoundedHeight && constraints.maxHeight.isFinite;
      final maxHeight = hasHeight
          ? math.min(
              math.max(80.0, constraints.maxHeight - 24.0),
              math.max(140.0, constraints.maxHeight * 0.42).clamp(80.0, 280.0),
            )
          : 280.0;

      return Stack(
        fit: .expand,
        children: [
          Positioned.fill(child: _EcDemoSurfaceCanvas(surface: _surface)),
          Positioned.fill(child: widget.backdrop),
          if (_expanded)
            Positioned(
              left: 12,
              right: 60,
              bottom: 12,
              child: Theme(
                data: _demoDarkTheme,
                child: _EcDemoTranslucentSurface(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: maxHeight),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        mainAxisSize: .min,
                        crossAxisAlignment: .stretch,
                        children: [
                          SingleChildScrollView(
                            scrollDirection: .horizontal,
                            child: Row(
                              mainAxisSize: .min,
                              children: [
                                if (widget.controller case final ctrl?) ...[
                                  EcBackdropControllerBar(controller: ctrl),
                                  const SizedBox(width: 8),
                                  const _HeaderDivider(),
                                  const SizedBox(width: 8),
                                ],
                                _SurfaceSwitcher(
                                  selected: _surface,
                                  onChanged: (next) =>
                                      setState(() => _surface = next),
                                ),
                                if (widget.onReset case final onReset?) ...[
                                  const SizedBox(width: 6),
                                  SizedBox.square(
                                    dimension: 28,
                                    child: IconButton(
                                      tooltip: 'Reset defaults',
                                      padding: EdgeInsets.zero,
                                      iconSize: 16,
                                      onPressed: onReset,
                                      icon: const Icon(Icons.refresh_rounded),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0x28FFFFFF),
                              ),
                            ),
                            child: SelectionArea(
                              child: SingleChildScrollView(
                                scrollDirection: .horizontal,
                                child: Text(
                                  widget.code,
                                  maxLines: 1,
                                  softWrap: false,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 11,
                                    color: Color(0xFFE2E8F0),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Flexible(
                            child: SingleChildScrollView(
                              child: widget.settings,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            right: 12,
            bottom: 12,
            child: Theme(
              data: _demoDarkTheme,
              child: _EcDemoTranslucentSurface(
                child: SizedBox.square(
                  dimension: 40,
                  child: IconButton(
                    tooltip: _expanded ? 'Close settings' : 'Open settings',
                    padding: EdgeInsets.zero,
                    iconSize: 20,
                    onPressed: () => setState(() => _expanded = !_expanded),
                    icon: Icon(
                      _expanded ? Icons.close_rounded : Icons.settings_rounded,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _HeaderDivider extends StatelessWidget {
  const _HeaderDivider();

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 1,
    height: 18,
    child: ColoredBox(color: Color(0x33FFFFFF)),
  );
}

class const _SurfaceSwitcher({
  required final EcDemoSurface selected,
  required final ValueChanged<EcDemoSurface> onChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: .min,
    children: [
      for (final surface in EcDemoSurface.values) ...[
        Tooltip(
          message: 'Surface: ${surface.name}',
          child: InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: () => onChanged(surface),
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: selected == surface
                      ? const Color(0xFF38BDF8)
                      : const Color(0x55FFFFFF),
                  width: selected == surface ? 1.8 : 1.0,
                ),
                color: switch (surface) {
                  .dark => const Color(0xFF0B1120),
                  .light => const Color(0xFFF1F5F9),
                  .pattern => null,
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
            ),
          ),
        ),
        if (surface != EcDemoSurface.values.last) const SizedBox(width: 4),
      ],
    ],
  );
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

class const _EcDemoSurfaceCanvas({required final EcDemoSurface surface})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => switch (surface) {
    .dark => const ColoredBox(color: Color(0xFF0B1120)),
    .light => const ColoredBox(color: Color(0xFFF1F5F9)),
    .pattern => const RepaintBoundary(
      child: CustomPaint(painter: _EcDemoPatternPainter()),
    ),
  };
}

class _EcDemoPatternPainter extends CustomPainter {
  const _EcDemoPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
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
