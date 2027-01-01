// ec_backdrop_controller_bar.dart

import 'package:ec_backdrop_flutter/ec_backdrop_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Standalone toggle button switching between play and pause on [controller].
///
/// Listens to [EcBackdropController.statusListenable] directly so it can be
/// Displays [Icons.pause_rounded] (`Pause`) while [EcBackdropStatus.running],
/// a custom rounded play-pause (`▶||`) vector icon (`Resume`) while
/// [EcBackdropStatus.paused], and [Icons.play_arrow_rounded] (`Play`) while
/// [EcBackdropStatus.stopped].
class const EcBackdropPlayPauseButton({
  super.key,

  /// Controller observed and mutated by this button.
  required final EcBackdropController controller,

  /// Square touch-target dimension in logical pixels. Defaults to `40.0`.
  final double size = 40.0,

  /// Icon glyph size in logical pixels. Defaults to `20.0`.
  final double iconSize = 20.0,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<EcBackdropStatus>(
        valueListenable: controller.statusListenable,
        builder: (context, status, _) {
          final (tooltip, icon, bg, fg, onPressed) = switch (status) {
            .running => (
              'Pause',
              const Icon(Icons.pause_rounded),
              const Color(0x4438BDF8),
              const Color(0xFF7DD3FC),
              controller.pause,
            ),
            .paused => (
              'Resume',
              _EcPlayPauseVectorIcon(size: iconSize),
              const Color(0x33FBBF24),
              const Color(0xFFFDE68A),
              controller.start,
            ),
            .stopped => (
              'Play',
              const Icon(Icons.play_arrow_rounded),
              null,
              null,
              controller.start,
            ),
          };
          return _EcControllerIconButton(
            tooltip: tooltip,
            icon: icon,
            backgroundColor: bg,
            foregroundColor: fg,
            size: size,
            iconSize: iconSize,
            onPressed: onPressed,
          );
        },
      );
}

/// Standalone button that calls [EcBackdropController.stop] when active.
///
/// Automatically disables itself while [EcBackdropStatus.stopped].
class const EcBackdropStopButton({
  super.key,

  /// Controller observed and mutated by this button.
  required final EcBackdropController controller,

  /// Square touch-target dimension in logical pixels. Defaults to `40.0`.
  final double size = 40.0,

  /// Icon glyph size in logical pixels. Defaults to `20.0`.
  final double iconSize = 20.0,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<EcBackdropStatus>(
        valueListenable: controller.statusListenable,
        builder: (context, status, _) => _EcControllerIconButton(
          tooltip: 'Stop',
          icon: const Icon(Icons.stop_rounded),
          size: size,
          iconSize: iconSize,
          onPressed: status == .stopped ? null : controller.stop,
        ),
      );
}

/// Standalone button that calls [EcBackdropController.restart] when active.
///
/// Automatically disables itself while [EcBackdropStatus.stopped].
class const EcBackdropRestartButton({
  super.key,

  /// Controller observed and mutated by this button.
  required final EcBackdropController controller,

  /// Square touch-target dimension in logical pixels. Defaults to `40.0`.
  final double size = 40.0,

  /// Icon glyph size in logical pixels. Defaults to `20.0`.
  final double iconSize = 20.0,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<EcBackdropStatus>(
        valueListenable: controller.statusListenable,
        builder: (context, status, _) => _EcControllerIconButton(
          tooltip: 'Restart',
          icon: const Icon(Icons.replay_rounded),
          size: size,
          iconSize: iconSize,
          onPressed: status == .stopped ? null : controller.restart,
        ),
      );
}

/// Standalone status pill displaying the current [EcBackdropStatus].
///
/// Subscribes directly to [EcBackdropController.statusListenable] and renders a
/// color-coded dot alongside the status name (`running`, `paused`, or
/// `stopped`).
class const EcBackdropStatusIndicator({
  super.key,

  /// Controller whose playback status is displayed.
  required final EcBackdropController controller,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<EcBackdropStatus>(
        valueListenable: controller.statusListenable,
        builder: (context, status, _) {
          final (bg, fg) = switch (status) {
            .running => (const Color(0x3338BDF8), const Color(0xFF7DD3FC)),
            .paused => (const Color(0x33FBBF24), const Color(0xFFFDE68A)),
            .stopped => (const Color(0x22FFFFFF), const Color(0x99FFFFFF)),
          };
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: .min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(color: fg, shape: .circle),
                ),
                const SizedBox(width: 5),
                Text(
                  status.name,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ],
            ),
          );
        },
      );
}

/// Touch-friendly playback control bar wired to an [EcBackdropController].
///
/// Composes [EcBackdropPlayPauseButton], [EcBackdropStopButton],
/// [EcBackdropRestartButton], and optionally [EcBackdropStatusIndicator].
/// Each sub-widget can also be imported and used independently from
/// `package:ec_backdrop_flutter_demo/widgets.dart`.
class const EcBackdropControllerBar({
  super.key,

  /// Controller observed and mutated by the playback buttons.
  required final EcBackdropController controller,

  /// Whether to show [EcBackdropStatusIndicator] next to the buttons.
  /// Defaults to `true`.
  final bool showStatusIndicator = true,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: .min,
    children: [
      EcBackdropPlayPauseButton(controller: controller),
      const SizedBox(width: 4),
      EcBackdropStopButton(controller: controller),
      const SizedBox(width: 4),
      EcBackdropRestartButton(controller: controller),
      if (showStatusIndicator) ...[
        const SizedBox(width: 6),
        EcBackdropStatusIndicator(controller: controller),
      ],
    ],
  );
}

class const _EcControllerIconButton({
  required final String tooltip,
  required final Widget icon,
  final Color? backgroundColor,
  final Color? foregroundColor,
  required final double size,
  required final double iconSize,
  required final VoidCallback? onPressed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: IconButton(
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      iconSize: iconSize,
      style: IconButton.styleFrom(
        backgroundColor: backgroundColor ?? Colors.transparent,
        foregroundColor: foregroundColor ?? const Color(0xF2FFFFFF),
        disabledBackgroundColor: Colors.transparent,
        disabledForegroundColor: const Color(0x4DFFFFFF),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: onPressed,
      icon: icon,
    ),
  );
}

class const _EcPlayPauseVectorIcon({required final double size})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final color = IconTheme.of(context).color ?? const Color(0xF2FFFFFF);
    return Semantics(
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _EcPlayPauseIconPainter(color: color)),
      ),
    );
  }
}

