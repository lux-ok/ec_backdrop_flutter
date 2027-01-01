// ec_sim_motion.dart

/// Framework-independent motion finite-state machine shared by animated
/// simulation controllers.
library;

/// Motion state tracked by an [EcSimMotionState].
enum EcSimMotionStatus {
  /// Stopped and reset with no active frame loop.
  stopped,

  /// Actively stepping simulation time.
  running,

  /// Paused at the current state with no active frame loop.
  paused,
}

/// Callback notified when an imperative motion command changes state or
/// requests a reset.
typedef EcSimMotionListener = void Function();

/// Callback notified when [EcSimMotionState.status] transitions to a different
/// value.
typedef EcSimMotionStatusListener = void Function(EcSimMotionStatus status);

/// Pure-Dart motion finite-state machine (`stopped`, `running`, `paused`).
///
/// Tracks [EcSimMotionStatus], explicit vs automatic initial startup, and a
/// monotonically increasing [resetRevision] without depending on Flutter's
/// `ChangeNotifier` or `SchedulerBinding`.
class EcSimMotionState {
  /// Creates a motion state machine.
  ///
  /// When [initialStatus] is provided, it takes precedence over any later
  /// [applyInitialAutoStart] call.
  EcSimMotionState({EcSimMotionStatus? initialStatus})
    : _status = initialStatus ?? .stopped,
      _hasExplicitStatus = initialStatus != null;

  EcSimMotionStatus _status;
  bool _hasExplicitStatus;
  int _resetRevision = 0;
  bool _disposed = false;
  final List<EcSimMotionStatusListener> _statusListeners = [];
  final List<EcSimMotionListener> _commandListeners = [];

  /// Current motion state.
  EcSimMotionStatus get status => _status;

  /// Whether motion is currently set to [EcSimMotionStatus.running].
  bool get isRunning => _status == .running;

  /// Whether motion is currently set to [EcSimMotionStatus.paused].
  bool get isPaused => _status == .paused;

  /// Whether motion is currently set to [EcSimMotionStatus.stopped].
  bool get isStopped => _status == .stopped;

  /// Whether an explicit initial status or command has been applied.
  bool get hasExplicitStatus => _hasExplicitStatus;

  /// Monotonically increasing counter incremented on every [stop] and [restart]
  /// command that resets attached simulations to frame 0.
  int get resetRevision => _resetRevision;

  /// Whether [dispose] has been called on this state machine.
  bool get isDisposed => _disposed;

  /// Starts or resumes motion.
  ///
  /// Returns `true` when [status] actually changed to
  /// [EcSimMotionStatus.running].
  bool start() {
    _hasExplicitStatus = true;
    if (_status == .running) return false;
    _status = .running;
    _notifyStatusListeners();
    _notifyCommandListeners();
    return true;
  }

  /// Pauses motion at the current frame.
  ///
  /// Returns `true` when [status] actually changed to
  /// [EcSimMotionStatus.paused].
  bool pause() {
    _hasExplicitStatus = true;
    if (_status == .paused) return false;
    _status = .paused;
    _notifyStatusListeners();
    _notifyCommandListeners();
    return true;
  }

  /// Stops motion and increments [resetRevision].
  ///
  /// Returns `true` when [status] actually changed to
  /// [EcSimMotionStatus.stopped].
  bool stop() {
    _hasExplicitStatus = true;
    if (_status == .stopped) return false;
    _resetRevision++;
    _status = .stopped;
    _notifyStatusListeners();
    _notifyCommandListeners();
    return true;
  }

  /// Increments [resetRevision] and transitions to [EcSimMotionStatus.running].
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

  /// Toggles between [EcSimMotionStatus.running] and [EcSimMotionStatus.paused].
  void toggle() {
    if (_status == .running) {
      pause();
    } else {
      start();
    }
  }

  /// Applies an initial [autoStart] flag when no explicit status has been set
  /// yet.
  ///
  /// Returns `true` if [status] changed. Pass `notifyStatusListeners: false`
  /// when a platform wrapper defers listener notification.
  bool applyInitialAutoStart(
    bool autoStart, {
    bool notifyStatusListeners = true,
  }) {
    if (_hasExplicitStatus) return false;
    _hasExplicitStatus = true;
    final EcSimMotionStatus target = autoStart ? .running : .stopped;
    if (_status == target) return false;
    _status = target;
    if (notifyStatusListeners) {
      _notifyStatusListeners();
    }
    return true;
  }

  /// Registers [listener] to receive [EcSimMotionStatus] transitions.
  ///
  /// Ignored after [dispose].
  void addStatusListener(EcSimMotionStatusListener listener) {
    if (_disposed) return;
    _statusListeners.add(listener);
  }

  /// Unregisters a previously added status [listener].
  void removeStatusListener(EcSimMotionStatusListener listener) {
    _statusListeners.remove(listener);
  }

  /// Registers [listener] to receive imperative motion commands.
  ///
  /// Ignored after [dispose].
  void addCommandListener(EcSimMotionListener listener) {
    if (_disposed) return;
    _commandListeners.add(listener);
  }

  /// Unregisters a previously added command [listener].
  void removeCommandListener(EcSimMotionListener listener) {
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
    for (final listener in List<EcSimMotionStatusListener>.of(
      _statusListeners,
    )) {
      listener(current);
    }
  }

  void _notifyCommandListeners() {
    if (_disposed || _commandListeners.isEmpty) return;
    for (final listener in List<EcSimMotionListener>.of(_commandListeners)) {
      listener();
    }
  }
}
