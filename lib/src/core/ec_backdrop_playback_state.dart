// ec_backdrop_playback_state.dart

import 'ec_backdrop_enums.dart';

/// Callback notified when an imperative playback command changes state or
/// requests a reset.
typedef EcBackdropPlaybackListener = void Function();

/// Callback notified when [EcBackdropPlaybackState.status] transitions to a
/// different value.
typedef EcBackdropStatusListener = void Function(EcBackdropStatus status);

/// Pure-Dart playback state machine shared across platform backdrop
/// controllers.
///
/// Tracks [EcBackdropStatus], explicit vs `autoStart` initialization, and
/// monotonically increasing [resetRevision] without depending on Flutter's
/// `ChangeNotifier` or `SchedulerBinding`.
class EcBackdropPlaybackState {
  /// Creates a playback state machine.
  ///
  /// When [initialStatus] is provided, it takes precedence over any later
  /// [applyInitialAutoStart] call.
  EcBackdropPlaybackState({EcBackdropStatus? initialStatus})
    : _status = initialStatus ?? .stopped,
      _hasExplicitStatus = initialStatus != null;

  EcBackdropStatus _status;
  bool _hasExplicitStatus;
  int _resetRevision = 0;
  bool _disposed = false;
  final List<EcBackdropStatusListener> _statusListeners = [];
  final List<EcBackdropPlaybackListener> _commandListeners = [];

  /// Current playback state.
  EcBackdropStatus get status => _status;

  /// Whether playback is currently set to [EcBackdropStatus.running].
  bool get isRunning => _status == .running;

  /// Whether playback is currently set to [EcBackdropStatus.paused].
  bool get isPaused => _status == .paused;

  /// Whether playback is currently set to [EcBackdropStatus.stopped].
  bool get isStopped => _status == .stopped;

  /// Whether an explicit initial status or command has been applied.
  bool get hasExplicitStatus => _hasExplicitStatus;

  /// Monotonically increasing counter incremented on every [stop] and [restart]
  /// command that resets attached backdrops to frame 0.
  int get resetRevision => _resetRevision;

  /// Whether [dispose] has been called on this state machine.
  bool get isDisposed => _disposed;

  /// Starts or resumes playback.
  ///
  /// Returns `true` when [status] actually changed to
  /// [EcBackdropStatus.running].
  bool start() {
    _hasExplicitStatus = true;
    if (_status == .running) return false;
    _status = .running;
    _notifyStatusListeners();
    _notifyCommandListeners();
    return true;
  }

  /// Pauses playback at the current frame.
  ///
  /// Returns `true` when [status] actually changed to
  /// [EcBackdropStatus.paused].
  bool pause() {
    _hasExplicitStatus = true;
    if (_status == .paused) return false;
    _status = .paused;
    _notifyStatusListeners();
    _notifyCommandListeners();
    return true;
  }

  /// Stops playback and increments [resetRevision].
  ///
  /// Returns `true` when [status] actually changed to
  /// [EcBackdropStatus.stopped].
  bool stop() {
    _hasExplicitStatus = true;
    if (_status == .stopped) return false;
    _resetRevision++;
    _status = .stopped;
    _notifyStatusListeners();
    _notifyCommandListeners();
    return true;
  }

  /// Increments [resetRevision] and transitions to [EcBackdropStatus.running].
  ///
  /// Always notifies command listeners even when already running, while
  /// notifying status listeners only when [status] actually changed.
  void restart() {
    _hasExplicitStatus = true;
    _resetRevision++;
    final statusChanged = _status != .running;
    _status = .running;
    if (statusChanged) {
      _notifyStatusListeners();
    }
    _notifyCommandListeners();
  }

  /// Toggles between [EcBackdropStatus.running] and [EcBackdropStatus.paused].
  void toggle() {
    if (_status == .running) {
      pause();
    } else {
      start();
    }
  }

  /// Applies the attached backdrop's initial [autoStart] flag when no explicit
  /// status has been set yet.
  ///
  /// Returns `true` if [status] changed. Pass `notifyStatusListeners: false`
  /// when a platform wrapper defers listener notification (for example, to
  /// avoid notifying Flutter widgets during a build phase).
  bool applyInitialAutoStart(
    bool autoStart, {
    bool notifyStatusListeners = true,
  }) {
    if (_hasExplicitStatus) return false;
    _hasExplicitStatus = true;
    final EcBackdropStatus target = autoStart ? .running : .stopped;
    if (_status == target) return false;
    _status = target;
    if (notifyStatusListeners) {
      _notifyStatusListeners();
    }
    return true;
  }

  /// Registers [listener] to receive [EcBackdropStatus] transitions.
  ///
  /// Ignored after [dispose].
  void addStatusListener(EcBackdropStatusListener listener) {
    if (_disposed) return;
    _statusListeners.add(listener);
  }

  /// Unregisters a previously added status [listener].
  void removeStatusListener(EcBackdropStatusListener listener) {
    _statusListeners.remove(listener);
  }

  /// Registers [listener] to receive imperative playback commands.
  ///
  /// Ignored after [dispose].
  void addCommandListener(EcBackdropPlaybackListener listener) {
    if (_disposed) return;
    _commandListeners.add(listener);
  }

  /// Unregisters a previously added command [listener].
  void removeCommandListener(EcBackdropPlaybackListener listener) {
    _commandListeners.remove(listener);
  }

  /// Marks this state machine as disposed and clears all registered listeners.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _statusListeners.clear();
    _commandListeners.clear();
  }

  void _notifyStatusListeners() {
    if (_disposed || _statusListeners.isEmpty) return;
    final current = _status;
    for (final listener in List<EcBackdropStatusListener>.of(
      _statusListeners,
    )) {
      listener(current);
    }
  }

  void _notifyCommandListeners() {
    if (_disposed || _commandListeners.isEmpty) return;
    for (final listener in List<EcBackdropPlaybackListener>.of(
      _commandListeners,
    )) {
      listener();
    }
  }
}