class const _EcPlayPauseIconPainter({required final Color color})
    extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }
    final s = size.shortestSide / 24.0;
    final fillPaint = Paint()
      ..color = color
      ..style = .fill
      ..isAntiAlias = true;
    final strokePaint = Paint()
      ..color = color
      ..style = .stroke
      ..strokeWidth = 1.6 * s
      ..strokeJoin = .round
      ..strokeCap = .round
      ..isAntiAlias = true;

    final triangle = Path()
      ..moveTo(4.4 * s, 7.2 * s)
      ..lineTo(11.0 * s, 12.0 * s)
      ..lineTo(4.4 * s, 16.8 * s)
      ..close();
    canvas
      ..drawPath(triangle, fillPaint)
      ..drawPath(triangle, strokePaint)
      ..drawRRect(
        RRect.fromLTRBR(
          13.6 * s,
          6.3 * s,
          16.0 * s,
          17.7 * s,
          Radius.circular(1.2 * s),
        ),
        fillPaint,
      )
      ..drawRRect(
        RRect.fromLTRBR(
          18.0 * s,
          6.3 * s,
          20.4 * s,
          17.7 * s,
          Radius.circular(1.2 * s),
        ),
        fillPaint,
      );
  }

  @override
  bool shouldRepaint(covariant _EcPlayPauseIconPainter oldDelegate) =>
      oldDelegate.color != color;
}
