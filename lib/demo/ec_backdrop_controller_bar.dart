// ec_backdrop_controller_bar.dart

import 'package:material_ui/material_ui.dart';

import '../flutter_ec_backdrop.dart';

/// Compact playback control bar wired to an [EcBackdropController].
///
/// Renders play (`start`), pause, stop (reset to frame 0), and restart buttons
/// alongside the current [EcBackdropStatus] label.
class const EcBackdropControllerBar({
  super.key,

  /// Controller observed and mutated by the playback buttons.
  required final EcBackdropController controller,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final status = controller.status;
      return Row(
        mainAxisSize: .min,
        children: [
          _ControllerIconButton(
            tooltip: 'Start',
            icon: Icons.play_arrow_rounded,
            selected: status == .running,
            onPressed: controller.start,
          ),
          const SizedBox(width: 2),
          _ControllerIconButton(
            tooltip: 'Pause',
            icon: Icons.pause_rounded,
            selected: status == .paused,
            onPressed: controller.pause,
          ),
          const SizedBox(width: 2),
          _ControllerIconButton(
            tooltip: 'Stop',
            icon: Icons.stop_rounded,
            selected: status == .stopped,
            onPressed: controller.stop,
          ),
          const SizedBox(width: 2),
          _ControllerIconButton(
            tooltip: 'Restart',
            icon: Icons.replay_rounded,
            selected: false,
            onPressed: controller.restart,
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: status == .running
                  ? const Color(0x3338BDF8)
                  : const Color(0x22FFFFFF),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              status.name,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: status == .running
                    ? const Color(0xFF7DD3FC)
                    : const Color(0xCCFFFFFF),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class const _ControllerIconButton({
  required final String tooltip,
  required final IconData icon,
  required final bool selected,
  required final VoidCallback onPressed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 28,
    child: IconButton(
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      iconSize: 16,
      style: IconButton.styleFrom(
        backgroundColor: selected
            ? const Color(0x4438BDF8)
            : Colors.transparent,
        foregroundColor: selected
            ? const Color(0xFF7DD3FC)
            : const Color(0xE6FFFFFF),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: onPressed,
      icon: Icon(icon),
    ),
  );
}
