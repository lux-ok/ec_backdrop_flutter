// ec_backdrop_controller.dart

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Playback state reported by an [EcBackdropController].
enum EcBackdropStatus {
  /// Stopped at frame 0 with no active [Ticker].
  stopped,

  /// Actively animating (when rate parameters such as `speed` are non-zero).
  running,

  /// Paused at the current frame with no active [Ticker].
  paused,
}

/// Imperative playback controller for animated `EcBackdrop` widgets.
///
/// Pass an optional instance to any animated `EcBackdrop.xxx(controller: ...)`
/// factory to control playback with [start], [pause], [stop], [restart], and
/// [toggle]. When omitted, backdrops start automatically according to their
/// `autoStart` flag (which defaults to `true`).
///
/// When [initialStatus] is omitted, the first attached backdrop applies its
/// `autoStart` parameter without disrupting an ongoing build frame.
///
/// ### Basic usage
/// ```dart
/// final controller = EcBackdropController();
///
/// EcBackdrop.snow(controller: controller, autoStart: false);
///
/// controller.start();
/// controller.pause();
/// controller.stop(); // Resets to frame 0.
/// controller.restart(); // Resets to frame 0 and starts immediately.
/// ```
class EcBackdropController extends ChangeNotifier {
  /// Creates a playback controller.
  ///
  /// When [initialStatus] is provided, it takes precedence over the attached
  /// backdrop's `autoStart` value.
  EcBackdropController({EcBackdropStatus? initialStatus})
    : _status = initialStatus ?? .stopped,
      _hasExplicitStatus = initialStatus != null;

  EcBackdropStatus _status;
  bool _hasExplicitStatus;
  int _resetRevision = 0;
  bool _disposed = false;

  /// Current playback state.
  EcBackdropStatus get status => _status;

  /// Whether playback is currently set to [EcBackdropStatus.running].
  bool get isRunning => _status == .running;

  /// Whether playback is currently set to [EcBackdropStatus.paused].
  bool get isPaused => _status == .paused;

  /// Whether playback is currently set to [EcBackdropStatus.stopped].
  bool get isStopped => _status == .stopped;

  /// Starts or resumes playback from the current frame.
  void start() {
    _hasExplicitStatus = true;
    if (_status == .running) return;
    _status = .running;
    notifyListeners();
  }

  /// Pauses playback at the current frame and disposes the active [Ticker].
  void pause() {
    _hasExplicitStatus = true;
    if (_status == .paused) return;
    _status = .paused;
    notifyListeners();
  }

  /// Stops playback, disposes the active [Ticker], and resets to frame 0.
  void stop() {
    _hasExplicitStatus = true;
    if (_status == .stopped) return;
    _status = .stopped;
    _resetRevision++;
    notifyListeners();
  }

  /// Resets to frame 0 and immediately starts playback.
  void restart() {
    _hasExplicitStatus = true;
    _status = .running;
    _resetRevision++;
    notifyListeners();
  }

  /// Toggles between [EcBackdropStatus.running] and [EcBackdropStatus.paused].
  void toggle() {
    if (_status == .running) {
      pause();
    } else {
      start();
    }
  }

  void _applyInitialAutoStart(bool autoStart) {
    if (_hasExplicitStatus) return;
    _hasExplicitStatus = true;
    final EcBackdropStatus target = autoStart ? .running : .stopped;
    if (_status == target) return;
    _status = target;
    if (hasListeners) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!_disposed) notifyListeners();
      });
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Internal mixin centralizing [Ticker] lifecycle, clamped `dt` stepping, and
/// optional [EcBackdropController] synchronization for animated backdrops.
mixin EcBackdropTickerMixin<T extends StatefulWidget>
    on TickerProviderStateMixin<T> {
  Ticker? _ticker;
  Duration _lastElapsed = Duration.zero;
  EcBackdropController? _attachedController;
  int _lastResetRevision = 0;

  /// Optional controller provided by the widget.
  EcBackdropController? get backdropController;

  /// Whether playback starts automatically when no explicit controller status
  /// is active.
  bool get backdropAutoStart;

  /// Whether at least one animation rate parameter is greater than `0.0`.
  bool get backdropHasActiveRate;

  /// Advances animation state using a frame delta clamped to `(0.0, 0.05]`.
  void onBackdropTick(double dt);

  /// Resets animation state back to frame 0 and triggers a repaint.
  void onBackdropReset();

  bool get _isPlaybackRunning =>
      _attachedController?.isRunning ?? backdropAutoStart;

  /// Attaches the initial controller and synchronizes the [Ticker].
  void initBackdropPlayback() {
    _attachController(backdropController, applyInitialAutoStart: true);
    syncBackdropTicker();
  }

  /// Updates controller attachment and [Ticker] state after widget updates.
  void updateBackdropPlayback({
    required EcBackdropController? oldController,
    required bool oldAutoStart,
    bool rateChanged = false,
  }) {
    if (oldController != backdropController) {
      _detachController();
      _attachController(backdropController, applyInitialAutoStart: true);
      syncBackdropTicker();
      return;
    }
    if (rateChanged ||
        (_attachedController == null && oldAutoStart != backdropAutoStart)) {
      syncBackdropTicker();
    }
  }

  /// Detaches any active controller and disposes the internal [Ticker].
  void disposeBackdropPlayback() {
    _detachController();
    _ticker?.dispose();
    _ticker = null;
    _lastElapsed = Duration.zero;
  }

  /// Starts or disposes the internal [Ticker] based on rate and playback state.
  void syncBackdropTicker() {
    if (!backdropHasActiveRate || !_isPlaybackRunning) {
      _ticker?.dispose();
      _ticker = null;
      _lastElapsed = Duration.zero;
      return;
    }
    if (_ticker != null) return;
    _lastElapsed = Duration.zero;
    _ticker = createTicker((elapsed) {
      final dt = _lastElapsed == Duration.zero
          ? (1.0 / 60.0)
          : (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
      _lastElapsed = elapsed;
      if (dt <= 0.0) return;
      onBackdropTick(dt > 0.05 ? 0.05 : dt);
    })..start();
  }

  void _attachController(
    EcBackdropController? controller, {
    required bool applyInitialAutoStart,
  }) {
    _attachedController = controller;
    if (controller == null) {
      _lastResetRevision = 0;
      return;
    }
    if (applyInitialAutoStart) {
      controller._applyInitialAutoStart(backdropAutoStart);
    }
    _lastResetRevision = controller._resetRevision;
    controller.addListener(_handleControllerChanged);
  }

  void _detachController() {
    _attachedController?.removeListener(_handleControllerChanged);
    _attachedController = null;
  }

  void _handleControllerChanged() {
    final controller = _attachedController;
    if (controller == null) return;
    if (controller._resetRevision != _lastResetRevision) {
      _lastResetRevision = controller._resetRevision;
      _lastElapsed = Duration.zero;
      onBackdropReset();
    }
    syncBackdropTicker();
  }
}
