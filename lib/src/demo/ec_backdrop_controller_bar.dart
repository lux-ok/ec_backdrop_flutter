// ec_backdrop_controller_bar.dart

import 'package:material_ui/material_ui.dart';

import '../../flutter_ec_backdrop.dart';

/// Standalone toggle button switching between play and pause on [controller].
///
/// Listens to [EcBackdropController.statusListenable] directly so it can be
/// embedded alone or composed inside [EcBackdropControllerBar]. Displays
/// [Icons.pause_rounded] while [EcBackdropStatus.running] and
/// [Icons.play_arrow_rounded] while paused or stopped.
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
          final isRunning = status == .running;
          return _EcControllerIconButton(
            tooltip: isRunning ? 'Pause' : 'Play',
            icon: isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
            selected: isRunning,
            size: size,
            iconSize: iconSize,
            onPressed: isRunning ? controller.pause : controller.start,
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
          icon: Icons.stop_rounded,
          selected: false,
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
          icon: Icons.replay_rounded,
          selected: false,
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
/// `package:flutter_ec_backdrop/demo.dart`.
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
  required final IconData icon,
  required final bool selected,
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
        backgroundColor: selected
            ? const Color(0x4438BDF8)
            : Colors.transparent,
        foregroundColor: selected
            ? const Color(0xFF7DD3FC)
            : const Color(0xF2FFFFFF),
        disabledBackgroundColor: Colors.transparent,
        disabledForegroundColor: const Color(0x4DFFFFFF),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: onPressed,
      icon: Icon(icon),
    ),
  );
}
