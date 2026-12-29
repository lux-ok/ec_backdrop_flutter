// ec_backdrop_controller.dart

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Playback state reported by an [EcBackdropController].
enum EcBackdropStatus {
  /// Stopped and hidden (fully transparent, unmounted layer) with no active
  /// [Ticker], reset to frame 0 once any fade-out completes.
  stopped,

  /// Actively animating (when rate parameters such as `speed` are non-zero).
  running,

  /// Paused and frozen at the current frame with no active [Ticker].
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
/// controller.start();   // Mounts (fading in if configured) and plays.
/// controller.pause();   // Freezes at the current frame.
/// controller.stop();    // Fades out to transparent, unmounts, and resets.
/// controller.restart(); // Resets to frame 0 and starts immediately.
/// ```
///
/// ### External fade synchronization
/// To synchronize opacity with sibling widgets via an outer `AnimatedOpacity`
/// or `FadeTransition`, pass `fadeInDuration: Duration.zero` and
/// `fadeOutDuration: Duration.zero` to the backdrop. Call [start] when beginning
/// the external fade-in, and call [stop] in `onEnd` after the external fade-out
/// completes (optionally calling [pause] when fade-out begins).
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

  /// Starts or resumes playback, mounting and fading in if currently stopped.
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

  /// Stops playback, hides the backdrop (after any configured fade-out),
  /// disposes the active [Ticker], and resets state to frame 0.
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

/// Internal mixin centralizing [Ticker] lifecycle, clamped `dt` stepping,
/// transparent `stopped` layer unmounting, lazy opacity fade transitions, and
/// optional [EcBackdropController] synchronization for animated backdrops.
mixin EcBackdropTickerMixin<T extends StatefulWidget>
    on TickerProviderStateMixin<T> {
  Ticker? _ticker;
  Duration _lastElapsed = Duration.zero;
  EcBackdropController? _attachedController;
  int _lastResetRevision = 0;
  bool _isLayerMounted = false;
  bool _isFadingOut = false;
  AnimationController? _fadeController;

  /// Optional controller provided by the widget.
  EcBackdropController? get backdropController;

  /// Whether playback starts automatically when no explicit controller status
  /// is active.
  bool get backdropAutoStart;

  /// Whether at least one animation rate parameter is greater than `0.0`.
  bool get backdropHasActiveRate;

  /// Opacity fade-in duration when transitioning from stopped to visible.
  ///
  /// Defaults to [Duration.zero] so effects that cannot safely use
  /// [FadeTransition] do not have to opt in.
  Duration get backdropFadeInDuration => Duration.zero;

  /// Opacity fade-out duration when transitioning from visible to stopped.
  ///
  /// Defaults to [Duration.zero] so effects that cannot safely use
  /// [FadeTransition] do not have to opt in.
  Duration get backdropFadeOutDuration => Duration.zero;

  /// Advances animation state using a frame delta clamped to `(0.0, 0.05]`.
  void onBackdropTick(double dt);

  /// Resets animation state back to frame 0 and triggers a repaint.
  void onBackdropReset();

  Duration get _effectiveFadeIn => backdropFadeInDuration > Duration.zero
      ? backdropFadeInDuration
      : Duration.zero;

  Duration get _effectiveFadeOut => backdropFadeOutDuration > Duration.zero
      ? backdropFadeOutDuration
      : Duration.zero;

  EcBackdropStatus get _targetStatus =>
      _attachedController?.status ?? (backdropAutoStart ? .running : .stopped);

  bool get _isTargetVisible => _targetStatus != .stopped;

  bool get _isTargetRunning => _targetStatus == .running;

  /// Builds the backdrop layer, returning an empty [SizedBox.expand] while
  /// fully stopped so painters and repaint boundaries are skipped completely.
  Widget buildBackdropLayer(Widget Function() builder) {
    if (!_isLayerMounted) {
      return const SizedBox.expand();
    }
    final child = builder();
    final fade = _fadeController;
    if (fade == null) {
      return child;
    }
    return FadeTransition(opacity: fade, child: child);
  }

  /// Attaches the initial controller and synchronizes visibility and [Ticker].
  void initBackdropPlayback() {
    _attachController(backdropController, applyInitialAutoStart: true);
    _isLayerMounted = _isTargetVisible;
    _isFadingOut = false;
    _disposeFadeController();
    syncBackdropTicker();
  }

  /// Updates controller attachment, fade durations, visibility, and [Ticker]
  /// state after widget updates.
  void updateBackdropPlayback({
    required EcBackdropController? oldController,
    required bool oldAutoStart,
    bool rateChanged = false,
  }) {
    if (oldController != backdropController) {
      _detachController();
      _attachController(backdropController, applyInitialAutoStart: true);
      _syncPlaybackTransition(resetRequested: false);
      return;
    }
    _syncFadeDurations();
    if (oldController == null &&
        backdropController == null &&
        oldAutoStart != backdropAutoStart) {
      _syncPlaybackTransition(resetRequested: false);
    } else if (rateChanged) {
      syncBackdropTicker();
    }
  }

  /// Detaches any active controller and disposes internal [Ticker] and fade
  /// animation resources.
  void disposeBackdropPlayback() {
    _detachController();
    _disposeFadeController();
    _ticker?.dispose();
    _ticker = null;
    _lastElapsed = Duration.zero;
  }

  /// Starts or disposes the internal [Ticker] based on rate and playback state.
  void syncBackdropTicker() {
    if (!backdropHasActiveRate || (!_isTargetRunning && !_isFadingOut)) {
      _ticker?.dispose();
      _ticker = null;
      _lastElapsed = Duration.zero;
      return;
    }
    if (!_isTargetRunning) return;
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

  void _disposeFadeController() {
    _fadeController?.dispose();
    _fadeController = null;
  }

  void _syncFadeDurations() {
    final fade = _fadeController;
    if (fade == null) return;
    final fadeIn = _effectiveFadeIn;
    final fadeOut = _effectiveFadeOut;
    fade.duration = fadeIn;
    fade.reverseDuration = fadeOut;
    if (_isFadingOut && fadeOut == Duration.zero) {
      _completeFadeOut();
    } else if (!_isFadingOut && fade.isAnimating && fadeIn == Duration.zero) {
      fade.value = 1.0;
    }
  }

  void _handleFadeStatusChanged(AnimationStatus status) {
    if (status == .dismissed && _isFadingOut) {
      _completeFadeOut();
    }
  }

  void _completeFadeOut() {
    _isFadingOut = false;
    _isLayerMounted = false;
    _disposeFadeController();
    syncBackdropTicker();
    _lastElapsed = Duration.zero;
    onBackdropReset();
    if (mounted) {
      setState(() {});
    }
  }

  void _syncPlaybackTransition({required bool resetRequested}) {
    if (!_isTargetVisible) {
      if (!_isLayerMounted || _isFadingOut) {
        syncBackdropTicker();
        return;
      }
      final fadeOut = _effectiveFadeOut;
      if (fadeOut == Duration.zero) {
        _completeFadeOut();
        return;
      }
      _isFadingOut = true;
      var createdController = false;
      if (_fadeController == null) {
        _fadeController = AnimationController(
          vsync: this,
          value: 1.0,
          duration: _effectiveFadeIn,
          reverseDuration: fadeOut,
        )..addStatusListener(_handleFadeStatusChanged);
        createdController = true;
      } else {
        _fadeController!.reverseDuration = fadeOut;
      }
      _fadeController!.reverse();
      syncBackdropTicker();
      if (createdController && mounted) {
        setState(() {});
      }
      return;
    }

    if (!_isLayerMounted) {
      if (resetRequested) {
        _lastElapsed = Duration.zero;
        onBackdropReset();
      }
      _isFadingOut = false;
      _isLayerMounted = true;
      _disposeFadeController();
      final fadeIn = _effectiveFadeIn;
      if (fadeIn > Duration.zero) {
        _fadeController = AnimationController(
          vsync: this,
          value: 0.0,
          duration: fadeIn,
          reverseDuration: _effectiveFadeOut,
        )..addStatusListener(_handleFadeStatusChanged);
        _fadeController!.forward();
      }
      syncBackdropTicker();
      if (mounted) {
        setState(() {});
      }
      return;
    }

    if (_isFadingOut) {
      _isFadingOut = false;
      if (resetRequested) {
        _lastElapsed = Duration.zero;
        onBackdropReset();
      }
      final fadeIn = _effectiveFadeIn;
      if (fadeIn == Duration.zero) {
        _fadeController?.value = 1.0;
      } else {
        _fadeController!.duration = fadeIn;
        _fadeController!.forward();
      }
      syncBackdropTicker();
      return;
    }

    if (resetRequested) {
      _lastElapsed = Duration.zero;
      onBackdropReset();
    }
    syncBackdropTicker();
  }

  void _handleControllerChanged() {
    final controller = _attachedController;
    if (controller == null) return;
    final resetRequested = controller._resetRevision != _lastResetRevision;
    if (resetRequested) {
      _lastResetRevision = controller._resetRevision;
    }
    _syncPlaybackTransition(resetRequested: resetRequested);
  }
}
